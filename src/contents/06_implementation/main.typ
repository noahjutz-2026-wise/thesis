#import "/src/template.typ": template_subfigure

= System Design

This chapter describes the software developed to answer the research question of the introduction. Testing it requires a physical labyrinth and a simulated counterpart that are comparable with respect to their dynamics, observations and learning algorithm. The chapter first gives an overview of the components of the system and the dependencies between them (@sec:architecture). It then describes each component in the order in which its artifacts are produced: the real backend, which senses and actuates the physical labyrinth (@sec:real); the simulated backend, which represents the labyrinth in simulation (@sec:sim); the environments that define the learning task on top of both (@sec:task); and the runtimes that train policies in them (@sec:runtime).

== Architectural Overview <sec:architecture>

The system is organized along two axes: the domain (real or simulated) and the architectural layer within each domain, of which there are three. A _backend_ provides access to the labyrinth itself, by sensing and actuating the rig in the real domain and by representing its geometry and dynamics in the simulated one. An _environment_ defines the learning task on top of a backend in terms of observations, actions, rewards, and terminations. We use the term _runtime_ for the code that invokes the learning algorithms through their underlying frameworks to train or evaluate a policy. It defines hyperparameters, seeds, training durations, metrics collection and aggregation, and @DR, as well as policy export and import for transfer or checkpointing. The modules we implement are shown in @fig:components, along with the framework they are built upon. rows correspond to architectural layers, and highlighted areas indicate whether a component provides functionality for the real or simulated game. In total, we contribute three environments for learning to play the labyrinth game: Two Gymnasium environments -- one for the real game and one for the simulated game -- which are interoperable, and one @Mjlab environment, which is much faster due to its GPU acceleration.

#figure(caption: [Broad overview of every component])[
  #include "figures/architecture.typ"
] <fig:components>

Two links connect the domains. The first runs from the real to the simulated domain: recordings taken on the rig by the real backend are used to identify the parameters of the MuJoCo model (@sec:sim_sysid). The second runs through the environments. If transferability is required, then the observations and actions spaces must be defined identically in both, and since only what can be sensed and actuated on the physical rig can be defined at all, this common definition is constrained by the real domain.

Going further into detail, the dependency graphs for each domain are shown in @fig:dags. Each component will be explained in detail in the following sections.

#figure(
  caption: [Directed Acyclic Graphs of dependencies for the real and simulated labyrinth. Dependencies are shown as dashed arrows, artifacts as a note shape and external dependencies as grey boxes.],
)[
  #show: template_subfigure
  #show: align.with(bottom)
  #grid(
    columns: 2,
    [
      #figure(
        caption: [Simulated],
      )[
        #include "figures/dag_sim.typ"
      ] <fig:dags.sim>
    ],

    [
      #figure(
        caption: [Real],
      )[
        #include "figures/dag_real.typ"
      ] <fig:dags.real>
    ],
  )
] <fig:dags>

== Real Backend <sec:real>

The real backend is the software that senses and actuates the physical labyrinth. Its main functional component is a computer vision pipeline that estimates the state of the ball and the board from camera images, supplemented by an inertial sensor and a motor interface. It exposes these sensors and actuators to client programs, and it does not itself define a learning task. The requirements for the backend are given in @tbl:req_real.

// The backend adapts the hardware setup and asynchronous, message-passing node architecture of the @CR project. Our implementation deviates from theirs in that it is simpler, decoupled from the learning process, and containerized.

#figure(
  caption: [Requirements for the real backend.],
)[
  #include "tables/requirements_real.typ"
] <tbl:req_real>

=== Previous Work and Learnings <sec:real_prior>

@CR @cyberrunner is the closest published implementation of a state estimation and actuation loop for this rig, and its design is similar to ours: a camera node that estimates the state of the board and the ball, a set of small nodes that exchange messages, and an actuator interface that accepts velocity commands. @fig:cr_nodes shows the architecture of @CR and ours side-by-side, highlighting the similarities. After training a policy using their published code for a few hours, we observed regular progress of about 30% of the path, but no run was able to reach the goal.

Our requirements are not entirely satisfied by the @CR repository. Because it depends on outdated dependencies, combining it with more modern tools is difficult #footnote[The fork depends on NumPy 1, whereas the algorithm implementations and the simulation toolchain we use require NumPy 2.]. Furthermore, it tightly couples the learning algorithm, a modified version of @DreamerV3, with its code, making it difficult to use other @RL architectures including @PPO. Additionally, performing system identification using camera-derived sensor values requires gathering data from within their @CV pipeline, which is vast and cannot be trivially extended. Resolving these issues would have amounted to a reimplementation in effort, and would have left a larger codebase whose internals are not ours.

#figure(caption: [@CR nodes (left) and reimplementation (right).])[
  #include "figures/nodes.typ"
] <fig:cr_nodes>

=== Architecture <sec:real_arch>

The backend consists of nodes that each run in their own process and exchange messages through a @PubSub. The nodes are:

- `camera`: acquires frames from the camera and publishes them with a capture timestamp. We use a See3Cam 24CUG.
- `vision`: estimates the state of the ball and the board from camera images.
- `mpu`: reads an MPU-6050 inertial measurement unit attached to the board through an Arduino Nano microcontroller, and publishes timestamped measurements.
- `actuator`: forwards commands from its message queue to the two DYNAMIXEL XL330-M077-T motors.
- `broker`: relays messages between all other nodes.

The nodes of our backend are shown in @fig:nodes_s2r. Further clients can attach to the same message bus without being part of this set. The backend ships a debugger that visualizes the state estimates, a manual controller, and clients that drive the actuators and record the response for system identification. The clock rate of any control loop is determined by the client that uses the backend.

Messages are passed using @ZMQ, chosen for its simplicity and its light weight. In a real-time setting its default queueing behavior is a pitfall: with the `CONFLATE` option set, queues become unbounded unless drained, messages sent to a full buffer are silently discarded, causing a memory leak. To remedy this, we limit buffer sizes, drain buffers regularly, and attach timestamps to sensor messages so that stale data can be identified and discarded.

// TODO: docker image

The backend is a Python project with locked dependency versions, packaged as a container image (@req:real_reproducible). The camera, motor controller and inertial measurement unit are all connected to the computer running the container by USB. The devices are mapped to each container in a compose file so that swapping them is a matter of updating the mappings.

=== Computer Vision <sec:real_cv>

The backend estimates the pose of the board from camera images. It is built from two artifacts produced once per setup of the rig: the intrinsic parameters and distortion coefficients of the fisheye camera, obtained by calibration, and the image positions of eight manually selected reference markers on the board, one at each corner of the outer frame and one at each corner of the inner playing area.

At runtime each frame is blurred, converted to a hue, saturation and value representation and segmented into a mask. The dots are localised as blobs within a patch around their position in the previous frame and the new position is assigned. The initial estimate is the manually selected markers, which implies that the board must be flat when the program is launched. This loop is visualized in @fig:cv_pipeline.

To project the pixel coordinates into the frame of the board, a perspective-n-point problem is solved for each of the two rectangles separately, using classical methods of @CV implemented with @OpenCV. Since both rectangles are seen by the same camera, the rotation of the inner with respect to the outer rectangle is the tilt of the board relative to its frame, from which roll, pitch and yaw follow.

The position of the ball is not estimated. Recovering it requires the homography between the plane of the board and the image, which has not been implemented. The estimate published by the backend is therefore restricted to the board angles, and these do not determine the state of the game: neither the position of the ball along the path nor a reward derived from it can be evaluated without it. The backend is unfinished in this respect, and it cannot drive a policy until the ball is localised.

#figure(caption: [@CV Pipeline. /* TODO Description */])[
  #include "figures/cv_pipeline.typ"
] <fig:cv_pipeline>

== Simulated Backend <sec:sim>

The simulated backend is a representation of the labyrinth in the physics engine, without any learning task attached to it. Its product is a single MuJoCo XML model that describes the geometry, joints, actuators and sensors of the rig along with the parameters of its dynamics. The requirements are summarized in @tbl:req_sim. The model has to replicate the dimensions, dynamics and timing of the real rig closely enough for a policy to transfer (@req:sim_fidelity), while friction coefficients, masses, motor speeds and latencies remain exposed as parameters, so that they can be varied for @DR (@req:sim_configurability).

#figure(
  caption: [Requirements for the simulation backend.],
)[
  #include "tables/requirements_simulation.typ"
] <tbl:req_sim>

=== Previous Work and Learnings

We assessed an existing implementation of the task in Unity, the marble maze of @marble_maze, which is built on @MLAgents @mlagents, as a candidate source of high fidelity simulation for the transfer. Each step contributes 28 values to the observation, and the environment stacks ten consecutive observations into a vector of 280: the positions of the ball and of the goal in the board frame, the tilt of the board, the positions of the nearest holes, a guidance vector sampled along a navigation mesh path to the goal, the progress along that path, and radial casts against obstacles. See @sec:task_comparison for a comparison of its task structure with @CR and our @Mjlab environment. Two continuous actions set the tilt about the two board axes, training uses the @PPO implementation of @MLAgents, and the reward combines progress and milestone bonuses with penalties for holes and stalling. // We wrapped the environment through the communication layer of @MLAgents and drove it from Ray RLlib, so that algorithms other than those of the toolkit could be applied to it.

Notably, this project generalizes by training on multiple layouts. For this, observations are relative to the ball and include radial casts against obstacles and hole positions. The target path is computed by passing the mesh to a shortest-paths algorithm through Unity's `NavMesh`, and passed to the observation. Our task, on the other hand, is defined for a single maze.

However, the unity construction does not model the mechanics of the rig accurately: the maze is tilted by setting the pose of the board directly rather than by driving any joints, and the geometry of the maze and gravity constant deviate from the physical rig by orders of magnitude. Its toolchain is difficult to interoperate with the rest of our software #footnote[The communication layer of @MLAgents requires Python 3.10 and matching releases of protobuf and @GRPC, whereas Ray RLlib and the simulation toolchain require versions that are incompatible with them.]. Because simulation in Unity runs on the CPU, training is limited to as many parallel arenas as there are processors.


=== Engine

A range of simulators targeting robotics and @RL research is available. Isaac Lab is a highly configurable framework, but its scope and infrastructure exceed the requirements of a single tilting maze. Gazebo is closely coupled to @ROS, which @CR employs, but we preferred a more contemporary toolchain that is not dependent on that ecosystem. General-purpose game engines such as Godot and Unreal Engine have likewise been used for @RL.

We chose @MuJoCo for its computational performance, in particular its GPU-parallel implementation @MuJoCo Warp @GoogledeepmindMujoco_warp2026. It is also well suited to articulated mechanisms with hinges and actuators, and it provides a system identification module that is used to model the actuator dynamics. Its collision detection requires concave shapes such as the maze to be decomposed into convex sub-shapes.

=== Maze Geometry <sec:sim_cad>

While generating meshes directly is computationally faster and can accelerate procedural level generation, the present scope is restricted to a single maze level. The primary objectives are therefore dimensional accuracy and implementation simplicity. To achieve this, we eschewed direct mesh generation and the Unity-based @SVG importer provided by @marble_maze in favor of a @CAD\-based approach. We selected build123d @build123d, an open-source @CAD modeling library, due to its Pythonic interface. This programmatic approach yields parameterized models, and establishes a foundation that can later be extended to randomized mazes and curriculum learning. The maze layout is taken from the @CR project, stored as data, and converted to the coordinate conventions of the model. Because @MuJoCo requires convex shapes for collision meshes, the exported geometry is decomposed automatically using @CoACD @coacd.

#figure(
  caption: [Maze geometry in CAD and in the MuJoCo scene.],
)[
  #include "figures/maze_cad_geometry.typ"
]

=== Simulated Model

The exported meshes are assembled into the MuJoCo XML model, which is the core artifact of the backend. Besides the collision geometry of the maze and the ball, the model defines the hinges that tilt the board, the actuators that drive them, and the sensors whose outputs correspond to the quantities provided by the real backend. The physical parameters of the model are the subject of the following section.

=== System Identification <sec:sim_sysid>

Accurately replicating the dynamics of the system requires selecting a set of parameters such as friction coefficients and gear ratios. We use a gray-box system identification method, in which certain values such as body weights and dimensions are measured, and the remaining parameters are estimated by regression (@fig:sysid). The masses of the ball and of the board and the dimensions of the board and of the maze are measured or taken from the @CAD model. The parameters that remain are the gain of the two actuators and the armature and friction loss of the two hinges, which gives six free parameters with bounds that keep them physically plausible.

#figure(caption: [Gray-box residual optimization])[
  #include "figures/sysid.typ"
] <fig:sysid>

The identification uses the system identification module of @MuJoCo. The real backend drives the actuators with prescribed excitation signals and records the readings of the inertial sensor together with the commands, using the dedicated clients mentioned in @sec:real_arch; the recordings are sampled at 50 Hz. The same command sequence is replayed in the model, and the module minimizes the residual between the recorded and the simulated sensor trajectories with respect to the six parameters, within their bounds.

The parameter values the model carries were chosen by hand, at values at which the simulated board responds plausibly to commands.

== Environments <sec:task>

An environment defines what a learning algorithm observes, which actions it can take, which rewards it receives, and when an episode terminates. The definition of these quantities has to be identical in the real and the simulated domain for the outcomes of the two to be comparable. It is derived from what is possible on the physical rig, since only quantities that can be sensed and actuated there can be part of it. The simulated environment is then built to match this definition, not the other way round.

#figure(
  [TODO figure: A single task definition (observation, action, reward, termination) at the center, implemented by the real environment on top of the real backend and by the mjlab environment on top of the simulated backend, with the real domain marked as the source of the constraints.],
  caption: [A common task definition implemented in both domains.],
)

=== Real Environment <sec:task_real>

The real environment is a Gymnasium environment that wraps the real backend. It subscribes to the state estimates, assembles them into observations of the same shape as those of the simulated environment, translates actions into motor commands, and computes rewards and terminations from the estimated state, among them the progress along the path and the fall of the ball into a hole. The environment is implemented, but it cannot run, since the observations require the position of the ball and the backend publishes the board angles only (@sec:real_cv).

=== Simulated Environment <sec:task_sim>

The simulated environment is an mjlab task built on the simulated backend. It declares observations, actions, rewards and terminations through the manager-based interface of the framework, and in addition the metrics by which policies are evaluated. The observations are the quantities of the task definition: the linear and angular velocity of the board and the gravity vector projected into its frame, the positions and velocities of the two hinges, the linear and angular velocity of the ball and its position in the board frame, the action of the previous step, and the direction toward the path ahead at the four look-aheads. The action sets a torque for each of the two hinges, and it is applied every fifth simulation step of two milliseconds, so that a control step spans ten milliseconds of simulated time.

Rewards and terminations follow the definitions of @sec:reward and @sec:task_structure in both domains. The framework supplies the event terms through which the physical parameters of the model can be randomized for @DR.

mjlab simulates many instances of the environment in parallel on a GPU, using @MuJoCo Warp as the physics engine, which is handled by the framework and does not enter the task definition. The environment is accordingly not a Gymnasium environment, which distinguishes it from the real environment although both implement the same task definition.

== Runtimes <sec:runtime>

A runtime trains policies in an environment. We build on existing frameworks for this and develop only what they do not provide. The requirements for training and evaluation are given in @tbl:req_run.

#figure(
  caption: [Requirements for training and evaluation.],
)[
  #include "tables/requirements_pipeline.typ"
] <tbl:req_run>

=== Real Runtime

Training on hardware differs from training in simulation in that the environment cannot be stepped faster than real time, cannot be reset instantaneously and cannot be copied. The real runtime therefore wraps the real environment in a control loop of fixed step duration, whose clock rate the runtime sets, and performs the policy updates in batches so that learning does not interrupt the loop. It builds on @RLlib for the learning algorithms, saves checkpoints of the policy it trains, and aggregates episode statistics for @WandB (@req:run_data). It carries the training and fine-tuning of policies on the rig (@req:run_baselines) and is implemented, but it has not been used for training, because it depends on the real environment, which cannot produce observations without the ball position (@sec:task_real).

=== Simulated Runtime

The mjlab runtime is provided by the framework. Training is started from the entry points of mjlab, with the algorithms supplied by @RSLRL @rsl_rl2025, and metrics are written to @WandB. The runs share a single seed.

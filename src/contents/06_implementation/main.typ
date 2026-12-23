#import "/src/template.typ": template_subfigure

= System Design

This chapter describes the software developed to answer the research question of the introduction. Testing it requires a physical labyrinth and a simulated counterpart that are comparable with respect to their dynamics, observations and learning algorithm. The chapter first gives an overview of the components of the system and the dependencies between them (@sec:architecture). It then describes each component in the order in which its artifacts are produced: the real backend, which senses and actuates the physical labyrinth (@sec:real); the simulated backend, which represents the labyrinth in simulation (@sec:sim); the environments that define the learning task on top of both (@sec:task); and the runtimes that train policies in them (@sec:runtime).

== Architectural Overview <sec:architecture>

The system is organized along two axes: the domain (real or simulated) and the architectural layer within each domain, of which there are three. A _backend_ provides access to the labyrinth itself, by sensing and actuating the rig in the real domain and by representing its geometry and dynamics in the simulated one. An _environment_ defines the learning task on top of a backend in terms of observations, actions, rewards, and terminations. We use the term _runtime_ for the code that invokes the learning algorithms through their underlying frameworks to train or evaluate a policy. It defines hyperparameters, seeds, training durations, metrics collection and aggregation, and @DR, as well as policy export and import for transfer or checkpointing. The modules we implement are shown in @fig:components, along with the framework they are built upon. rows correspond to architectural layers, and highlighted areas indicate whether a component provides functionality for the real or simulated game. In total, we contribute three environments for learning to play the labyrinth game: Two Gymnasium environments -- one for the real game and one for the simulated game -- which are interoperable, and one @Mjlab environment, which is much faster due to its GPU acceleration.

#figure(caption: [Broad overview of every component])[
  #include "figures/architecture.typ"
] <fig:components>

Two links connect the domains. The first runs from the real to the simulated domain: recordings taken on the rig by the real backend are used to identify the parameters of the MuJoCo model. The second runs through the environments. If transferability is required, then the observations and actions spaces must be defined identically in both, and since only what can be sensed and actuated on the physical rig can be defined at all, this common definition is constrained by the real domain.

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

At runtime, the tracking loop proceeds through six stages, as shown in @fig:cv_pipeline. First, the raw camera frame is acquired (1. Input) and blurred, converted to a hue, saturation, and value representation, and segmented into a binary mask (2. Preprocessed). At initialization, the eight manually selected marker coordinates seed the marker estimate, which requires the board to be flat when the program is launched. In each subsequent step, the estimate from timestep $t$ (3. Estimate at $t$) defines eight local sub-patches around the previous marker positions (4. Sub-Patches). Blob detection is then run within each sub-patch (5. Blob detection) to localize the dots and produce the updated marker coordinates for the next timestep (6. Estimate at $t+1$), which feed back into the following iteration.

To project the pixel coordinates into the frame of the board, a perspective-n-point problem is solved for each of the two rectangles separately, using classical methods of @CV implemented with @OpenCV. Since both rectangles are seen by the same camera, the rotation of the inner with respect to the outer rectangle is the tilt of the board relative to its frame, from which roll, pitch and yaw follow.

The position of the ball is not estimated. Recovering it requires the homography between the plane of the board and the image, which has not been implemented. The estimate published by the backend is therefore restricted to the board angles, and these do not determine the state of the game: neither the position of the ball along the path nor a reward derived from it can be evaluated without it. The backend is unfinished in this respect, and it cannot drive a policy until the ball is localised.

#figure(caption: [@CV Pipeline.])[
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
  caption: [Maze geometry in CAD, after splitting into convex parts, and in the MuJoCo scene.],
)[
  #include "figures/maze_cad_geometry.typ"
] <fig:maze_cad_geometry>

The exported convex meshes are assembled into the @MuJoCo XML model and assigned to bodies, which define the physical behavior. @fig:maze_cad_geometry shows the three stages of this pipeline: the parameterized @CAD model in build123d, its convex decomposition via @CoACD, and the resulting scene in @Mjlab.

=== Modeling and System Identification

The dynamical behavior is defined by adding hinges that tilt the board, actuators that drive them, and sensors whose outputs correspond to the quantities provided by the real backend. These elements are then configured with the parameters listed in @sec:method_sysid.

We use a gray-box system identification method to ascertain the values for each parameter. This means that certain values such as body weights and dimensions are measured and known, and the remaining parameters are estimated by regression. The masses and dimensions of the ball and of the maze were measured. The free parameters that we chose to optimize are the gain of the two actuators and the armature and friction loss of the two hinges. We chose initial values by hand at which the board and ball react visually plausibly to commands, and apply bounds that keep them physically plausible.

// TODO: describe clients/sysid_recorder, _actuator?
The results were not used because the optimizer was unable to fit these parameters to the measured trajectories. We instead proceeded with the hand-picked initial values.

== Environments <sec:task>

An environment defines what a learning algorithm observes, which actions it can take, which rewards it receives, and when an episode terminates. It sits between the @RL algorithm and the task definition or backend. We implemented three environments: One that connects to the real backend via @ZMQ, a simulated one that matches its observation and action spaces, and a simulated @Mjlab environment that observes the full state.

=== Real Environment <sec:task_real>

The real environment is a Gymnasium environment that wraps the real backend. It subscribes to the state estimates, assembles them into observations of the same shape as those of the simulated environment, translates actions into motor commands, and computes rewards and terminations from the estimated state, among them the progress along the path and the fall of the ball into a hole. The environment is implemented, but it cannot run, since the observations require the position of the ball and the backend publishes the board angles only.

=== Simulated Environment (@Mjlab:short) <sec:task_sim>

The simulated environment is an mjlab task built on the simulated backend. It declares observations, actions, rewards and terminations through the manager-based interface of the framework, and in addition the metrics by which policies are evaluated. The observations are the quantities of the task definition: the linear and angular velocity of the board and the gravity vector projected into its frame, the positions and velocities of the two hinges, the linear and angular velocity of the ball and its position in the board frame, the action of the previous step, and the direction toward the path ahead at the four look-aheads. We opted to provide the agent with a full state in this implementation in order to rule out a limited observability as a reason for limited performance.

The action sets a torque for each of the two hinges, and it is applied every fifth simulation step of two milliseconds, so that a control step spans ten milliseconds of simulated time. Rewards and terminations follow the definitions of @sec:task_structure and @sec:reward.

== Runtimes <sec:runtime>

A runtime trains policies in an environment. We build on existing frameworks for this and develop only what they do not provide.

We implement two runtimes: One based on @RLlib, which can step our real and simulated Gymnasium environments, and another based on @Mjlab.

// #figure(
//   caption: [Requirements for training and evaluation.],
// )[
//   #include "tables/requirements_pipeline.typ"
// ] <tbl:req_run>

=== @RLlib:long Runtime (real and simulated)

The runtime is built on Ray RLlib. It contains a training loop for developing a policy and an evaluation loop for performing inference on a pre-trained model. Together, these loops manage algorithm configuration, environment setup, sample collection, checkpointing, and metrics logging across both domains.

Training runs under Ray Tune. The Ray API expects a Gymnasium environment. One exists for each domain, and the two can be used interchangeably. In simulation, parallel environment runners host multiple vectorized instances that collect rollout fragments on the CPU while a GPU learner updates the policy. On the physical rig, the runtime uses inversion of control, so the external environment runs its own stepping loop instead of being polled by the learner. Policy updates occur asynchronously in batches to avoid stalling the control loop, which maximizes hardware uptime (@fig:rllib_ext_env). Each experiment sets its own sample budget and random seed. Because the algorithm configuration is separate from the training loop, alternatives such as DreamerV3 can replace @PPO.

Model import and export rely on Ray's RLModule and ConnectorV2 pipeline (@fig:rllib_connectorv2). RLModule holds the neural network, its weights, and its forward passes. ConnectorV2 separates data transformation from the network. An environment-to-module connector turns episode data into input batches, and a module-to-environment connector maps network outputs back to environment actions. This separation lets the runtime save the RLModule after each training result and restore it at initialization. Training progress is preserved, and policies can transfer between runs. Ray Tune also stores periodic checkpoints. After each episode, a callback sums termination reasons across steps and records lifetime totals. Experiment metrics are logged to @WandB.

Evaluation runs a standalone client-side inference loop using the same RLModule and ConnectorV2 components. It loads the most recent RLModule checkpoint from disk and constructs both connectors from the algorithm configuration. For each episode, the loop stores observations and transitions in a single-agent episode record. At each control step, the environment-to-module connector builds an input batch from the episode history, and the RLModule performs a deterministic forward pass without exploration. The module-to-environment connector maps the resulting action back to the environment space. The loop then steps the environment and adds the reward to the episode return.

#figure(caption: [Batched policy update for a self-stepping environment. Redrawn from TODO-citation])[
  #include "figures/external_env_setup_client_inference.typ"
] <fig:rllib_ext_env>

#figure(caption: [@RLlib\'s ConnectorV2 Pipeline. Taken from TODO-citation.])[
  #image("/src/assets/images/rllib_generic_connector_pipeline.svg", width: 90%)
] <fig:rllib_connectorv2>

=== @Mjlab Runtime (simulated)

The @Mjlab runtime relies on the entry points of the framework and the rsl-rl library to execute training and write metrics to @WandB. We use default hyperparameter values for @PPO. Because it is provided by @Mjlab, we do not implement custom checkpointing or evaluation logic.

Metrics are declared through the manager-based interface of @Mjlab. We define metric terms in order to record the progress according to the value map and the x and y components of the ball position in the board frame. Individual reward components are reported without additional configuration. @RSLRL integrates with @WandB to report these values.

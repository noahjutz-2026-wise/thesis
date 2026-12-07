#let todo_fig(body) = rect(
  width: 100%,
  inset: 1em,
  stroke: (dash: "dashed"),
)[*TODO figure:* #body]

= System Design

This chapter describes the software developed to test the hypothesis formulated in the problem statement. Testing it requires a physical labyrinth and a simulated counterpart that are comparable with respect to their dynamics, observations and learning algorithm. The chapter first gives an overview of the components of the system and the dependencies between them (@sec:architecture). It then describes each component in the order in which its artifacts are produced: the real backend, which senses and actuates the physical labyrinth (@sec:real); the simulated backend, which represents the labyrinth in simulation (@sec:sim); the environments that define the learning task on top of both (@sec:task); and the runtimes that train policies in them (@sec:runtime).

== Architectural Overview <sec:architecture>

The system is organized along two axes. The first is the domain, real or simulated. The second is the layer within a domain, of which there are three. A _backend_ provides access to the labyrinth itself, by sensing and actuating the rig in the real domain and by representing its geometry and dynamics in the simulated one. An _environment_ defines the learning task on top of a backend, in terms of observations, actions, rewards, and terminations. A _runtime_ trains policies in an environment. This yields six components, listed in @tbl:components together with what each depends on and the artifact it produces. Their relationships are shown in @fig:components.

#figure(
  table(
    columns: (auto, 1fr, 1fr),
    align: (start + horizon, start + horizon, start + horizon),
    table.header[*Component*][*Depends on*][*Artifact*],
    [Real backend], [Camera calibration and markers, MPU-6050 microcontroller, ZeroMQ], [Container image],
    [Simulated backend], [build123d maze model, MuJoCo system identification], [MuJoCo XML model],
    [Real environment], [Real backend], [Gymnasium environment],
    [mjlab environment], [Simulated backend, mjlab], [mjlab task],
    [Real runtime], [RLlib, Weights & Biases], [Trained policy module],
    [mjlab runtime], [mjlab, rsl-rl, Weights & Biases], [Trained policy],
  ),
  caption: [Components of the system, their dependencies, and the artifacts they produce.],
) <tbl:components>

#figure(
  todo_fig[Dependency diagram of the six components, arranged in a grid of real and simulated domain versus backend, environment and runtime layer, with arrows for dependencies and labeled artifacts on the connections between layers.],
  caption: [Overview of the components of the system.],
) <fig:components>

Two links connect the domains. The first runs from the real to the simulated domain: recordings taken on the rig by the real backend are used to identify the parameters of the MuJoCo model (@sec:sim_sysid). The second runs through the environments. Observations, actions, rewards and terminations must be defined identically in both, and since only what can be sensed and actuated on the physical rig can be defined at all, this common definition is constrained by the real domain rather than by what is convenient to simulate (@sec:task). A policy trained in either domain can therefore be executed in the other.

== Real Backend <sec:real>

The real backend is the software that senses and actuates the physical labyrinth. Its main functional component is a computer vision pipeline that estimates the state of the ball and the board from camera images, supplemented by an inertial sensor and a motor interface. It exposes these sensors and actuators to client programs, and it does not itself define a learning task.

The backend follows the same goals as the nodes of the CyberRunner project @cyberrunner @cyberrunner2, and adopts its hardware setup and its architecture of asynchronous nodes that exchange messages. It is, however, an independent project with a more limited scope, and it is not derived from the CyberRunner codebase. The experience with the original that led to this decision is summarized in @sec:real_prior. The requirements the backend meets are given in @tbl:req_real.

#figure(
  caption: [Requirements for the real backend.],
)[
  #include "tables/requirements_real.typ"
] <tbl:req_real>

=== Architecture <sec:real_arch>

The backend consists of nodes that each run in their own process and exchange messages through a @PubSub. The nodes are:

- `camera`: acquires frames from the camera and publishes them with a capture timestamp.
- `vision`: estimates the state of the ball and the board from frames (@sec:real_cv).
- `mpu`: reads an MPU-6050 inertial measurement unit attached to the board through an Arduino Nano microcontroller, and publishes timestamped measurements.
- `actuator`: forwards commands to the motors and restricts their range of motion, so that the rig cannot be driven into damaging positions (@req:real_safety).
- `broker`: relays messages between all other nodes.

Further clients can attach to the same message bus without being part of this set. The backend ships a debugger that visualizes the state estimates, a manual controller, and clients that drive the actuators and record the response for system identification (@sec:sim_sysid). The clock rate of any control loop is determined by the client that uses the backend, not by the backend.

Messages are passed using @ZMQ, chosen for its simplicity and its light weight. In a real-time setting its default queueing behavior is a pitfall: with the conflation option set, queues become unbounded unless drained, messages sent to a full buffer are silently discarded, and many publishers can overload a subscriber. Buffer sizes are therefore limited, subscribers drain their sockets, and sensor messages carry timestamps so that stale data can be identified and discarded.

The backend is a Python project with locked dependency versions, packaged as a container image (@req:real_reproducible). With the camera, motor controller and microcontroller mapped to their devices in a compose file, the backend is built and started with a single command, `podman-compose up -d --build`.

#include "figures/nodes.typ"

=== Previous Work and Learnings <sec:real_prior>

@cyberrunner is the closest published implementation of a state estimation and actuation loop for this rig, and its design informs ours: a camera node that estimates the state of the board and the ball, a set of small nodes that exchange messages, and an actuator interface that accepts velocity commands. Its code was not adopted. The environment and the learning algorithm are separate there, the first in the environment node and the second in the algorithm module, but they reference each other in both directions, so that neither side can be changed independently of the other. The algorithm is moreover a fork of @DreamerV3 whose dependencies conflict with those of the software we combine it with #footnote[The fork depends on NumPy 1, whereas the algorithm implementations and the simulation toolchain we use require NumPy 2.]. Maintaining it in parallel to the rest of the stack would have amounted to a reimplementation in effort, and would have left a larger codebase whose internals are not ours. Two deliberate deviations from the original are documented in the sections below: sensor messages carry timestamps of acquisition rather than of publication, and the range of motion of the motors is limited in software (@req:real_safety).

=== Computer Vision <sec:real_cv>

The backend estimates the pose of the board from camera images. It is built from two artifacts produced once per setup of the rig: the intrinsic parameters and distortion coefficients of the fisheye camera, obtained by calibration, and the image positions of eight reference dots on the board, four at the corners of the outer frame and four at the corners of the inner playing area, both in the plane of the board.

At runtime each frame is blurred, converted to a hue, saturation and value representation and segmented into a mask. The dots are localised as blobs within a patch around their position in the previous frame, and a perspective-n-point problem is solved for each of the two rectangles separately, from the image points and their known coordinates on the board, using classical methods of @CV implemented with OpenCV #footnote[TODO cite OpenCV]. Since both rectangles are seen by the same camera, the rotation of the inner with respect to the outer rectangle is the tilt of the board relative to its frame, from which roll, pitch and yaw follow. Each estimate is published with the timestamp of the frame it was computed from.

The position of the ball is not estimated. Recovering it requires the homography between the plane of the board and the image, illustrated in @fig:homography, which has not been implemented. The estimate published by the backend is therefore restricted to the board angles, and these do not determine the state of the game: neither the position of the ball along the path nor a reward derived from it can be evaluated without it. The backend is unfinished in this respect, and it cannot drive a policy until the ball is localised.

#figure(
  todo_fig[Pipeline from a raw camera frame to the board angles, with the calibration artifacts shown as inputs.],
  caption: [Overview of the state estimation pipeline.],
) <fig:cv_pipeline>

== Simulated Backend <sec:sim>

The simulated backend is a representation of the labyrinth in the physics engine, without any learning task attached to it. Its product is a single MuJoCo XML model that describes the geometry, joints, actuators and sensors of the rig along with the parameters of its dynamics. The model has to replicate the dimensions, dynamics and timing of the real rig closely enough for a policy to transfer (@req:sim_fidelity), while friction coefficients, masses, motor speeds and latencies remain exposed as parameters, so that they can be varied for @DR (@req:sim_configurability). These requirements are summarized in @tbl:req_sim.

#figure(
  caption: [Requirements for the simulation backend.],
)[
  #include "tables/requirements_simulation.typ"
] <tbl:req_sim>

=== Previous Work and Learnings <sec:sim_prior>

We assessed an existing implementation of the task in Unity, the marble maze of @marble_maze, which is built on @mlagents, as a candidate source of high fidelity simulation for the transfer. Its agent design is what our task definition reacts to. Each step contributes 28 values to the observation, and the environment stacks ten consecutive observations into a vector of 280: the positions of the ball and of the goal in the board frame, the tilt of the board, the positions of the nearest holes, a guidance vector sampled along a navigation mesh path to the goal, the progress along that path, and radial casts against obstacles. The appendix gives its composition alongside that of the @cyberrunner agent (@sec:unity_eval). Two continuous actions set the tilt about the two board axes, training uses the @PPO implementation of the toolkit, and the reward combines progress and milestone bonuses with penalties for holes, stalling and truncation. We wrapped the environment through the communication layer of ML-Agents and drove it from Ray RLlib @rllib, so that algorithms other than those of the toolkit could be applied to it.

The project was not adopted. It does not model the mechanics of the rig: the maze is tilted by setting the pose of the board directly rather than by driving its joints, and the extent of the maze and the acceleration due to gravity deviate from the physical rig by orders of magnitude. Its toolchain is difficult to interoperate with the rest of our software #footnote[The communication layer of ML-Agents requires Python 3.10 and matching releases of protobuf and @GRPC, whereas Ray RLlib and the simulation toolchain require versions that are incompatible with them.]. Because simulation in Unity runs on the CPU, training is limited to as many parallel arenas as there are processors. Its agent is nevertheless instructive. Observing the nearest holes, radial casts against obstacles and a path computed on a navigation mesh allows it to act on layouts other than those it was trained on, whereas our task is defined for a single maze.

=== Engine <sec:sim_engine>

A range of simulators targeting robotics and @RL research is available. Isaac Lab is a highly configurable framework, but its scope and infrastructure exceed the requirements of a single tilting maze. Gazebo is closely coupled to @ROS, which the CyberRunner project employs, but we preferred a more contemporary toolchain that is not dependent on that ecosystem. General-purpose game engines such as Godot and Unreal Engine have likewise been used for @RL.

We chose @MuJoCo @mujoco for its computational performance, in particular its GPU-parallel implementation @MuJoCo Warp #footnote[TODO cite MuJoCo Warp]. It is also well suited to articulated mechanisms with hinges and actuators, and it provides a system identification module that is used to model the actuator dynamics (@sec:sim_sysid). Its collision detection requires concave shapes such as the maze to be decomposed into convex sub-shapes (@sec:sim_cad).

=== Maze Geometry <sec:sim_cad>

While generating meshes directly is computationally faster and can accelerate procedural level generation, the present scope is restricted to a single maze level. The primary objectives are therefore dimensional accuracy and implementation simplicity. To achieve this, we eschewed direct mesh generation -- and the Unity-based @SVG importer provided by @marble_maze -- in favor of a @CAD\-based approach. We selected build123d @build123d, an open-source @CAD modeling library, due to its Pythonic interface. This programmatic approach yields parameterized models, and establishes a foundation that can later be extended to randomized mazes and curriculum learning. The maze layout is taken from the CyberRunner project, stored as data, and converted to the coordinate conventions of the model. Because @MuJoCo requires convex shapes for collision meshes, the exported geometry is decomposed automatically using @CoACD @coacd.

#figure(
  caption: [Maze geometry in CAD and in the MuJoCo scene.],
)[
  #include "figures/maze_cad_geometry.typ"
] <fig:maze_model>

=== Simulated Model <sec:sim_xml>

The exported meshes are assembled into the MuJoCo XML model, which is the core artifact of the backend. Besides the collision geometry of the maze and the ball, the model defines the hinges that tilt the board, the actuators that drive them, and the sensors whose outputs correspond to the quantities provided by the real backend. The physical parameters of the model are the subject of the following section.

=== System Identification <sec:sim_sysid>

Accurately replicating the dynamics of the system requires selecting a set of parameters such as friction coefficients and gear ratios. We use a gray-box system identification method, in which certain values such as body weights and dimensions are measured, and the remaining parameters are estimated by regression (@fig:sysid). The masses of the ball and of the board and the dimensions of the board and of the maze are measured or taken from the @CAD model. The parameters that remain are the gain of the two actuators and the armature and friction loss of the two hinges, which gives six free parameters with bounds that keep them physically plausible.

#figure(caption: [Black-box residual optimization])[
  #include "figures/sysid.typ"
] <fig:sysid>

The identification uses the system identification module of @MuJoCo. The real backend drives the actuators with prescribed excitation signals and records the readings of the inertial sensor together with the commands, using the dedicated clients mentioned in @sec:real_arch; the recordings are sampled at 50 Hz. The same command sequence is replayed in the model, and the module minimizes the residual between the recorded and the simulated sensor trajectories with respect to the six parameters, within their bounds.

The parameter values the model carries were chosen by hand, at values at which the simulated board responds plausibly to commands. The values obtained from the identification and the quality of the fit are reported in the results chapter.

The delay between the capture of a frame and its availability to the process is measured over one thousand frames, as the difference between the capture timestamp reported by the camera and the host clock at the moment the frame has been read. It excludes the processing of the frame and is reported in the results chapter.

== Environments <sec:task>

An environment defines what a learning algorithm observes, which actions it can take, which rewards it receives, and when an episode terminates. The definition of these quantities has to be identical in the real and the simulated domain for the outcomes of the two to be comparable (@req:run_comparability). It is derived from what is possible on the physical rig, since only quantities that can be sensed and actuated there can be part of it. The simulated environment is then built to match this definition, not the other way round.

#figure(
  todo_fig[A single task definition (observation, action, reward, termination) at the center, implemented by the real environment on top of the real backend and by the mjlab environment on top of the simulated backend, with the real domain marked as the source of the constraints.],
  caption: [A common task definition implemented in both domains.],
) <fig:task_alignment>

=== Real Environment <sec:task_real>

The real environment is a Gymnasium environment that wraps the real backend. It subscribes to the state estimates, assembles them into observations of the same shape as those of the simulated environment, translates actions into motor commands, and computes rewards and terminations from the estimated state, among them the progress along the path and the fall of the ball into a hole. The environment is implemented, but it cannot run, since the observations require the position of the ball and the backend publishes the board angles only (@sec:real_cv).

=== Simulated Environment <sec:task_sim>

The simulated environment is an mjlab task @mjlab built on the simulated backend. It declares observations, actions, rewards and terminations through the manager-based interface of the framework, and in addition the metrics by which policies are evaluated (@req:run_eval). The observations are the quantities that the rig makes accessible without a vision pipeline: the linear and angular velocity of the board, its projected gravity vector, the positions and velocities of the two hinges, the linear and angular velocity of the ball, and the action of the previous step. The action sets a torque for each of the two hinges, and it is applied every fifth simulation step, so that the agent acts at fifty hertz while the physics runs at two hundred and fifty.

Rewards and terminations follow the definitions of @sec:reward and @sec:task_structure, and are therefore identical in both domains. The framework supplies the event terms through which the physical parameters of the model can be randomized for @DR (@req:run_parameterize).

mjlab simulates many instances of the environment in parallel on a GPU, using @MuJoCo Warp as the physics engine, which is handled by the framework and does not enter the task definition. The environment is accordingly not a Gymnasium environment, which distinguishes it from the real environment although both implement the same task definition.

== Runtimes <sec:runtime>

A runtime trains policies in an environment. We build on existing frameworks for this and develop only what they do not provide. The requirements for training and evaluation are given in @tbl:req_run.

#figure(
  caption: [Requirements for training and evaluation.],
)[
  #include "tables/requirements_pipeline.typ"
] <tbl:req_run>

=== Real Runtime <sec:runtime_real>

Training on hardware differs from training in simulation in that the environment cannot be stepped faster than real time, cannot be reset instantaneously and cannot be copied. The real runtime therefore wraps the real environment in a control loop of fixed step duration, whose clock rate the runtime sets, and performs the policy updates in batches so that learning does not interrupt the loop. It builds on RLlib @rllib for the learning algorithms, imports and exports policies for use in either domain (@req:run_checkpoint), and aggregates episode statistics for @WandB (@req:run_data). It carries the training and fine-tuning of policies on the rig (@req:run_baselines) and is implemented, but it has not been used for training, because it depends on the real environment, which cannot produce observations without the ball position (@sec:task_real).


=== Simulated Runtime <sec:runtime_sim>

The mjlab runtime is provided by the framework. Training is started from the entry points of mjlab, with the algorithms supplied by @RSLRL @rsl_rl2025, and metrics are written to @WandB. The runs share a single seed.

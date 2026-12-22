= Methodology

== Experiments

// - Which questions should be answered?
// - Which experiments are needed?
// - Which metrics are recorded?
// - How are metrics analyzed?
// - What possible answers exist?

To answer the research question, the experiments have to produce quantities from which it can be read how well a policy trained in simulation performs, and which environment terms contribute to its success.

- _Performance._ Accuracy is the fraction of evaluation episodes that end in success, which is the case when the goal is reached within a number of timesteps without falling into a hole. Since a policy that never succeeds still differs in how far it carries the ball, the progress along the path and the episode return are recorded as well. The duration of an episode should be minimized, in order to solve the maze as quickly as possible.
- _Diagnosis._ The composition of terminations over a run indicates whether a policy approaches the goal or settles into a behaviour that collects reward without advancing, such as holding the ball in place until the episode times out.
- _Cost._ The practicality of the approach is limited by the number of environment steps required to reach a given return, and by the wall-clock time per policy iteration.


The independent variables of an experiment range from individual _steps_, which make up _episodes_, which in turn belong to a single _run_. Irrespective of this hierarchy, the wall-clock time for an entire run is recorded.

Implementation details including the reward function and the observation space were revised while the experiments were under way, so runs from before a revision are not directly comparable to those after it; the results chapter reports the runs of the final configuration. Notably, the simulation was initially developed for use on a CPU, but due to insufficient sampling speed, it was rewritten using a GPU-Accelerated Framework.

The environment was first stepped through a Gymnasium @towersGymnasiumStandardInterface2025 wrapper on the @MuJoCo backend and trained with Ray @RLlib @rllib. In this setup, the simulation could be parallelized on the CPU while training occured on the GPU. Policies trained in this pipeline were not able to achieve the goal after $500 thin 000$ environment steps. To rule out an insufficient number of samples and training iterations as a cause, we reimplemented the environment so that it can be fully run on GPU, yielding a far greater degree of parallelization. This new implementation uses an @Mjlab @mjlab environment and an implementation of @PPO provided by @RSLRL @rsl_rl2025.

Data is recorded at each level of this hierarchy. Per step, the environment reports the ball position in the board frame, the waypoint index from the progress map, and the individual reward terms. Per episode, it records the return, the length, and the termination condition. These metrics are aggregated per learning iteration by reducing them to a sum, average or maximum. The runs are logged to @WandB and processed into the data set of the results chapter.

== Replicating physical parameters <sec:method_sysid>

The model reproduces the rig through measured physical properties, and each of them enters it in a particular way.

The physical setup consists of a rectangular wooden playing area mounted on a gimbal rig with two rotating hinges, providing the required degrees of freedom to rotate. For each axis, a rope is attached on two opposing sides of the board and wound along an orthogonal rod. When a player or motor rotates the rod using a knob, the friction between the rod and rope causes the rope to move and pull on one end of the surface, causing it to tilt. This in turn causes a spherical metal ball on the playing area to begin rolling downwards, potentially bumping into walls or falling into a hole.

The system consists of three coupled subsystems: the gimbal-mounted board, the rope transmission, and the rolling ball. Simulating the rope-pulley transmission would require parameters that are difficult to measure, such as rope elasticity, pulley friction and capstan slip, so the model omits it. The board is a single rigid body carried by two hinge joints, and the motors act on those joints directly instead of on the rods.

We can alter the dynamics of the board rotation and ball movement by tweaking the following parameters in the @MuJoCo simulation. In the case of joints and actuators, we configure a parameter for each of the two axes.

- Joint _armature_ adds inertia to the joint, causing it to accelerate more slowly for a given motor torque.
- Joint _friction loss_ models dry friction, thereby causing it to resist small disturbances and lose momentum quickly once torque is removed.
- Joint _stiffness_ produces a linear spring force that pulls the joint to its rest angle.
- Joint _damping_ models viscous friction, which scales proportionally with velocity, making it resist fast motion.
- Actuator _gain_ scales the output force, making the motor more or less responsive to inputs.
- Solver _impedance_ and _reference_ govern how contact constraints are enforced, controlling how soft or bouncy impacts are.

The parameters that are not measured directly are fitted by gray-box system identification. We fit actuator gain as well as joint armature and friction loss against measured values that relate to board angles as follows. First, we record a trajectory of predefined actuation signals (e.g. random values) and the resulting inertial measurements on the real rig. The system identification tool provided by @MuJoCo reproduces the series of actions in simulation, starting in the same initial state. The error of the measured values from a simulated inertial measurement unit against the real values is used to perform an optimization with respect to the free parameters. When the error is minimized, the resulting parameters yield a simulation whose dynamics are fitted to the recorded real trajectory.

// TODO: show this?
// #figure(caption: [Gray-box residual optimization])[
//   #include "figures/sysid.typ"
// ] <fig:sysid>

To replicate the sensors, their delays and noise distribution must be identified. We measured the camera latency using internal hardware timestamps, which only carry a portion of the end-to-end latency. We do this by stamping each frame at capture and again when it is available to the process. Modeling sensor noise falls outside the scope of this work, and we did not use the ascertained latency values in modeling the simulation. There was no attempt to improve the visual fidelity of camera images, because we don't use them to train our policy. // TODO: move limitations to introduction?

// #figure(
//   caption: [Latencies occured during sensing and actuation on real-world systems. Redrawn from @nathRevisitingStateAugmentation2021.],
// )[
//   #include "figures/latency.typ"
// ] <fig:latency>

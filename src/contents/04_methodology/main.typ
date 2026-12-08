= Methodology


== Experiments

// - Which questions should be answered?
// - Which experiments are needed?
// - Which metrics are recorded?
// - How are metrics analyzed?
// - What possible answers exist?

To answer the research question, the experiments have to produce quantities from which it can be read whether a policy trained in simulation advances the ball along the path, and if it does not, which part of the setup the observed behaviour points to.

- _Performance._ Accuracy is the fraction of evaluation episodes that end in success, which is the case when the goal is reached within a number of timesteps without falling into a hole. Since a policy that never succeeds still differs in how far it carries the ball, the progress along the path and the episode return are recorded as well. The duration of an episode should be minimized, in order to solve the maze as quickly as possible.
- _Diagnosis._ The composition of terminations over a run, the mean episode length per termination class, and the entropy and standard deviation of the action distribution indicate whether a policy approaches the goal or settles into a behaviour that collects reward without advancing, such as holding the ball in place until the episode times out.
- _Cost._ The practicality of the approach is limited by the number of environment steps required to reach a given return, and by the wall-clock time per policy iteration.

Robustness to perturbations in sensing and actuation is measured by re-evaluating a policy under physical parameters drawn from ranges around the nominal values of the model, and by training with the same ranges in effect (@req:run_parameterize). #footnote[TODO: finalize the parameter ranges, which derive from the identification of the rig, and add the corresponding runs.]

The independent variables of an experiment range from individual _steps_, which make up _episodes_, which in turn belong to a single _run_. Irrespective of this hierarchy, the wall-clock time is mapped to each of these discrete variables.

The runs reported here share one configuration: the simulated environment, the @PPO implementation supplied by mjlab, its observation and action spaces, default hyperparameters, and the reward function of @sec:reward. Five runs were started with the same configuration and seed, which does not isolate a factor but does show how far runs of an identical setup diverge from one another. The reward function and the observation space were revised while the experiments were under way, so runs from before a revision are not directly comparable to those after it; the results chapter reports the runs of the final configuration. Training was continued for as long as compute was available, which gives the runs their different iteration counts. Domain randomization is declared in the environment (@req:run_parameterize) and its evaluation is still outstanding.

The environment was first stepped through a Gymnasium wrapper on the MuJoCo backend, one environment per process, and trained with Ray RLlib. Because the simulation ran on the CPU, the number of steps per second bounded the campaign, and a configuration comprised 500,000 steps over five seeds. The policies of that campaign did not separate from a random policy, and at that budget it could not be decided whether the environment or the number of iterations was responsible. Since raising the iteration count was the cheaper of the two to test, the task was reimplemented as an mjlab task, which steps thousands of environments in parallel on the GPU, and the campaign reported in the results chapter was run there.

Data is recorded at each level of this hierarchy. Per step, the environment reports the ball position in the board frame, the closest waypoint index from the progress map, and the individual reward terms. Per episode, it records the return, the length, and the termination condition. Per iteration, it records the policy entropy and the standard deviation of the action distribution, from which it can be determined how much the behaviour changes as more policy updates occur. The runs are logged to @WandB #footnote[TODO cite Weights & Biases] and processed into the data set of the results chapter.

== Transfer

Returning to the central theme of this work, namely the transfer of models across environments, it is useful to first consider the general methodological procedure. In seeking to offload sample collection to a simulated environment, the conventional approach consists of training a model in simulation until it works reasonably well, subsequently fine-tuning it with data collected in the real world, and finally evaluating its performance. @fig:pipeline shows our experiment pipeline for @S2R.

This reference pipeline can be decomposed and reconfigured to serve different experimental objectives. To establish non-transfer baselines, the fine-tuning step may be omitted. To assess the performance of the simulated model in a more tractable setting, the model may be transferred to a different simulation rather than to the real world (sim-to-sim). Similarly, to iteratively improve the fidelity of the simulation, the order of the environments may be reversed (real-to-sim).

#figure(caption: [
  The @S2R pipeline, exemplifying the research procedure. A set of parameters is defined for each experiment. A model is trained in simulation, fine-tuned in reality and finally evaluated in reality. Data is collected at each step of the way.
])[
  #include "figures/experiment.typ"
] <fig:pipeline>

Before we get into more advanced optimization techniques, we need to ensure that a naive zero-shot @S2R transfer works. The requisites for this include that both the simulated and real environment share some properties: They must have identical state and action spaces and utilize compatible model architectures.

== Replicating physical parameters

Modeling a realistic simulation of a robotics control tasks requires intricate knowledge of the dymanics, and therefore physical properties, of the system. We will evaluate which properties must be taken into account, how they can be approximated, and how we can gather the physical values that best represent the labyrinth game.

The physical setup consists of a rectangular wooden playing area mounted on a gimbal rig with two rotating hinges, providing the required degrees of freedom to rotate. For each axis, a rope is attached on two opposing sides of the board and wound along an orthogonal rod. When a player or motor rotates the rod using a knob, the friction between the rod and rope causes the rope to move and pull on one end of the surface, causing it to tilt. This in turn causes a spherical metal ball on the playing area to begin rolling downwards, potentially bumping into walls or falling into a hole.

The system consists of three coupled subsystems: the gimbal-mounted board, the rope transmission, and the rolling ball. Simulating the rope-pulley transmission would require parameters that are difficult to measure, such as rope elasticity, pulley friction and capstan slip, so the model omits it. The board is a single rigid body carried by two hinge joints, and the motors act on those joints directly instead of on the rods.

What the transmission does to the board therefore enters the model through the parameters of the joints and their actuators: armature, friction loss, joint limits and actuator gain. Together with the mass of the board and the geometry of the maze, these are the quantities the model exposes, and the quantities we vary. The mass and dimensions of the board are measured directly and its inertia tensor is computed from them. The ball is a sphere with a free joint; its mass and radius are measured, and its contact with the board is described by a contact model of six dimensions, so that sliding, torsional and rolling friction are represented separately.

The parameters that cannot be measured directly are the subject of the system identification of the simulated model. Excitation signals are applied identically on the rig and in the model, consisting of a slow back-and-forth sweep of the rod and a sudden step to a new angle, and the free parameters are adjusted until the simulated responses reproduce the recorded ones. Repeating the tests at different speeds and with the ball at different positions shows how strongly the behaviour depends on load. The values that result serve as the nominal values around which the parameters are randomized during training (@req:run_parameterize).

For the sensors, the camera’s resolution, frame rate and the latency between image capture and the availability of the state estimate bound the quality of the state information, as does the noise of the detected ball position. The training environment does not simulate a camera and observes the state of the simulated system directly, so none of these quantities enter the model at present. The latency is measured nonetheless, by stamping each frame at capture and again when the estimate is published, so that the interval contains acquisition and processing. It is reported in the results chapter as a measurement of the physical pipeline, since a delay of this size would shift the state against which an action is chosen were the observation formed from the camera.

#figure(
  caption: [Latencies occured during sensing and actuation on real-world systems. Based on @nathRevisitingStateAugmentation2021],
)[
  #include "figures/latency.typ"
]

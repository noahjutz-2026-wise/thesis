= Conclusion

== Summary

We aimed to train a policy in simulation that can later play the labyrinth on the physical rig. For the rig, we implemented a backend that estimates the tilt of the board and drives the motors. Localizing the ball remains open. Producing a policy for the real rig is blocked by the absence of the ball location. In simulation, we implemented a model of the labyrinth, maps for progress and direction, and a GPU-parallel environment. Policies trained in this environment advance along part of the path.

We first evaluated an existing Unity project that learns a BRIO-like game with @MLAgents. We added a reproducible build pipeline and were able to generate a Gymnasium interface for it using @MLAgents, but did not pursue this further due to insufficient dynamics fidelity. We then tried the original @JAX implementation of @DreamerV3. Due to difficulties in the installation,#footnote[The current PyPI release (v1.5.0) does not ship all required code, and has not been updated since 2023. https://github.com/danijar/dreamerv3/issues/132] we switched to a @RLlib's reimplementation of @DreamerV3. While evaluating the suitability of this stack for the task, we trained a policy with it that plays Flappy Bird from an image observation alone. @RLlib's @DreamerV3 implementation does not support a convolutional network for images together with a multilayer perceptron for vector observations. A one-to-one reimplementation of the @CR environment was therefore not possible, and we only used vector observations. For training in simulation, we switched to @PPO, because simulated samples are cheap and the sample efficiency of @DreamerV3 comes at a compute cost. In the Gymnasium environment, progress is the nearest point on the path by Euclidean distance, searched within a limited window so that adjacent corridors are not matched. To collect samples faster, we then switched to @Mjlab. There, we precomputed maps that provide the progress reward and the path directions. Since the policy still did not reach the goal, we implemented a @PID controller that follows a moving target along the path. The controller was too shaky, and the ball fell into holes or got stuck at walls.

== Research Question

Our policies do not solve the labyrinth in simulation. In the Gymnasium simulation, no change to the observation space or the reward function substantially improved the return, and all variants stayed near the level of a random policy. In @Mjlab, we did not vary either of them, so their effect there is unknown. The @Mjlab policies learned to advance along part of the path but never reached the goal. The two setups differ in framework, progress computation, observations and number of samples, so their results can't be directly compared. The possible causes of the failure lie in the backend, the environment or the runtime.

In the @MuJoCo backend, we chose the dynamic parameters by hand. The maze also consists of many convex parts, and the ball may catch on their edges. Either could make the task harder than it is on the rig or cause unrealistic ball motion.

The environment may make the task too difficult to learn. Its time limit is shorter than the 14.48 s that @CR needed for its record run on the physical labyrinth. The hole penalty may be badly sized. It is small compared with the progress reward and may not discourage risky motion. CR uses no hole penalty at all, so ours could also be too large or superfluous. The policy commands joint torques, which change the ball position only indirectly through the motion of the board. In @Mjlab, every episode starts at the same point, so later parts of the path are rarely explored. However, our @RLlib experiments used random start positions and did not succeed either. Missing observations are an unlikely cause in @Mjlab, since the policy observes the state of the board and the ball directly.

In the runtime, the adaptive learning rate may fall too quickly, which would prevent the policy from changing sufficiently. Unnormalized observations and actions generally make training worse. Too few samples are an unlikely cause, since our longest run collects roughly 2000 times as many as @CR and path coverage declines late in training. The model-free approach may still play a role, because @CR plans with a learned model and we did not test such a method on our simulation.

== Limitations

The real side of the pipeline is incomplete. The homography that locates the ball on the board is not implemented, so the real environment and its runtime cannot run. The simulation is not fitted to the rig. The optimizer was unable to fit the actuator gains, joint armature and friction loss, so we chose them by hand. The simulation also omits the camera latency, sensor noise and the rope transmission. We did not apply @DR, fine-tune a policy or transfer one to another simulator or to the rig. We therefore do not know the size of the @RG.

The @Mjlab runs use a single configuration and differ only in their seed, so they cannot confirm any of the explanations above. The @RLlib runs end after $500 thin 000$ steps. Their variants use different reward terms, so their returns do scale proportionally to the true path progress. The @Mjlab runs are not deterministic, because @MuJoCo Warp does not guarantee determinism by default in favor of speed, so a seed does not reproduce a run exactly. We measure coverage and termination shares on training episodes, in which actions are sampled, and do not evaluate the mean action of the final policy. Neither a policy nor the @PID controller has completed the path, so we have not shown that our two simulated tasks are solvable. All results apply to a single maze layout.

== Future Work

The first step that the result itself indicates is the reward. A policy that gains more by holding the ball than by advancing locates the defect in the weighting of the progress term against the terminal terms, and a comparison of alternative weightings, at the same budget and with the same observations, separates the reward from the implementation.

The model can be grounded once the identification is repeated, which yields values in place of the hand-chosen ones and the camera latency as a parameter of the observation rather than as a measurement of the rig.

The pipeline generalises beyond this layout. The maze is generated from @CAD, the path is stored as data, and the task definition is independent of both, so variants of the layout can be produced programmatically, perhaps procedurally, and ordered by difficulty for curriculum learning. The marble maze of @marble_maze shows the alternative in full: it observes ray casts against the walls and a shortest path on a navigation mesh, which lets one agent act on layouts it was not trained on, and its @SVG importer makes heterogenous levels cheap to create. The same observations cost the ability to transfer, since they require the mesh of the maze rather than a camera image. Both directions remain open for our model, which can be parameterised per layout while keeping the observation of the rig.

The cost of reaching the result is itself unmeasured. The runs logged the time spent on sample collection and on learning, and the steps per second, but no experiment varied the number of environments or the steps per iteration, so the share of the throughput that parallelisation contributes, and the overhead it introduces, are unknown. Distributing learning across several GPUs or nodes was not attempted. Runtimes such as @MuJoCo Playground @mujoco_playground_2026 raise the question of how far GPU-accelerated simulation inference can be pushed beyond our batch of 4096 environments, which is bounded by memory rather than by the number of processors, and answering it would allow policies to be trained on larger sample budgets.

=== Transfer to the rig

Transferring a policy from simulation to the rig requires more than the training that this work completes. The procedure adds the fine-tuning of the policy with data collected on the rig and its evaluation there, as @fig:pipeline shows: a set of parameters is defined for each experiment, data is collected at every step, and the result of each step feeds the next.

The reference pipeline can be decomposed and reconfigured to serve different experimental objectives. To establish non-transfer baselines, the fine-tuning step may be omitted. To assess the performance of the simulated model in a more tractable setting, the model may be transferred to a different simulation rather than to the real world (sim-to-sim). Similarly, to iteratively improve the fidelity of the simulation, the order of the environments may be reversed (real-to-sim).

#figure(caption: [
  The @S2R pipeline, exemplifying the research procedure. A set of parameters is defined for each experiment. A model is trained in simulation, fine-tuned in reality and finally evaluated in reality. Data is collected at each step of the way. HPO, hyperparameter optimization.
])[
  #include "figures/experiment.typ"
] <fig:pipeline>

Before more advanced optimization techniques are applied, a naive zero-shot @S2R transfer has to work. Both environments implement the same task definition, so their observations and actions have the same shape and the same policy architecture applies in either.

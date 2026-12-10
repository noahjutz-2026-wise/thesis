= Conclusion

== Summary

This thesis asked whether a simulation of the labyrinth, constrained by what the physical rig can sense and actuate, is sufficient to train a model-free policy that solves the maze. The answer is no, within the budget that was tested. Two policies trained with @PPO for 300 iterations over 4096 parallel environments advanced the ball over $0.054$ of the path, which is 27 of the 499 waypoints between the start and the goal, and then stopped improving. No episode reached the goal. Of the episodes that ended, $82 %$ ended with the ball in a hole and $17 %$ at the end of the ten seconds.

The pipeline that surrounds this result was built in three layers. The real backend estimates the tilt of the board from camera images and drives the two motors, and it publishes no ball position. The simulated backend carries a model of the rig derived from @CAD of the rig, with hand-chosen values for the six parameters that the identification failed to recover. The environments implement one task definition in both domains, and only the simulated one could be trained, since the real one depends on the missing ball position.

== Justification

The answer above is a negative result of the form that none of the tested policies reaches the goal, and a negative result of that form is weak on its own, since a policy can fail for reasons that lie outside the environment. The argument therefore proceeds by contradiction. Assume that the simulated environment is sufficient, that is, that a policy trained in it reaches the goal when the task is defined in the manner of @cyberrunner and when 300 iterations over 4096 environments are available, which amounts to $29.5$ million control steps.

Two consequences follow. First, where the observations of our environment are at least as informative as those of the reference implementation, they cannot be what limits the policy. The actor observes the linear and angular velocity of the board, its projected gravity vector, the positions and velocities of the hinges, the linear and angular velocity of the ball and the previous action, which is the full state of the model, whereas @cyberrunner works from a 64 by 64 image, the tilt of the board and five future waypoints. Second, where the reward is the one of @cyberrunner, extended by the auxiliary terms of @sec:reward, it cannot be what prevents the policy from advancing, unless the extension itself is the cause.

Under the assumption and these two consequences, the policy should gain along the path as training proceeds. The series contradict this. Coverage grows during the first hundred iterations and then remains at $0.054$ for the remaining two hundred, in both runs of the configuration (@fig:mjlab_training). The action distribution narrows over the same interval, with its standard deviation falling from $0.99$ to $0.63$ and its entropy from $2.83$ to $1.87$, so the behaviour converges rather than fluctuating. The samples of the ball position collect in a few cells of the board (@fig:ball_positions), which means that the converged behaviour holds the ball in one region instead of moving it.

The contradiction refutes the assumption, and the observations rule out one of the three candidates for the cause. If the full state were insufficient, a policy working from an image and five waypoints could not succeed, which the reference implementation does. The remaining candidates are the reward and the implementation. The position samples point at the reward, since a converged policy that holds the ball where it is collects the time penalty and the hole penalty without ever advancing, and the plateau is what a policy does when that is the best return it can find. An implementation fault that corrupts the reward, the observation or the dynamics cannot be excluded by the logged series, since none of them records the internal state of the environment.

== Limitations

The budget bounds the claim. Three hundred iterations correspond to $29.5$ million control steps, and the series show a plateau rather than a decline, so nothing here shows what a larger budget would produce.

The fidelity of the model is unverified. The masses of the ball and of the board and the dimensions of the maze are measured, but the six dynamic parameters were chosen by hand after the identification failed to reproduce the recordings, and the camera latency of $7.5 "ms"$ was not applied to the simulation. The model reproduces the geometry and the contact of the ball with the board and omits the transmission, so the board follows the joint angles without the delay and the dead zone of the rope.

The actuator node forwards commands to the motors without a limit on their range of motion (@req:real_safety), so the software does not protect the rig from a command that exceeds it. The real half of the pipeline stops below the environment. The backend publishes the tilt of the board and not the position of the ball, so the real environment and the real runtime are implemented but never run, and no policy was transferred to the rig. The thesis therefore measures nothing about the reality gap.

The task is the single fixed layout of the BRIO labyrinth, with the path imposed by the reward. The policy memorises the route rather than navigating, and the results say nothing about other layouts.

== Future Work

The first step that the result itself indicates is the reward. A policy that gains more by holding the ball than by advancing locates the defect in the weighting of the progress term against the terminal terms, and a comparison of alternative weightings, at the same budget and with the same observations, separates the reward from the implementation.

The model can be grounded once the identification is repeated on recordings that are not corrupted, which yields values in place of the hand-chosen ones and the camera latency as a parameter of the observation rather than as a measurement of the rig.

The pipeline generalises beyond this layout. The maze is generated from @CAD, the path is stored as data, and the task definition is independent of both, so variants of the layout can be produced programmatically, perhaps procedurally, and ordered by difficulty for curriculum learning. The marble maze of @marble_maze shows the alternative in full: it observes ray casts against the walls and a shortest path on a navigation mesh, which lets one agent act on layouts it was not trained on, and its @SVG importer makes heterogenous levels cheap to create. The same observations cost the ability to transfer, since they require the mesh of the maze rather than a camera image, and the dynamics of that environment are difficult to tune toward the rig #footnote[TODO give evidence for this claim.]. Both directions remain open for our model, which can be parameterised per layout while keeping the observation of the rig.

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

= Introduction

== Motivation

@DRL has proven to be applicable in various robotics tasks, including complex non-linear applications, and remains a promising field of study for all matter of control tasks. The trial-and-error learning method allows for developing novel solutions to problems without explicit direction given by the researcher due to its reward-based exploratory approach. By utilizing Deep @NN:pl for encoding behavior and world models, large continuous state spaces (e.g. camera images) and action spaces (e.g. motor target velocity) become tractable.

Training real-world systems entails new challenges that are subject to current research. Parallelizing learning requires purchasing the physical systems required for agents and environments, which is often prohibitively expensive. Manual supervision of failure-prone setups, maintenance of assemblies subject to constant wear and storage contribute to the costs of conducting research on real-world physical systems. The physical constraints of the real-world environment that agents act in impose a lower bound on the required wall-clock time for collecting a unit of experience. For example, resetting an environment might require waiting for the motors in a system to revert to their original position. Finally, equipment that is being used for training cannot be otherwise utilized in the mean time, increasing downtime. In summary, collecting experience in real-world experiments can quickly become unsustainable.

To address this issue, a multitude of solutions have been proposed, which can be categorized into those that aim to improve sample efficiency, and those that aim to lower the cost of generating samples. As for the former, developments to improve general-purpose learning algorithms -- such as learned world models and latent states @dreamerv3 -- are ongoing. The same can be said for application-specific efforts such as reward shaping, data augmenting and selective sampling @cyberrunner2. In this thesis we focus on the latter case. After creating a digital twin of the robotic task we aim to accomplish, we train a policy on it which can provide the basis for a real-world solution. This strategy, known as @S2R, has seen a stark increase in research activity recently @zhaoSimtoRealTransferDeep2020a.

While @S2R offers a promising path toward lowering the cost of @RL research on control tasks, it introduces its own challenges. Replicating a system in simulation with high-fidelity dynamics requires not only a thorough understanding of the underlying physics but also careful modeling of sensor and actuator latencies. Furthermore, designers of simulated environments must navigate a set of interlocking trade-offs: simulation fidelity versus compute cost, the number of fine-tuning steps versus policy robustness, and the degree of domain randomization.

A central activity in @RL research is the design of benchmark environments, in order to evaluate algorithms and methods. Of particular interest in the field of @S2R are tasks that present a considerable discrepancy in the performance of a model in simulation and in the real world; this is known as a @RG. Studying control tasks which exhibit this difficulty helps us to figure out why some methods work well under ideal conditions, but fail to transfer to the real world. One such task is the BRIO Labyrinth Game: despite being conceptually simple and inexpensive to replicate, it exhibits continuous, nonlinear, and only partially observable dynamics, which is why @metzenBRIOLabyrinthGameA2009[a:] proposed it as a testbed for @RL @metzenBRIOLabyrinthGameA2009.

We build upon their work and create a simulated counterpart of the BRIO Labyrinth Game with the aim of training a policy that can transfer to the real world. Our main contributions are:

- *A hardware backend for the physical labyrinth.* An independent backend that estimates the tilt of the board from camera images, reads an inertial sensor and drives the two motors, packaged as a container image and organized as asynchronous nodes that clients can drive and record. This provides the control and sensing infrastructure required for future sim-to-real deployment.

- *A simulated labyrinth and a task definition shared by both domains.* A @CAD\-derived @MuJoCo @mujoco model of the rig, and an environment definition whose observations, actions, rewards and terminations are described in detail here.

- *An evaluation of policies trained in our simulation.* Policies trained with @PPO in the simulated environment, and the behaviour of those policies, measured by the share of the path they cover and by the conditions under which their episodes end.

== Problem formulation

The goal of the labyrinth game is to navigate a marble along a predefined path through a labyrinth on a flat surface. The player uses two rotating knobs, which together control the rotation of the surface around two perpendicular axes. The resulting composed surface rotation determines the direction that ball gravitates toward. Holes adjacent to the path can cause the marble to fall, forcing the player to start over again. The maze is made up of walls, which constrain the ball's movement and make it difficult to skip sections of the path. We are going to limit our efforts to solving the game without cheating, i.e. without skipping sections of the path.

Among other adversities associated with training real-world systems mentioned in the previous chapter, the following apply concretely to this environment: Human supervision is required to remedy failures that cannot be recovered from, such as a marble falling outside the playing area. Physical wear, such as strings fraying and eventually ripping due to constant friction with rotating rods, necessitates active maintenance and leads to downtime. Training cannot be artificially sped up due to the immutable physical forces acting upon the rig. Parallelizing the system brings about compounding material costs -- despite the game frequently being hailed as an affordable testbed for @RL, it relies on expensive electronics. These are just some of the challenges we faced while attempting to reproduce the results @cyberrunner2 produced.

To address these issues, and to make reproducing these results less dependent on access to the rig, we use a simulation of the labyrinth game as the source of the training data for a model that may be transferred to the physical system.

This leads to the research question of this thesis: *How well does a model-free policy trained in a simulation of the labyrinth perform in this environment, and how do the reward function, observation space, and implementation choices affect that performance?*. The question is posed against the CyberRunner project, which solves the task by training solely on hardware @cyberrunner @cyberrunner2. Their agent learns a model of the environment, whereas the policies of this thesis are model-free, so their success establishes that the task is solvable and leaves open whether a model-free policy reaches the goal.

Full camera-based ball position estimation, comprehensive system identification, and transferring the trained policies to the physical rig lie outside the scope of this thesis; preliminary work on these components is documented as a foundation for future work. Furthermore, our work does not generalize for different maze layouts, rather it is focused on the single layout of the real BRIO labyrinth. Previous works have successfully produced a generalized policy that navigates a marble through a maze with holes @marble_maze, but this is not our aim. Our policy instead memorizes the path and won't be applicable to other layouts.

== Related work

// The labyrinth game

To our knowledge, @waldemarkUsingReinforcementLearning1995 is the earliest published attempt to solve the labyrinth game with @RL. The author simulates the task using a frictionless physical model with rolling inertia and observes a marked performance degradation upon transfer to the real world, citing timing and noise as the dominant causes. The first work to employ dedicated simulation software in the form of the @ODE, which additionally accounts for friction, is @abdenebaouiConnectionistArchitectureLearning2007. There, the maze is manually subdivided into a set of smaller subproblems, which are solved in a discrete action space.

The labyrinth game was first proposed as a benchmark environment by @metzenBRIOLabyrinthGameA2009, with an emphasis on the engineering aspects of automating the control task. The same environment later served as a testbed for @Bergatt2009Quantification, in which a metric for quantifying the @RG is introduced. A similar, though not identical, physical setup is presented in @ofjallCombiningVisionMachine2016, which covers the entire pipeline from physical setup and control loop to visual object detection and learning. The authors were able to solve the maze by explicitly providing the algorithm with a model of the physical behavior of the maze.

A different physical setup, the @CME, serves as a similar testbed for complex ball-in-maze dynamics: it is used by @jhaLearningTasksComplex, @baarSimtoRealTransferLearning2019, and @otaDataEfficientLearningComplex2021, who study model-free and model-based learning approaches on it.

A breakthrough was achieved by @CR, which applied a sample-efficient @RL algorithm to the labyrinth and surpassed the human record for the fastest play-time, without requiring simulated samples. In a later revision, they refined their approach through data augmentation and selective sampling, reducing the required training time from four hours to one and a half.

See @tbl:publications_brio for a systematic comparison of publications that use the labyrinth game or a similar environment.

#figure(
  caption: [Classification of publications tackling the labyrinth game. Abbreviations: SARSA, State-Action-Reward-State-Action; CMAC, Cerebellar Model Articulation Controller; LWPR, Locally Weighted Projection Regression; MF and MB, model-free and model-based reinforcement learning; NMPC, Nonlinear Model Predictive Control; GP, Gaussian process.],
)[
  #include "tables/brio_papers.typ"
] <tbl:publications_brio>

= Results

== System Identification

#figure(caption: [Histogram of observed camera latencies (n samples over a period of m seconds).])[
  #include "figures/cam_latency.typ"
]

== Simulation Training

The mjlab environment of @sec:task-sim was trained with the PPO implementation bundled with mjlab, which is built on RSL-RL @rllib. Training runs 4096 environments in parallel for 24 steps each per iteration, with actor and critic @gl:NN, each three hidden layers of 128 units, a learning rate of $10^(-3)$, five epochs over four minibatches, and the reward function of @sec:reward with an episode limit of $10 "s"$.

Five runs were started with the same configuration and seed. Two were stopped after 30 and 41 iterations; the remaining three ran for 300, 300 and 472 iterations, the longest corresponding to about 46 million environment steps. @fig:mjlab-training shows the mean episode return per iteration and the composition of episode terminations.

The return rises from $0.01$ to about $0.2$ within the first 50 iterations and then saturates between $0.24$ and $0.27$ for the rest of training, independently of the run length. A completed path would return on the order of $20$, the goal bonus of $20$ plus unit total progress, so the plateau corresponds to roughly one percent of a successful episode. Consistently, no episode in any run terminates by reaching the goal.

Beyond the plateau the runs diverge despite the identical configuration. One of the two 300-iteration runs ends time-out dominated and keeps the ball alive until the episode limit (mean episode length $750$ of $1000$ steps), while the other falls (mean episode length $116$). In the 472-iteration run the fall count grows to about $50$ per environment step while the mean episode length shrinks to $82$ steps, and the policy standard deviation rises from $0.97$ to $1.23$ and the entropy from $2.77$ to $3.25$ over the same interval. The same return is thus reached through two degenerate behaviours: one that keeps the ball on the board without advancing along the path, and one that loses the ball early while collecting slightly more reward per step.

Training was not continued beyond these runs, so these results do not establish whether the return keeps rising given a larger budget. They do show that within the tested budget no policy reached the goal, and that repeated runs of the identical configuration settled into different behaviours.

#include "figures/mjlab_training.typ"

== @S2R:long

#figure[
  #include "figures/s2r.typ"
]

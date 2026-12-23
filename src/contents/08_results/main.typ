= Results <sec:results>

== System Identification

The delay of the camera pipeline was measured over one hundred consecutive frames. The interval between the capture timestamp of a frame and the moment the frame was available to the process lay between $7.5 "ms"$ and $9.8 "ms"$, with a median of $7.5 "ms"$. A control step of the simulated environment lasts $10 "ms"$.

#figure(caption: [Histogram of the camera latency over one hundred consecutive frames.])[
  #include "figures/cam_latency.typ"
]

// The identification /*of @sec:sim_sysid*/ fitted the gain of the two actuators and the armature and friction loss of the two hinges against recordings of the inertial sensor. The fit did not reproduce the recorded responses, and the parameter values it produced do not describe the behaviour of the rig. The model therefore runs with the values chosen by hand, and the figure below shows the shape of the comparison that a repeated identification has to produce.

@fig:sysid_signals shows the recorded system identification signals over $2637$ samples. Only the recorded trajectory is shown because the optimization did not yield a fitted result; the strong per-step action deviations may have introduced excessive noise into the inertial sensor and degenerated the fit. Another possible explanation is that the time of each series does not line up; we did not record timestamps, so we cannot confirm this. The two actuator commands $a_x$ and $a_y$ span $[-200, 200]$, while the recorded inertial rotation signals $r_x$, $r_y$, and $r_z$ remain within $[-0.70, 0.30]$, $[0.05, 0.80]$, and $[-0.40, 0.02]$, respectively.

#figure(
  caption: [
    Recorded system identification signals ($a_x, a_y, r_x, r_y, r_z$) over time.
  ],
)[
  #include "figures/sysid_signals.typ"
] <fig:sysid_signals>

== Simulation Training (@RLlib)

Initial experiments trained on the simulated backend through the Gymnasium environment in combination with the @RLlib runtime, in which the MuJoCo model is stepped on the CPU. Each configuration ran for $500 space 000$ steps with five distinct seeds and changes one part of the setup relative to an arbitrary baseline. @fig:sim_optim_methods shows the distribution of the maximum episode return that each configuration reached, grouped by whether it changes the observation space, the reward, or both.

#figure(
  caption: [Distribution of the maximum episode return per configuration of the first campaign.],
)[
  #include "figures/sim_optim_methods.typ"
] <fig:sim_optim_methods>

The performance of a policy cannot directly be read from the reward plotted in @fig:sim_optim_methods, since the reward contains terms that do not correlate with the path progress. That being said, the distributions of all configurations overlap and lie approximately at the level of a random policy, and no change to the observation space or to the reward shape yielded a substantial increase in the reward.

The runs reported below were produced with @Mjlab instead, which steps thousands of environments in parallel on the GPU. The simulation was trained with the @PPO implementation that @RSLRL supplies. Each iteration steps 4096 environments in parallel for 24 control steps each. A control step spans ten milliseconds of simulated time, so an episode of ten seconds lasts $T = 1000$ steps. The ten runs differ only in their seed, which runs from $60$ to $69$.

== Simulation Training (@Mjlab) <sec:results.mjlab>

Ten runs with distinct seeds completed the full budget of $25\,000$ iterations, and @fig:mjlab_training aggregates resulting metrics. The metrics that the chapter reports are:

- _Path covered_. Progress reward converted back to waypoints and given as a share of the path.
- _Episode return_. Sum of the weighted reward terms of an episode.
- _Episode length_. Number of control steps until the episode terminates.
- _Termination share_. Share of episodes that end by goal, fall, time-out or progress jump.

The share of the path covered rises from $0.22 %$ at the first iteration to $5.0 %$ after a hundred, $9.2 %$ after a thousand and $15.5 %$ after five thousand, and falls back to $12.7 %$ at the end of the budget, which is 63 of the 499 waypoints that separate the start from the goal. The episode return follows the same course, from $0.011$ to $0.24$, $0.45$ and $0.76$ at the same points and $0.62$ at the end. A successful episode would return about $5.2$: 499 waypoints of unit progress and the bonus of 20, each multiplied by the control step, less the time penalty of the episode.

No episode reaches the goal at any point. Of the episodes that end, $52 %$ end with the ball falling into a hole, $46 %$ reach the ten-second limit and $2 %$ end at a jump in progress. An episode lasts 743 control steps on average. The standard deviation of the action distribution starts at $1$, falls to $0.16$ after a thousand iterations and rises again to $0.42$ at the end, so the behaviour settles and then loosens.

A single run was extended to $600 thin 000$ iterations, shown in the right column of @fig:mjlab_training. Its path covered peaks at $27.3 %$ (episode return $1.35$) around iteration $370 thin 800$ and declines to $16.4 %$ (episode return $0.85$) at the end of the budget. No episode reaches the goal, and the final termination shares are $55 %$ fallen, $44 %$ time-out and $1 %$ jump. The logged episode return and the path covered differ slightly (e.g. $0.85$ against $0.164 times 499 times 0.01 approx 0.82$ at the end) because @Mjlab scales all reward terms by the control step $Delta t = 0.01 "s"$ and logs the mean return over the rollout buffer rather than at episode termination.

@fig:rollouts shows the trajectory of the ball over one episode of each run, taken from the final checkpoint. All ten leave the release point toward the upper left of the board and stay in a band along its upper edge, from $x = 10 "mm"$ to about $x = -115 "mm"$. Six episodes end at the ten-second limit and four with the ball in a hole, which reproduces the termination mix of the last iterations. The policy therefore holds the ball in one region instead of moving it along the path.

#figure(
  caption: [
    Training of the policy in the simulated environment, aggregated over ten runs of one configuration with distinct seeds.
    Lines are the median, bands the standard error over the seeds.
    Left: the share of the path covered, read on the left axis, against the episode return of all reward terms, read on the right axis.
    Right: the share of episode terminations by cause.
  ],
)[
  #include "figures/mjlab_training.typ"
] <fig:mjlab_training>

#figure(
  caption: [
    Walls of the layout and the ball trajectory of one episode of each of the ten runs, in the board frame.
    Every episode starts in the top right.
    The longest episode is highlighted with a gradient that goes from dark to light with the timestep, showing that the ball is kept in the same location for a long time.
  ],
)[
  #include "figures/rollouts.typ"
] <fig:rollouts>

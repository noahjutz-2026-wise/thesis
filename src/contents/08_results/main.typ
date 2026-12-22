= Results

== System Identification

The masses of the ball and of the board and the dimensions of the maze were measured directly. The delay of the camera pipeline was measured as well. Over one hundred consecutive frames, the interval between the capture timestamp of a frame and the moment the frame was available to the process lay between $7.5 "ms"$ and $9.8 "ms"$, with a median of $7.5 "ms"$. A control step of the simulated environment lasts $10 "ms"$, so the delay amounts to three quarters of a step. It enters the loop only where the state estimate is formed from images, and not in the simulated environment, which observes the state directly.

#figure(caption: [Histogram of the camera latency over one hundred consecutive frames.])[
  #include "figures/cam_latency.typ"
]

The identification /*of @sec:sim_sysid*/ fitted the gain of the two actuators and the armature and friction loss of the two hinges against recordings of the inertial sensor. The fit did not reproduce the recorded responses, and the parameter values it produced do not describe the behaviour of the rig. The model therefore runs with the values chosen by hand, and the figure below shows the shape of the comparison that a repeated identification has to produce.

// TODO: replace with the fitted parameters, their bounds and the residual of the recording.
#include "figures/sysid_response.typ"

== Simulation Training

The first campaign trained on the simulated backend through a Gymnasium environment, which steps the MuJoCo model on the CPU and was driven by Ray RLlib. Each configuration ran for 500,000 steps with five seeds and changes one part of the setup relative to the baseline. @fig:sim_optim_methods shows the distribution of the maximum episode return that each configuration reached, grouped by whether it changes the observation space, the reward, or both.

#figure(
  caption: [Distribution of the maximum episode return per configuration of the first campaign. The data comes from training with Ray RLlib on a Gymnasium environment that steps the MuJoCo model on the CPU.],
)[
  #include "figures/sim_optim_methods.typ"
] <fig:sim_optim_methods>

The distributions of all configurations overlap and lie at the level of a random policy, so no change to the observation space or to the reward shape separated from the baseline. The runs reported below were produced with mjlab instead, which steps thousands of environments in parallel on the GPU.

The simulation was trained with the @PPO implementation that @RSLRL supplies and mjlab ships, on the task of @sec:task_sim. Each iteration steps 4096 environments in parallel for 24 control steps each. A control step spans ten milliseconds of simulated time, so an episode of ten seconds lasts $T = 1000$ steps. The ten runs differ only in their seed, which runs from $60$ to $69$.

Ten runs with distinct seeds completed the full budget of $25\,000$ iterations, and @fig:mjlab_training aggregates their series. The metrics that the chapter reports are listed in @tbl:results_metrics.

#figure(
  caption: [Metrics reported in this chapter.],
)[
  #include "tables/results_metrics.typ"
] <tbl:results_metrics>

The share of the path covered rises from $0.22 %$ at the first iteration to $5.0 %$ after a hundred, $9.2 %$ after a thousand and $15.5 %$ after five thousand, and falls back to $12.7 %$ at the end of the budget, which is 63 of the 499 waypoints that separate the start from the goal. The episode return follows the same course, from $0.011$ to $0.24$, $0.45$ and $0.76$ at the same points and $0.62$ at the end. A successful episode would return about $0.5$: 499 waypoints of unit progress and the bonus of 20, each multiplied by the control step and divided by the ten-second episode, less the time penalty of the episode.

The share of the path is derived from the progress reward. The map term rewards the change in the waypoint index $l_t$, and mjlab logs every reward term as the episode sum scaled by the step duration and divided by the episode length in seconds. With $T$ the number of steps in the episode, the scaling cancels, and the logged map return relates to the index gain in both directions,

#grid(
  columns: (1fr, 1fr),
  column-gutter: 12pt,
  [
    #align(center)[$G -> l$]
    $
      Delta l = G^"map" T
    $
  ],
  [
    #align(center)[$l -> G$]
    $
      G^"map" = 1/T sum_(t=1)^T Delta l_t = (l_T - l_0)/T
    $
  ],
)

with $Delta l$ the number of waypoints the ball passed and $G^"map"$ the logged value, which scales with the episode length. The share of the path relates that number to the $N - 1$ intervals between the first and the last waypoint, for $N = 500$,

$
  P = (Delta l)/(N - 1).
$

No episode reaches the goal at any point. Of the episodes that end, $52 %$ end with the ball falling into a hole, $46 %$ reach the ten-second limit and $2 %$ end at a jump in progress. An episode lasts 743 control steps on average. The standard deviation of the action distribution starts at $1$, falls to $0.16$ after a thousand iterations and rises again to $0.42$ at the end, so the behaviour settles and then loosens.

@fig:rollouts shows the trajectory of the ball over one episode of each run, taken from the final checkpoint. All ten leave the release point toward the upper left of the board and stay in a band along its upper edge, from $x = 10 "mm"$ to about $x = -115 "mm"$. Six episodes end at the ten-second limit and four with the ball in a hole, which reproduces the termination mix of the last iterations. The policy therefore holds the ball in one region instead of moving it along the path.


#include "figures/mjlab_training.typ"
#include "figures/rollouts.typ"

The two components that are visible here are the gain in path coverage and the change in how the episodes end. Coverage stops growing around a tenth of the path, with a policy that still loses the ball in half of its episodes, and nothing in the logged series distinguishes a policy that is limited by its observations from one that is limited by the reward it was given.

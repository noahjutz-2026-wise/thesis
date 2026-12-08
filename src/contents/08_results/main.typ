= Results

== System Identification

The masses of the ball and of the board and the dimensions of the maze were measured directly. The delay of the camera pipeline was measured as well. Over one hundred consecutive frames, the interval between the capture timestamp of a frame and the moment the frame was available to the process lay between $7.5 "ms"$ and $9.8 "ms"$, with a median of $7.5 "ms"$. A control step of the simulated environment lasts $10 "ms"$, so the delay amounts to three quarters of a step. It enters the loop only where the state estimate is formed from images, and not in the simulated environment, which observes the state directly.

#figure(caption: [Histogram of the camera latency over one hundred consecutive frames.])[
  #include "figures/cam_latency.typ"
]

The identification of @sec:sim_sysid fitted the gain of the two actuators and the armature and friction loss of the two hinges against recordings of the inertial sensor. The fit did not reproduce the recorded responses, and the parameter values it produced do not describe the behaviour of the rig. The model therefore runs with the values chosen by hand, and the figure below shows the shape of the comparison that a repeated identification has to produce.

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

The simulation was trained with the @PPO implementation that @RSLRL supplies and mjlab ships, on the task of @sec:task_sim. Each iteration steps 4096 environments in parallel for 24 control steps each. A control step spans ten milliseconds of simulated time, so an episode of ten seconds lasts $T = 1000$ steps. #footnote[TODO: repeat the runs with distinct seeds and report confidence intervals. The reported runs share one configuration, and no reward weighting or observation variant was trained in this environment, so the outcome cannot be attributed to either; the variants of the first campaign were trained on the CPU pipeline and are reported above.]

Two runs completed the full budget of 300 iterations, and @fig:mjlab_training aggregates their series. The metrics that the chapter reports are listed in @tbl:results_metrics.

#figure(
  caption: [Metrics reported in this chapter.],
)[
  #include "tables/results_metrics.typ"
] <tbl:results_metrics>

The policy advances the ball over about five percent of the path within the first hundred iterations and then stops improving. The share of the path covered rises from $0.0026$ to $0.054$, which corresponds to 27 of the 499 waypoints that separate the start from the goal, and the episode return rises from $0.013$ to $0.26$ over the same interval. A successful episode would return about $5.2$, the sum of the unit progress over 499 waypoints and the bonus of 20, each scaled by the step duration and offset by the time penalty of a full episode.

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

No episode reaches the goal. Of the episodes that end, $82 %$ end with the ball falling into a hole, $17 %$ reach the ten-second limit and $1.3 %$ end at a jump in progress. An episode lasts 457 control steps on average. The policy becomes more concentrated as training proceeds, with the standard deviation of the action distribution falling from $0.99$ to $0.63$ and its entropy from $2.83$ to $1.87$, so the behaviour settles rather than remaining exploratory.

Where the ball spends its time follows from the same series. @fig:ball_positions discretizes the board into cells of one centimetre and counts the mean ball position of each iteration, and the samples concentrate in a few cells around $x = -50 "mm"$, $y = 90 "mm"$, toward the upper left of the board. The policy therefore holds the ball in one region instead of moving it along the path.


#include "figures/mjlab_training.typ"
#include "figures/ball_positions.typ"

The two components that are visible here are the gain in path coverage and the change in how the episodes end. The plateau at five percent of the path is reached with a policy that still loses the ball in most episodes, and nothing in the logged series distinguishes a policy that is limited by its observations from one that is limited by the reward it was given.

#table(
  columns: (auto, 1fr),
  align: (start + horizon, start + horizon),
  table.header[*Metric*][*Definition*],
  [Path covered], [Progress reward converted back to waypoints and given as a share of the path],
  [Episode return], [Sum of the weighted reward terms of an episode],
  [Episode length], [Number of control steps until the episode terminates],
  [Termination share], [Share of episodes that end by goal, fall, time-out or progress jump],
  [Action standard deviation], [Standard deviation of the Gaussian action distribution of the policy],
  [Policy entropy], [Entropy of the action distribution of the policy],
)

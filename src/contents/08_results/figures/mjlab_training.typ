#import "/src/deps.typ": lilaq as lq

#let data = json("/vendor/data/mjlab_training.json")

#let share = data.progress_pct.median.map(x => x / 100)
#let share_lo = data.progress_pct.median.zip(data.progress_pct.se).map(((m, e)) => (m - e) / 100)
#let share_hi = data.progress_pct.median.zip(data.progress_pct.se).map(((m, e)) => (m + e) / 100)
#let ret = data.return.median
#let ret_lo = data.return.median.zip(data.return.se).map(((m, e)) => m - e)
#let ret_hi = data.return.median.zip(data.return.se).map(((m, e)) => m + e)

#let causes = (
  ("term_fallen", [fallen]),
  ("term_time_out", [time-out]),
  ("term_jump", [jump]),
  ("term_goal", [goal]),
)

#show: lq.set-diagram(
  width: 100%,
  height: 4.4cm,
  xaxis: (label: [Training iteration], exponent: none, ticks: (0, 10000, 20000)),
)

#show figure: set block(breakable: false)

#figure(
  caption: [
    Training of the policy in the simulated environment, aggregated over ten runs of one configuration with distinct seeds.
    Lines are the median, bands the standard error over the seeds.
    Left: the share of the path covered, read on the left axis, against the episode return of all reward terms, read on the right axis.
    Right: the share of episode terminations by cause.
  ],
)[
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 12pt,
    lq.diagram(
      title: [Path covered and return],
      yaxis: (label: [share of path], lim: (0, 1)),
      legend: (position: bottom + right, fill: none, stroke: none),
      lq.fill-between(data.iteration, share_lo, y2: share_hi, fill: black.transparentize(85%), stroke: none),
      lq.plot(data.iteration, share, mark: none, label: [path covered]),
      lq.axis(
        kind: "y",
        position: right,
        label: [episode return],
        lim: (0, 1.0),
        lq.fill-between(data.iteration, ret_lo, y2: ret_hi, fill: black.transparentize(85%), stroke: none),
        lq.plot(data.iteration, ret, mark: none, label: [return], stroke: .6pt + black.transparentize(40%)),
      ),
    ),
    lq.diagram(
      title: [Termination cause],
      yaxis: (label: [share], lim: (0, 1), ticks: (0, 0.2, 0.4, 0.6, 0.8, 1), subticks: none),
      legend: (position: top + right, fill: none, stroke: none),
      ..causes.map(c => lq.plot(
        data.iteration,
        data.at(c.at(0)).median,
        mark: none,
        label: c.at(1),
      )),
    ),
  )
] <fig:mjlab_training>

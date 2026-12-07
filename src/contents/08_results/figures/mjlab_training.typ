#import "/src/deps.typ": lilaq as lq

#let data = json("/vendor/data/mjlab_training.json")

#let causes = (
  ("term_fallen", [fallen]),
  ("term_time_out", [time-out]),
  ("term_jump", [jump]),
  ("term_goal", [goal]),
)

#show: lq.set-diagram(
  width: 100%,
  height: 4.4cm,
  xaxis: (label: [Training iteration], exponent: none),
)

#show figure: set block(breakable: false)

#figure(
  caption: [
    Training of the policy in the simulated environment, aggregated over the two completed runs of one configuration.
    Left: the share of the path covered, read on the left axis, against the episode return of all reward terms, read on the right axis.
    Right: the share of episode terminations by cause.
  ],
)[
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 12pt,
    lq.diagram(
      title: [Path covered and return],
      yaxis: (label: [share of path], lim: (0, 0.06)),
      legend: (position: bottom + right, fill: none, stroke: none),
      lq.plot(data.iteration, data.progress_pct.mean.map(x => x / 100), mark: none, label: [path covered]),
      lq.axis(
        kind: "y",
        position: right,
        label: [episode return],
        lim: (0, 0.3),
        lq.plot(data.iteration, data.return.mean, mark: none, label: [return], stroke: .6pt + black.transparentize(40%)),
      ),
    ),
    lq.diagram(
      title: [Termination cause],
      yaxis: (label: [share], lim: (0, 1.35), ticks: (0, 0.2, 0.4, 0.6, 0.8, 1), subticks: none),
      legend: (position: top + right, fill: none, stroke: none),
      ..causes.map(c => lq.plot(
        data.iteration,
        data.at(c.at(0)).mean,
        mark: none,
        label: c.at(1),
      )),
    ),
  )
] <fig:mjlab_training>

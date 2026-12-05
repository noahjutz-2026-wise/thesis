#import "/src/deps.typ": lilaq as lq

#let data = json("/vendor/data/mjlab_training.json")
#let runs = data.runs

// Runs with at least 300 logged iterations; shorter restarts are omitted.
#let trained = runs.filter(r => r.iterations >= 300)
#let longest = runs.fold(none, (acc, r) => if acc == none or r.iterations > acc.iterations { r } else { acc })

#let short-name(name) = {
  let parts = name.split("_")
  parts.at(0).slice(5) + " " + parts.at(1).replace("-", ":")
}

#let causes = (
  ("goal", [goal]),
  ("fallen", [fallen]),
  ("time_out", [time-out]),
  ("jump", [jump]),
)

#let total-terminations(s, i) = causes.fold(
  0,
  (acc, c) => acc + s.at("Episode_Termination/" + c.at(0)).at(i),
)

#let share(s, key) = range(s.iteration.len()).map(i => {
  let total = total-terminations(s, i)
  if total == 0 { 0 } else { s.at("Episode_Termination/" + key).at(i) / total }
})

#show: lq.set-diagram(
  width: 100%,
  height: 4.6cm,
  xaxis: (label: [PPO iteration], exponent: none),
)

#figure(
  caption: [
    Training runs of the @gl:CR policy in the mjlab environment, all with seed 42.
    Left: mean episode return per PPO iteration for the three runs that trained for at least 300 iterations.
    Right: share of episode terminations by cause for the longest run (472 iterations).
    No episode terminates by reaching the goal in any run.
  ],
)[
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 10pt,
    lq.diagram(
      title: [Mean episode return],
      yaxis: (label: [return]),
      legend: (position: bottom + right, fill: none, stroke: none),
      ..trained.map(r => lq.plot(
        r.series.iteration,
        r.series.at("Train/mean_reward"),
        label: short-name(r.name),
      )),
    ),
    lq.diagram(
      title: [Termination cause],
      yaxis: (label: [share], lim: (0, 1)),
      legend: (position: bottom + right, fill: none, stroke: none),
      ..causes.map(c => lq.plot(
        longest.series.iteration,
        share(longest.series, c.at(0)),
        label: c.at(1),
      )),
    ),
  )
] <fig:mjlab-training>

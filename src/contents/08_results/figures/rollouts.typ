#import "/src/deps.typ": lilaq as lq

#let d = json("/vendor/data/mjlab_rollouts.json")
#let layout = json("/vendor/data/cyberrunner_hard_layout.json")

// Every mod-th sample of a run, to keep the file and the drawing small.
#let mod = 10
#let sample(a) = a.chunks(mod).map(c => c.first())

#show: lq.set-diagram(
  width: 8cm,
  height: 6.76cm,
  xaxis: (label: [x in mm], lim: (-145, 145), exponent: none),
  yaxis: (label: [y in mm], lim: (-122.5, 122.5), exponent: none),
)

#figure(
  caption: [
    Walls of the layout and the ball trajectory of one episode of each of the ten runs, in the board frame.
    Every episode starts at the release point at $x = 10$ mm and $y = 100$ mm.
  ],
)[
  #lq.diagram(
    grid: none,
    ..layout.walls_h.map(w => lq.plot(
      (w.at(0) * 1000, w.at(1) * 1000),
      (w.at(2) * 1000, w.at(2) * 1000),
      mark: none,
      stroke: .5pt + black.transparentize(50%),
    )),
    ..layout.walls_v.map(w => lq.plot(
      (w.at(2) * 1000, w.at(2) * 1000),
      (w.at(0) * 1000, w.at(1) * 1000),
      mark: none,
      stroke: .5pt + black.transparentize(50%),
    )),
    ..d.runs.map(r => lq.plot(
      sample(r.series.ball_x).map(x => x * 1000),
      sample(r.series.ball_y).map(y => y * 1000),
      mark: none,
      stroke: .5pt + black.transparentize(95%),
    )),
  )
] <fig:rollouts>

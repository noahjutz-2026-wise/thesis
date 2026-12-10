#import "/src/deps.typ": lilaq as lq

#let d = json("/vendor/data/mjlab_rollouts.json")
#let layout = json("/vendor/data/cyberrunner_hard_layout.json")

// Every mod-th sample of a run, to keep the file and the drawing small.
#let mod = 10
#let sample(a) = a.chunks(mod).map(c => c.first())

#let alpha = 95%
#let wall_alpha = 50%

// Indices of the runs that take the magma gradient; the others stay black.
// #let focus = range(d.runs.len())
#let focus = (1,)

#let runs = d.runs.map(r => (
  x: sample(r.series.ball_x).map(x => x * 1000),
  y: sample(r.series.ball_y).map(y => y * 1000),
))
#let longest = runs.map(r => r.x.len()).fold(0, calc.max)

#let stops = lq.color.map.magma
#let tint(t) = stops.at(calc.clamp(int(calc.round(t * (stops.len() - 1))), 0, stops.len() - 1))

#let segments(r, coloured) = range(r.x.len() - 1).map(i => lq.plot(
  (r.x.at(i), r.x.at(i + 1)),
  (r.y.at(i), r.y.at(i + 1)),
  mark: none,
  stroke: if coloured { tint(i / (longest - 1)) + 1pt } else { black.transparentize(alpha) + 0.5pt },
))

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
    The colour runs from dark to light along an episode, and the longest episode carries the whole range.
  ],
)[
  #lq.diagram(
    grid: none,
    ..layout.walls_h.map(w => lq.plot(
      (w.at(0) * 1000, w.at(1) * 1000),
      (w.at(2) * 1000, w.at(2) * 1000),
      mark: none,
      stroke: .5pt + black.transparentize(wall_alpha),
    )),
    ..layout.walls_v.map(w => lq.plot(
      (w.at(2) * 1000, w.at(2) * 1000),
      (w.at(0) * 1000, w.at(1) * 1000),
      mark: none,
      stroke: .5pt + black.transparentize(wall_alpha),
    )),
    ..runs.enumerate().map(((k, r)) => segments(r, k in focus)).flatten(),
  )
] <fig:rollouts>

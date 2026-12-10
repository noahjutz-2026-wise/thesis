#import "/src/deps.typ": lilaq as lq

#let d = json("/vendor/data/mjlab_rollouts.json")
#let layout = json("/vendor/data/cyberrunner_hard_layout.json")

// Every mod-th sample of a run, to keep the file and the drawing small.
#let mod = 5
#let sample(a) = a.chunks(mod).map(c => c.first())

#let alpha = 95%
#let wall_alpha = 50%

// The run with the longest path, seed 63 with 1155 mm, takes the magma
// gradient over its full range; the others stay black.
#let focus = (3,)

#let runs = d.runs.map(r => (
  x: sample(r.series.ball_x).map(x => x * 1000),
  y: sample(r.series.ball_y).map(y => y * 1000),
))

// Distance travelled up to each sample, and the progress it represents.
#let distance(r) = {
  let out = (0,)
  for i in range(r.x.len() - 1) {
    let dx = r.x.at(i + 1) - r.x.at(i)
    let dy = r.y.at(i + 1) - r.y.at(i)
    out.push(out.at(i) + calc.sqrt(dx * dx + dy * dy))
  }
  out
}

#let path = runs.map(distance)
#let longest = path.map(p => p.last()).fold(0, calc.max)
#let progress = path.map(p => p.map(v => v / longest))

#let stops = lq.color.map.magma
#let last = stops.len() - 1

#let lerp(c1, c2, t) = {
  let a = c1.components()
  let b = c2.components()
  rgb(
    a.at(0) * (1 - t) + b.at(0) * t,
    a.at(1) * (1 - t) + b.at(1) * t,
    a.at(2) * (1 - t) + b.at(2) * t,
  )
}

// Colour at a fraction of the gradient, interpolated between the stops.
#let tint(t) = {
  let p = calc.clamp(t * last, 0, last)
  let i = int(calc.floor(p))
  if i >= last { stops.at(last) } else { lerp(stops.at(i), stops.at(i + 1), p - i) }
}

// Progress quantized to a number of colour steps.
#let levels = 24
#let level(v) = calc.round(v * levels)

// Runs of consecutive samples that share one colour, as inclusive ranges.
#let pieces(p) = {
  let out = ()
  let a = 0
  for i in range(1, p.len()) {
    if level(p.at(i)) != level(p.at(a)) {
      out.push((a, i))
      a = i
    }
  }
  out.push((a, p.len() - 1))
  out
}

#let draw(k, coloured) = if not coloured {
  (lq.plot(runs.at(k).x, runs.at(k).y, mark: none, stroke: 1pt + black.transparentize(alpha)),)
} else {
  pieces(progress.at(k)).map(p => lq.plot(
    runs.at(k).x.slice(p.at(0), p.at(1) + 1),
    runs.at(k).y.slice(p.at(0), p.at(1) + 1),
    mark: none,
    stroke: 1pt + tint(level(progress.at(k).at(p.at(0))) / levels),
  ))
}

// Extent of the trajectories, with a margin; the walls span the whole board
// and would keep an automatic scale at the full board.
#let pad = 5
#let xs_all = runs.map(r => r.x).flatten()
#let ys_all = runs.map(r => r.y).flatten()
#let x0 = calc.min(..xs_all) - pad
#let x1 = calc.max(..xs_all) + pad
#let y0 = calc.min(..ys_all) - pad
#let y1 = calc.max(..ys_all) + pad

#show: lq.set-diagram(
  width: 8cm,
  height: 8cm * (y1 - y0) / (x1 - x0),
  xaxis: (label: [x in mm], lim: (x0, x1), exponent: none),
  yaxis: (label: [y in mm], lim: (y0, y1), exponent: none),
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
    ..runs.enumerate().map(((k, _)) => draw(k, k in focus)).flatten(),
  )
] <fig:rollouts>

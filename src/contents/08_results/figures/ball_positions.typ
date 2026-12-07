#import "/src/deps.typ": lilaq as lq, regoli

#let d = regoli.npz(path("/vendor/data/mjlab_positions.npz"))
#let n = d.at("samples").at(0)
#let hist = d.at("hist").map(row => row.map(v => v / n))
#let x = d.at("x_edges").map(v => v * 1000)
#let y = d.at("y_edges").map(v => v * 1000)
#let g = range(11).map(i => i / 10)

#show: lq.set-diagram(
  width: 7cm,
  height: 6cm,
  xaxis: (label: [x in mm], exponent: none),
  yaxis: (label: [y in mm], exponent: none),
)

#figure(
  caption: [
    Distribution of the ball position in the board frame over all iterations of the two completed runs, on a grid of one centimetre. Each sample is the mean position of the episodes of one iteration, #n in total.
  ],
)[
  #grid(
    columns: (auto, auto),
    column-gutter: 8pt,
    lq.diagram(
      lq.colormesh(x, y, hist, map: (white, black)),
    ),
    lq.colorbar(
      lq.colormesh(g, g, g.map(_ => g), map: (white, black)),
      title: [share],
      xaxis: (ticks: none, label: none),
      yaxis: (position: right, mirror: (:), ticks: (0, 0.5, 1), subticks: none, label: none),
    ),
  )
] <fig:ball_positions>

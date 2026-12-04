#import "/src/deps.typ": lilaq as lq, regoli

#let data = "/vendor/data/value_map.npz"

#let naive = regoli.npz(path(data)).at("naive")

#let X = 290
#let Y = 245

#show: lq.set-diagram(
  width: X * 0.3mm,
  height: Y * 0.3mm,
  aspect-ratio: naive.first().len() / naive.len(),
)

#show: lq.layout

#let colmesh = lq.colormesh(
  range(naive.first().len()),
  range(naive.len()),
  naive,
)

#grid(
  columns: 2,
  column-gutter: 12pt,
  lq.diagram(
    title: [Naive Value Map],
    colmesh,
  ),
  lq.colorbar(
    colmesh,
  ),
)

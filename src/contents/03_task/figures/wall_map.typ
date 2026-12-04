#import "/src/deps.typ": lilaq as lq, regoli

// Transpose
#let T(a) = array.zip(..a)

#let value_map_path = "/vendor/data/value_map.npz"
#let dir_map_path = "/vendor/data/dirmap.npz"

#let naive = regoli.npz(path(value_map_path)).at("naive")
#let walled = regoli.npz(path(value_map_path)).at("walled")

#let n0 = regoli.npz(path(dir_map_path)).at("n0")
#let n1 = regoli.npz(path(dir_map_path)).at("n1")
#let n2 = regoli.npz(path(dir_map_path)).at("n2")

#let X = 290
#let Y = 245

// #show: lq.layout

#show: lq.set-diagram(
  width: X * 0.12mm,
  height: Y * 0.12mm,
  // aspect-ratio: naive.first().len() / naive.len(),
  xaxis: (ticks: none, label: none),
  yaxis: (ticks: none, label: none),
)

#let colmesh = lq.colormesh.with(
  lq.linspace(-X / 2, X / 2, num: naive.len()),
  lq.linspace(-Y / 2, Y / 2, num: naive.first().len()),
)

#let vec_colors(m) = T(m).map(row => row.map(v => rgb(v.at(0) * 50% + 50%, v.at(1) * 50% + 50%, 0%)))

#let naive_colmesh = colmesh(T(naive), map: lq.color.map.magma)
#let walled_colmesh = colmesh(T(walled), map: lq.color.map.magma)

#let n0_colmesh = colmesh(vec_colors(n0))
#let n1_colmesh = colmesh(vec_colors(n1))
#let n2_colmesh = colmesh(vec_colors(n2))

#show grid.cell.where(x: 3): it => {
  show: lq.set-diagram(yaxis: (ticks: auto, label: [value]))
  it
}

#let tmpx = range(10).map(i => i/10)

#figure(caption: [Precomputed Value Maps for ball board positions])[
  #grid(
    columns: 4,
    column-gutter: 12pt,
    row-gutter: 12pt,
    lq.diagram(
      title: [Naive Value Map],
      naive_colmesh,
    ),
    lq.diagram(
      title: [Walled Value Map],
      walled_colmesh,
    ),
    [],
    lq.colorbar(
      naive_colmesh,
    ),

    lq.diagram(
      title: [$n = 0$],
      n0_colmesh,
    ),
    lq.diagram(
      title: [$n = 1$],
      n1_colmesh,
    ),
    lq.diagram(
      title: [$n = 2$],
      n2_colmesh,
    ),
    stack(dir: ltr,
      lq.colorbar(
        lq.colormesh(
          tmpx,
          tmpx,
          tmpx.map(_ => tmpx),
          map: (white, red),
        ),
        title: [x],
        yaxis: (
          locate-ticks: none,
          label: none
        )
      ),
      lq.colorbar(
        lq.colormesh(
          tmpx,
          tmpx,
          tmpx.map(_ => tmpx),
          map: (white, green),
        ),
        title: [y],
        yaxis: (
          locate-ticks: none,
          label: none
        ),
      ),
      lq.colorbar(
        lq.colormesh(
          tmpx,
          tmpx,
          tmpx.map(_ => tmpx),
          map: (white, blue),
        ),
        title: [z]
      ),
    ),
  )
]

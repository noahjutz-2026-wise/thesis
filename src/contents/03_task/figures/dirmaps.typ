#import "/src/common/util.typ": X, Y, colmesh, vec_colors
#import "/src/deps.typ": lilaq as lq, regoli

#let dir_map_path = "/vendor/data/dirmap.npz"

#let n0 = regoli.npz(path(dir_map_path)).at("n0")
#let n1 = regoli.npz(path(dir_map_path)).at("n1")
#let n2 = regoli.npz(path(dir_map_path)).at("n2")

#show: lq.set-diagram(
  width: X * 0.12mm,
  height: Y * 0.12mm,
  xaxis: (ticks: none, label: none),
  yaxis: (ticks: none, label: none),
)

#show grid.cell.where(x: 3): it => {
  show: lq.set-diagram(yaxis: (ticks: auto, label: [value]))
  it
}

#let n0_colmesh = colmesh(vec_colors(n0))
#let n1_colmesh = colmesh(vec_colors(n1))
#let n2_colmesh = colmesh(vec_colors(n2))

#let tmpx = range(11).map(i => i / 10)

#figure(
  caption: [Precomputed Direction Vector Maps for ball board positions],
)[
  #grid(
    columns: 4,
    column-gutter: 12pt,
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
    stack(
      dir: ltr,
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
          label: none,
        ),
      ),
      lq.colorbar(
        lq.colormesh(
          tmpx,
          tmpx,
          tmpx.map(_ => tmpx),
          map: (white, green),
        ),
        title: [y],
        yaxis: (position: right, mirror: (:), ticks: (0, 0.5, 1), subticks: none),
      ),
    ),
  )
]

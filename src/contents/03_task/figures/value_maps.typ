#import "/src/common/util.typ": X, Y, T, colmesh
#import "/src/deps.typ": lilaq as lq, regoli

#let value_map_path = "/vendor/data/value_map.npz"

#let naive = regoli.npz(path(value_map_path)).at("naive")
#let walled = regoli.npz(path(value_map_path)).at("walled")

#show: lq.set-diagram(
  width: X * 0.12mm,
  height: Y * 0.12mm,
  xaxis: (ticks: none, label: none),
  yaxis: (ticks: none, label: none),
)

#show grid.cell.where(x: 2): it => {
  show: lq.set-diagram(yaxis: (ticks: auto, label: [value]))
  it
}

#let naive_colmesh = colmesh(T(naive), map: lq.color.map.magma)
#let walled_colmesh = colmesh(T(walled), map: lq.color.map.magma)

#figure(
  caption: [
    Progress value assigned to every ball position on the board.
    Left: index of the closest of 500 waypoints along the path, ignoring the maze geometry.
    Right: index of the closest waypoint that is visible from the ball, with walls and holes treated as occluders.
    Blank cells admit no visible waypoint.
  ],
)[
  #grid(
    columns: 3,
    column-gutter: 12pt,
    lq.diagram(
      title: [Naive Value Map],
      naive_colmesh,
    ),
    lq.diagram(
      title: [Visible Value Map],
      walled_colmesh,
    ),
    lq.colorbar(
      naive_colmesh,
    ),
  )
] <fig:value_map>

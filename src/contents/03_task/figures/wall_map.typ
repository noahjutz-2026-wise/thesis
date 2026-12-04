#import "/src/deps.typ": lilaq as lq, regoli

// Transpose
#let T(a) = array.zip(..a)

#let value_map_path = "/vendor/data/value_map.npz"
#let dir_map_path = "/vendor/data/dirmap.npz"

#let naive = regoli.npz(path(value_map_path)).at("naive")
#let walled = regoli.npz(path(value_map_path)).at("walled")

#let n0 = regoli.npz(path(dir_map_path)).at("n0")

#let X = 290
#let Y = 245

#show: lq.set-diagram(
  width: X * 0.15mm,
  height: Y * 0.15mm,
  aspect-ratio: naive.first().len() / naive.len(),
)

#show: lq.layout

#let colmesh = lq.colormesh.with(
  lq.linspace(-X / 2, X / 2, num: naive.len()),
  lq.linspace(-Y / 2, Y / 2, num: naive.first().len()),
  map: lq.color.map.magma,
)

#let naive_colmesh = colmesh(T(naive))
#let walled_colmesh = colmesh(T(walled))

#figure(caption: [Precomputed Value Maps for ball board positions])[
  #grid(
    columns: 3,
    column-gutter: 12pt,
    lq.diagram(
      title: [Naive Value Map],
      xaxis: (
        label: [x [mm]],
      ),
      yaxis: (
        label: [y [mm]],
      ),
      naive_colmesh,
    ),
    lq.diagram(
      title: [Naive Value Map],
      xaxis: (
        label: [x [mm]],
      ),
      yaxis: (
        format-ticks: none,
      ),
      walled_colmesh,
    ),
    lq.colorbar(
      naive_colmesh,
      label: [value],
    ),
  )
]

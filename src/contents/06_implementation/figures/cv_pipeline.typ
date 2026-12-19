#import "/src/deps.typ": cetz, regoli
#import "@preview/fletcher:0.6.0"
#import fletcher: edge, node

#let nparray = regoli.npz(path("/src/assets/images/cv/cv_estimate.npz"))
#let image_w = 128pt
#let aspect = 720 / 1280
#let patches = range(8).map(i => "/src/assets/images/cv/patch" + str(i) + ".png")
#let g = 4pt

#let patchgrid = box(width: image_w)[
  #std.grid(
    columns: 4 * (1fr,),
    column-gutter: g,
    row-gutter: g,
    ..patches.map(image.with(width: 100%)),
  )
]

#cetz.canvas({
  import cetz.draw: *

  set-style(
    node: (
      inset: 0pt,
    ),
  )
  fletcher.flexigrid(spacing: (8pt, 8pt), {
    node((0, 0))[#image("/src/assets/images/cv/01_source.png", width: image_w)]
    edge("->")
    node((0, 1), name: "prep")[#image("/src/assets/images/cv/02_preprocessed.png", width: image_w)]
    edge("->")
    node((0, 2), name: "markers")[#image("/src/assets/images/cv/02_preprocessed.png", width: image_w)]
    edge("->")
    node((0, 3), name: "patches")[
      #patchgrid
    ]
    edge("->")
    node((1, 3), name: "blobs")[
      #patchgrid
    ]
    edge("r,u", "->")
    node((2, 2), name: "estimate")[
      #image("/src/assets/images/cv/02_preprocessed.png", width: image_w)
    ]
    edge("u,l", "->")

    node((1, 0))[
      #stack(
        spacing: 4pt,
        $
          mat(x_1, y_1; dots.v, dots.v; x_8, y_8)
        $,
        [Markers],
      )
    ]
    edge("->")
    node((1, 1))[
      #stack(
        spacing: 4pt,
        $
          mat(x_1, y_1; dots.v, dots.v; x_8, y_8)
        $,
        [Estimate],
      )
    ]
    edge("d,l", "->")
  })

  // Markers
  scope({
    set-viewport("markers.north-west", "markers.south-east")
    for (i, marker) in nparray.markers.enumerate() {
      circle(marker, name: "mark" + str(i), radius: 0)
    }
  })
  for i in range(nparray.markers.len()) {
    circle("mark" + str(i), radius: .02, stroke: none, fill: red)
    content("mark" + str(i), anchor: "west", padding: 2pt)[
      #text(red, size: 6pt)[
        $
          mat(x_#{ i + 1 }, y_#{ i + 1 })
        $
      ]
    ]
  }

  // blobs
  scope({
    set-origin("blobs.north-west")
    let w = (image_w - 3 * g) / 4
    for (i, marker) in nparray.error_sub.enumerate() {
      scope({
        scale(x: 1, y: -1)
        let x = calc.rem(i, 4) * (w + g)
        let y = calc.quo(i, 4) * (w + g)
        set-origin((x, y))
        scale(w / 1cm)
        set-origin((0.5, 0.5))
        scale(0.5)
        // circle(marker, name: "error_sub" + str(i), radius: 0.1, stroke: blue)
        line((0, 0), marker, stroke: gray, mark: (end: "straight", scale: 0.4))
        circle((0, 0), radius: 2pt, fill: red, stroke: none)
        circle(marker, radius: 2pt, fill: blue, stroke: none)
      })
    }
  })

  // estimates
  scope({
    set-origin("estimate.north-west")
    scale(x: image_w / 1cm, y: (image_w * aspect) / 1cm)
    scale(x: 1, y: -1)
    let w = (image_w - 3 * g) / 4
    for (i, marker) in nparray.estimate_img.enumerate() {
      circle(marker, name: "estimate" + str(i), radius: 0)
    }
  })
  for i in range(nparray.estimate_img.len()) {
    circle("estimate" + str(i), radius: .02, stroke: none, fill: blue)
  }
})

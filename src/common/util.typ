#import "/src/deps.typ": cetz, lilaq as lq
#import "/src/common/symbols.typ"

#let symbol(body, canvas-size: 1cm, symbol-size: 1cm) = {
  box(
    width: canvas-size,
    height: canvas-size,
    align(center + horizon, cetz.canvas(length: symbol-size, body)),
  )
}

#let uml_component(
  body,
  name: [component],
  symb: symbol(symbols.symbol_module, canvas-size: auto, symbol-size: 12pt),
) = box({
  stack(
    stack(
      dir: ltr,
      spacing: 1fr,
      hide(symb),
      h(4pt),
      text(gray)[«#name»],
      h(4pt),
      symb,
    ),
    v(4pt),
    v(1fr),
    body,
    v(1fr),
  )
})

#let ref_requirement(l) = box[
  #stack[
    #hide[
      #figure(
        kind: "requirement",
        supplement: none,
        numbering: n => [R#n],
      )[] #label(l)
    ]
  ][
    #ref(label(l))
  ]
]

#let X = 290
#let Y = 245

#let T(a) = array.zip(..a)

#let colmesh = lq.colormesh.with(
  lq.linspace(-X / 2, X / 2, num: X),
  lq.linspace(-Y / 2, Y / 2, num: Y),
)

#let vec_colors(m) = T(m).map(row => row.map(v => rgb(v.at(0) * 50% + 50%, v.at(1) * 50% + 50%, 0%)))

#let shape_library(it) = {
  set text(gray)
  set rect(stroke: gray)
  show: align.with(center)
  show: rect
  it
}

#let shape_module(it) = {
  show: rect
  show: align.with(center)
  it
}

#let shape_artifact(
  body,
  fold: 12pt,
  inset: 8pt,
  stroke: (
    thickness: 1pt,
    join: "round",
    paint: gray,
  ),
  fill: luma(220),
) = context {
  let b = block(inset: (rest: inset, right: inset + fold), body)
  let (width: w, height: h) = measure(b)
  box(width: w, height: h)[
    #place(curve(
      stroke: stroke,
      curve.move((0pt, 0pt)),
      curve.line((w - fold, 0pt)),
      curve.line((w, fold)),
      curve.line((w, h)),
      curve.line((0pt, h)),
      curve.close(),
    ))
    #place(curve(
      fill: fill,
      stroke: stroke,
      curve.move((w - fold, 0pt)),
      curve.line((w - fold, fold)),
      curve.line((w, fold)),
      curve.close(),
    ))
    #b
  ]
}

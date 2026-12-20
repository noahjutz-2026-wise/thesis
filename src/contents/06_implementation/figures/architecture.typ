#import "/src/deps.typ": cetz
#import "@preview/fletcher:0.6.0"
#import fletcher: edge, node

#let nodes-convex-hull(ctx, nodes) = {
  let collect-vertices(nodes) = {
    let anchors = ("north-west", "north-east", "south-east", "south-west")
    nodes
      .map(n => anchors.map(a => {
        let (_, pt) = cetz.coordinate.resolve(ctx, n + "." + a)
        (pt.at(0), pt.at(1))
      }))
      .join()
  }

  let cross(o, a, b) = (
    (a.at(0) - o.at(0)) * (b.at(1) - o.at(1)) - (a.at(1) - o.at(1)) * (b.at(0) - o.at(0))
  )

  let pts = collect-vertices(nodes).sorted(key: p => (p.at(0), p.at(1)))
  if pts.len() <= 2 { return pts }

  let lower = ()
  for p in pts {
    while lower.len() >= 2 and cross(lower.at(-2), lower.at(-1), p) <= 0 {
      let _ = lower.pop()
    }
    lower.push(p)
  }

  let upper = ()
  for p in pts.rev() {
    while upper.len() >= 2 and cross(upper.at(-2), upper.at(-1), p) <= 0 {
      let _ = upper.pop()
    }
    upper.push(p)
  }

  lower.slice(0, -1) + upper.slice(0, -1)
}

#let fig = cetz.canvas({
  import cetz.draw: *

  set-style(
    node: (
      inset: 6pt,
      stroke: 1pt + gray,
      fill: white,
    ),
  )

  fletcher.flexigrid(spacing: (16pt, 16pt), {
    node((1, 0), name: "real", stroke: none, fill: none)[*Real*]
    node((2.5, 0), name: "simulated", stroke: none, fill: none)[*Simulated*]

    node((0, 1), stroke: none, align: right)[*Backend*]
    node((1, 1), name: "backend_real")[backend_real]
    node((2.5, 1), name: "backend_mujoco")[backend_mujoco]

    node((0, 2), stroke: none, align: right)[*Environment*]
    node((1, 2), name: "gym_real")[gym_real]
    node((2, 2), name: "gym_mujoco")[gym_mujoco]

    node((3, 2), name: "hello_mjlab", rowspan: 2)[hello_mjlab]

    node((0, 3), stroke: none, align: right)[*Runtime*]
    node((1.5, 3), name: "pipeline_rllib")[pipeline_rllib]

    node((0, 4), stroke: none, align: right)[*Framework*]
    node((1.5, 4), name: "rllib")[rllib]
    node((3, 4), name: "mjlab_rsl_rl")[mjlab + rsl_rl]

    edge(<rllib>, <pipeline_rllib>, "->")
    edge(<mjlab_rsl_rl>, <hello_mjlab>, "->")

    edge(<pipeline_rllib>, <gym_real>, "->")
    edge(<pipeline_rllib>, <gym_mujoco>, "->")

    edge(<gym_real>, <backend_real>, "->")
    edge(<gym_mujoco>, <backend_mujoco>, "->")
    edge(<hello_mjlab>, <backend_mujoco>, "->")
  })

  on-layer(-10, {
    let fill_sim = black.lighten(90%)
    let fill_real = black.lighten(90%)
    get-ctx(ctx => {
      let hull = nodes-convex-hull(ctx, ("simulated", "backend_mujoco", "gym_mujoco", "hello_mjlab", "mjlab_rsl_rl"))
      line(..hull, close: true, fill: fill_sim, stroke: (thickness: 16pt, paint: fill_sim, join: "round"))
      let hull = nodes-convex-hull(ctx, ("real", "backend_real", "gym_real"))
      line(..hull, close: true, fill: fill_real, stroke: (thickness: 16pt, paint: fill_sim, join: "round"))
    })
  })
})

#box(inset: (y: 8pt))[
  #fig
]

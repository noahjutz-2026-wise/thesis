#import "/src/deps.typ": cetz
#import "@preview/fletcher:0.6.0"
#import fletcher: edge, node


#cetz.canvas({
  import cetz.draw: *

  set-style(
    node: (
      stroke: black,
    ),
    edge: (
      stroke: gray,
      mark-scale: 2
    ),
  )

  fletcher.flexigrid(spacing: (24pt, 24pt), {
    node((0, 1), name: "env")[External Simulator / Env]
    node((1, 0), name: "server")[RLlib Server]

    edge(
      <env.north>,
      (<env.north>, "|-", <server.west>),
      <server.west>,
      "->",
      label: (
          (
          body: [tcp/shared mem/etc.],
          side: right,
          ),
          (
                    body: [batch],
                    side: left,
                    ),
      )
    )
    edge(
      <server.south>,
      (<server.south>, "|-", <env.east>),
      <env.east>,
      "->",
      label: [weights],
      label-side: right,
    )
  })
})

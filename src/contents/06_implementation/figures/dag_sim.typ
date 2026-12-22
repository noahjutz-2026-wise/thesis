#import "/src/deps.typ": cetz
#import "@preview/fletcher:0.6.0"
#import fletcher: edge, node
#import "/src/common/util.typ": shape_artifact, shape_library, shape_module

#set text(size: 8pt)
#set rect(inset: 3pt)
#let artifact = shape_artifact.with(inset: 3pt, fold: 6pt)

#let stagger_w = 16pt
#let stagger_h = 2pt

#let libraries = (
  rslrl: [RSL-RL (PPO Impl.)],
  wandb: [@WandB (Metrics)],
  build123d: [build123d (@CAD:short)],
  coacd: [@CoACD (Convex split)],
  mujoco: [@MuJoCo (Sim Engine)],
  mjlab: [mjlab (Sim Runtime)],
  numpy: [Numpy (Util)],
).map(shape_library)


#context {
  let libraries_sizes = libraries.map(measure).map(it => it.height)
  cetz.canvas({
    import cetz.draw: *

    set-style(
      node: (
        inset: 0pt,
        stroke: none,
        fill: none,
      ),
      edge: (
        stroke: gray,
      ),
    )

    group(name: "diagram", {
      fletcher.flexigrid(spacing: (8pt, 16pt), {
        node((0.5, 2), name: "labyrinth_mesh")[#shape_module[Labyrinth Model \ (`maze_build123d`)]]
        node((0.5, 3), name: "stl")[#artifact[Mesh (STL)]]

        node((1, 4), name: "sim_spec")[#shape_module[Sim Spec \ (`backend_mujoco`)]]
        node((2, 4), name: "val_obs_maps")[#shape_module[Value / Obs. Maps \ (`marimo_notebooks`)]]

        node((1, 5), name: "mjcf_xml")[#artifact[Spec (XML)]]
        node((2, 5), name: "npz")[#artifact[Arrays (NPZ)]]

        node((1.5, 6), name: "sim_env")[#shape_module[Sim Env \ (`hello_mjlab`)]]

        edge(<labyrinth_mesh.south>, <stl>, "<--", stroke: gray)
        edge(<stl.south>, <sim_spec>, "<--", stroke: gray)
        edge(<sim_spec.south>, <mjcf_xml>, "<--", stroke: gray)
        edge(<mjcf_xml.south>, <sim_env>, "<--", stroke: gray)
        edge(<val_obs_maps.south>, <npz>, "<--", stroke: gray)
        edge(<npz.south>, <sim_env>, "<--", stroke: gray)
      })
    })
    group(name: "deps", {
      set-origin("diagram.north")
      translate(x: -((libraries.len()) * stagger_w) / 2) // approx
      for (i, pair) in libraries.pairs().enumerate() {
        let (key, c) = pair
        let h_prev = if i == 0 { 0pt } else { libraries_sizes.values().at(i - 1) }
        content(
          (
            i * stagger_w,
            libraries_sizes.values().sum() - libraries_sizes.values().slice(0, i).sum(default: 0pt) - i * stagger_h,
          ),
          name: key,
          anchor: "north-west",
          c,
        )
      }
    })

    edge(
      <deps.wandb.east>,
      ("deps.wandb.east", "-|", (rel: (-8pt, 0), to: "deps.mjlab.east")),
      (rel: (-8pt, 0), to: "deps.mjlab.north-east"),
      "-->",
    )
    edge(
      <deps.rslrl.east>,
      ("deps.rslrl.east", "-|", (rel: (-4pt, 0), to: "deps.mjlab.east")),
      (rel: (-4pt, 0), to: "deps.mjlab.north-east"),
      "-->",
    )
    edge(
      <diagram.labyrinth_mesh.north>,
      ("diagram.labyrinth_mesh.north", "|-", "deps.build123d"),
      <deps.build123d.west>,
      "-->",
    )
    edge(
      <diagram.labyrinth_mesh.north>,
      ("diagram.labyrinth_mesh.north", "|-", "deps.coacd"),
      <deps.coacd.west>,
      "-->",
    )
    edge(
      (rel: (16pt, 0), to: "diagram.sim_spec.north"),
      ((rel: (16pt, 0), to: "diagram.sim_spec.north"), "|-", "deps.mujoco"),
      <deps.mujoco.west>,
      "-->",
    )
    edge(
      <diagram.sim_env.north>,
      ("diagram.sim_env.north", "|-", "deps.mjlab"),
      <deps.mjlab.west>,
      "-->",
    )
    edge(
      <diagram.val_obs_maps.north>,
      ("diagram.val_obs_maps.north", "|-", "deps.numpy.south"),
      "-->",
    )
  })
}

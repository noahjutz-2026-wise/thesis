#import "/src/deps.typ": cetz
#import "@preview/fletcher:0.6.0"
#import fletcher: edge, node
#import "/src/common/util.typ": shape_artifact, shape_library, shape_module

#set text(size: 8pt)
#set rect(inset: 3pt)
#let artifact = shape_artifact.with(inset: 3pt, fold: 6pt)

#cetz.canvas({
  import cetz.draw: *

  set-style(
    node: (
      inset: 0pt,
      stroke: none,
      fill: none,
    ),
  )

  group(name: "diagram", {
    fletcher.flexigrid(spacing: (0pt, 16pt), {
      node((2.5, 0), name: "rsl_rl")[#shape_library[RSL-RL \ (PPO Impl.)]]
      node((3.5, 0), name: "wandb")[#shape_library[@WandB \ (Metrics)]]

      node((0, 1), name: "build123d")[#shape_library[build123d \ (@CAD)]]
      node((1, 1), name: "coacd")[#shape_library[@CoACD \ (Convex split)]]
      node((2, 1), name: "mujoco")[#shape_library[@MuJoCo \ (Sim Engine)]]
      node((3, 1), name: "mjlab")[#shape_library[mjlab \ (Sim Runtime)]]
      node((4, 1), name: "numpy")[#shape_library[Numpy \ (Util)]]

      node((0.5, 2), name: "labyrinth_mesh")[#shape_module[Labyrinth Model \ (`maze_build123d`)]]
      node((0.5, 3), name: "stl")[#artifact[Mesh (STL)]]

      node((1.5, 4), name: "sim_spec")[#shape_module[Sim Spec \ (`backend_mujoco`)]]
      node((4, 4), name: "val_obs_maps")[#shape_module[Value / Obs. Maps \ (`marimo_notebooks`)]]

      node((1.5, 5), name: "mjcf_xml")[#artifact[Spec (XML)]]
      node((4, 5), name: "npz")[#artifact[Arrays (NPZ)]]

      node((3, 6), name: "sim_env")[#shape_module[Sim Env \ (`hello_mjlab`)]]

      edge(<rsl_rl.south>, <mjlab>, "<--", stroke: gray)
      edge(<wandb.south>, <mjlab>, "<--", stroke: gray)
      edge(<build123d.south>, <labyrinth_mesh>, "<--", stroke: gray)
      edge(<coacd.south>, <labyrinth_mesh>, "<--", stroke: gray)
      edge(<labyrinth_mesh.south>, <stl>, "<--", stroke: gray)
      edge(<stl.south>, <sim_spec>, "<--", stroke: gray)
      edge(<mujoco.south>, <sim_spec>, "<--", stroke: gray)
      edge(<numpy.south>, <val_obs_maps>, "<--", stroke: gray)
      edge(<sim_spec.south>, <mjcf_xml>, "<--", stroke: gray)
      edge(<mjcf_xml.south>, <sim_env>, "<--", stroke: gray)
      edge(<mjlab.south>, <sim_env>, "<--", stroke: gray)
      edge(<val_obs_maps.south>, <npz>, "<--", stroke: gray)
      edge(<npz.south>, <sim_env>, "<--", stroke: gray)
    })
  })
  group(name: "deps", anchor: "south", {
    set-origin("diagram.north")
    circle((1, 1), name: "c", radius: 2pt)
  })
  edge(<deps.c.south>, <diagram.mjcf_xml.north>, "->")
})

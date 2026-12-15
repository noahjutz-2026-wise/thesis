#import "/src/deps.typ": diagraph
#import "/src/common/util.typ": shape_artifact, shape_library, shape_module

#let label_map = (
  "rsl_rl": [
    RSL-RL \ (PPO Impl.)
  ],
  "wandb": [
    @WandB \ (Metrics)
  ],
  "mjlab": [
    mjlab \ (Sim Runtime)
  ],
  "mujoco": [
    @MuJoCo \ (Sim Engine)
  ],
  "build123d": [
    build123d \ (@CAD)
  ],
  "coacd": [
    @CoACD \ (Convex split)
  ],
  "numpy": [
    Numpy \ (Util)
  ],
  "labyrinth_mesh": [
    Labyrinth Model \ (`maze_build123d`)
  ],
  "sim_spec": [
    Sim Spec \ (`backend_mujoco`)
  ],
  "val_obs_maps": [
    Value / Obs. Maps \ (`marimo_notebooks`)
  ],
  "sim_env": [
    Sim Env \ (`hello_mjlab`)
  ],
  "mjcf_xml": [
    Spec (XML)
  ],
  "stl": [
    Mesh (STL)
  ],
  "npz": [
    Arrays (NPZ)
  ],
)

#let styles = (
  "rsl_rl": shape_library,
  "wandb": shape_library,
  "mjlab": shape_library,
  "mujoco": shape_library,
  "build123d": shape_library,
  "coacd": shape_library,
  "numpy": shape_library,
  "labyrinth_mesh": shape_module,
  "sim_spec": shape_module,
  "val_obs_maps": shape_module,
  "sim_env": shape_module,
  "mjcf_xml": shape_artifact,
  "stl": shape_artifact,
  "npz": shape_artifact,
)

#diagraph.render(
  ```
  digraph {
    node [shape=none,width=0,height=0,margin=0]
    edge [dir=back,color=gray]
    nodesep=0.1
    ranksep=0.3
    rsl_rl
    wandb
    build123d
    coacd
    mujoco
    mjlab
    numpy
    labyrinth_mesh
    stl
    sim_spec
    mjcf_xml
    val_obs_maps
    npz
    sim_env

    {rank=same; rsl_rl; wandb}
    {rank=same; build123d; coacd; mujoco; mjlab; numpy}
    {rank=same; labyrinth_mesh}
    {rank=same; stl}
    {rank=same; sim_spec; val_obs_maps}
    {rank=same; mjcf_xml; npz}
    {rank=same; sim_env}

    rsl_rl -> mjlab
    wandb -> mjlab
    build123d -> labyrinth_mesh
    coacd -> labyrinth_mesh
    labyrinth_mesh -> stl -> sim_spec
    mujoco -> sim_spec
    numpy -> val_obs_maps
    sim_spec -> mjcf_xml -> sim_env
    mjlab -> sim_env
    val_obs_maps -> npz -> sim_env
  }
  ```.text,
  labels: it => {
    let cont = label_map.at(it, default: none)
    if cont == none {
      return none
    }
    let wrapper = styles.at(it, default: it => it)
    return wrapper(cont)
  },
)

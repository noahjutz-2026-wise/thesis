#import "/src/deps.typ": diagraph
#import "/src/common/util.typ": shape_artifact, shape_library, shape_module

#let label_map = (
  "opencv": [
    OpenCV \ (Computer Vision)
  ],
  "pyserial": [
    pyserial \ (MPU Comms)
  ],
  "dynamixel": [
    dynamixel-sdk \ (Motors)
  ],
  "containers": [
    Podman/Docker \ (Containers)
  ],
  "scipy": [
    SciPy \ (Utils)
  ],
  "pyzmq": [
    pyzmq \ (Communication)
  ],
  "gymnasium": [
    Gymnasium \ (RL Envs)
  ],
  "rllib": [
    RLlib \ (PPO Impl.)
  ],
  "wandb": [
    @WandB \ (Metrics)
  ],
  "actuation": [
    Actuation & Sensing \ (`backend_real`)
  ],
  "rl_interface": [
    RL Interface \ (`real_gymnasium`)
  ],
  "training": [
    Training Pipeline \ (`hello_rllib`)
  ],
)

#let styles = (
  "opencv": shape_library,
  "pyserial": shape_library,
  "dynamixel": shape_library,
  "containers": shape_library,
  "scipy": shape_library,
  "pyzmq": shape_library,
  "gymnasium": shape_library,
  "rllib": shape_library,
  "wandb": shape_library,
  "actuation": shape_module,
  "ipc": shape_artifact,
  "rl_interface": shape_module,
  "training": shape_module,
)

#diagraph.render(
  "
  digraph {
      node [shape=none,width=0,height=0,margin=0]
      edge [dir=back,color=gray]
      // concentrate=true
      // splines=ortho
      nodesep=0.1
      ranksep=0.3
      rankdir=LR

      opencv ->
      pyserial ->
      dynamixel ->
      containers ->
      scipy ->
      pyzmq ->
      gymnasium ->
      rllib ->
      wandb [style=invis, minlen=0]
      actuation
      rl_interface
      training

      {rank=same; opencv; wandb; pyserial; dynamixel; containers; pyzmq; scipy; gymnasium; rllib}
      {rank=same; actuation; rl_interface}
      {rank=same; training}

      opencv -> actuation
      pyserial -> actuation
      dynamixel -> actuation
      containers -> actuation
      scipy -> actuation
      pyzmq -> actuation
      pyzmq -> rl_interface
      gymnasium -> rl_interface
      actuation -> rl_interface [dir=both, color=black]
      rl_interface -> training
      rllib -> training
      wandb -> training

  }
",
  labels: it => {
    let cont = label_map.at(it, default: none)
    if cont == none {
      return none
    }
    let wrapper = styles.at(it, default: it => it)
    return wrapper(cont)
  },
  edges: (
    "actuation": (
      "rl_interface": "IPC",
    ),
  ),
)

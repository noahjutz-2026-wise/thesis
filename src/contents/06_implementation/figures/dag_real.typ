#import "/src/deps.typ": cetz
#import "@preview/fletcher:0.6.0"
#import fletcher: edge, node
#import "/src/common/util.typ": shape_library, shape_module

#set text(size: 8pt)
#set rect(inset: 3pt)

#cetz.canvas({
  import cetz.draw: *

  set-style(
    node: (
      inset: 0pt,
      stroke: none,
      fill: none,
    ),
  )

  fletcher.flexigrid(spacing: (0pt, 16pt), {
    node((0, 0), name: "opencv")[#shape_library[OpenCV \ (Computer Vision)]]
    node((1, 0), name: "pyserial")[#shape_library[pyserial \ (MPU Comms)]]
    node((2, 0), name: "dynamixel")[#shape_library[dynamixel-sdk \ (Motors)]]
    node((3, 0), name: "containers")[#shape_library[Podman/Docker \ (Containers)]]
    node((4, 0), name: "scipy")[#shape_library[SciPy \ (Utils)]]
    node((5, 0), name: "pyzmq")[#shape_library[pyzmq \ (Communication)]]
    node((6, 0), name: "gymnasium")[#shape_library[Gymnasium \ (RL Envs)]]

    node((2, 1), name: "actuation")[#shape_module[Actuation & Sensing \ (`backend_real`)]]
    node((5, 1), name: "rl_interface")[#shape_module[RL Interface \ (`real_gymnasium`)]]
    node((6, 1), name: "rllib")[#shape_library[RLlib \ (PPO Impl.)]]
    node((7, 1), name: "wandb")[#shape_library[@WandB \ (Metrics)]]

    node((6, 2), name: "training")[#shape_module[Training Pipeline \ (`hello_rllib`)]]

    edge(<opencv.south>, <actuation>, "<--", stroke: gray)
    edge(<pyserial.south>, <actuation>, "<--", stroke: gray)
    edge(<dynamixel.south>, <actuation>, "<--", stroke: gray)
    edge(<containers.south>, <actuation>, "<--", stroke: gray)
    edge(<scipy.south>, <actuation>, "<--", stroke: gray)
    edge(<pyzmq.south>, <actuation>, "<--", stroke: gray)
    edge(<pyzmq.south>, <rl_interface>, "<--", stroke: gray)
    edge(<gymnasium.south>, <rl_interface>, "<--", stroke: gray)
    edge(<actuation>, <rl_interface>, "<->", [IPC])
    edge(<rl_interface.south>, <training>, "<--", stroke: gray)
    edge(<rllib.south>, <training>, "<--", stroke: gray)
    edge(<wandb.south>, <training>, "<--", stroke: gray)
  })
})

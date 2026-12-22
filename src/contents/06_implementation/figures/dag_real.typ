#import "/src/deps.typ": cetz
#import "@preview/fletcher:0.6.0"
#import fletcher: edge, node
#import "/src/common/util.typ": shape_library, shape_module

#set text(size: 8pt)
#set rect(inset: 3pt)

#let stagger_w = 16pt

#let libraries = (
  opencv: [OpenCV (Computer Vision)],
  pyserial: [pyserial (MPU Comms)],
  dynamixel: [dynamixel-sdk (Motors)],
  containers: [Podman/Docker (Containers)],
  scipy: [SciPy (Utils)],
  pyzmq: [pyzmq (Communication)],
  gymnasium: [Gymnasium (RL Envs)],
  rllib: [RLlib (PPO Impl.)],
  wandb: [@WandB (Metrics)],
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
      fletcher.flexigrid(spacing: (24pt, 16pt), {
        node((0, 0), name: "actuation")[#shape_module[Actuation & Sensing \ (`backend_real`)]]
        node((1, 0), name: "rl_interface")[#shape_module[RL Interface \ (`real_gymnasium`)]]
        node((1.5, 1), name: "training")[#shape_module[Training Pipeline \ (`hello_rllib`)]]

        edge(<actuation>, <rl_interface>, "<->", [IPC])
        edge(<rl_interface.south>, <training>, "<--", stroke: gray)
      })
    })

    group(name: "deps", {
      set-origin("diagram.north")
      translate(x: -1cm) // approx
      for (i, pair) in libraries.pairs().enumerate() {
        let (key, c) = pair
        content(
          (i * stagger_w, libraries_sizes.values().sum() - libraries_sizes.values().slice(0, i).sum(default: 0pt)),
          name: key,
          anchor: "north-west",
          c,
        )
      }
    })

    for lib in ("opencv", "pyserial", "dynamixel", "containers", "scipy", "pyzmq") {
      edge(
        <diagram.actuation.north>,
        ("diagram.actuation.north", "|-", "deps." + lib),
        label("deps." + lib + ".west"),
        "-->",
      )
    }

    for lib in ("pyzmq", "gymnasium") {
      edge(
        <diagram.rl_interface.north>,
        ("diagram.rl_interface.north", "|-", "deps." + lib),
        label("deps." + lib + ".west"),
        "-->",
      )
    }

    for lib in ("rllib", "wandb") {
      edge(
        (rel: (8pt, 0), to: "diagram.training.north"),
        ((rel: (8pt, 0), to: "diagram.training.north"), "|-", "deps." + lib),
        label("deps." + lib + ".west"),
        "-->",
      )
    }
  })
}

#let _add_group(dict, group) = {}


#let _ml = (
  NN: (
    short: "NN",
    long: "Neural Network",
  ),
  VAE: (
    short: "VAE",
    long: "Variational Auto-Encoder",
  ),
  JAX: (
    short: "JAX",
  ),
)

#let _rl = (
  CR: (
    short: "CR",
    long: "CyberRunner",
  ),
  MM: (
    short: "marble-maze",
  ),
  RL: (
    short: "RL",
    long: "Reinforcement Learning",
  ),
  A3C: (
    short: "A3C",
    long: "Asynchronous Advantage Actor-Critic",
  ),
  DRL: (
    short: "DRL",
    long: "Deep Reinforcement Learning",
  ),
  DR: (
    short: "DR",
    long: "Domain Randomization",
  ),
  S2R: (
    short: "S2R",
    long: "Sim-to-Real Transfer",
  ),
  RG: (
    short: "RG",
    long: "reality gap",
  ),
  MDP: (
    short: "MDP",
    long: "Markov Decision Process",
  ),
  POMDP: (
    short: "POMDP",
    long: "Partially Observable Markov Decision Process",
  ),
  GPI: (
    short: "GPI",
    long: "Generalized Policy Improvement",
  ),
  GAE: (
    short: "GAE",
    long: "Generalized Advantage Estimation",
  ),
  TD: (
    short: "TD",
    long: "Temporal Difference",
  ),
  DP: (
    short: "DP",
    long: "Dynamic Programming",
  ),
  PPO: (
    short: "PPO",
    long: "Proximal Policy Optimization",
  ),
  DreamerV3: (
    short: "DreamerV3",
  ),
  CME: (
    short: "CME",
    long: "Circular Maze Environment",
  ),
)

#let _software = (
  MLAgents: (
    short: "ML-Agents",
  ),
  Ray: (
    short: "Ray",
  ),
  WandB: (
    short: "WandB",
    long: "Weights & Biases",
  ),
  MuJoCo: (
    short: "MuJoCo",
    long: "Multi-Joint dynamics with Contact",
  ),
  ODE: (
    short: "ODE",
    long: "Open Dynamics Engine",
  ),
  CoACD: (
    short: "CoACD",
  ),
  OpenCV: (
    short: "OpenCV",
  ),
  ZMQ: (
    short: "ZMQ",
    long: "ZeroMQ",
  ),
  RLlib: (
    short: "RLlib",
  ),
  RSLRL: (
    short: "rsl-rl",
  ),
  Mjlab: (
    short: "mjlab",
  ),
)

#let _general = (
  IPC: (
    short: "IPC",
    long: "Inter-process Communication",
  ),
  CAD: (
    short: "CAD",
    long: "Computer-Aided Design",
  ),
  ROS: (
    short: "ROS",
    long: "Robot Operating System",
  ),
  SVG: (
    short: "SVG",
    long: "Scalable Vector Graphics",
  ),
  CV: (
    short: "CV",
    long: "Computer Vision",
  ),
  PnP: (
    short: "PnP",
    long: "Perspective-n-Point",
  ),
  PubSub: (
    short: "pub/sub",
    long: "publish-subscribe pattern",
  ),
  OCI: (
    short: "OCI",
    long: "Open Container Initiative",
  ),
  GRPC: (
    short: "gRPC",
    long: "gRPC Remote Procedure Call",
  ),
  PID: (
    short: "PID",
    long: "proportional-integral-derivative",
  ),
)

#let glossary = (
  _rl.map(v => v + (group: "Reinforcement Learning")),
  _ml.map(v => v + (group: "Machine Learning")),
  _software.map(v => v + (group: "Tools, Libraries & Frameworks")),
  _general,
).join()

#let _add_group(dict, group) = {}


#let _ml = (
  NN: (
    short: "NN",
    long: "Neural Network",
    description: "Computational model composed of interconnected layers of parameterized nodes trained to approximate functions.",
  ),
  VAE: (
    short: "VAE",
    long: "Variational Auto-Encoder",
    description: "Generative neural network that learns a probabilistic latent representation of input data.",
  ),
  JAX: (
    short: "JAX",
    description: "Python library for high-performance numerical computing and automatic differentiation.",
  ),
)

#let _rl = (
  CR: (
    short: "CR",
    long: "CyberRunner",
    description: "Robotic platform and reinforcement learning task for labyrinth game.",
  ),
  MM: (
    short: "marble-maze",
    description: "Unity simulation and reinforcement learning task for the labyrinth game",
  ),
  RL: (
    short: "RL",
    long: "Reinforcement Learning",
  ),
  A3C: (
    short: "A3C",
    long: "Asynchronous Advantage Actor-Critic",
    description: "Actor-critic reinforcement learning algorithm.",
  ),
  DRL: (
    short: "DRL",
    long: "Deep Reinforcement Learning",
    description: "Reinforcement learning that uses deep neural networks.",
  ),
  DR: (
    short: "DR",
    long: "Domain Randomization",
    description: "Technique that varies simulation parameters during training to improve policy robustness under real-world uncertainty.",
  ),
  S2R: (
    short: "S2R",
    long: "Sim-to-Real Transfer",
    description: "Deployment of a policy trained in simulation onto a physical system.",
  ),
  RG: (
    short: "RG",
    long: "reality gap",
    description: "Discrepancy between simulated dynamics or observations and those of the physical world.",
  ),
  MDP: (
    short: "MDP",
    long: "Markov Decision Process",
    description: "Mathematical framework for sequential decision-making where transitions depend only on the current state and action.",
  ),
  POMDP: (
    short: "POMDP",
    long: "Partially Observable Markov Decision Process",
    description: "Generalization of a Markov Decision Process in which the agent receives partial or noisy observations rather than the full state.",
  ),
  GPI: (
    short: "GPI",
    long: "Generalized Policy Improvement",
    description: "Framework that combines policy evaluation and policy improvement steps to iteratively approach an optimal policy.",
  ),
  GAE: (
    short: "GAE",
    long: "Generalized Advantage Estimation",
    description: "Method for estimating advantage values.",
  ),
  TD: (
    short: "TD",
    long: "Temporal Difference",
    description: "Learning method that updates value estimates from bootstrapped predictions of subsequent states.",
  ),
  DP: (
    short: "DP",
    long: "Dynamic Programming",
    description: "Class of algorithms that compute optimal policies using a known model of environment dynamics.",
  ),
  PPO: (
    short: "PPO",
    long: "Proximal Policy Optimization",
    description: "On-policy actor-critic algorithm that constrains policy updates using a clipped surrogate objective.",
  ),
  DreamerV3: (
    short: "DreamerV3",
    description: "Model-based reinforcement learning algorithm that learns a world model in latent space and optimizes behavior from imagined trajectories.",
  ),
  CME: (
    short: "CME",
    long: "Circular Maze Environment",
    description: "Custom circular labyrinth environment.",
  ),
)

#let _software = (
  MLAgents: (
    short: "ML-Agents",
    description: "Toolkit for training intelligent agents in Unity environments.",
  ),
  Ray: (
    short: "Ray",
    description: "Distributed computing framework for scaling machine learning workloads.",
  ),
  WandB: (
    short: "WandB",
    long: "Weights & Biases",
    description: "Experiment tracking and visualization platform for machine learning.",
  ),
  MuJoCo: (
    short: "MuJoCo",
    long: "Multi-Joint dynamics with Contact",
    description: "Physics engine for simulating articulated rigid-body systems with contact dynamics.",
  ),
  ODE: (
    short: "ODE",
    long: "Open Dynamics Engine",
    description: "Physics engine for simulating rigid-body dynamics.",
  ),
  CoACD: (
    short: "CoACD",
    description: "Approximate convex decomposition algorithm for partitioning non-convex meshes into convex hulls.",
  ),
  OpenCV: (
    short: "OpenCV",
    description: "Computer vision library",
  ),
  ZMQ: (
    short: "ZMQ",
    long: "ZeroMQ",
    description: "Messaging library.",
  ),
  RLlib: (
    short: "RLlib",
    description: "Scalable reinforcement learning library.",
  ),
  RSLRL: (
    short: "rsl-rl",
    description: "Reinforcement learning library optimized for GPU-accelerated physics environments.",
  ),
  Mjlab: (
    short: "mjlab",
    description: "Reinforcement learning framework built around MuJoCo for robotic control tasks.",
  ),
)

#let _general = (
  IPC: (
    short: "IPC",
    long: "Inter-process Communication",
    description: "Mechanisms that allow separate operating system processes to exchange data.",
  ),
  CAD: (
    short: "CAD",
    long: "Computer-Aided Design",
    description: "Software-based creation and modification of geometric models.",
  ),
  ROS: (
    short: "ROS",
    long: "Robot Operating System",
    description: "Middleware framework providing communication, hardware abstraction, and tooling for robotics.",
  ),
  SVG: (
    short: "SVG",
    long: "Scalable Vector Graphics",
    description: "Vector image format.",
  ),
  CV: (
    short: "CV",
    long: "Computer Vision",
    description: "Field concerned with extracting information from digital images or video.",
  ),
  PnP: (
    short: "PnP",
    long: "Perspective-n-Point",
    description: "Problem of estimating a camera pose from 3D-to-2D point correspondences.",
  ),
  PubSub: (
    short: "pub/sub",
    long: "publish-subscribe pattern",
    description: "Topic-based messaging pattern",
  ),
  OCI: (
    short: "OCI",
    long: "Open Container Initiative",
    description: "Open standard defining container image formats.",
  ),
  GRPC: (
    short: "gRPC",
    long: "Google Remote Procedure Call",
    description: "Remote procedure call framework using Protocol Buffers.",
  ),
  PID: (
    short: "PID",
    long: "proportional-integral-derivative",
    description: "Feedback control loop mechanism that computes an actuation signal from proportional, integral, and derivative error terms.",
  ),
)

#let glossary = (
  _rl.map(v => v + (group: "Reinforcement Learning")),
  _ml.map(v => v + (group: "Machine Learning")),
  _software.map(v => v + (group: "Tools, Libraries & Frameworks")),
  _general,
).join()

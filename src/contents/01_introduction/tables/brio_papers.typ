#table(
  columns: 5,
  align: horizon,
  table.header([*Reference*], [*Real platform*], [*@RL Algorithm*], [*Simulator*], [*@S2R*]),
  [@waldemarkUsingReinforcementLearning1995],
  [BRIO #footnote[simplified maze]],
  [Associative @RL:short, stochastic unit, hand critic],
  [Analytic rolling-sphere model, 0.08 s step],
  [Direct transfer],

  [@abdenebaouiConnectionistArchitectureLearning2007], [BRIO], [Q-learning], [@ODE:short], [$crossmark$],

  [@metzenBRIOLabyrinthGameA2009], [BRIO], [SARSA($lambda$) with CMAC approximation], [@ODE:short], [$crossmark$],

  [@Bergatt2009Quantification], [BRIO], [$crossmark$ (evolution)], [@ODE:short], [$crossmark$],

  [@ofjallCombiningVisionMachine2016], [BRIO], [Supervised locally weighted regression], [$crossmark$], [$crossmark$],

  [@jhaLearningTasksComplex],
  [@CME:short],
  [Model-free A3C; per-ring Gaussian process with iLQG],
  [@MuJoCo],
  [@DR:short, fine-tuning],

  [@baarSimtoRealTransferLearning2019],
  [@CME:short],
  [A3C with recurrent network and auxiliary tasks],
  [@MuJoCo],
  [@DR:short, fine-tuning],

  [@otaDataEfficientLearningComplex2021],
  [@CME:short],
  [iLQR/NMPC with @MuJoCo model and Gaussian-process residual],
  [@MuJoCo],
  [System identification and residual learning],

  [@cyberrunner], [BRIO], [DreamerV3], [$crossmark$], [$crossmark$],
  [@cyberrunner2], [BRIO], [DreamerV3 #footnote[with prioritized experience replay]], [$crossmark$], [$crossmark$],
  [@fischertechnik_kugellabyrinth], [Fischertechnik], [$crossmark$], [$crossmark$], [$crossmark$],
)

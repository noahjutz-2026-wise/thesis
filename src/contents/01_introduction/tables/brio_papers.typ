#table(
  columns: 5,
  align: horizon,
  table.header([*Reference*], [*Real platform*], [*@RL Algorithm*], [*Simulator*], [*@S2R*]),
  [@waldemarkUsingReinforcementLearning1995],
  [BRIO #footnote[simplified maze]],
  [Associative @RL:short],
  [Analytic model],
  [Direct transfer],

  [@abdenebaouiConnectionistArchitectureLearning2007], [BRIO], [Q-learning], [@ODE:short], [$crossmark$],

  [@metzenBRIOLabyrinthGameA2009], [BRIO], [SARSA($lambda$)], [@ODE:short], [$crossmark$],

  [@Bergatt2009Quantification], [BRIO], [$crossmark$ (evolution)], [@ODE:short], [$crossmark$],

  [@ofjallCombiningVisionMachine2016], [BRIO], [Locally weighted regression], [$crossmark$], [$crossmark$],

  [@jhaLearningTasksComplex],
  [@CME:short],
  [@A3C:short],
  [@MuJoCo],
  [@DR:short, fine-tuning],

  [@baarSimtoRealTransferLearning2019],
  [@CME:short],
  [@A3C:short],
  [@MuJoCo],
  [@DR:short, fine-tuning],

  [@otaDataEfficientLearningComplex2021],
  [@CME:short],
  [NMPC],
  [@MuJoCo],
  [System identification],

  [@cyberrunner], [BRIO], [DreamerV3], [$crossmark$], [$crossmark$],
  [@cyberrunner2], [BRIO], [DreamerV3 #footnote[with prioritized experience replay]], [$crossmark$], [$crossmark$],
  [@fischertechnik_kugellabyrinth], [Fischertechnik], [$crossmark$], [$crossmark$], [$crossmark$],
)

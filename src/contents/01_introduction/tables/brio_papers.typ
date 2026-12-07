#table(
  columns: 5,
  table.header([*Reference*], [*Real platform*], [*@RL Algorithm*], [*Simulator*], [*@S2R*]),
  [@waldemarkUsingReinforcementLearning1995],
  [BRIO #footnote[simplified maze]],
  [SRV-Net (@RL:short)],
  [Custom],
  [Direct policy transfer],

  [@abdenebaouiConnectionistArchitectureLearning2007], [BRIO], [QCON], [@ODE:short], [],

  [@metzenBRIOLabyrinthGameA2009], [BRIO], [SARSA($lambda$) + CMAC], [@ODE:short], [✗],

  [@Bergatt2009Quantification], [BRIO], [$crossmark$], [@ODE:short], [$crossmark$],

  [@ofjallCombiningVisionMachine2016], [BRIO], [LWPR], [No], [#sym.crossmark],
  [@jhaLearningTasksComplex], [@CME:short], [MF + MB @RL:short], [Custom], [✗],
  [@baarSimtoRealTransferLearning2019], [@CME:short], [@RL:short], [Custom], [@DR:short],
  [@otaDataEfficientLearningComplex2021], [@CME:short], [NMPC], [Physics + GP], [Sys-ID, GP Res.],
  [@cyberrunner], [BRIO], [DreamerV3], [$crossmark$], [$crossmark$],
  [@cyberrunner2], [BRIO], [DreamerV3 #footnote[with prioritized experience replay]], [$crossmark$], [$crossmark$],
  [@fischertechnik_kugellabyrinth], [Fischertechnik], [$crossmark$], [$crossmark$], [$crossmark$],
)

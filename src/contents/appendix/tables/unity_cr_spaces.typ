#[
  #show math.equation: it => align(left, it)
  #table(
    columns: 2,
    align: (left, left),
    stroke: none,
    table.vline(x: 1),

    [], [*CyberRunner*],
    [*Observation*],
    $
      mat(
        delim: "{",
        #[`image`:] & {0,...,255}^(64 times 64 times 1);
        #[`states`:] & (x_b, y_b, alpha, beta)^top;
        #[`goal`:] & (x_(g,1), y_(g,1), ..., x_(g,5), y_(g,5))^top;
        #[`progress`:] & l in RR;
      )
    $,
    [*Action*], $[-1, 1]^2 quad "target speed"$,
    [*Reward*],
    $
      r_t & = Delta_l \
      r_T & = 0
    $,
    [*Termination*], $"timeout" ("over" n )quad or quad "goal" quad or quad "hole" quad or quad "cheated"$,
    table.hline(),

    [], [*Marble Maze*],
    [*Observation*],
    $
      (x_b, y_b, alpha, beta, upright(p)_("h,1"), dots, upright(p)_("h,5"),
        upright(v)_x^"nav", 0, upright(v)_z^"nav", l, d_1^"ray", dots, d_8^"ray")^top^10
    $,
    [*Action*], $[-1, 1]^2 quad "target rotation"$,
    [*Reward*],
    $
      r_t & = -0.005 + 0.5 Delta_l + bold(m)_"bonus" dot bb(1)_(m_t>m_(t-1)) \
      r_T & = cases(
              +5 & "if goal",
              -0.2 & "if hole",
              0 & "if stall",
              -0.005 & "if truncated"
            )
    $,
    [*Termination*], $n >= 50000 quad or quad "stall" quad or quad "goal" quad or quad "hole"$,
    table.hline(),

    [], [*Our environment*],
    [*Observation*],
    $
      (bold(upright(v))^"board", bold(omega)^"board", bold(upright(g))^"proj", q^"rel",
        dot(q)^"rel", bold(upright(v))^"ball", bold(omega)^"ball", bold(upright(p))^"ball",
        a_(t-1), bold(d)_0, bold(d)_1, bold(d)_3, bold(d)_20)^top in RR^32
    $,
    [*Action*], $bold(tau) in RR^2 quad "joint effort"$,
    [*Reward*],
    $
      r_t & = Delta_l - 0.001 \
      r_T & = cases(
              20 & "if goal",
              -0.5 & "if hole",
              0 & "otherwise"
            )
    $,
    [*Termination*], $t >= 10 "s" quad or quad "fallen" quad or quad "goal" quad or quad "jump"$,
    table.vline(x: 1),
  )
]

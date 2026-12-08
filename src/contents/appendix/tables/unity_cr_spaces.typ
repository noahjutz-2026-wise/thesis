#block(breakable: false)[#table(
  columns: (auto, 1fr),
  align: (left, left + horizon),
  stroke: none,
  table.cell(colspan: 2)[*CyberRunner*],
  [Obs], $
    mat(
      delim: "{",
      #[`image`:] & {0,...,255}^(64 times 64 times 1);
      #[`states`:] & vec(x_b, y_b, alpha, beta);
      #[`goal`:] & vec(x_(g,1), y_(g,1), ..., x_(g,5), y_(g,5));
      #[`progress`:] & l in RR;
    )
  $,
  [Act], [$[-1, 1]^2$ (target speed)],
  [Rew], $
    r_t & = Delta_l \
    r_T & = 0
  $,
  [Term], [episode limit, goal, hole, lifted ball],
)]

#v(10pt)

#block(breakable: false)[#table(
  columns: (auto, 1fr),
  align: (left, left + horizon),
  stroke: none,
  table.cell(colspan: 2)[*Marble Maze*],
  [Obs], $
    (x_b, y_b, alpha, beta, upright(p)_("h,1"), dots, upright(p)_("h,5"),
      upright(v)_x^"nav", 0, upright(v)_z^"nav", l, d_1^"ray", dots, d_8^"ray")^top^10
  $,
  [Act], [$[-1, 1]^2$ (target rotation)],
  [Rew], $
    r_t & = -0.005 + 0.5 Delta_l + bold(m)_"bonus" dot bb(1)_(m_t>m_(t-1)) \
    r_T & = cases(
            +5 & "if goal",
            -0.2 & "if hole",
            0 & "if stall",
            -0.005 & "if truncated"
          )
  $,
  [Term], [episode limit, stall limit, goal, hole],
)]

#v(10pt)

#block(breakable: false)[#table(
  columns: (auto, 1fr),
  align: (left, left + horizon),
  stroke: none,
  table.cell(colspan: 2)[*Our environment*],
  [Obs], $
    (bold(upright(v))^"board", bold(omega)^"board", bold(upright(g))^"proj", q^"rel",
      dot(q)^"rel", bold(upright(v))^"ball", bold(omega)^"ball", a_(t-1))^top in RR^21
  $,
  [Act], [$bold(tau) in RR^2$ (joint effort)],
  [Rew], $
    r_t & = Delta_l - 0.001 \
    r_T & = cases(
            20 & "if goal",
            -0.5 & "if hole",
            0 & "otherwise"
          )
  $,
  [Term], [$t >= 10 "s"$, falling ball, goal, progress jump],
  [], [],
)]

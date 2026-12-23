#import "/src/deps.typ": lilaq as lq

#let data = json("/vendor/data/mjlab_training.json")
#let data600 = json("/vendor/data/mjlab_training_600k.json")

#let share = data.progress_pct.median.map(x => x / 100)
#let share_lo = data.progress_pct.median.zip(data.progress_pct.se).map(((m, e)) => (m - e) / 100)
#let share_hi = data.progress_pct.median.zip(data.progress_pct.se).map(((m, e)) => (m + e) / 100)
#let ret = data.return.median
#let ret_lo = data.return.median.zip(data.return.se).map(((m, e)) => m - e)
#let ret_hi = data.return.median.zip(data.return.se).map(((m, e)) => m + e)
#let share600 = data600.progress_pct.map(x => x / 100)

#let causes = (
  ("term_fallen", [fallen]),
  ("term_time_out", [time-out]),
  ("term_jump", [jump]),
  ("term_goal", [goal]),
)

#let ticks600 = (0, 200000, 400000, 600000)

#show: lq.layout

#show: lq.set-diagram(
  width: 100%,
  height: 4.4cm,
  xaxis: (label: [Training iteration], exponent: none, ticks: (0, 10000, 20000)),
  yaxis: (label: none, lim: (0, 1)),
)

#show grid.cell.where(y: 0): it => {
  show: lq.set-diagram(
    xaxis: (label: none),
    legend: (position: bottom + center, dx: 0pt, dy: -100% - 2em, fill: none, stroke: none),
  )
  it
}

#show grid.cell.where(y: 1): it => {
  show: lq.set-diagram(
    title: none,
    legend: none,
  )
  it
}

#show grid.cell.where(x: 0): it => {
  show: lq.set-diagram(yaxis: (label: [share]))
  it
}

#show grid.cell.where(x: 1): it => {
  show: lq.set-diagram(yaxis: (format-ticks: none))
  it
}

#show grid.cell.where(x: 2): it => {
  show: lq.set-diagram(yaxis: (label: [return], lim: (0, 1.5), position: right))
  it
}

#show figure: set block(breakable: false)

#grid(
  columns: (1fr, 1fr, 1fr),
  column-gutter: 12pt,
  row-gutter: 8pt,
  lq.diagram(
    title: [Termination cause],
    ..causes.map(c => lq.plot(
      data.iteration,
      data.at(c.at(0)).median,
      mark: none,
      label: c.at(1),
    )),
  ),
  lq.diagram(
    title: [Path covered],
    lq.fill-between(data.iteration, share_lo, y2: share_hi, fill: black.transparentize(85%), stroke: none),
    lq.plot(data.iteration, share, mark: none),
  ),
  lq.diagram(
    title: [Return],
    lq.fill-between(data.iteration, ret_lo, y2: ret_hi, fill: black.transparentize(85%), stroke: none),
    lq.plot(data.iteration, ret, mark: none),
  ),
  lq.diagram(
    xaxis: (ticks: ticks600),
    ..causes.map(c => lq.plot(
      data600.iteration,
      data600.at(c.at(0)),
      mark: none,
    )),
  ),
  lq.diagram(
    xaxis: (ticks: ticks600),
    lq.plot(data600.iteration, share600, mark: none),
  ),
  lq.diagram(
    xaxis: (ticks: ticks600),
    lq.plot(data600.iteration, data600.return, mark: none),
  ),
)

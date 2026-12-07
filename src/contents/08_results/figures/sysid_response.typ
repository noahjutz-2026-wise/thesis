#import "/src/deps.typ": lilaq as lq, suiji

// TODO: placeholder. Replace with the response of the identified model and the
// residual against the recording of the rig once the identification is redone.
#let rng = suiji.gen-rng-f(7)
#let t = lq.linspace(0, 2, num: 200)

#let measured = {
  let (rn, r) = suiji.random-f(rng)
  rng = rn
  t.map(x => 12 * (1 - calc.exp(-x / 0.25)) + (r - 0.5))
}

#let simulated = {
  let (rn, r) = suiji.random-f(rng)
  rng = rn
  t.map(x => 11 * (1 - calc.exp(-x / 0.35)) + (r - 0.5))
}

#show: lq.set-diagram(
  width: 100%,
  height: 5cm,
  xaxis: (label: [time in s], exponent: none),
  yaxis: (label: [board angle in °]),
  legend: (position: bottom + right, fill: none, stroke: none),
)

#figure(
  caption: [
    Response of the board to a step command, recorded on the rig and reproduced by the identified model. #footnote[TODO: replace the placeholder curves with the recordings and the response of the fitted model.]
  ],
)[
  #lq.diagram(
    lq.plot(t, measured, mark: none, label: [measured]),
    lq.plot(t, simulated, mark: none, label: [simulated]),
  )
] <fig:sysid_response>

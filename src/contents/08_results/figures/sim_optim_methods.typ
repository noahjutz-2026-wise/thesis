#import "/src/deps.typ": lilaq as lq

// Configurations of the first campaign. The keys match the source data, the
// values are the labels of the axis, and the prefix of each key gives the
// group that the configuration belongs to.
#let runs = (
  "baseline": "baseline",
  "obs-holes-1": "1 nearest hole",
  "obs-holes-2": "2 nearest holes",
  "obs-holes-3": "3 nearest holes",
  "obs-holes-10": "10 nearest holes",
  "obs-walls-ray5": "5 wall rays",
  "obs-walls-ray15": "15 wall rays",
  // "obs-walls-pts20": "20 wall points",
  "obs-tvec-t0-False": "direction 0.01 m",
  "obs-tvec-t0-True": "direction 0.01 m, normalised",
  "obs-tvec-t002-False": "direction 0.02 m",
  "obs-tvec-t002-True": "direction 0.02 m, normalised",
  // "obs-tvec-tdefault-False": "directions, default set",
  // "obs-tvec-tdefault-True": "directions, default set, normalised",
  "obs-tvec-tfar-False": "direction 0.08 m",
  "obs-tvec-tfar-True": "direction 0.08 m, normalised",
  "obs-tvec-tmid-False": "direction 0.04 m",
  "obs-tvec-tmid-True": "direction 0.04 m, normalised",
  // "obs-img-ball-rgb": "ball image, colour",
  // "obs-img-ball-gray": "ball image, grey",
  // "obs-img-top-rgb": "board image, colour",
  // "obs-img-top-gray": "board image, grey",
  // "obs-img-ball-gray-vec": "ball image with vectors",
  // "obs-img-top-gray-vec": "board image with vectors",
  "rew-const-0.0": "constant penalty 0",
  "rew-const-0.0001": "constant penalty 0.0001",
  "rew-const-1e-05": "constant penalty 0.00001",
  "rew-holes-1e-05": "hole term 0.00001",
  "rew-holes-0.001": "hole term 0.001",
  "rew-holes-0.1": "hole term 0.1",
  "rew-negdelta-0.0": "backward term 0",
  "rew-negdelta-0.1": "backward term 0.1",
  "rew-clamp-0.1": "clamped progress 0.1",
  "combo-tvec002-holes10": "direction 0.02 m, 10 holes",
  "combo-tvec002-wallsray5": "direction 0.02 m, 5 wall rays",
  "combo-tvecdef-negdelta01": "default directions, backward term 0.1",
  "mujoco-imu": "inertial sensor",
)

#let data = json("/vendor/data/wandb_returns.json")

#let group(key) = if key.starts-with("obs") or key == "mujoco-imu" {
  "observation term"
} else if key.starts-with("rew") {
  "reward term"
} else if key.starts-with("combo") {
  "combination"
} else {
  "baseline"
}

#let order = ("baseline", "observation term", "reward term", "combination")

#let members(g) = runs.keys().filter(key => group(key) == g)
#let row = 0.45cm

// common x limits, taken from the data of all panels
#let values = runs.keys().map(key => data.at(key)).flatten()
#let lo = calc.min(..values)
#let hi = calc.max(..values)

#let panel(g) = {
  let keys = members(g)
  lq.diagram(
    width: 100%,
    height: keys.len() * row,
    title: g,
    yaxis: (
      ticks: range(keys.len()).map(i => (i, runs.at(keys.at(i)))),
      subticks: none,
    ),
    xaxis: if g == order.last() {
      (label: [max episode return])
    } else {
      (label: none, format-ticks: none)
    },
    lq.hviolin(y: range(keys.len()), ..keys.map(key => data.at(key))),
  )
}

#show: lq.set-diagram(xaxis: (lim: (lo, hi)))
#show: lq.layout

#grid(
  columns: 1,
  row-gutter: 12pt,
  ..order.map(panel),
)

#import "/src/common/util.typ": X, Y
#import "/src/deps.typ": lilaq as lq

#let layout_path = "/vendor/data/cyberrunner_hard_layout.json"

#let waypoints = json(path(layout_path)).at("waypoints")

// layout coordinates are in meters, the board is X by Y millimeters
#let points = waypoints.map(w => (w.at(0) * 1000, w.at(1) * 1000))

#figure(
  caption: [
    Hand-authored waypoint polyline of the @gl:CR hard layout.
    The path winds through the board between walls and holes.
  ],
)[
  #lq.diagram(
    width: X * 0.12mm,
    height: Y * 0.12mm,
    xaxis: (ticks: none, label: none),
    yaxis: (ticks: none, label: none),
    lq.path(..points, stroke: 0.5pt),
  )
] <fig:waypoints>

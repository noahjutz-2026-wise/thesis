= Appendix

== Comparison of task definitions <sec:task_comparison>

#figure(caption: [Observation, action, reward and termination of the three task definitions. The values of the marble maze and of the environment of this thesis are given as they are implemented, the values of CyberRunner as its publication describes them.])[
  #include "tables/unity_cr_spaces.typ"
] <tbl:unity_cr_spaces>

== Servo-based actuation

The rig of this thesis is driven by two motors through a rope transmission. An alternative construction replaces the transmission with two position servos that act on the frame of the maze, and it was modelled to the point of a working actuation before it was set aside, so no experiment in this thesis used it.

#figure(
  caption: [Components of the servo-based assembly, rendered from the models. The elevator is not shown.],
)[
  #include "figures/servo_parts.typ"
] <fig:servo_assembly>

The main assembly consists of the mounts of the two servos, one pushrod per servo that links it to the frame of the maze, the maze itself, and a catcher below the board that collects the falling ball. The elevator that was to return the ball to the start is left out of the model and of the figure above, because it is unfinished.


The model of the maze carries the basic dimensions of the playing area and of the frame, not the layout of the labyrinth, so the walls and holes of the fixed layout are not part of it. The models are open source and available.#footnote[https://codeberg.org/CyberRunner/cr-3d-models] They were not used for the work reported here.

The assembly was designed in FreeCAD as a parametric model, where the dimensions of the maze drive the positions of the mounts and of the catcher, so that a change of the playing area propagates through the parts. Manufacturing was split between the two processes the parts suit: the mounts, the pushrods and the maze are printed, the plate of the catcher is laser cut, and the parts are joined with M2 screws.

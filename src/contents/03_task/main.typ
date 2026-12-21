= Task

The robotic labyrinth game rig which was use in this thesis is the @CR rig. It is an episodic, indefinite-horizon, single-agent and ideally stationary @RL task. It is partially observable in reality due to the sensing limitations of a single top-down camera. We initially modeled the simulation with these observability constraints in place, however they were later relaxed in order to examine the advantage that full observability provides on the performance of a policy, if any.

== Structure <sec:task_structure>

The task fits neatly into the definition of an episodic task due to the mandatory reset after a marble falls into a hole or reaches the goal, but these two are not the only sufficient termination conditions, as it is also possible for an episode to end if the ball skips a section of the path. Lastly, if none of these conditions apply within a fixed number of time steps, which amounts to ten seconds, the episode will be truncated early. The reset returns the board to level and the ball to the start of the path, so that every episode begins from the same state, and the goal is the last waypoint of the path.

While the labyrinth game is ideally stationary, we have found that when subjected to constant wear and tear due to high-speed motors performing movements that the rig was not laid out for during training, the wires start to fray, which may cause a shift in dynamics. This was not modeled in the simulation.

== Reward Function <sec:reward>

The path is fixed and known, so the reward has to express one thing above all: whether the ball advanced along it. Three properties follow for the value assigned to a ball position. It must be defined everywhere on the board, it must order positions according to their location along the path, and it must vary gradually, so that a policy is credited for incremental motion rather than only for reaching the goal. We therefore derive the dense reward from a scalar progress value that is precomputed for every board position and changes by the amount the ball has moved along the path.

@fig:waypoints shows the hand-authored polyline that dictates the direction of our policy, which we have reused from @cyberrunner. It does not show an optimal path with respect to some parameter, much rather one possible path from start to finish. A naive reward construction interpolates this polyline at $N = 500$ equidistant arc-length positions $bold(upright(w))_i in RR^2$. Each ball position $bold(upright(b))_t in RR^2$ is assigned the index of its closest waypoint,

$
  l_t = limits(arg min)_i norm(bold(upright(w))_i - bold(upright(b))_t)_2
$

and the reward is the change of this index between consecutive steps,

$
  r_t = l_t - l_(t-1).
$ <eq:progress_diff>

#figure(
  caption: [
    Hand-authored waypoint polyline of a legal ball path from start to finish. The path winds through the board between walls and holes.
  ],
)[
  #include "figures/waypoints.typ"
] <fig:waypoints>

The left panel of @fig:value_map shows the value that results from this naive approach for every position on the board.

This construction potentially fails because it carries no notion of visibility. Where two sections of the path run parallel on opposite sides of a wall, positions near the wall can be closer to waypoints of the adjacent section than to those of their own, and the map assigns them the progress of a part of the path that the ball cannot reach without traversing the maze. This can cause unwarranted reward spikes when the ball crosses the median axis at which the euclidian distance between both waypoints is equal. To avoid this, we only take into account waypoints within the _visibility polygon_ of the ball position $bold(upright(b))$ with respect to walls and holes: That is the shape for which every point that is within it has an unoccluded straight line toward $bold(upright(b))$. This way, a waypoint is admissible the ball has a direct path to it that neither crosses a wall nor the boundary of a hole.

Whether a candidate is occluded reduces to a segment-segment intersection test. Let $bold(upright(v))$ be the vector from the ball to the waypoint candidate and $bold(upright(w))$ the direction of a boundary edge, with $circle(bold(upright(v)))$ and $circle(bold(upright(w)))$ their respective base points. The two segments intersect if there are $s, t in [0, 1]$ such that

$
  s bold(upright(v)) - t bold(upright(w)) = circle(bold(upright(w))) - circle(bold(upright(v))).
$ <eq:occlusion>

Collecting the unknowns into a vector yields

$
  mat(bold(upright(v)), -bold(upright(w))) vec(s, t) = bold(upright(q)),
$

with $bold(upright(q)) = circle(bold(upright(w))) - circle(bold(upright(v)))$. Solving the system by Cramer's rule gives the parameters

#grid(
  columns: (1fr,) * 2,
  $
    s & = det(
          mat(
            bold(upright(q)),
            bold(upright(-w))
          )
        ) / det(
          mat(
            bold(upright(v)),
            bold(upright(-w))
          )
        ) \
      & =
        (bold(upright(q)) times bold(upright(w))) /
        (bold(upright(v)) times bold(upright(w)))
  $,
  $
    t & = det(mat(bold(upright(v)), bold(upright(q)))) / det(mat(bold(upright(v)), bold(upright(-w)))) \
      & =
        (bold(upright(q)) times bold(upright(v))) /
        (bold(upright(v)) times bold(upright(w)))
  $,
)

where $times$ denotes the scalar cross product. A waypoint is occluded if any wall segment or hole edge yields $s, t in [0, 1]$ for @eq:occlusion; otherwise it is visible and eligible as the nearest waypoint. Each hole is represented by a polygonal approximation, so its edges enter the same test as the walls.

Evaluating the test for all $500$ waypoints and all boundary edges at every cell of a $1 "mm"$ grid over the board yields the right panel of @fig:value_map. The value follows the corridor, adjacent cells along the reachable path carry adjacent indices, and the large jumps across walls are removed. Cells without a visible waypoint are marked invalid. In the environment, lookup is a single table access, and invalid cells contribute no reward while the previous progress estimate is retained.

The reward of our simulated environment contains the change of this visibility-constrained value with unit weight. It adds adds three more auxiliary terms to this reward: a terminal bonus of $+20$ when the goal waypoint is reached, a terminal penalty of $-0.5$ when the ball falls into a hole, and a per-step penalty of $-0.001$ for being alive. The negative alive weight breaks ties between policies that reach the goal at different speeds and removes any incentive to idle, while the hole penalty discourages solutions that expose the ball to holes. No control-effort or velocity penalties are applied, so the reward is solely based on maximizing progress and speed without falling.

Complementing the reward, a jump of more than $30$ waypoint indices within one control step terminates the episode, which catches a ball that skips a section of the path as well as inconsistent state estimates.

#include "figures/value_maps.typ"

== Observation Space

The actor and critic of our @Mjlab simulation observe the same quantities: the linear and the angular velocity of the board, the gravity vector projected into the board frame, the position and the velocity of each of the two hinges, the linear and the angular velocity of the ball and its position in the board frame, the action of the previous step, and the direction toward the path ahead at four look-aheads. The critic observes the same terms as the actor.

The progress map assigns each position on the board a single index along the path. The direction maps are a second family of fields over the same grid: for every position, a unit vector toward the waypoint that lies a fixed number of indices further along the path. The four maps that enter the observation look ahead by zero, one, three and twenty waypoints. @fig:dirmaps shows such fields with different look-ahead values $n$.

#figure(
  caption: [
    Direction of the path ahead for every position on the board. The left panel
    shows the unit vector toward the closest waypoint, the other two the vectors
    toward the waypoints one and two indices further along the path. The
    components along the board axes are drawn as colour, x in red and y in green.
  ],
)[
  #include "figures/dirmaps.typ"
] <fig:dirmaps>

== Action Space

The action is the torque of each of the two hinges, in newton meters. This is not the same as the real rig, in which the stepper motors are controlled using a current value in milliamps. They are roughly proportional, so a ratio exists for which the outputs of a simulation trained policy can be applied on the real system.

An action is applied once per control step, which collects five simulation steps of two milliseconds each and therefore spans ten milliseconds.

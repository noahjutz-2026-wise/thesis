= Task

The @CR variant of the labyrinth game, which we will be implementing, is an episodic, indefinite-horizon, single-agent and stationary @RL task. It is fully observable in the simulation, whose observations carry the full state of the model, and partially observable on the rig, whose backend publishes the tilt of the board and no position of the ball.

== Structure <sec:task_structure>

The task fits neatly into the definition of an episodic task due to the mandatory reset after a marble falls into a hole or reaches the goal, but these two are not the only sufficient termination conditions, as it is also possible for an episode to end if the ball skips a section of the path. Lastly, if none of these conditions apply within a fixed number of time steps, which amounts to ten seconds at a control step of ten milliseconds, the episode will be truncated early. The reset returns the board to level and the ball to the start of the path, so that every episode begins from the same state, and the goal is the last waypoint of the path.

While the labyrinth game is ideally stationary, we have found that when subjected to constant wear and tear due to high-speed motors performing movements that the rig was not laid out for during training, the wires start to fray, which may cause a shift in dynamics.

While @RL has been deployed in previous works to solve the generalized task of navigating a marble through a maze with holes @marble_maze, @CR and subsequently our work will focus on the single layout that is used on the BRIO Labyrinth Game. The policy will memorize the path and won't be applicable to other layouts. We therefore can't refer to the problem as a navigation task, as there is a predefined path to follow, and finding it is not part of the task.

== Reward Function <sec:reward>

The path is fixed and known, so the reward has to express one thing above all: whether the ball advanced along it. Three properties follow for the value assigned to a ball position. It must be defined everywhere on the board, it must order positions according to their location along the path, and it must vary gradually, so that a policy is credited for incremental motion rather than only for reaching the goal. We therefore derive the dense reward from a scalar progress value that is precomputed for every board position and changes by the amount the ball has moved along the path.

The path is defined in the layout file as a hand-authored polyline; @fig:waypoints shows it for the @CR hard layout. The straightforward construction interpolates this polyline at $N = 500$ equidistant arc-length positions $bold(upright(w))_i in RR^2$. Each ball position $bold(upright(b))_t in RR^2$ is assigned the index of its closest waypoint,

$
  l_t = limits(arg min)_i norm(bold(upright(w))_i - bold(upright(b))_t)_2,
$

and the reward is the change of this index between consecutive steps,

$
  r_t = l_t - l_(t-1).
$ <eq:progress_diff>

#include "figures/waypoints.typ"

The left panel of @fig:value_map shows the value that results for every position on the board.

This construction fails because Euclidean proximity carries no notion of reachability. Where two sections of the path run parallel on opposite sides of a wall, positions near the wall can be closer to waypoints of the adjacent section than to those of their own, and the map assigns them the progress of a part of the path that the ball cannot reach without traversing the maze. Crossing the medial axis between the two sections then changes the value by many indices in a single step, and the map in @fig:value_map contains regions whose value follows a different corridor than the one the ball occupies. Two consequences make the naive map unsuitable for learning. First, the reward contains discontinuities that are not attributable to motion, so the same physical displacement receives different credit depending on where it occurs relative to a medial axis. Second, approaching a wall can increase the value, which rewards the policy for moving toward an occluded section instead of following the corridor. At a finer scale, the piecewise-constant assignment adds quantization: motion below the waypoint spacing produces no change in $l_t$ and therefore no reward.

To remove assignments across occluders, we restrict the candidate waypoints to those visible from the ball. A waypoint is admissible if the straight segment from the ball to the waypoint intersects neither a wall segment nor the boundary of a hole. The admissible waypoints are exactly those on the part of the path inside the visibility polygon of the ball with respect to walls and holes.

Whether a candidate is occluded reduces to a segment-segment intersection test. Let $bold(upright(v))$ be the vector from the ball to the candidate and $bold(upright(w))$ the direction of a boundary edge, with $circle(bold(upright(v)))$ and $circle(bold(upright(w)))$ their respective base points. The two segments intersect if there are $s, t in [0, 1]$ such that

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

Evaluating the test for all $500$ waypoints and all boundary edges at every cell of a $1 "mm"$ grid over the board yields the right panel of @fig:value_map. The value follows the corridor, adjacent cells along the reachable path carry adjacent indices, and the large jumps across walls are removed. What remains are the quantization of the waypoint spacing and small discontinuities where the visible part of the path changes, such as at a corner. Cells without a visible waypoint are marked invalid. In the environment, lookup is a single table access, and invalid cells contribute no reward while the previous progress estimate is retained, so a missing value cannot produce a jump.

The reward of the environment is the change of this visibility-constrained value, @eq:progress_diff, with unit weight. The implementation of the environment, built on @mjlab, adds three auxiliary terms to this reward: a terminal bonus of $+20$ when the goal waypoint is reached, a terminal penalty of $-0.5$ when the ball falls into a hole, and a per-step penalty of $-0.001$ for being alive. The negative alive weight breaks ties between policies that reach the goal at different speeds and removes any incentive to idle, while the hole penalty discourages solutions that expose the ball to holes. No control-effort or velocity penalties are applied, so the shaping remains in the progress term. Complementing the reward, a jump of more than $30$ waypoint indices within one control step terminates the episode, which catches a ball that skips a section of the path as well as inconsistent state estimates.

#include "figures/value_maps.typ"

== Observation and Action Space

The actor observes thirteen quantities, thirty-two values in total: the linear and the angular velocity of the board, the gravity vector projected into the board frame, the position and the velocity of each of the two hinges, the linear and the angular velocity of the ball and its position in the board frame, the action of the previous step, and the direction toward the path ahead at four look-aheads, of zero, one, three and twenty waypoints. The critic observes the same terms as the actor, so no quantity enters the value estimate that the policy does not have.

#include "figures/dirmaps.typ"

The action is the torque of each of the two hinges, in newton metres. It is applied once per control step, which collects five simulation steps of two milliseconds and therefore spans ten milliseconds.

The progress map assigns each position on the board a single index along the path. The direction maps are a second family of fields over the same grid: for every position, a unit vector toward the waypoint that lies a fixed number of indices further along the path. The four maps that enter the observation look ahead by zero, one, three and twenty waypoints. @fig:dirmaps shows such fields side by side, on a grid of 290 by 245 cells at a spacing of one millimetre.

# Studies

Research scripts by Steve Harnett (2023), moved here from BoundedAStar on 2026-12-26. Each plans a route past moving obstacles with this repo's functions. They are not function tests.

| Study | Name in BoundedAStar | What it does | Result (R2025b, 2026-12-26) |
|---|---|---|---|
| `script_study_Timespace_threePolytopes` | `script_study_3d_polytope` | a route past three moving triangles, to a moving finish | reaches the finish at time 21, distance 8.093 |
| `script_study_Timespace_obstacleField` | `script_study_3d_polytope_multiple` | the fastest route through 20 obstacles with random velocities | reaches the finish at time 10, distance 0.977 |
| `script_study_Timespace_goalSortingHeuristic` | `script_study_3d_polytope_multiple_goal_sorting_heuristic` | can the nearest of five finishes be picked by straight distance? | almost: finish 5 is nearest in a straight line, but finish 4 by route (1.0051 against 1.0100) |
| `script_study_Timespace_threadpulling` | `script_study_3d_polytope_multiple_threadpulling` | shortens a route by planning again from points along it | no gain on this map: 1.0323 before and after |

Run `script_demo_Timespace` first, which sets the path. The first study takes a few seconds; the others take 20 to 35 seconds and several GB of memory, nearly all for the visibility graph.

## What the studies need

One thing that this repo and MATLAB lack: the **3D visibility graph**, `fcn_Visibility_3dGraphGlobal`, which says which points can be reached from which without going through an obstacle or too fast. It is in BoundedAStar and is moving to the [VGraph](https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_VGraph) library. Until VGraph has a release with it: run BoundedAStar's demo first, then this repo's. A study without it stops at once and says so.

It is not in `dependencies.json`, because the functions, tests and demos of this repo do not need it.

What the studies used in BoundedAStar and do not need:

| Library | What it did there | Now |
|---|---|---|
| BoundedAStar, AStar | cost of each leg, and the search for the cheapest route | MATLAB's own `digraph` and `shortestpath` |
| PlannerTools | which points can be reached; no study used the answer | left out |
| MapGen | one number in a plot's title | left out |

Checked on 2026-12-26: on the maps of all four studies (eight routes in all), MATLAB's search gave the same cost as the AStar library, to rounding, and the same route.

A route through the field of 20 obstacles, in timespace and from above (from the first version, with other random velocities):

![A route (blue) between 20 leaning columns, the moving obstacles in x, y and time](../Images/script_study_Timespace_obstacleField_timespace.png)

![The same, seen from above, as an animation](../Images/script_study_Timespace_obstacleField_animation.gif)

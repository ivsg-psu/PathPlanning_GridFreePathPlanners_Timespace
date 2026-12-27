# README_DATA.md
Last update:  2026-12-26 by S. Brennan (drafted with Claude)

IVSG template: README_DATA v1.0 (2026-11-29)

## Description

| File | What it holds | Used by |
|---|---|---|
| `baseline_BoundedAStar_2026_12_26.mat` (29 KB) | what the timespace functions gave in BoundedAStar, before they moved here and before any fault was fixed | test case 20001 of the test scripts of `makePolyhedraFromPolygons`, `makeFacetsFromVerts`, `makeSurfelsFromFacets`, `interpolatePolytopesInTime` and `interpolateRouteInTime` |
| `shrunk_polytopes.mat` (5 KB) | a map of 20 flat obstacles, `shrunk_polytopes`, made with MapGen (Steve Harnett, 2023) | the studies obstacleField and goalSortingHeuristic |
| `threadpulling_polytopes.mat` (16 KB) | the same 20 obstacles in motion, `time_space_polytopes`, with their faces | the study threadpulling |

The last two are unchanged copies from BoundedAStar's `Test_Fixtures/`. The map was made with these lines (from the studies' comments; not run again):

```matlab
tiled_polytopes = fcn_MapGen_haltonVoronoiTiling([1,20],[1 1]);
shrunk_polytopes = fcn_MapGen_polytopesShrinkToRadius(tiled_polytopes, 0.05, 0.002, 0.0001);
```

The baseline file is a record: do not change it. Where a function gives something else on purpose now, its test says so and names the bug (B001, B005).

## How the baseline file was made

On 2026-12-26, with MATLAB R2025b, by the untouched copies of the functions (this repo's commit `ed45346`; BoundedAStar's branch `claude/2026-12-26-after-release`, commit `dd374e3`).

* `map`: 10 obstacles with the fields `xv` and `yv`, from the MapGen library (release `MapGenClass_v2026_12_26`):

  ```matlab
  polytopes = fcn_MapGen_generatePolysFromSeedGeneratorNames('haltonset', [1 25],[], ([100 100]), (-1));
  trimmed   = fcn_MapGen_polytopesDeleteByAABB(polytopes, [0.1 0.1 99.9 99.9], (-1));
  shrunk    = fcn_MapGen_polytopesShrinkEvenly(trimmed, 2.5, (-1));
  ```

* `results`: a structure, one field per call:

  | Fields | Function | Inputs |
  |---|---|---|
  | `polyMoved` | makePolyhedra | `map`, 0.15, 20, after `rng(0)` |
  | `polyMovedFast` | makePolyhedra | `map(1:4)`, 7, 3, after `rng(3)` |
  | `polyStill` | makePolyhedra | `map`, 0, 20, after `rng(5)` |
  | `facetsMap`, `facetsWall`, `facetsTriangle` | makeFacets | `polyMoved`; a wall; a triangle at three times (their corners are in the field `vertices`) |
  | `surfelsMap`, `surfelsWall`, `surfelsTriangle` | makeSurfels | the three above |
  | `denseMap`, `denseWall`, `denseTriangle`, `denseWallUneven` and the same names with `Poly` | interpolatePolytopesInTime, outputs 1 and 2 | time steps 5, 2, 0.5, and 3 for the wall again |
  | `routeInTime`, `routeInTimeIDs`, `routeInTimeUneven` | interpolateRouteInTime | the route of its demo case; time steps 1, 0.25 (with a column of point numbers) and 7 |
  | `routeSpatially`, `routeSpatiallyCoarse` | interpolateRouteSpatially | the route of its demo case; spacings 0.25 and 0.4 |

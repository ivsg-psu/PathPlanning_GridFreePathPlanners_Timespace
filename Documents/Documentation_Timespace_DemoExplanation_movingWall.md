# Demo: a moving wall is a solid shape in x, y and time

*Script `DemoScripts/script_demo_Timespace_movingWall.m`. Menu option 1 of `script_demo_Timespace`. It shows `fcn_Timespace_makeFacetsFromVerts`, `fcn_Timespace_makeSurfelsFromFacets`, `fcn_Timespace_interpolatePolytopesInTime` and `fcn_Timespace_interpolateRouteInTime`.*

## How to run it

After `script_demo_Timespace` has run once (it sets the path), type:
```
script_demo_Timespace_movingWall
```
To open it where the shape is closed, panel 4:
```
demoStartPanel = 4; script_demo_Timespace_movingWall
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 9 | The wall from above, at 0 s | The goal |
| 2 of 9 | The wall at 0 s, 5 s and 10 s, from above | Its places overlap: from above, it is hard to say where a route is safe |
| 3 of 9 | The wall at 0 s and at 10 s, with time as the third axis | The corner numbers say which corner becomes which |
| 4 of 9 (4 steps) | The four sides, one by one | Each side is one edge of the wall, moving; together with the two flats they close the shape |
| 5 of 9 | The faces cut into 12 triangles | Two for each of the 2 flats and 4 sides |
| 6 of 9 | Corners added every 2 s | They lie on the shape's edges |
| 7 of 9 | A route past the shape | It always goes up, since time does |
| 8 of 9 (41 steps) | The route from above, as time goes on | The vehicle passes just over the top of the wall at about 5 s |
| 9 of 9 | The summary | A route outside the shape never meets the wall |

## The idea

Write down where each corner is at each time: x, y, time and the corner's number. The demo uses meters and seconds; the functions take any units, as long as all inputs agree. They do the rest:

```matlab
timeSpacePolytopes(1).vertices = [4 0 0 1; 5 0 0 2; 5 4 0 3; 4 4 0 4; 4 2 10 1; 5 2 10 2; 5 6 10 3; 4 6 10 4];
timeSpacePolytopes = fcn_Timespace_makeFacetsFromVerts(timeSpacePolytopes);
allSurfels = fcn_Timespace_makeSurfelsFromFacets(timeSpacePolytopes);
```

The route in the demo is given, not planned. The studies in `Studies/` plan theirs.

## The picture

The last panel: the wall as a shape, and the route past it.

![The wall as a leaning column in x, y and time, and a route of two straight pieces that passes beside it](../Images/DemoExplanation_movingWall_lastPanel.png)

## Try this

- Make the wall move twice as far: change the y of the last four rows of `vertices` from 2, 2, 6, 6 to 4, 4, 8, 8. The route now goes through the wall (watch panel 8).
- Add a third time: four more rows, at 20 s. Panel 4 then has more sides than it shows; run `fcn_Timespace_makeFacetsFromVerts(timeSpacePolytopes, FigNum=1)` to see them all.

## Where it is tested

Each function has its own test script, `script_test_fcn_Timespace_<name>`, in `Functions/`.

# PathPlanning_GridFreePathPlanners_Timespace

<!--
The following template is based on:
Best-README-Template
Search for this, and you will find!
-->
<!-- PROJECT LOGO -->
<br />
<p align="center">

  <h2 align="center"> PathPlanning_GridFreePathPlanners_Timespace
  </h2>

  <p align="center">
    Makes moving obstacles into solid shapes in x, y and time, so that a planner can find a path past them.
    <br />
    <br />
    <a href="https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_Timespace/tree/main/Documents">View Documents</a>
    ·
    <a href="https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_Timespace/issues">Report Bug</a>
    ·
    <a href="https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_Timespace/issues">Request Feature</a>
  </p>
</p>

IVSG template: README v1.1 (2026-12-12)

***

<!-- TABLE OF CONTENTS -->
<details open="open">
  <summary><h2 style="display: inline-block">Table of Contents</h2></summary>
  <ol>
    <li><a href="#about-the-project">About the Project</a></li>
    <li>
      <a href="#getting-started">Getting Started</a>
      <ul>
        <li><a href="#installation">Installation</a></li>
        <li><a href="#directories">Top-Level Directories</a></li>
        <li><a href="#dependencies">Dependencies</a></li>
      </ul>
    </li>
    <li><a href="#functions">Functions</a></li>
    <li>
      <a href="#usage">Usage</a>
      <ul>
        <li><a href="#from-a-map-to-triangles">From a map to triangles</a></li>
        <li><a href="#general-usage">General Usage</a></li>
        <li><a href="#calling-convention">Calling Convention</a></li>
        <li><a href="#studies">Studies</a></li>
      </ul>
    </li>
    <li><a href="#license">License</a></li>
    <li><a href="#release-notes">Release notes</a></li>
    <li><a href="#contact">Contact</a></li>
  </ol>
</details>

***

<!-- ABOUT THE PROJECT -->
## About The Project

An obstacle that moves in the plane is hard to plan around: a path that is free now may be blocked a moment later. If time is drawn as a third axis, the moving obstacle becomes a solid shape that stands still. A route is then a line through that space, and it is safe if it stays outside every shape. The space of x, y and time is called timespace.

![A flat obstacle at one time and at the next: joined corner to corner, the two outlines make a solid shape in x, y and time](Images/README_movingObstacle.png)

This repo holds the functions that make those shapes, cut their surface into triangles that a planner can check a route against, add points for a route to pass, and animate the result. It does not plan: the planners are in other IVSG repos, such as [BoundedAStar](https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_BoundedAStar), where these functions were first written.

<a href="#pathplanning_gridfreepathplanners_timespace">Back to top</a>

***

<!-- GETTING STARTED -->
## Getting Started

### Installation

1. Make sure to run MATLAB R2025b or later. The code is tested on R2025b.

2. Clone the repo

   ```sh
   git clone https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_Timespace
   ```

3. Run the main script in the root of the folder, script_demo_Timespace.m. It puts the repo's folders on the MATLAB path. It installs nothing and needs no internet connection.

4. Confirm it works! A menu of demos opens in its own window. Click a demo (or type its number) to watch it: it plays as panels, with buttons along the bottom to step back and forward, pause, change speed, and close.

<a href="#pathplanning_gridfreepathplanners_timespace">Back to top</a>

***

<!-- STRUCTURE OF THE REPO -->
### Directories

The following are the top level directories within the repository:
<ul>
 <li>/Data folder: The maps the studies use, and the record the tests compare with. README_DATA.md describes them.</li>
 <li>/DemoScripts folder: Demo scripts, run from the menu of script_demo_Timespace. Each has an explanation file, Documents/Documentation_Timespace_DemoExplanation_&lt;topic&gt;.md.</li>
 <li>/Documents folder: Descriptions of the functionality and usage of the functions and scripts in the repository.</li>
 <li>/Functions folder: All functions of the library, each named fcn_Timespace_&lt;verbNoun&gt; and each with a test script named script_test_fcn_Timespace_&lt;verbNoun&gt;.</li>
 <li>/Images folder: The images this README and the documents use.</li>
 <li>/Installer folder: The installer that every IVSG repo carries. This repo needs no libraries, so it is not used.</li>
 <li>/Studies folder: Research scripts that plan routes past moving obstacles. They need one thing more than this repo: see Studies/README.md.</li>
</ul>

<a href="#pathplanning_gridfreepathplanners_timespace">Back to top</a>

***

### Dependencies

The functions, tests and demos need only MATLAB: dependencies.json is `[]`.

The four studies also need the [VGraph](https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_VGraph) library, for its 3D visibility graph. It is not installed by the demo: [Studies/README.md](Studies/README.md) says how to get it.

<a href="#pathplanning_gridfreepathplanners_timespace">Back to top</a>

***

<!-- FUNCTION DEFINITIONS -->
## Functions

The first four are used in this order; the last three work on routes.

#### fcn_Timespace_makePolyhedraFromPolygons

Takes a map of flat obstacles and gives each a random, limited, constant velocity. Returns the corners of each at time 0 and at the final time.

#### fcn_Timespace_makeFacetsFromVerts

Joins the corners into facets, the faces of the solid shape: "flats", the obstacle at each time, and "sides", each edge as it moves from one time to the next.

![The faces of a triangle that moves away and back: three flats, at times 0, 20 and 30, joined by sides](Images/fcn_Timespace_makeFacetsFromVerts.png)

#### fcn_Timespace_makeSurfelsFromFacets

Cuts the facets into triangles, called surfels (surface elements). A planner needs them to check whether a straight piece of a route goes through an obstacle.

![The same shape with every face cut into triangles](Images/fcn_Timespace_makeSurfelsFromFacets.png)

#### fcn_Timespace_interpolatePolytopesInTime

Adds corners at times between those a shape already has, so that a planner has more points to route past.

![Two drawings of an obstacle in timespace, seen from the side. Left: with corners added halfway in time, a route can pass at those too. Right: only the corners given](Images/fcn_Timespace_interpolatePolytopesInTime_cartoon.png)

![The moving triangle of the pictures above as corners only (cyan), after points were added in time, with a start (green) and a finish at several times (red)](Images/fcn_Timespace_interpolatePolytopesInTime.png)

#### fcn_Timespace_interpolateRouteInTime

Adds points to a route every so often in time. Use it before an animation, or to give a moving finish more points.

#### fcn_Timespace_interpolateRouteSpatially

Adds points to a flat route, no farther apart than a given spacing. Use it to plan again from points along a first route.

#### fcn_Timespace_animatePathPlan

Saves an animated GIF of a route, seen from above: the vehicle, the route so far, and the obstacles where they are at each time.

#### fcn_Timespace_demoPanels, fcn_Timespace_demoMenu, fcn_Timespace_demoIcon

Play the demos and their menu. They come from the IVSG template and are the same in every repo.

The pictures above are from the functions' first version, in BoundedAStar. The plots look a little different now, and no longer name units.

<a href="#pathplanning_gridfreepathplanners_timespace">Back to top</a>

***

## Usage

### From a map to triangles

```matlab
% One obstacle: the x and y of its corners, in order around it
polytopes = struct('xv',[4 5 5 4], 'yv',[0 0 4 4]);

% Set it in motion: it moves at most 2 by time 10
timeSpacePolytopes = fcn_Timespace_makePolyhedraFromPolygons(polytopes, 2, 10);

% Its faces, then the triangles
timeSpacePolytopes = fcn_Timespace_makeFacetsFromVerts(timeSpacePolytopes);
allSurfels = fcn_Timespace_makeSurfelsFromFacets(timeSpacePolytopes, FigNum=1);

% More corners, every 2 in time
[denseVertices, timeSpacePolytopes] = fcn_Timespace_interpolatePolytopesInTime(timeSpacePolytopes, 2);
```

To set the motion yourself, skip the first function and write the corners down: one row per corner per time, with x, y, time and the corner's number. The demo script_demo_Timespace_movingWall does this.

Any units may be used, as long as all inputs agree.

<a href="#pathplanning_gridfreepathplanners_timespace">Back to top</a>

### General Usage

Each of the functions has an associated test script, using the convention

```matlab
script_test_fcn_fcnname
```

where fcnname is the function name as listed above. Each function also has a header that explains its inputs and outputs, shown by

```matlab
help fcn_fcnname
```

<a href="#pathplanning_gridfreepathplanners_timespace">Back to top</a>

### Calling Convention

Required inputs are given in order. The figure number is optional, and can be given by name or, as in older code, by position after the required inputs:

```matlab
allSurfels = fcn_Timespace_makeSurfelsFromFacets(timeSpacePolytopes, FigNum=1);
allSurfels = fcn_Timespace_makeSurfelsFromFacets(timeSpacePolytopes, 1);
```

Without a figure number nothing is plotted. FigNum=-1 is fast mode: input checks, debugging and plotting are skipped. Input checks can also be turned off for every function by two environment variables. script_demo_Timespace turns them on when it starts, so set these after running it:

```matlab
setenv("MATLABFLAG_TIMESPACE_FLAG_CHECK_INPUTS","0");
setenv("MATLABFLAG_TIMESPACE_FLAG_DO_DEBUG","0");
```

<a href="#pathplanning_gridfreepathplanners_timespace">Back to top</a>

### Studies

Four research scripts plan routes past moving obstacles. What each does, and what they need: [Studies/README.md](Studies/README.md).

![A route (blue) past three moving triangles, in x, y and time](Images/script_study_Timespace_threePolytopes_timespace.png)

![The same route seen from above, as an animation](Images/script_study_Timespace_threePolytopes_animation.gif)

<a href="#pathplanning_gridfreepathplanners_timespace">Back to top</a>

***

## License

Distributed under the MIT License. See `LICENSE` for more information.

<a href="#pathplanning_gridfreepathplanners_timespace">Back to top</a>

***

## Release notes

Releases are listed newest first. How to make a release, and how to bring the repo up to a newer template: the README of [Errata_MATLAB_Templates](https://github.com/ivsg-psu/Errata_MATLAB_Templates). This repo follows template v1.10.

### Timespace_2026_12_27: the first release

Turns moving obstacles into solid shapes in x, y and time, so that a planner can find a path past them. Needs only MATLAB (tested on R2025b).

**What's new**

* **Shapes from a map.** `fcn_Timespace_makePolyhedraFromPolygons` sets flat obstacles in motion, `fcn_Timespace_makeFacetsFromVerts` finds the faces of the shapes they make in x, y and time, and `fcn_Timespace_makeSurfelsFromFacets` cuts those into triangles for a planner to check.
* **More points.** `fcn_Timespace_interpolatePolytopesInTime` adds corners between the times given; `fcn_Timespace_interpolateRouteInTime` and `fcn_Timespace_interpolateRouteSpatially` add points to a route.
* **Animation.** `fcn_Timespace_animatePathPlan` saves a GIF of a route past the moving obstacles.
* **A demo to step through.** Run `script_demo_Timespace` and choose Demo 1.
* **Four studies** that plan routes past moving obstacles. They also need the VGraph library, release VGraph_v2026_12_26 or newer: see [Studies/README.md](Studies/README.md).

**Fixed.** The functions come from BoundedAStar. These faults were found and fixed on the way; each has a test (B001 to B009 in the test scripts):

* **Routes keep all their points.** `interpolateRouteInTime` could lose the last point (B001); `interpolateRouteSpatially` could lose the start (B003), or the second visit to a point (B004).
* **A route in two places at one time is now an error.** Before, the whole route was silently put at its first point (B002).
* **Points are no farther apart than asked** in `interpolateRouteSpatially` (B003).
* **No obstacle moves farther than the limit.** Before, it could move 1.41 times as far (B005).
* **The order of the corner rows no longer matters** in `makeFacetsFromVerts` (B006).
* **The animation leaves your other figures open** (B007), and takes any route time, not only the obstacles' own (B008).
* **A wall of two corners works** in `makeSurfelsFromFacets` (B009).

**How to update from BoundedAStar.** Change the names in your calls. The inputs and their order are the same, and the figure number can still be the last input.

| In BoundedAStar | Here |
|---|---|
| `fcn_BoundedAStar_makeTimespacePolyhedrafromPolygons` | `fcn_Timespace_makePolyhedraFromPolygons` |
| `fcn_BoundedAStar_makeFacetsFromVerts` | `fcn_Timespace_makeFacetsFromVerts` |
| `fcn_BoundedAStar_makeTriangularSurfelsFromFacets` | `fcn_Timespace_makeSurfelsFromFacets` |
| `fcn_BoundedAStar_interpolatePolytopesInTime` | `fcn_Timespace_interpolatePolytopesInTime` |
| `fcn_BoundedAStar_interpolateRouteInTime` | `fcn_Timespace_interpolateRouteInTime` |
| `fcn_BoundedAStar_interpolateRouteSpatially` | `fcn_Timespace_interpolateRouteSpatially` |
| `fcn_BoundedAStar_animateTimespacePathPlan` | `fcn_Timespace_animatePathPlan` |

**What may break**

* **Different numbers where a fault is fixed:** more points from the two route functions, and shorter motions for obstacles that moved too far. In all other recorded cases the results are the same as before.
* **An existing GIF is not replaced** unless you add `Overwrite=true`. Before, a window asked.
* **Plots name no units.** Any units work, as long as all inputs agree.
* **Wrong inputs stop with a clear error,** for example a corner that is missing at one of the times.

<a href="#pathplanning_gridfreepathplanners_timespace">Back to top</a>

***

<!-- CONTACT -->
## Contact

Sean Brennan - [sbrennan@psu.edu](mailto:sbrennan@psu.edu)

The functions were written by Steve Harnett (2023) and brought into library form by K. Hayes (2025), in BoundedAStar.

Project Link: [https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_Timespace](https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_Timespace)

<a href="#pathplanning_gridfreepathplanners_timespace">Back to top</a>

***

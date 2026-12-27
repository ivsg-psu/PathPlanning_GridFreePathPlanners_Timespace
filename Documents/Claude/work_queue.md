# Work queue: Timespace   (updated 2026-12-26)
Next IDs: Q011 · S001 · W007 · D004 · T002 · B010 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Confirmed by Sean, 2026-12-26 (D003).*
- **G1 Anyone can turn moving obstacles into solid shapes in x, y and time without installing BoundedAStar.** Done when: the seven functions are here, their tests pass, and a release holds them.
- **G2 The shapes and routes these functions give can be trusted.** Done when: every fault found while moving them has a test that failed before its fix and passes after.
- **G3 Nothing of Templates' example content is left.** Done when: no example file remains and the README, main demo and demo menu are this repo's own.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **the seven functions**: the timespace functions that were staged in BoundedAStar, `Functions/ToVisibility3D/`: they make moving obstacles into solid shapes, add points in time or along a route, and animate a route.
- **surfel**: a small triangle; the surface of a solid shape is cut into them.
- **the baseline**: what the untouched functions gave, `Data/baseline_BoundedAStar_2026_12_26.mat`.
- **the 3D visibility graph**: `fcn_Visibility_3dGraphGlobal`, which says which points in x, y and time can be reached from which. It is in BoundedAStar and is moving to VGraph.

## Priorities
*As of: 2026-12-26 22:38*
*One card per topic, its open W- and T-items inside, ranked in the user's order (#1 first); 7 cards or fewer recommended. Only this repo's own work. Fields and rules: skill session-handoff, cards.md.*

### #1 Timespace has its first release
*Functions, demo, studies and README are done and tested, on a branch. Nothing is on main yet.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Sean looks at the demo, says what happens to four leftover Templates files, then merges and publishes.
- **Why:** BoundedAStar can only switch to these functions once there is a release.
- **Next by:** Sean
- **Next:** play the demo (T001) and answer Q010
- **Sean's part:** Light: about 5 min now, then a merge and a release
- **Duration:** Claude 10 min, Sean 15 min
- **Can start:** now
- **Waits on:** Sean's look at the demo, Sean's OK, and a VGraph release that holds the 3D visibility graph
- **As of:** 2026-12-26 22:38
- **W-items:**
  - T001 (Sean, light): the demo is clear and well paced. The Kit's session asks Sean.
  - W004 (Claude, waiting): the release is asked for, with its notes. Resumes when: T001 has passed, Q010 is answered and W006 is done.

### #2 The studies run with VGraph's release
*The four studies run today with BoundedAStar's copy of the 3D visibility graph, which is moving to VGraph.*
- **Status:** Waiting
- **Goal:** G2
- **What:** the studies call the function by the name VGraph gives it, and their README says how to get it.
- **Why:** when BoundedAStar drops its copy, the studies would stop at their first check.
- **Next by:** Claude
- **Next:** change the call in four studies to `fcn_VGraph_3dGraphGlobal` (see Item notes, W006), and run them again
- **Sean's part:** Unattended: nothing
- **Duration:** Claude 10 min
- **Can start:** when VGraph has a release with the 3D functions
- **Waits on:** a VGraph release that holds the 3D visibility graph
- **As of:** 2026-12-26 22:34
- **W-items:**
  - W006 (Claude, waiting): the studies use VGraph's function. Resumes when: that release is out.

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q010** What happens to four Templates files still in Timespace's `Documents/`: `Documentation_Templates_DemoScripts.md` (rules for demos), `Documentation_Templates_Dependencies.md` (how libraries are installed), `Documentation_Templates_template.md` and `ExampleTemplatePowerpoint.pptx`? They are not examples, so they were left. (A) *Recommended.* Take them out: the originals are in Templates, and the kit's `Documentation_Timespace_template.md` replaces the third. (B) Keep them.

### Tests to run
*T-step ranges and the design file they are in.*
- **T001** Is the new demo clear, and is its pace right? Run `script_demo_Timespace` in the repo's root folder, then choose demo 1 (about 30 s). Judge the 3D view angle, the colors, and the animation in panel 8. Code already checks that it plays to the end and prints nothing.

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- (none)

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- (none)

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*
- **W006** VGraph's session answered on 2026-12-26: the function will be `fcn_VGraph_3dGraphGlobal(verts, start, finish, allSurfels, speedLimit, timeSpacePolytopes, FigNum=figNum)`, without `dt`. Sean settled these inputs that evening (VGraph's Q036 A, passed on by the Kit). The change is not prepared before the release: it could not be tested, since VGraph's folder is not approved for this repo's sessions. VGraph does not need Timespace, so there is no circle. Planned release: VGraph_v2026_12_26.
- **REQ_Timespace_W003** sent to BoundedAStar on 2026-12-26: the nine faults its copies still have.
- **Which libraries the studies need** (Sean, D003: "investigate if additional dependencies are really needed"): only the 3D visibility graph. On all four maps, eight routes, MATLAB's `shortestpath` gave the same cost (to rounding) and the same route as AStar through BoundedAStar. PlannerTools' answer was never used, and MapGen gave one number in a title. Details: `Studies/README.md`.
- **Q008** (what writes the GIF) was settled by a test and is not asked. MATLAB's `exportgraphics` with `Append` showed each picture for 0.08 s, whatever was wanted, and made pictures of another size. The outside function `gif` itself only calls MATLAB's `getframe` and `imwrite`; called directly, they gave the same number of pictures, size and time per picture as `gif`. So `gif` was not copied.
- **What a caller from BoundedAStar will notice** (for the release notes):
  - `interpolateRouteSpatially` gives more points (127 where it gave 118 in its demo case; B003, B004).
  - `interpolateRouteInTime` can give one point more, the last (B001), and refuses a route in two places at one time (B002).
  - `makePolyhedraFromPolygons` gives other motions to the obstacles that moved too far (B005); the rest are unchanged.
  - `animatePathPlan` stops if the GIF file is already there, unless `Overwrite=true`; `gif` opened a question window.
  - Plots show no units, and no longer use random colors.

## Finished (newest first)
- 2026-12-26 W002 Timespace has its own README, main demo and one demo (movingWall). Templates' examples are out, and the four studies are in, with the same route costs as before.
- 2026-12-26 W005 The four draft choices are confirmed (D003): no units, inputs by position and by name, no MapGen, the shorter names.
- 2026-12-26 W003 The suspected faults are settled: all were real, plus one found on the way (B009). Each has a BUG case that failed before the fix and passes after. B007 and B008 were shown on the untouched code.
  - B001 `interpolateRouteInTime` lost the last point when the time step did not divide the last stretch.
  - B002 `interpolateRouteInTime` put the whole route at its first point when two points had one time.
  - B003 `interpolateRouteSpatially` left gaps wider than asked, and could lose the start point.
  - B004 `interpolateRouteSpatially` left out a second visit to a point, so a closed route did not close.
  - B005 `makePolyhedraFromPolygons` let an obstacle move up to 1.41 times the limit.
  - B006 `makeFacetsFromVerts` crossed the outline when the rows were not in order of corner number.
  - B007 `animatePathPlan` closed every open figure.
  - B008 `animatePathPlan` stopped at a route time that was not a time of the obstacles.
  - B009 `makeSurfelsFromFacets` stopped for a wall of two corners, which BoundedAStar's README3D.md shows.
- 2026-12-26 W001 The seven functions and tests are here in the template form. Before the fixes, 22 of 22 recorded results were equal to the baseline (commit 5984da7).
- 2026-12-26 Project set up from Claude_BrennanStarterKit (core, matlab).

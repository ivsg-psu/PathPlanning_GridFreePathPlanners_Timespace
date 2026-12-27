# Work queue: Timespace   (updated 2026-12-26)
Next IDs: Q010 · S001 · W006 · D003 · T001 · B010 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 (draft) Anyone can turn moving obstacles into solid shapes in x, y and time without installing BoundedAStar.** Done when: the seven functions are here, their tests pass, and a release holds them.
- **G2 (draft) The shapes and routes these functions give can be trusted.** Done when: every fault found while moving them has a test that failed before its fix and passes after.
- **G3 (draft) Nothing of Templates' example content is left.** Done when: no example file remains and the README, main demo and demo menu are this repo's own.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **the seven functions**: the timespace functions that were staged in BoundedAStar, `Functions/ToVisibility3D/`: they make moving obstacles into solid shapes, add points in time or along a route, and animate a route.
- **surfel**: a small triangle; the surface of a solid shape is cut into them.
- **the baseline**: what the untouched functions gave, `Data/baseline_BoundedAStar_2026_12_26.mat`.

## Priorities
*As of: 2026-12-26 22:04*
*One card per topic, its open W- and T-items inside, ranked in the user's order (#1 first); 7 cards or fewer recommended. Only this repo's own work. Fields and rules: skill session-handoff, cards.md.*

### #1 The seven functions are in their final form
*They are here, tested, with their faults fixed. Four choices in them are drafts, made as Claude recommends, until Sean answers.*
- **Status:** Waiting
- **Goal:** G1
- **What:** take the "draft" off four choices: no units, inputs by position and by name, no MapGen, three shorter names.
- **Why:** after the first release, changing a name or an input breaks callers.
- **Next by:** Sean
- **Next:** answer Q003, Q005, Q007 and Q009
- **Sean's part:** Light: four answers, about 3 min
- **Duration:** Claude 10 min, Sean 3 min
- **Can start:** after the answers
- **Waits on:** Sean's answers to Q003, Q005, Q007 and Q009
- **As of:** 2026-12-26 22:04
- **W-items:**
  - W005 (Claude, waiting): the four drafts are confirmed or changed. Resumes when: the four questions are answered.

### #2 The repo is Timespace's own, and has a release
*The README, main demo, demos and some helper functions are still Templates' examples.*
- **Status:** Waiting
- **Goal:** G3
- **What:** a README, main demo and demos about timespace; Templates' examples out; then the first release.
- **Why:** a reader who opens the repo now is told about path lengths, not moving obstacles.
- **Next by:** Sean
- **Next:** answer Q004 (examples) and Q006 (README parts and studies)
- **Sean's part:** Light: two answers, later the merge and the release
- **Duration:** Claude 60 min, Sean 15 min
- **Can start:** after the answers
- **Waits on:** Sean's answers to Q004 and Q006
- **As of:** 2026-12-26 22:04
- **W-items:**
  - W002 (Claude, waiting): Templates' content is replaced or removed. Resumes when: Q004 and Q006 are answered.
  - W004 (Claude, waiting): the first release is asked for. Resumes when: W002 and W005 are done.

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q001** Does Timespace have files Claude must never open? The Kit assumed "none", because the repo is a fresh copy of Templates. (A) *Recommended.* None: the line in `CLAUDE.md` gets Sean's name and date. (B) Some: Sean names them.
- **Q002** Are these the right goals for Timespace: G1, moving obstacles become solid shapes without installing BoundedAStar; G2, the shapes and routes can be trusted; G3, none of Templates' example content is left? (A) *Recommended.* Yes, all three. (B) Other goals: Sean names them.
- **Q003** What units do the timespace functions use? The inputs name none; the plot labels said km and min. (A) *Recommended; the draft does this.* Any units, as long as all inputs agree: the labels say only x, y and t. (B) Kilometers and minutes: the labels and the help say so. (C) Meters and seconds: the same.
- **Q004** May Templates' examples be taken out of Timespace (the path-length function and its test, seven demos with their explanation files and images)? They are still in Templates. (A) *Recommended.* Yes, once Timespace has a demo of its own. (B) No, keep them.
- **Q005** How are optional inputs given to the timespace functions? (A) *Recommended; the draft does this.* By position and by name, as Sean chose for PlannerTools: BoundedAStar's calls keep working once the name is changed. (B) By name only, as in the template: calls that give a figure number must change.
- **Q006** What moves from BoundedAStar to Timespace besides the seven functions and their tests? `README3D.md` describes them among the 3D planners; four studies `script_study_3d_polytope*` use them together with the 3D visibility graph and planner. (A) *Recommended.* The README text about these functions and its images; the studies stay, because they need the planners. (B) The studies too: Timespace then needs VGraph and BoundedAStar. (C) Only the functions and tests.
- **Q007** Should Timespace depend on the MapGen library? The functions used it for one plot (outlines of the obstacles). (A) *Recommended; the draft does this.* No: MATLAB's own commands draw them, and Timespace needs no library. (B) Yes: MapGen is installed with it.
- **Q009** Are the shorter names right for three functions? BoundedAStar's list of moves proposed `fcn_Timespace_makePolyhedraFromPolygons`, `fcn_Timespace_makeSurfelsFromFacets` and `fcn_Timespace_animatePathPlan`. (A) *Recommended; the draft does this.* Yes: the old names said "timespace" or "triangular" twice. (B) Keep the old endings, `makeTimespacePolyhedrafromPolygons`, `makeTriangularSurfelsFromFacets` and `animateTimespacePathPlan`.

### Tests to run
*T-step ranges and the design file they are in.*
- (none)

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- (none)

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- (none)

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*
- **Q008** (what writes the GIF) was settled by a test and is not asked. MATLAB's `exportgraphics` with `Append` showed each picture for 0.08 s, whatever was wanted, and made pictures of another size. The outside function `gif` itself only calls MATLAB's `getframe` and `imwrite`; called directly, they gave the same number of pictures, size and time per picture as `gif`. So `gif` was not copied.
- **What a caller from BoundedAStar will notice** (for the release notes):
  - `interpolateRouteSpatially` gives more points (127 where it gave 118 in its demo case; B003, B004).
  - `interpolateRouteInTime` can give one point more, the last (B001), and refuses a route in two places at one time (B002).
  - `makePolyhedraFromPolygons` gives other motions to the obstacles that moved too far (B005); the rest are unchanged.
  - `animatePathPlan` stops if the GIF file is already there, unless `Overwrite=true`; `gif` opened a question window.
  - Plots show no units, and no longer use random colors.

## Finished (newest first)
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

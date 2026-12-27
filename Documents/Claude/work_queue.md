# Work queue: Timespace   (updated 2026-12-26)
Next IDs: Q009 · S001 · W005 · D003 · T001 · B001 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 (draft) Anyone can turn moving obstacles into solid shapes in x, y and time without installing BoundedAStar.** Done when: the seven functions are here, their tests pass, and a release holds them.
- **G2 (draft) The shapes and routes these functions give can be trusted.** Done when: every fault found while moving them has a test that failed before its fix and passes after.
- **G3 (draft) Nothing of Templates' example content is left.** Done when: no example file remains and the README, main demo and demo menu are this repo's own.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **the seven functions**: the timespace functions staged in BoundedAStar, `Functions/ToVisibility3D/`: they make moving obstacles into solid shapes, add points in time or along a route, and animate a route.
- **surfel**: a small triangle; the surface of a solid shape is cut into them.

## Priorities
*As of: 2026-12-26 21:47*
*One card per topic, its open W- and T-items inside, ranked in the user's order (#1 first); 7 cards or fewer recommended. Only this repo's own work. Fields and rules: skill session-handoff, cards.md.*

### #1 The seven timespace functions work here, tested, in the template form
*The repo is set up. The functions are still only in BoundedAStar; they come in next.*
- **Status:** Now
- **Goal:** G1
- **What:** copy the seven functions and their tests, record their results, then bring them into the template form under `fcn_Timespace_` names.
- **Why:** they belong to no planner in particular, and VGraph and BoundedAStar both need them.
- **How:** numbers recorded from the untouched copies first; the new form must give the same numbers. A suspected fault gets a failing test before its fix.
- **Next by:** Claude
- **Next:** copy the files into the work folder and record the baseline
- **Sean's part:** Light: answers the questions below, about 5 min
- **Duration:** Claude 60 min, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-26 21:47
- **W-items:**
  - W001 (Claude, now): the seven functions and tests are here in the template form; next: record the baseline.
  - W003 (Claude, now): the faults suspected from reading are settled by tests; next: write each test (list under Item notes).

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
- **As of:** 2026-12-26 21:47
- **W-items:**
  - W002 (Claude, waiting): Templates' content is replaced or removed. Resumes when: Q004 and Q006 are answered.
  - W004 (Claude, waiting): the first release is asked for. Resumes when: W001, W002 and W003 are done.

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q001** Does Timespace have files Claude must never open? The Kit assumed "none", because the repo is a fresh copy of Templates. (A) *Recommended.* None: the line in `CLAUDE.md` gets Sean's name and date. (B) Some: Sean names them.
- **Q002** Are these the right goals for Timespace: G1, moving obstacles become solid shapes without installing BoundedAStar; G2, the shapes and routes can be trusted; G3, none of Templates' example content is left? (A) *Recommended.* Yes, all three. (B) Other goals: Sean names them.
- **Q003** What units do the timespace functions use? The inputs name none; the plot labels say km and min. (A) *Recommended.* Any units, as long as all inputs agree: the help says so and the plot labels lose "km" and "min". (B) Kilometers and minutes: the help says so too. (C) Meters and seconds: the help and labels say so.
- **Q004** May Templates' examples be taken out of Timespace (the path-length function and its test, seven demos with their explanation files and images)? They are still in Templates. (A) *Recommended.* Yes, once Timespace has a demo of its own. (B) No, keep them.
- **Q005** How are optional inputs given to the timespace functions? (A) *Recommended.* Both by position and by name, as Sean chose for PlannerTools: old calls keep working. (B) By name only, as in the template: every call in BoundedAStar must change.
- **Q006** What moves from BoundedAStar to Timespace besides the seven functions and their tests? `README3D.md` describes them among the 3D planners; four studies `script_study_3d_polytope*` use them together with the 3D visibility graph and planner. (A) *Recommended.* The README text about these functions and its images; the studies stay, because they need the planners. (B) The studies too: Timespace then needs VGraph and BoundedAStar. (C) Only the functions and tests.
- **Q007** Should Timespace depend on the MapGen library? The functions use it for one plot (outlines of the obstacles). (A) *Recommended.* No: the plot is drawn with MATLAB's own commands, and Timespace needs no library. (B) Yes: MapGen is installed with it.
- **Q008** What writes the animated GIF of a route? BoundedAStar uses `gif`, by Chad Greene, outside code with its own (BSD) license. (A) *Recommended.* MATLAB's own `exportgraphics` with `Append`, if a test shows that it gives the same frames: no outside code. (B) `gif`, copied here with its license file.

### Tests to run
*T-step ranges and the design file they are in.*
- (none)

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- (none shown by a test yet; suspicions are in W003)

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- (none)

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*
- **W003** Suspected from reading the code in BoundedAStar; each line ends with the test that would settle it.
  1. `interpolateRouteInTime`: the route loses its last point when the time step does not divide the last stretch. Test: a route from time 0 to 10 with step 3 must end at time 10.
  2. `interpolateRouteInTime`: two waypoints at one time make the whole route stand still at its first point, with no message. Test: such a route must be refused or keep its other points.
  3. `interpolateRouteSpatially`: points are farther apart than the spacing asked for, and a first stretch shorter than the spacing loses the start point. Test: check the largest gap and the first point.
  4. `interpolateRouteSpatially`: a route that returns to a point it has passed loses the second visit. Test: a closed route must end where it started.
  5. `makeTimespacePolyhedrafromPolygons`: an obstacle can move up to 1.41 times the "maximum" distance, because x and y are limited separately. Test: many random moves, none longer than the limit.
  6. `makeFacetsFromVerts`: the flats follow the order of the rows, not the corner numbers, so shuffled rows give a crossed outline. Test: the same obstacle with its rows shuffled must give the same facets.
  7. `animateTimespacePathPlan`: closes every open figure, the user's too, and stops with an error when a time of the route is not a time of the obstacles. Test: one figure kept open; one route with an extra time.

## Finished (newest first)
- 2026-12-26 Project set up from Claude_BrennanStarterKit (core, matlab).

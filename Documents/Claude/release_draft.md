# Draft: Timespace's first release (W004)

Not a request yet. It waits for one thing: the four studies on VGraph's released function (W006). After that: run the checks marked "again", fill in the date and branch, merge request, then release request (skill merge-and-release).

- **Release name:** `Timespace_<date of the release>`, for example `Timespace_2026_12_27`
- **Branch:** `claude/2026-12-26-kit-add`. Everything is on it, so one merge holds the whole release

## The five lines of evidence

1. **Release check:** passed on 2026-12-26 at 11:10 PM: `fcn_DebugTools_testRepoForRelease` (DebugTools_2026_12_24), 209 of 209 test sections, no warnings about dependencies or the revision history. Run on a copy of the tracked files without `.git`, so the check did not ask GitHub for the last release (there is none). **Again** after W006. It does not run the studies: run those by hand.
2. **Known bugs:** none open. B001 to B009 are fixed, each with a test.
3. **Planned changes to names, inputs or results:** none. W006 changes only the studies.
4. **Template:** v1.10 (2026-12-24), the release that Templates had when this repo was copied from it on 2026-12-26. Not checked whether Templates has a newer one: its folder is not approved for this repo's sessions.
5. **Clean install:** passed on 2026-12-26 at 11:08 PM: the tracked files alone in an empty folder, only MATLAB on the path; `script_demo_Timespace` installed nothing and Demo 1 played to its last panel. **Again** after W006. Not tried: the ZIP file from GitHub, which exists only after the release.

**Downloads needed:** none for these checks. After the release, one optional check would download the release's source ZIP from this repo's GitHub page (about 1 MB, an estimate); Sean is asked first.

## At release time

1. In `script_demo_Timespace.m`, cut the full entry 2026_12_26 from the revision history into README.md, "Release notes", and leave one line. In the README, replace "No release yet."
2. **Last commit before the merge request** (Sean's rule, 2026-12-26 11:27 PM, passed on by the Kit: open cards that wait only for the merge close before it, so the release shows clean to-do items):
   - every item that waits only for the merge or release is closed, worded "closed by the release <name>" (W004 and its card);
   - the handoff reads as it should after the release, with one line for the next session: check once that the release exists; if not, it did not happen.
3. The release request also lists everything still open: cards, bugs, tests, questions, to-do marks in the code, requests in this repo's mailbox.
4. Merge (Sean), then publish the release with the notes below (Sean).
5. One look with `gh release list --limit 3` that it is marked Latest, reported in the chat only, with no commit.
6. Tell BoundedAStar's mailbox the release name (their W031, REQ_Timespace_W003); this is outside the repo, so it needs no commit.

## The release notes

Paste-ready; the version line and the VGraph line are checked again on the day.

````markdown
# Timespace_<date of the release>

The first release: turns moving obstacles into solid shapes in x, y and time, so that a planner can find a path past them. Needs only MATLAB (tested on R2025b).

## What's new

* **Shapes from a map.** `fcn_Timespace_makePolyhedraFromPolygons` sets flat obstacles in motion, `fcn_Timespace_makeFacetsFromVerts` finds the faces of the shapes they make in x, y and time, and `fcn_Timespace_makeSurfelsFromFacets` cuts those into triangles for a planner to check.
* **More points.** `fcn_Timespace_interpolatePolytopesInTime` adds corners between the times given; `fcn_Timespace_interpolateRouteInTime` and `fcn_Timespace_interpolateRouteSpatially` add points to a route.
* **Animation.** `fcn_Timespace_animatePathPlan` saves a GIF of a route past the moving obstacles.
* **A demo to step through.** Run `script_demo_Timespace` and choose Demo 1.
* **Four studies** that plan routes past moving obstacles. They also need the VGraph library: see `Studies/README.md`.

## Fixed

The functions come from BoundedAStar. These faults were found and fixed on the way:

* **Routes keep all their points.** `fcn_Timespace_interpolateRouteInTime` could lose the last point; `fcn_Timespace_interpolateRouteSpatially` could lose the start, or the second visit to a point.
* **A route in two places at one time is now an error.** Before, the whole route was silently put at its first point.
* **Points are no farther apart than asked** in `fcn_Timespace_interpolateRouteSpatially`.
* **No obstacle moves farther than the limit.** Before, it could move 1.41 times as far.
* **The order of the corner rows no longer matters** in `fcn_Timespace_makeFacetsFromVerts`.
* **A wall of two corners works** in `fcn_Timespace_makeSurfelsFromFacets`.
* **The animation leaves your other figures open,** and takes any route time, not only the obstacles' own.

## How to update from BoundedAStar

Change the names in your calls. The inputs and their order are the same, and the figure number can still be the last input.

| In BoundedAStar | Here |
|---|---|
| `fcn_BoundedAStar_makeTimespacePolyhedrafromPolygons` | `fcn_Timespace_makePolyhedraFromPolygons` |
| `fcn_BoundedAStar_makeFacetsFromVerts` | `fcn_Timespace_makeFacetsFromVerts` |
| `fcn_BoundedAStar_makeTriangularSurfelsFromFacets` | `fcn_Timespace_makeSurfelsFromFacets` |
| `fcn_BoundedAStar_interpolatePolytopesInTime` | `fcn_Timespace_interpolatePolytopesInTime` |
| `fcn_BoundedAStar_interpolateRouteInTime` | `fcn_Timespace_interpolateRouteInTime` |
| `fcn_BoundedAStar_interpolateRouteSpatially` | `fcn_Timespace_interpolateRouteSpatially` |
| `fcn_BoundedAStar_animateTimespacePathPlan` | `fcn_Timespace_animatePathPlan` |

## What may break

* **Different numbers where a fault is fixed:** more points from the two route functions, and shorter motions for obstacles that moved too far. In all other recorded cases the results are the same as before.
* **An existing GIF is not replaced** unless you add `Overwrite=true`. Before, a window asked.
* **Plots name no units.** Any units work, as long as all inputs agree.
* **Wrong inputs stop with a clear error,** for example a corner that is missing at one of the times.

## Known issues

None known.
````

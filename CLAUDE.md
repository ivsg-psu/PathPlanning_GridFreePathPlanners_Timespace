# Timespace   (project code TMSPC)
<!-- Kit v0.9 (DRAFT), roles per KIT-D029. Made from Claude_BrennanStarterKit profiles: core, matlab on 2026-12-26. Fill in every <...>; delete sections that don't apply. Keep under ~100 lines: this file loads in every session in this repo. -->

**Owner: Sean Brennan (sbrennan@psu.edu)**   <!-- The repo owner (KIT-D029): reviews and merges into main (in branch mode Claude makes its own claude/ branches, KIT-D053; in owner-commits mode the owner makes them), approves exceptions, deletions and copies between repos. Skills say "the repo owner" and mean this person. -->

**Session marker: ⏳ Timespace**   <!-- One icon per project, from the list in the kit README; no two projects share one (KIT-D022). Every message starts with it, then the time. A second session on this project at the same time adds its role: ⏳ Timespace·UI. -->

**This file and `Documents/Claude/` are this project's rules and record.** Nothing else holds project rules (no copies in a Claude app project, no stray how-we-work files). If another document disagrees with this one, say so to the user.

## Never open   <!-- KIT-D042. Files and folders Claude must never read, search, copy or check, even when asked indirectly. Each line here ALSO gets deny rules in .claude/settings.json, so Claude Code enforces it: "Read(/<path>)", "Edit(/<path>)" and "Bash(*<distinctive part of the name>*)" (a single leading / means "from the repo root"; use /<folder>/** for a whole folder). Never "//C:/...": with the colon it matches nothing (sandbox test 2026-12-07). The Read rule stops Claude's file tools and cat; only the Bash rule stops Windows type and Get-Content; the rule in the global CLAUDE.md covers everything else (scripts, MATLAB, wildcard names). Delete this section only if the repo has no such files. -->
- (none: Sean Brennan, 2026-12-26, Q001 A)

## Git
- GitHub: ivsg-psu/PathPlanning_GridFreePathPlanners_Timespace
- **Git mode: branch mode**   <!-- "branch mode" (default: Claude commits and pushes only claude/… branches; the repo owner merges into main) or "owner commits" (opt-out: Claude never commits). The two modes differ in .claude/settings.json. To switch modes, the repo owner runs the kit's update_repo_kit.ps1 -GitMode branch (or owner): it changes this line and the settings together, keeping the repo's own rules. Details: skill git-workflow. -->
- File sizes: under 20 MB may be committed; over 20 MB goes to `LargeData/` (never committed) unless the repo owner approves an exception, recorded in `Documents/Claude/style_exceptions.md` (KIT-D030). (GitHub warns at 50 MB and refuses 100 MB.) No `LargeData/` folder yet.

## Purpose
Makes moving obstacles into solid shapes in x, y and time, so that a planner can find a path past them, for IVSG's path planners. (from the request REQ_BoundedAStar_W031, 2026-12-26)
State: seven functions, one demo and four studies; no release yet (W004). (from the file list)

## Start here
- State: `Documents/Claude/handoff.md`, `work_queue.md`, `decisions.md` (the kit's start-up hook, installed on each computer, shows Claude the top of the handoff and the open work at session start).
- Paths on this computer (where this repo is, Claude's work folder `Project_Timespace`, git, MATLAB version): `CLAUDE.local.md`, one per computer, not committed. If it is missing, ask the user and create it from the kit's template.
- Design and reference docs: `Documents/Documentation_Timespace_<topic>.md`.
- Using the Claude app instead of Claude Code: paste `Documents/Claude/claude_app_project_instructions.md` into the app project's instructions.

## Commands
- Demo: run `script_demo_Timespace.m` in the repo's root folder; it sets the path and opens a menu of demos. (from script_demo_Timespace.m)
- One test: after the demo has set the path, run `script_test_fcn_Timespace_<name>`. (from README.md, "General Usage")
- All tests: the demo's section "Check if repo is ready for release", switched off by `if 1==0`; it downloads DebugTools first. The ten test scripts take about 2 minutes, `demoPanels` most of it. (from script_demo_Timespace.m; timed 2026-12-26)
- Claude runs MATLAB hidden, by `matlab -batch` (skill `matlab-from-claude` §4).

## Layout (only what differs from the profile's standard)
- Studies: research scripts that plan routes past moving obstacles; on the path, not function tests. (from Studies/README.md)
- `Documents/Documentation_Templates_*.md` and `Documents/ExampleTemplatePowerpoint.pptx` are Templates' own (Q010). (from the file list)

## Single sources ("one list in one place")
- The demos in the menu: `demoList` in the main demo script, its EDIT HERE block. (from script_demo_Timespace.m)
- The libraries this repo needs: `dependencies.json`. What only the studies need: `Studies/README.md`. (from script_demo_Timespace.m, Studies/README.md)   <!-- Other files point to the list instead of copying it (example: "what never goes to the student repo: README.md, 'What stays in this repo'"). -->

## Conventions for this repo
- Any units, as long as all inputs agree; plots name none (Sean, D003).
- Optional inputs work by position and by name (Sean, D003).
- A point is x, y, t (time is the third axis); a corner of an obstacle has its number in a fourth column, the same number at every time. (from `fcn_BoundedAStar_makeTimespacePolyhedrafromPolygons.m`:36-38, in BoundedAStar)

## Related repos
- Change requests to any repo go to the shared folder `%USERPROFILE%\Desktop\Claude\Requests\<that repo>\`, never into that repo (skill `change-requests`, KIT-D052).   <!-- kit line: update_repo_kit.ps1 keeps it current -->
- BoundedAStar (read only from here): where the seven functions come from. Its studies call them, so it installs this repo's releases later. (from REQ_BoundedAStar_W031)
- VGraph: is getting `fcn_Visibility_3dGraphGlobal`, which the four studies call (W006). It is not in `dependencies.json`, since only the studies need it. (from Studies/README.md)
- MapGen: makes maps of obstacles that these functions take. Not needed here (Sean, D003).

## Glossary
- timespace: the space of x, y and time; a moving flat obstacle is a solid shape in it. (from BoundedAStar's README3D.md)
- polytope: an obstacle, held as its corners. (from BoundedAStar's README3D.md)
- facet: one face of the solid shape: a "flat" (the obstacle at one time) or a "side" (one edge of it moving between two times). (from `fcn_BoundedAStar_makeFacetsFromVerts.m`:35-36, in BoundedAStar)
- surfel: a triangle, nine numbers x1 y1 t1 x2 y2 t2 x3 y3 t3; facets are cut into these. (from `fcn_BoundedAStar_makeTriangularSurfelsFromFacets.m`:36-39, in BoundedAStar)

## Gotchas
- A demo run from the menu saves `Data/answersSoFar_Timespace_demo.mat` (git-ignored). (from script_demo_Timespace.m, Functions/fcn_Timespace_demoMenu.m)
- Three studies use several GB of memory: run them one at a time. (from Studies/README.md)
- The release check, and any demo run once `dependencies.json` lists a library, downloads into `Utilities/` and can replace `Installer/fcn_DebugTools_autoInstallRepos.m`. (from script_demo_Timespace.m, Installer/fcn_DebugTools_autoInstallRepos.m:1261, :1625)
- `Data/baseline_BoundedAStar_2026_12_26.mat` is a record of the old results, faults included: never remake it to make a test pass. (from Data/README_DATA.md)
- `fcn_INTERNAL_clearUtilitiesFromPathAndFolders` deletes `Utilities/`; its call is switched off by `if 1==0`. (from script_demo_Timespace.m)

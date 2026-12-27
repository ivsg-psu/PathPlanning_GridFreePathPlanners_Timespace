# Decisions: Timespace
<!-- Kit v0.9. Append-only: add entries at the bottom; never edit an old one. To change a decision, add a new entry that says "supersedes D###". Decisions in the words of the person who made them. -->

## Entry format

```
## D### · YYYY-MM-DD HH:MM ET · <who decided>
<What was decided.>  ← <Q-ID or S-ID it answers, if any>
Why: <reason>
Affects: <W-IDs, files, skills>
```

---

## D001 · 2026-12-26 · Sean Brennan (sbrennan@psu.edu)
Set up this repo from Claude_BrennanStarterKit with profiles core, matlab.
Why: uniform behavior across projects.
Affects: CLAUDE.md, .claude/, Documents/Claude/.

## D002 · 2026-12-26 21:32 ET · Sean Brennan (passed on by the Kit's session)
"Yes, GO on set up the Timespace repo now, with code TMSPC and icon ⏳". The timespace functions staged in BoundedAStar get this repo of their own.  ← Kit Q343 A
Why: they serve several planners, not BoundedAStar alone (REQ_BoundedAStar_W031).
Affects: W001, W002.

## D003 · 2026-12-26 22:15 ET · Sean Brennan
Answers to Q001 to Q007 and Q009, all (A), with one addition: Q006 "(A) and (B) but investigate if additional dependencies are really needed."
- Q001: no file here is off limits to Claude.
- Q002: the three goals stand.
- Q003: any units, as long as all inputs agree; the plots name none.
- Q004: Templates' examples come out.
- Q005: optional inputs by position and by name.
- Q006: the README text and images move, and the four studies too.
- Q007: no MapGen.
- Q009: the shorter names stay.
Affects: W002, W005.

## D004 · 2026-12-26, asked 22:42 ET · Sean Brennan (clicked in the Kit's chat, passed on by the Kit's session)
Q010 (A): the four leftover Templates files come out of `Documents/`.
Why: the originals are in Templates.
Affects: W002, W007.

## D005 · 2026-12-27, asked 01:38 ET · Sean Brennan
Q011 (A): Claude may download VGraph_v2026_12_26 with IVSG's installer, with the libraries it needs (354 MB in all), into Claude's work folder, to test the four studies.
Why: the studies call VGraph's 3D visibility graph.
Affects: W006.

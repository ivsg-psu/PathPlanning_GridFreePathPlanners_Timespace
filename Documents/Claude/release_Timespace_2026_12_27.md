# The release Timespace_2026_12_27: evidence

The first release (W004). The release notes are in README.md, "Release notes".

1. **Release check:** passed on 2026-12-27 at 1:48 AM: `fcn_DebugTools_testRepoForRelease` (DebugTools_2026_12_24), 209 of 209 test sections, no warnings about dependencies or the revision history. Run on a copy of the tracked files without `.git`; after it, only this file and the other records in `Documents/Claude/` changed. The four studies, which it does not cover, were run by hand with VGraph_v2026_12_26 the same night: same routes as before the switch to VGraph.
2. **Known bugs:** none open. B001 to B009 are fixed, each with a test.
3. **Planned changes:** none that change names, inputs or results.
4. **Template:** v1.10 (2026-12-24), the release that Templates had when this repo was copied from it on 2026-12-26. Whether a newer one is out was not checked: the Templates folder is not approved for this repo's sessions.
5. **Clean install:** passed on 2026-12-27 at 1:45 AM: the tracked files alone in an empty folder, only MATLAB on the path; `script_demo_Timespace` installed nothing, and Demo 1 played to its last panel. VGraph was installed for the studies with the lines in `Studies/README.md`.
6. **Still open:**
   - L001, a proposed rule for the kit (test sections that stand alone); nothing to do in this repo.
   - REQ_Timespace_W003 to BoundedAStar: no receipt yet. It asks for nothing before this release.
   - Two to-do notes that came with the template's demo functions (`fcn_Timespace_demoPanels`, `fcn_Timespace_demoMenu`): moving them to a repo of their own is Templates' idea, not planned here.

**Not checked:** installing from GitHub's own ZIP file of the release, which exists only after it; Demo 1 on a real screen since its axes got units (Sean passed it before that, and only text changed); any MATLAB release other than R2025b, or a Mac or Linux computer.

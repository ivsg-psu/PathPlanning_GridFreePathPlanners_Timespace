# Handoff — 2026-12-26
Was doing: applied Sean's answers (D003): README, main demo, the movingWall demo, the four studies; Templates' examples out (W002, W005: finished).
Where the code came from: BoundedAStar, branch claude/2026-12-26-after-release, commit dd374e3: functions from Functions/ToVisibility3D/, studies from Studies/, two maps from Test_Fixtures/, nine pictures from Images/.
Branch: claude/2026-12-26-kit-add (setup and move-in). Pushed; no merge asked for. Commits: see git log.
Files touched (uncommitted): none
Running now: nothing
Next step: when VGraph's release with the 3D functions is out, switch the four studies to it (W006); then, with T001 passed, fix one comment (W007) and prepare the first release (W004; skill merge-and-release). The Kit's session asks Sean T001; until the answer, keep this branch checked out and the demo's files unchanged.
Open questions: none
Waiting on the user: T001
Gotchas found this session: three studies use several GB of memory each; run them one at a time. They call BoundedAStar's copy of the 3D visibility graph until VGraph has a release with it (W006). VGraph's new name and inputs are in work_queue.md, Item notes, W006. REQ_Timespace_W003 (the nine faults) is in BoundedAStar's mailbox.
Not checked: the demo on a real screen (only hidden runs); the release check of the main demo (it downloads DebugTools).
Commit message ready: none
Context not carried over: Claude's scripts for the comparisons are in the work folder Project_Timespace\scratch.

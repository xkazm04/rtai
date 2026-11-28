# n33 fight 04h go (session 15, 05:08): where and when

Your brief is `C:/Users/kazda/kiro/gtai-wt/n23-street/evidence/briefs/n33-fight-04h-held-fix.md`: read it all. This file
names the worktree, the clock and the Godot rule; where they differ, THIS file wins.

- Worktree `C:/Users/kazda/kiro/gtai-wt/n33f-03i`. First: `git switch -c n33-fight-04h-b n33-fight` (the lane head,
  `f0aa24aef` or newer; it carries the 04b merge). Never touch another worktree.
- **Godot gate:** another builder of this lane holds the lane's second Godot until about 05:47. Do NOT start Godot
  (no `--import`, no tests, no check.mjs, no probe) until the file
  `C:/Users/kazda/kiro/gtai-wt/n23-street/build/n33/s15/godot_slot_04h.txt` exists (poll every 60 s with a plain
  file check). Until then: read the cause files, write the code and the new tests, run `node tools/lint/lint.mjs`
  (no Godot? if lint needs Godot, wait) and gdformat on your files. When the file appears: `--import` once, then tests.
- Clock: now 05:08. Code commit started by **06:05**; hard stop **06:22**: report and END (never end with a commit in
  the hook). If short of time, part 3 (plasma) and the gauntlet take are dropped; parts 1, 2, 4 (the hold table),
  5 (tests, load_all) and 6's 64 px/m strip are the bar. Mutate only if before 06:10.
- Machine law as in the brief (`APPDATA`, `GODOT_BIN`, one Godot, `--position 0,1440`, close your PIDs).

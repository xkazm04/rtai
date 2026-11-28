# n33 fight 04c-b: the gun kick in play (take), machine pistol weight, chest read at facing 90 (item 4)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md` first.
**Unattended: never ask, decide and go on.** Hard stop **45 minutes** from your start: report and END.
Commit each part as its checks pass (pathspec only, log `build/n33/04c-b/commit.log`; the hook takes up to 12 min, wait
for it; never END with a commit in the hook). Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook.

## Where
Worktree `C:/Users/kazda/kiro/gtai-wt/n33f-04c`, branch `n33-fight-04c` (04c gun kick, off `96b084748`). Read
`evidence/n33-fight/04-moves/04c.md` there (the design, the table, what is left). Never touch other worktrees.
**Step 0 (by +8):** `git merge --no-ff n33-fight` into `n33-fight-04c` (the lane head carries 03j/03k/03m/03n-b
and the newest take tool). Conflicts: `tools/debt/baseline.json` -> `node tools/debt/merge_baseline.mjs`, commit, then
`node tools/debt/debt.mjs --update` (a rise from `rivet_frames.gd` 202 lines: `--accept-regression="n33 fight 04c kick"`).
Godot `--import` once, `node tools/tests/run_unit.mjs --changed` green, then commit the merge.

## Do
1. `rivet_lean.gd` SNAP machine_pistol 0.16 -> 0.18 (the 270 bar: >= 4 px). Re-run its row of the 04a probe
   (`04c.md` gives the command) at 270, quote it.
2. Facing 90: add a chest reading to the probe (`move_reading.gd`: his axis at 0.6 h through the posed card vs the
   unposed card, the same maths as the kick reading) and report pistol + hand cannon at 90 (expected 5.1 / 8.7 px by
   code). Bar: >= 4 / >= 7 px at the chest. Table row in `04c.md`.
3. **Take in play (the point of this call):** `node tools/fight_n33/gauntlet_take.mjs` (read its header) on the
   gauntlet with the bot, default wheel controls, 32 px/m: find a seed (try 1-10, read the take log for the bot's
   pick and its shots) where Rivet holds a pistol-class gun or the hand cannon and fires for 15+ s on screen. Before =
   the same build with `GTAI_TAKE_NO_SNAP=1` (the n17 tip alone), after = default; same seed, same ticks. Side by side
   1920x1080, each half cropped around Rivet at 2x (he must be large enough to see the body throw back), 15-25 s, to
   `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/gun_kick_32_before_after.mp4`; ffprobe the duration; delete
   raw .avi. One 64 px/m still `gun_kick_64.png` (a shot frame, after). Read 5 frames around shots yourself: does
   the body throw back on the shot in the after half and not in the before? One honest sentence into `04c.md`.
4. Tests: extend `test_rivet_kick.gd` if the weight table moved; `run_unit --changed` green; mutate is done (86.7 %).

## Owned files (allowlist)
`project/features/characters/rivet_lean.gd`, `rivet_frames.gd`, `project/dev/fight_n33/**`,
`project/tests/unit/test_rivet_kick.gd`, `test_rivet_lean.gd`, the merge itself, `tools/debt/baseline.json` (tool
only), `evidence/n33-fight/04-moves/04c*`, `build/n33/04c-b/**`, `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/**`.
Forbidden: locomotion (`rivet_motion.json`, walk/run cells), `features/combat/ai/**`, `souls/**`, `boot/prologue/**`,
`docs/decisions.md` (the DECISION line stays in `04c.md`). Other path: stop, NEED in your report.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at
a time, repo tools only; windowed at `--position 0,1440`; close what you start by PID. Fix lint and format findings in
your own edit and go on.

## Report: commits, the 270 and 90 rows, film path + duration, still, look sentence, tests, what is left. END.

## Addendum (session 15, 05:02): lessons from the last two takes
- Always pass `--scratch=build/n33/04c-b/take-<arm>` and keep `--frames` <= 2500 (the AVI breaks at 2 GB, ~2500 frames at
  1080p): pick a seed where Rivet fires a pistol-class gun or the hand cannon BEFORE tick ~2000 (wave 1-2). Probe the
  seed first with a short headless/plain run and its take log, not with a full movie.
- Delete each raw `.avi` as soon as its mp4 is encoded (disk: C: had 9 GB free on 2026-11-27).
- Order if time runs short: Step 0 merge -> 3 (the take) -> 1 -> 2. The take is the point of the call.
- Hard stop 05:47; last commit started by 05:35.

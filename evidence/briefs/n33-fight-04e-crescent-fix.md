# n33 fight 04e: the katana crescent reads at 32 px/m, on the cut side; then 04b is mergeable (items 2 + 4)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md` first.
**Unattended: never ask, decide and go on.** Hard stop **55 minutes** from your start: report and END.
Commit each part as its checks pass (pathspec only, background, log `build/n33/04e/commit.log`, poll; hook up to
12 min; never END with a commit in the hook). Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook.

## Where
Worktree `C:/Users/kazda/kiro/gtai-wt/n33f-04b`, branch `n33-fight-04b` (= 02c/02e crescent + 04b katana wind-up,
39 commits behind `n33-fight`). Never touch `n23-street` (Astra works there) or other worktrees.
**Step 0 (by +10):** `git merge --no-ff n33-fight` into `n33-fight-04b`. Conflicts known: `project/dev/fight_n33/moves/move_street.gd`
(take n33-fight's version: `git checkout --theirs`... careful: in a merge INTO 04b, "theirs" = n33-fight), and
`tools/debt/baseline.json` (`node tools/debt/merge_baseline.mjs`, then after the commit `node tools/debt/debt.mjs --update`;
a dev_loc rise from probes: `--accept-regression="n33 fight 04e merge: dev probes"`). Run Godot `--import` once, then
`node tools/tests/run_unit.mjs --changed` green before the merge commit. The take tool needs n33-fight's
`tools/fight_n33/gauntlet_take.mjs` (`--blade-primary`, `--target-wave`, `--scratch`): it arrives with this merge.

## Cause (read it): `evidence/n33-fight/04-moves/04e-cause.md` (on this branch); finding: `04d.md`
At 32 px/m the crescent is a thin arc ~50 px for 3-4 frames (old swoosh ~100 px, 7 frames): it flickers; on swing 2
it trails on the far side from the cop (`RivetSwipeTip.trail_of` `rivet_swipe_tip.gd:71-72` trails toward the
wind-up tip by the short way, ignoring the sim's swing side).

## Do: levers 1-3 of the cause file (4-5 only if the bars miss)
1. Trail on the sim's swing side always (`lead - signf(a1 - a0) * span`), the wind-up tip only shortens.
2. `TAIL_A` 0.0 -> ~0.5 (`rivet_swipe_view.gd:34`); 3. `LEN_K` 0.15 -> ~0.25 (`rivet_swipe_tip.gd:19`). Tune.
First add a per-frame print-free probe (or reuse `project/dev/fight_n33/moves/move_measure.gd`) that records per
tick: crescent visible (alpha > 0.2 px count), arc length px, max thickness px, side (sign vs the hit side) at 32 px/m.
Bars at 32 px/m, katana, facings 0/90/180/270 (+ swing 2 of `04d`'s seed-15 window): visible >= 6 frames; arc
length >= 80 px; thickness >= 3 px over >= half its length; on the hit side in 100 % of swings; and 02e's shape bar
holds (no band wider than the swept tip path + 0.14 m: no paper-flag fan; Read the frames).
Tests: unit tests for the side rule and the tail alpha (extend `test_rivet_swipe_frame.gd` / `test_rivet_swipe_reach.gd`);
`run_unit --changed` green; lint clean (fix lint and format findings in your own edit and go on); mutate
`rivet_swipe_tip.gd --max=15 --lines=<changed> --tests=test_rivet_swipe_frame,test_rivet_swipe_reach`, quote it.
LOOK before the commit: a 64 px/m and a 32 px/m strip of one katana swing, Read them, copy to `evidence/n33-fight/04-moves/04e/`.
Take: `node tools/fight_n33/gauntlet_take.mjs --blade-primary --seed=15 --target-wave=1 --ppm=32` same window as 04d
(04d.md names it), before = `n33-fight` at the merge (temp worktree via `git worktree add` + `node tools/dev/wt_init.mjs
<dir> --donor=C:/Users/kazda/kiro/gtai-wt/n33f-04b`, removed after), after = your commit, side by side 1920x1080,
15-25 s, the halves cropped around Rivet at 2x (so a viewer sees the blade: 04d's native crops were too small to judge),
to `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/katana_swing_32_before_after.mp4` (replace 04d's); ffprobe;
delete raw .avi. `04e.md`: the bar table before (04d numbers) | after, film path + duration, one honest sentence.

## Owned files (allowlist)
`project/features/player/rivet_swipe_tip.gd`, `rivet_swipe_view.gd`, `melee_smear_view.gd`,
`project/features/characters/rivet_thrust.gd`, `rivet_strike.gd`, `project/dev/fight_n33/**`, tests
`project/tests/unit/test_rivet_swipe_*.gd`, `test_rivet_thrust*.gd`, `test_melee_sweep.gd` (+ `.uid`), the merge
itself, `tools/debt/baseline.json` (tool only), `evidence/n33-fight/04-moves/04e*`, `build/n33/04e/**`,
`C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/**`. Forbidden: locomotion, `features/combat/ai/**`, `souls/**`,
`boot/prologue/**`, `docs/decisions.md` (DECISION line into `04e.md`). Other path: stop, NEED.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at
a time, repo tools only; windowed at `--position 0,1440`; close what you start by PID.

## Report: commits, bars table, look sentence, film path + duration, tests, mutate, what is left. END.

## Session 10 amendment (22:45): Godot slot
The lane's two Godots are taken now (the gate, pid 9016, and Astra in n23-street). Until the file
`C:/Users/kazda/kiro/gtai-wt/n23-street/build/n33/s10/slot_04e.ok` exists, run NO Godot (no `--import`, no
`run_unit`, no check.mjs): do step 0's git merge and conflict resolution (do not commit the merge yet), read the cause,
write the lever code and the tests. Poll for the slot file every 2 minutes (it is written when the gate ends, about
23:10-23:20). Then `--import`, `run_unit --changed`, commit the merge, then the levers, probe, strips, take.
Hard stop 23:58 whatever happens: commit what passes, report and END. Commit the merge by 23:30.

# n32-g09d (ground lane, item 4 cops): commit the S/N walk (lever B) with its two test expectations re-baselined

Builder in `C:\Users\kazda\kiro\gtai-wt\n23-controls` (branch `n32-ground`). Read `AGENTS.md`. `date +%H:%M` at start. **Start the commit by +18 min and never later than 05:52 local; hard stop report and END at 06:05 local.** If the commit hook is still running at 06:05, report that (do not kill it).

## State (read first, 5 min max)
- `evidence/n32-ground/g09_walk.md` (g09b, g09c sections) and `build/n32/g09d/cause.md` (cause of the two reds: both are test expectations built on the old registration; idle never reaches lever B, `street_cop_walk.gd:172-173`).
- Patch: `build/n32/g09c/g09c.patch` (6 paths incl. new `test_street_patrol_step.gd` + `.uid`): `git apply --binary build/n32/g09c/g09c.patch`, then copy `build/n32/g09/part_b/cop_patrol_planted8_armed_walk.png` over `project/features/characters/art/view/p70/cop_patrol_planted8_armed_walk.png` (LFS: the patch holds only the pointer). Check the png is a real image (`file` / size > 100 KB), not a pointer.

## The job
1. Apply as above. `project/tests/unit/test_cast_patrol_feet.gd`: at lines ~98 and ~104 set the reused card to the side column (`card.frame_coords.x = StreetPatrolPose.SIDE_COLUMN` before the plants, cause.md option 2: E is bit-identical to HEAD, the reuse contract stays tested, S/N is covered by `test_street_patrol_step.gd`); in `_mid_stance_misses` keep the real sole height for step columns (`StreetPatrolPose.steps(...)`) instead of zeroing it, so the expectation follows the share 0.25 registration. Do NOT widen any tolerance.
2. `node tools/tests/run_unit.mjs --select=test_cast_patrol_feet,test_street_patrol_step,test_street_cop_walk` green, then `node tools/tests/run_unit.mjs --changed` (expect FULL; `test_audio_driving` is a known flake, re-run alone if it fails). `node tools/gate/quick.mjs`: its Godot parse check is known to fail on `cut_rig.gd` dependants on HEAD too (g09c): quote the line, do not chase it.
3. Commit with a pathspec (sheet, `.import` if changed, `street_patrol_pose.gd`, `street_patrol_anchors.gd`, `tools/art/cast_patrol_soles.py`, `test_street_patrol_step.gd` + `.uid`, `test_cast_patrol_feet.gd`): `n32 ground g09d: p70 patrol walk S/N redrawn with a step, share 0.25, contact on the stance point: slide 22 -> 5.5, head 3.5, disc 9.7 px at 32 px/m`. If the hook fails on `tools/film/kill_reel_*.break.test.mjs`, run a Godot `--import` and commit again; never skip the hook.
4. Append a `## g09d shipped` section to `evidence/n32-ground/g09_walk.md` (commit, tests, the two expectation changes and why) and commit it with a pathspec.
5. Report: commits, test counts, what you could not do. END.

## Repo law (binding)
- Before EVERY Godot run: `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ground`. Lane lock `build/n31-godot.lock`: repo tools take it; for your own chains create it exclusively with `g09d <pid>`, remove only YOUR lock; if the create fails, stop the chain and wait; never rm a lock you did not create. Godot only through repo tools; windows `--position 0,1440`. Delete any `project/override.cfg` a run leaves.
- Commit ONLY with a pathspec. No `git add -A/./-u`, stash, amend, rebase, `reset --hard`, `commit -a`. Fix lint/format in your own edit and go on. Files <= 300 lines (soft 200: `street_patrol_pose.gd` is at 198 in the patch, keep it there), functions <= 40 lines.
- Allowlist: the six patch paths, `project/tests/unit/test_cast_patrol_feet.gd`, `evidence/n32-ground/g09_*`, `build/n32/g09*/**`. No `docs/decisions.md` (the director adds the line). Forbidden: `project/features/combat/**`, other lanes' worktrees, `main`. Any other path: stop, report a NEED.

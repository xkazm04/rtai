# Brief b43b (foes n33): finish b43 parts A and B (code already in the tree), commit, mutate

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first, then the original brief `evidence/briefs/b43-ring-static-pose-pins.md` (parts A and B only; part C is CUT).
Hard stop 35 minutes after launch: report and END. Start the first commit within 8 minutes.

A previous builder died before committing. Its uncommitted edits are in the tree and are yours to verify and commit:
- `project/features/combat/squad/foe_walker_view.gd` (`ring_strokes()` static, `danger_ring()` loops over it) +
  `project/tests/unit/test_foe_walker.gd` (`test_ring_strokes_are_ink_then_vermilion_core_at_the_scaled_centre`).
- `project/tests/unit/test_street_patrol_step.gd` (`_eased`, `test_landing_eases_by_exactly_one_ease_step_per_continuous_call`,
  `test_roll_keeps_the_support_point_fixed`).

Other dirty files in the tree belong to a running Astra builder (`foe_sig_pair*.gd`, `foe_sig_row.gd`, `enemies.json`,
`enemies.schema.json`, `test_foe_sig*.gd`, JOURNAL.md, REPORT.md): NEVER stage, edit, or revert them. Commit only with pathspec.

Steps:
1. `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes`, `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
   `node tools/tests/run_unit.mjs --select=test_foe_walker,test_street_patrol_step` green. If a test fails, fix the test
   (not the product), keeping the brief's intent. Check gdformat/gdlint on the three files (`node tools/lint/lint.mjs` may
   be red from Astra's in-progress files: judge only your three files).
2. Hand-apply each mutant from the brief part B (l.~186 `placed.origin -= roll * ink.y` -> `+=`; l.~189 `ppm * LANDING_EASE`
   -> `/`) in `project/features/characters/street_patrol_pose.gd`, run `--select=test_street_patrol_step`, show the new test
   fails, REVERT exactly (check `git diff --stat project/features/characters/street_patrol_pose.gd` is empty after). Same
   for the ring: change `RING_INK_PX` use to `RING_CORE_PX` in `ring_strokes`, show the test fails, revert.
3. Two commits (pathspec; message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`;
   the hook can take ~12 min; if the hook fails on `tools/film/kill_reel_*.break.test.mjs`, run a Godot `--import` and
   commit again): (a) `foe_walker_view.gd` + `test_foe_walker.gd`; (b) `test_street_patrol_step.gd`.
   If the hook fails because of Astra's dirty files (lint on files you did not touch), report it and stop: do not touch them.
4. Mutate after the commits:
   `node tools/mutate/mutate.mjs --file=project/features/combat/squad/foe_walker_view.gd --lines=<ring_strokes + danger_ring lines> --max=10 --tests=test_foe_walker`
   and `node tools/mutate/mutate.mjs --file=project/features/characters/street_patrol_pose.gd --lines=180-198 --max=15 --tests=test_street_patrol_step`.
   Quote killed/(killed+survived) each.
5. Append "Mutate after the static (b43b)" to `evidence/n33/foes/item2/ring/ring.md` and "Mutate (b43b)" to
   `evidence/n33/foes/item3/cop_diag_film.md` (scores, survivors with line and mutant, hand-mutant runs). Commit those two.

One Godot of yours at a time (Astra runs one more in this tree). Free only PIDs you started. No stash, amend, rebase,
`add -A/./-u`, reset, push. Owned files: the three code/test files above (and `street_patrol_pose.gd` only for the
hand-mutant, reverted), the two evidence md files, `build/**`. Anything else: stop and report a NEED.

Final report: commits, test runs, hand-mutant runs (fail/pass), the two mutate scores and survivors, what you could not do.

# n33 fight 03x-a (Astra): a gun hit knocks a human back one way, eases him back, and weighs by the gun (item 3)

Worktree `C:/Users/kazda/kiro/gtai-wt/n33f-04b` (a free fight worktree; its branch `n33-fight-04e-c` is merged). Setup:
`git status --short` (tracked edits: stop and report), `git switch -c n33-fight-03x n33-fight` (note the hash),
`"$GODOT_BIN" --headless --path project --import` once. Read `AGENTS.md`.
**Unattended: never ask, decide and go on.** Hard stop 60 minutes from your start; commit the code by +25 (pathspec only:
`git add <paths>` then `git commit -m "..." -- <paths>`; the hook takes up to 12 min, wait; never END with a commit in the
hook; never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook; when the hook fails on
`tools/film/kill_reel_*.break.test.mjs` run `--import` and commit again). Fix lint and format findings in your own edit
and go on. `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`;
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at a time
(a Claude sub-agent may hold the lane's other one). `mem-budget: waiting` = wait. Windowed runs `--position 0,1440`.

## Cause (read all): `C:/Users/kazda/kiro/gtai-wt/n23-street/evidence/n33-fight/03-matrix/03x-cause.md`
All five light guns (pistol, machine pistol, assault rifle, gatling, gloria) play the same `flinch` on a human (0.24 s,
0.25 m drawn, 12-tick hit cell, the same tilt): nothing in the view scales with weapon weight. The drawn knock peaks at
+2 and is back to 0 by +12 while the sim shove is still drifting, so the body moves BACK toward the shooter (net
20 -> 18 -> 11 px at 64 px/m) in the window where the cell snaps straight to the aim drawing: the "pops back" of the
matrix (reaction 1 on 20 cells).

## Do (view only: no sim change, no digest move; the old read stays one data value away)
1. L1: the drawn knock hands over to the sim body and never reverses: record the rig position at `HumanReact.play`; in
   the flinch draw `off = dir * max(0, travel*env - moved_along_dir)` with env: attack 2 ticks, hold to the end of the
   hit cell (12-15), release over 10; flinch `len_s` 0.24 -> 0.42 (`human_reactions.json`). Files:
   `project/features/combat/react/human_react.gd`, `react_pose.gd` (`:49-54`, `snap` `:169-172`).
2. L2: per-weapon weight `react_k` (where the table pattern fits best: `human_reactions.json` `weapon_k` or
   `hit_feel.json` `weapons` rows, + schema) applied in `ReactLink.apply` after `_wound` (`react_link.gd:124`) to
   travel, snap and length; flinch `snap_m` 0.10. Start: machine pistol 0.7, gatling 0.8 per round (a burst restarts
   it), pistol 1.0, assault rifle 1.1, gloria 1.4 (hold 18 ticks). Tilt scales with it through a `lean_k` read of
   `StreetWalkerHit.LEAN` (`project/features/characters/street_walker_hit.gd:105`; the director's DECISION: the hit
   pose's lean is a hit drawing, so fight's): gloria up to 12 deg. Do NOT route gloria through `weapon_wound` (it stamps
   a plasma scorch, `react_link.gd:157-159`).
3. L3 (fight part): during the first 70 % of a flinch the rig drops `aiming`/`gun_out` the way `_stagger` already does
   (`react_pose.gd:94-96`), so the patrol cop and SWAT show the lowered gun before they aim again. Cast-card humans
   (contractor, rocket trooper; `cast_card_pose.gd`) are foes' files: do NOT edit; write a `NEED foes` line with the
   exact lines in `03x-a.md`.
4. Tests (GUT, `project/tests/unit/test_gun_knock.gd` + `.uid`): net drawn+sim position along the hit never decreases
   from contact to the end of the cell; eased release (no tick-to-tick step > 3 px at 32 px/m from the cell end to +24);
   machine pistol < pistol < gloria peak travel and tilt; the riot `shield` family and the melee families untouched; a
   `react_k` of 1 with `len_s` 0.24 gives today's offsets. `node tools/tests/run_unit.mjs --changed` (over 15 min:
   `--select` of the react tests, say so); `"$GODOT_BIN" --headless --path project -s res://tests/load_all.gd` 0 failed;
   `node tools/lint/lint.mjs`. COMMIT ("n33 fight 03x-a: ...").
5. Bars on the matrix: `node tools/fight_n33/react_matrix.mjs` (README; `--rev`, weapon/kind filters) for pistol,
   machine_pistol, gatling, gloria x patrol_cop, swat, contractor, rocket_trooper at 64 px/m, before (`--rev=<base>`) and
   after, into `build/n33/03x-a/{before,after}/`. Measured: peak drawn knock at 32-equivalent pistol >= 8 px, gloria >=
   11 px; the body never moves toward the shooter before +12. Read the cells yourself and score reaction 0-3 with the
   rubric of `C:/Users/kazda/kiro/gtai-wt/n23-street/evidence/briefs/n33-fight-03s-score-before.md` (target >= 2 on patrol
   cop and SWAT). Write `evidence/n33-fight/03-matrix/03x-a.md` (numbers, cells read, scores, a DECISION line for the
   director, the NEED foes line) and a 64 px/m before | after still (pistol on patrol cop)
   `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/gun_knock_64.png`. COMMIT the evidence.
6. If time is left: the take (`node tools/fight_n33/gauntlet_take.mjs`, ALWAYS `--scratch=<dir under build/n33/03x-a/>`)
   on a seed where Rivet shoots cops with a pistol in waves 1-3 (before tick ~4000; find it with a headless probe first),
   before (a temp worktree at the base, or the data values set back: say which) | after, same seed and ticks, 15-25 s,
   halves 2x, 32 px/m -> `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/gun_knock_before_after.mp4`; ffprobe;
   delete raw .avi. Then mutate `project/features/combat/react/react_pose.gd --max=14 --lines=<changed lines>
   --tests=test_gun_knock` (15 min budget). Commit.

## Owned files (allowlist)
`project/features/combat/react/**`, `project/features/characters/street_walker_hit.gd` (the `LEAN` read only),
`project/data/tables/human_reactions.json`, `project/data/tables/hit_feel.json` (a `react_k` field only) and their
schemas, `project/tests/unit/test_gun_knock.gd` (+ `.uid`), tests that pin the flinch family (keep them green; say which
moved), `tools/fight_n33/**` (a filter option + test if missing), `evidence/n33-fight/03-matrix/03x-a*`,
`build/n33/03x-a/**`, `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/**`.
Forbidden: `features/combat/ai/**`, `squad/**`, `cast_card_pose.gd`, every `*_card_view.gd`, `project/dev/gauntlet/**`,
`souls/**`, `boot/prologue/**`, `fight_shove.gd` and every sim number, `docs/decisions.md`, JOURNAL/REPORT/briefs. Any
other path: stop and report a NEED.
Report: base, commits, numbers against the bars, cells read and scores, the still, the take, tests, load_all, lint,
mutate. END.

# n33 fight 03y-a: the matrix sees the whole death; the rocket blast stops hiding its victim; flames read on metal (item 3)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Worktree: the director names it, on a new branch off
`n33-fight` (`git switch -c n33-fight-03y <head>`; `--import` once). Read `AGENTS.md`, `tools/fight_n33/README.md`.
**Unattended: never ask, decide and go on.** Hard stop 50 minutes from your start; commit each part as its checks pass,
part 1 by +15 (pathspec only: `git add <paths>` then `git commit -m "..." -- <paths>`; the hook takes up to 12 min, wait;
never END with a commit in the hook; never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook; when the
hook fails on `tools/film/kill_reel_*.break.test.mjs` run `--import` and commit again). Fix lint and format findings in
your own edit and go on. `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`;
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot of yours at
a time. `mem-budget: waiting` = wait. Kill only your own PIDs. Windowed runs `--position 0,1440`.

## Cause (read all): `evidence/n33-fight/03-matrix/03y-cause.md`

## Do
1. Harness (an honest measure first): the reaction matrix's kill strip gets two more columns at kill +70 and +90 ticks
   (`project/dev/fight_n33/matrix/**`, `tools/fight_n33/**`; keep the old columns; update its test and README). COMMIT.
2. Rocket blast (view only, `project/features/combat/weapons/weapon_fx_art.gd:10,149-171` or wherever the blast card
   lives): frames 0-1 sized off a fixed core radius 1.2 m (not the 3.5 m splash; the splash ring may stay as a thin
   outline), frame ticks `[0,2,5,15,25]`. Bar at 64 px/m: the victim's body visible (>= 60 % of its silhouette pixels not
   covered by the card) from +2 on.
3. Flames on metal (view only): a burning machine's flames (`fight_areas.gd:147-151`, drawn under the actors at
   `fight_areas_art.gd:33-34`) also draw over its card, the way humans get theirs (`shock_arcs_view.gd:93`): reuse that
   path for machines, amber (fire). Burn-char timings `kill_char_fx.gd:123-131`: `stand_ticks` 55 -> 30,
   `crumble_ticks` 75 -> 45. Check with one scenario replay that no digest moves (if one does: revert that value and
   say so).
4. Tests for 2-3 (GUT, `project/tests/unit/test_blast_flame.gd` + `.uid`): blast core radius and ticks; a burning
   machine gets an over-card flame; char timings. `node tools/tests/run_unit.mjs --changed`, load_all 0 failed, lint.
   COMMIT.
5. Bars: `node tools/fight_n33/react_matrix.mjs --rev=<commit>` on rocket_launcher and flamethrower x all kinds and
   chainsaw x the humans at 64 px/m, before (`--rev=<base>`, with the new columns: re-run the base with your part-1 tool;
   say how) and after into `build/n33/03y-a/{before,after}/`. Read the cells yourself and re-score hit/reaction/death
   0-3 with the rubric of `evidence/briefs/n33-fight-03s-score-before.md`; write `evidence/n33-fight/03-matrix/03y-a.md`
   (numbers, cells read, scores before -> after, a DECISION line for the director) and a 64 px/m before | after still
   (rocket on patrol cop) `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/rocket_blast_64.png`. COMMIT.
6. If time is left: mutate `weapon_fx_art.gd --max=12 --lines=<changed> --tests=test_blast_flame` (15 min budget).
   The gauntlet take is a separate call: skip it.

## Owned files (allowlist)
`project/dev/fight_n33/**`, `tools/fight_n33/**`, `project/features/combat/weapons/weapon_fx_art.gd`,
`fight_areas_art.gd`, `shock_arcs_view.gd`, `project/features/combat/kills/**`, `project/features/combat/react/**`,
`project/tests/unit/test_blast_flame.gd` (+ `.uid`), tests that pin those (keep green), `evidence/n33-fight/03-matrix/03y-a*`,
`build/n33/03y-a/**`, `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/**`.
Forbidden: every sim number (`fight_areas.gd` logic, `gib_sim.gd`), `features/combat/ai/**`, `squad/**`, every
`*_card_view.gd`, `cast_card_pose.gd`, `project/dev/gauntlet/**`, `souls/**`, `boot/prologue/**`, `docs/decisions.md`,
JOURNAL/REPORT/briefs. Any other path: stop and report a NEED.
Report: base, commits, the bars, the cells read and score changes, tests, load_all, lint, mutate. END.

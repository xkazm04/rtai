# n33 fight 03v-a: the reaction matrix shows travel again (crop fix + re-score of the melee cells) (item 3 measure)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Worktree: the director names it (on `n33-fight` or a branch
off it). Read `AGENTS.md`, `tools/fight_n33/README.md`. **Unattended: never ask, decide and go on.** Hard stop 45 minutes;
commit each part as its checks pass (pathspec only; the hook takes up to 12 min, wait; never END with a commit in the
hook; never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook). Fix lint and format findings in your
own edit and go on. Machine: `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`;
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at a time.

## Cause: `evidence/n33-fight/03-matrix/03v-cause.md` (read all)
Since `f34c15916` (03h) `MatrixCrop.frame` (`project/dev/fight_n33/matrix/matrix_crop.gd:35-40`) re-centres every melee
column (and blowback kills) on the victim's drawn body, so a body that slides 2.0 m (katana block) or 0.39 m (claw)
looks still, and the claw kill's blood pool and thrown shield leave the frame (death 3 -> 2 on 4 humans, no game change).

## Do
1. Crop: a non-lethal strip anchors every column on ONE ground rect (the first column's frame, grown once to hold the
   body's travel over the strip: union of the body bounds over all columns, capped at 2x side); a kill strip frames the
   union of the body bounds AND the contact point over all columns (halves stay in, pool and shield stay in). Keep native
   resolution (no downscale under 1.0). Tests for the rect rule (pure function, no render) in
   `project/tests/unit/test_matrix_crop*.gd` if the logic can be split pure; else a node test of `tools/fight_n33`.
   `--changed`, load_all, lint. Commit.
2. Re-capture only the melee weapons (katana, claw, chainsaw, electro_baton, plasma_sword) x all kinds with
   `node tools/fight_n33/react_matrix.mjs --label=after-03v --ppm=64 --rev=<your commit>` (its `--weapon`/`--kinds`
   options: read the tool), into `evidence/n33-fight/03-matrix/after-03v/`. Read `katana_riot_cop`, `claw_riot_cop`,
   `claw_contractor`, `claw_swat`: does the travel show now (bar: katana/riot top strip >= 25 px travel by +12 ticks
   at 64 px/m, measured on the cell), do the claw kills show pool + shield again?
3. Re-score by eye with the rubric of `evidence/briefs/n33-fight-03s-score-before.md` ONLY the re-captured cells into
   `scores_after-03v.json` (start from a copy of `scores_after-03n.json`, overwrite only those cells), with a notes file
   listing every changed cell (`weapon/kind h r d before -> after: why`) and the new means (overall, reaction, per kind).
   Commit evidence.
Owned: `project/dev/fight_n33/**`, `tools/fight_n33/**`, its tests, `evidence/n33-fight/03-matrix/after-03v/**`,
`scores_after-03v*`, `03v-a*`. Anything else: stop, NEED. Never stage JOURNAL/REPORT/briefs/decisions.
Report: commits, the bars, the cells read, the score changes and means. END.

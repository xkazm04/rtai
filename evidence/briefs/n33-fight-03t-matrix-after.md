# n33 fight 03t: the reaction matrix AFTER (03i..03n), captured and scored by eye: the owner's before|after sheet (item 3)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`), worktree `C:/Users/kazda/kiro/gtai-wt/n23-street`,
branch `n33-fight`. Read `AGENTS.md` and `tools/fight_n33/README.md`. **Unattended: never ask, decide and go on.**
Hard stop **55 minutes** from your start: commit what you have, report and END. Astra may work in this tree on other
files: commit ONLY by pathspec (`git add <paths>` then `git commit -m "..." -- <paths>`; `index.lock`: wait 30 s,
retry; the hook takes up to 12 min, wait for it). Never stage `JOURNAL.md`, `REPORT.md`, `evidence/briefs/**`. Never
amend/rebase/stash/reset/`add -A`.

## 1. Capture (one Godot process, by +20)
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`;
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`;
`node tools/fight_n33/react_matrix.mjs --label=after-03n --ppm=64 --rev=<REV>` where REV = the commit the director
names at launch (pinned: other builders edit the live tree). 140 cells into `evidence/n33-fight/03-matrix/after-03n/`.
ONE Godot at a time; close what you start.

## 2. Score by eye (no Godot, by +45)
Rubric and calibration: `evidence/briefs/n33-fight-03s-score-before.md` (Read it: the same rubric, the same two
calibration cells). Score what is DRAWN in every `after-03n/cells/<weapon>_<kind>.png` into
`evidence/n33-fight/03-matrix/scores_after-03n.json` (the same keys as `scores_before.json`). Read every cell; do not
copy the before score. Then `scores_after-03n_notes.md`: one line per cell that CHANGED from the before score
(`weapon/kind h r d before -> after: <= 15 words why`), then: mean before -> after (before = 1.45 over 405 scored),
mean per weapon and per kind before -> after, the count of cells with any score under 2 before -> after, the 15
worst cells now, and the patterns still open ("same weapon reads differently on the same kind" counts as a pattern).
Recompose: `python tools/fight_n33/react_matrix_sheet.py evidence/n33-fight/03-matrix/after-03n evidence/n33-fight/03-matrix/scores_after-03n.json`.

## 3. Commit (by +50)
Your paths: `evidence/n33-fight/03-matrix/after-03n/**`, `scores_after-03n.json`, `scores_after-03n_notes.md`.
Copy the two composed sheets to `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/matrix_after_sheet_{1,2}.png`
and the before sheets (`before/sheet_{1,2}.png`) beside them as `matrix_before_sheet_{1,2}.png`.

## Report: the capture's exit line, means before -> after (overall, per weapon, per kind), cells under 2 before ->
after, the 15 worst now, the patterns, the commit. END.

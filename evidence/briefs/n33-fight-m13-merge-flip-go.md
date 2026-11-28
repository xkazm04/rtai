# n33 fight m13-merge-flip-go (Astra, in-tree): merge 04e-c + 05c, then the claw graze on by default

Worktree `C:/Users/kazda/kiro/gtai-wt/n23-street`, branch `n33-fight` (the director's lane head; Claude sub-agents may
commit evidence/briefs/JOURNAL/REPORT here by path: never stage what you did not write). Start with
`git log --oneline -5` and `git status --short`: if your previous call (03q-b) left uncommitted edits of its own files,
commit them only if their checks pass, else leave them and name them. ONE Godot at a time (a sub-agent may hold the
lane's other one). `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`;
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook (up to 12 min; when it fails on
`tools/film/kill_reel_*.break.test.mjs` run `"$GODOT_BIN" --headless --path project --import` and commit again).
Hard stop 60 minutes from your start; commit each part as its checks pass; report and END.

## A. Merge (by +25)
1. `git merge --no-ff n33-fight-04e-c -m "n33 fight: merge 04e-c (katana crescent held at blade height)"`.
2. `git merge --no-ff n33-fight-05c -m "n33 fight: merge 05c (plasma glow back, crescent about the grip; --plasma-wide stays off)"`.
   Conflicts: keep both sides' intent (04e-c owns `rivet_swipe_view.gd`, `rivet_swipe_tip.gd`, `test_rivet_swipe_*`;
   05c owns `melee_smear_view.gd`, `plasma_crescent.gd`, `move_shape.gd`, `test_melee_smear_pins.gd`); JOURNAL.md /
   REPORT.md / evidence add/add: keep `n33-fight`'s side (`--ours`). `tools/debt/baseline.json`: `node
   tools/debt/merge_baseline.mjs`, then `node tools/debt/debt.mjs --update`. Name every conflict in the report.
3. `"$GODOT_BIN" --headless --path project --import`; `"$GODOT_BIN" --headless --path project -s res://tests/load_all.gd`
   (0 failed); `node tools/tests/run_unit.mjs --changed` (report; a merge artefact failure: fix in its own commit
   "n33 fight m13: <what>"); `node tools/lint/lint.mjs`.

## B. `--claw-graze` on by default (by +50) (DECISION fight n33 04g-e, director 03:06: bars met at 2.25 m, untouched 8 <= 12,
unanswered 14 <= 25 under the reaction rule, the flinch reads in `04-moves/04g-d/graze_829_target_10.png`)
1. Flip the default in `project/features/player/claw_graze.gd` so the graze is on unless the run passes `--claw-graze=off`
   (or the flag's existing off form; keep the replay header recording it: `project/core/replay/replay_log.gd`, 06b's
   SIM_FLAGS; a tape recorded before the flip must still replay as recorded: test it). Update the dev readers
   (`move_measure.gd`, `move_street.gd`, `plasma_take.gd`) only if they break. Update the `KNOWN_FLAGS` comment line 78
   (text only).
2. Tests: `test_claw_graze.gd` to the new default (on, and off with the flag). The graze is 0 damage and 0 sim metres:
   run `"$GODOT_BIN" --headless --path project -s res://tests/run_scenarios.gd` and the replay checks; if a digest or a
   pinned replay moves, re-pin it and write the dated line (item 04g-e moved digest X) in your report. `--changed`,
   load_all, lint. Commit ("n33 fight 04g-e: the claw graze is on by default").
3. Append ONE line to `docs/decisions.md` (nobody else appends during your call):
   `- [2026-11-28] DECISION fight n33 04g-e: the claw graze (a no-damage flinch or spark on a body the painted pincer
   reaches beyond the hit reach, band 2.25 m) is ON by default; untouched swings 39 -> 8, unanswered under the reaction
   rule 14 (30 waves); off with --claw-graze=off. Rejected: raising the claw's hit reach to the drawn ~1.85 m (a DPS change).`
   (adjust the off form to the real one). Commit it with the flip or alone.
Owned: the merge, `claw_graze.gd`, `test_claw_graze.gd`, `launch_args.gd` line 78 comment, `replay_log.gd` (only if
needed), the three dev readers, pinned digests the flip moves, `docs/decisions.md` (one line), `tools/debt/baseline.json`
via the tool. Anything else: stop and report a NEED.
Report: merge hashes + conflicts, load_all, --changed, lint, the flip commit, digests moved, the decisions line. END.

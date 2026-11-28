# n33 fight m13: pre-merge 04e-c + 05c off the lane head (worktree, no product edits beyond conflict resolution)

Worktree `C:/Users/kazda/kiro/gtai-wt/n33f-04b`. Unattended: never ask, decide and go on. Hard stop 35 minutes from
your start: report and END. Never amend/rebase/stash/reset/`add -A`/`commit -a`; stage per path.

Machine law: `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`;
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot of yours
at a time (Astra holds the lane's other slot). `mem-budget: waiting` = the machine is full, wait. Kill only your own PIDs.

1. `git status --short` must show no tracked change (untracked evidence is fine). If tracked edits exist, STOP and report.
2. `git switch -c n33-fight-m13 n33-fight` (the lane head at this moment; note its hash).
3. `git merge --no-ff n33-fight-04e-c -m "n33 fight: merge 04e-c (katana crescent hold at blade height)"`, then
   `git merge --no-ff n33-fight-05c -m "n33 fight: merge 05c (plasma glow back, crescent about the grip, flag stays off)"`.
   A conflict: resolve it keeping both sides' intent (04e-c owns `rivet_swipe_view.gd`/`rivet_swipe_tip.gd` and its
   tests; 05c owns `melee_smear_view.gd`, `plasma_crescent.gd`, `move_shape.gd`, `test_melee_smear_pins.gd`); in a
   JOURNAL.md / REPORT.md add/add conflict keep `n33-fight`'s side (`git checkout --ours`). Name every conflict in the report.
   The pre-commit hook can take up to 12 min: wait for it; if it fails on `tools/film/kill_reel_*.break.test.mjs`
   run `"$GODOT_BIN" --headless --path project --import` once and commit again (never skip the hook).
4. `"$GODOT_BIN" --headless --path project --import` once, then
   `"$GODOT_BIN" --headless --path project -s res://tests/load_all.gd` (report its pass/fail line), then
   `node tools/tests/run_unit.mjs --changed` (report pass/fail and failures; if over 15 min say so and stop it), then
   `node tools/lint/lint.mjs` (report). A failure that is a merge artefact: fix it in a separate commit
   ("n33 fight m13: <what>"); anything else: report it, do not fix.
Report: the base hash, the two merge hashes, conflicts and how resolved, load_all, --changed, lint, any fix commits. END.

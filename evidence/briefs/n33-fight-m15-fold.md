# n33 fight m15: fold the finished branches into the lane head (merge only)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Worktree: the lane tree `C:/Users/kazda/kiro/gtai-wt/n23-street`
(your cwd). Read `AGENTS.md`. **Unattended: never ask, decide and go on.** Hard stop **40 minutes**: report and END.
Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook (it can take 12 min: wait; never END with a
commit in the hook; when it fails on `tools/film/kill_reel_*.break.test.mjs` run `--import` and commit again).
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`;
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at a time.

## State
The director has put the tree on `n33-fight` at `a637bb8f8` (fast-forwarded to `n33-fight-03x`: 03x-a gun knock + the 03u merge +
03u-c). `git status --short` must show no tracked edits outside `JOURNAL.md`, `REPORT.md` and `evidence/briefs/**` (those are the director's live files: ignore them, NEVER stage or commit them; else stop and report).

## Do, in this order, one `git merge --no-ff <branch>` commit each
1. `n33-fight-04h-b` (blades back to guard: `rivet_strips/windup/thrust/swipe.gd`, `test_rivet_follow.gd`).
2. `n33-fight-02g` (katana blade cells + `rivet_swipe_tip.gd` TIPS) - YES, fold it (director 06:09: the 90 drop is the 04e-c crescent code, not the art: `02g-d-cause.md` on that branch).
3. `n33-fight-04c` (gun kick: `rivet_lean.gd`, `rivet_frames.gd`, take tool gun log, `move_measure.gd`).
Conflicts: `tools/debt/baseline.json` -> `node tools/debt/merge_baseline.mjs` then, after the merge commit,
`node tools/debt/debt.mjs --update` (a rise: `--accept-regression="n33 fight m15 fold"`); `project/dev/fight_n33/**` and
`tools/fight_n33/**` (take tools touched by several branches): keep every branch's options/flags working; a flag list
(`KNOWN_FLAGS`) is the union. Any conflict in product code (`project/features/**`): keep both intents, say exactly how.
After the last merge: `"$GODOT_BIN" --headless --path project --import`, `node tools/tests/run_unit.mjs --changed`
(green; a flake re-run alone is fine), `"$GODOT_BIN" --headless --path project -s res://tests/load_all.gd` 0 failed,
`node tools/lint/lint.mjs` 19/19, `"$GODOT_BIN" --headless --path project -s res://tests/run_scenarios.gd` (the replays:
if a digest moves, name the scenario and the branch that moved it; do NOT re-pin, report it).

## Owned: the merges, `tools/debt/baseline.json` (tool only), conflict resolution in the merged files. Nothing else.
Forbidden: new code, `docs/decisions.md`, JOURNAL/REPORT/briefs, other worktrees.
## Report: merge hashes, conflicts and how resolved, the test/lint/load_all/scenario lines, any digest moved. END.

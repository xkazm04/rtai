# n33 fight 04g-go (Astra, in-tree): merge 04b, then the claw pass-through fix

You are a builder in the RTAI game repo (Godot 4.7, `gtai`), worktree `C:/Users/kazda/kiro/gtai-wt/n23-street`,
branch `n33-fight`. Read `AGENTS.md`. **Unattended: never ask, decide and go on.** Hard stop **70 minutes** from your
start: report and END. Commit each part as its checks pass (pathspec only, log `build/n33/04g/commit.log`; the hook
takes up to 12 min, wait for it; never END with a commit in the hook). Never amend/rebase/stash/reset/`add -A`/`commit -a`;
never skip the hook. The lane gate runs beside you: you have ONE Godot at a time.

## Step 0 (by +20): merge `n33-fight-04b` into `n33-fight`
`git merge --no-ff --no-commit n33-fight-04b`. Expected conflicts: `tools/debt/baseline.json` only ->
`node tools/debt/merge_baseline.mjs`. `JOURNAL.md`/`REPORT.md`: keep `n33-fight`'s (ours). Godot `--import` once,
then `"$GODOT_BIN" --headless --path project -s res://tests/load_all.gd` must say 0 failed (two dev probes broke
silently on earlier merges), and `node tools/tests/run_unit.mjs --select=test_rivet_swipe_side,test_rivet_swipe_reach,test_rivet_swipe_frame,test_rivet_thrust,test_melee_sweep,test_melee_smear_plasma,test_replay_flags`
green. Commit the merge (message `n33 fight: merge n33-fight-04b (04b wind-up, 04e katana crescent)`), then
`node tools/debt/debt.mjs --check`; if it prints `tighten:`, `--update` and commit the baseline alone. Append the two
DECISION lines to `docs/decisions.md`, one line each, verbatim from the `DECISION` lines at the ends of
`evidence/n33-fight/04-moves/04b.md` and `04e.md` (dated 2026-11-27), commit alone.

## Then: the item
Do `evidence/briefs/n33-fight-04g-claw-pass-through.md` steps 1, 2, 3, 5 in that order (its allowlist, its bars).
Step 6 (the strip and the take) only if 20+ minutes are left after step 5's commit; else write in `04g.md` "take
not made" and END. Step 4 (graze) is NOT in this call.
After any rename or removal of a constant: run `tests/load_all.gd` again before the commit.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot, repo
tools only; windowed at `--position 0,1440`; close what you start by PID, never by name. Never touch other worktrees.
`mem-budget: waiting` = the machine is full: wait, note the minutes. Fix lint and format findings in your own edit and
go on. Mutate: `--max=15`, changed lines, a test subset.

## Report: commits (merge, decisions, each step), the before|after pass-through table, tests, load_all, mutate, look
or "take not made", what is left. END.

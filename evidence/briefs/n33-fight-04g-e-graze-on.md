# n33 fight 04g-e: the claw graze on by default (a short call, in-tree)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Worktree `C:/Users/kazda/kiro/gtai-wt/n23-street`, branch
`n33-fight` (the lane head; do not switch; other sessions commit evidence/JOURNAL/briefs here by path: never stage what
you did not write; `JOURNAL.md` is the director's: never stage it). Read `AGENTS.md`.
**Unattended: never ask, decide and go on.** Hard stop **04:30** (report and END by then; never END with a commit in the
hook). Pathspec commits only (`git add <paths>` then `git commit -m "..." -- <paths>`; hook up to 12 min, wait; never
amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook; if it fails on `tools/film/kill_reel_*.break.test.mjs`
run `"$GODOT_BIN" --headless --path project --import` and commit again). Fix lint and format findings in your own edit.
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`;
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at a time
(another builder holds the lane's other one). `mem-budget: waiting` = wait. Kill only your own PIDs.

Do part B of `evidence/briefs/n33-fight-m13-merge-flip-go.md` (part A, the merges, is done: `fb42de350`, `29c8925b1`).
The previous builder stopped there with this NEED, which the director APPROVES: `project/features/player/replay_flags.gd`
(the replay header's sim-flag restore, 06b; the SIM-05 path is fight's) is in your owned paths. A tape recorded before
the flip may omit `flags` (or record no `--claw-graze`): `ReplayFlags.restore()` must replay it with the graze OFF (the
old default) while keeping its current behaviour for every other switch. Test exactly that (a pre-flip header with no
flags and one with other flags but no graze -> graze off; a post-flip header -> as recorded), plus the new default.

Order: flip + replay_flags + tests -> `node tools/tests/run_unit.mjs --select=test_claw_graze,<the replay flag tests>` ->
`"$GODOT_BIN" --headless --path project -s res://tests/run_scenarios.gd` and the replay checks (if a digest moves, re-pin
it and name it in the decisions line: "04g-e moved digest X") -> load_all -> lint -> COMMIT the flip -> the ONE
decisions.md line of part B (adjust the off form to the real one; add the replay rule in a few words) -> COMMIT.
If the scenarios do not finish by 04:15, commit the flip only if the unit tests and load_all pass, say the scenarios are
pending, and still write the line.
Owned: as part B lists, plus `project/features/player/replay_flags.gd` and its tests. Anything else: stop, NEED.
Report: commits, tests, scenarios/replay (digests moved), load_all, lint, the decisions line. END.

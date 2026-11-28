# Brief b10d2 (foes n33, item 2): the dodge table and uncrowded sidestep takes (Astra call)

Read `C:\Users\kazda\kiro\gtai-wt\n23-prologue\evidence\briefs\b10d-dodge-table-takes.md` in full. This call is **part 2**
(its section "Addendum part 2 (b10d2, next call, 60 min)"), built on part 1 (`6abd6e43e` `SwingLog`) and the parse fix
`cf487cb01` (which already committed `project/dev/foes_n33/swing_log.gd.uid`: skip that part of step (a), run the rest).
Ignore the "this call is PART 1 only" addendum: it was for the previous call.

Hard stop 70 minutes after launch: report and END. Commit each part as soon as its checks pass, the first by 30 minutes
in. Every code commit runs `node tools/godot/check.mjs` on the changed .gd and `node tools/tests/run_unit.mjs
--select=<your tests>` first. Pathspec commits only (`git commit -m "..." -- <paths>`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`); never `--no-verify`, amend, rebase, stash, `add -A/./-u`,
`add -N`, reset. Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at a
time (a sub-agent holds the lane's other slot for films: never kill its processes; free only a PID you started; never
`taskkill /IM` or `Stop-Process -Name`). Fix lint and format findings in your own edit and go on.

Since part 1: the gauntlet default now carries five signatures (robot thug charge, riot wall, SWAT pair, gunner plant,
contractor shift; `a8114c6f7`, stall fix `2169754dc`). The takes are main | HEAD as the brief says: left
`rev:e4927ff3c`, right `HEAD`. Pick uncrowded windows from the table's own data (a swing of the followed foe with at most
3 other foes within 8 m), not by guessing; write the window choice down.

Owned files: as the b10d brief lists, plus `project/dev/foes_n31/play_take.gd` (a few lines for `GTAI_SWING_LOG=1`).
`docs/decisions.md`: one appended line at the end (the dodge table's result). Forbidden: `project/features/**`,
`project/data/**`, `project/dev/gauntlet/**`, `project/boot/**`, `evidence/n33/foes/item1/**`, `evidence/n33/foes/item4/**`,
JOURNAL.md, REPORT.md, other worktrees. Any other path: stop and report a NEED.

End: report commits, the table (per kind: swings, dodge hits | plain hits, strike-tick check), the takes (files, ffprobe,
window, what a frame shows at the dodge tick), mutate if you changed a non-dev file (you should not), what you could not
do. END.

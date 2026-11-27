# n33 fight 03k: a hand-cannon kill throws the man down, it does not slide him upright (item 3)

You are a builder in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first.
**Unattended run: never ask a question, never wait for approval; decide and go on.** Hard stop: **60 minutes**
from your start: report and END. **Cause by minute 15, fix + look committed by minute 45.** Never amend, rebase,
push, stash, `reset --hard`, `git add -A/./-u`, `git commit -a`; never skip the hook (up to 12 min: commit with a
pathspec in the background, log `build/n33/03k/commit.log`, poll it; never END with a commit in the hook).

## Where: your own worktree
`git -C C:/Users/kazda/kiro/gtai-wt/n23-street worktree add -b n33-fight-03k C:/Users/kazda/kiro/gtai-wt/n33f-03k n33-fight`,
`node tools/dev/wt_init.mjs C:/Users/kazda/kiro/gtai-wt/n33f-03k --donor=C:/Users/kazda/kiro/gtai-wt/n23-street`
(copy `project/.godot` if needed), one `--import`. Commit there. Never touch `n23-street`'s tree.

## The complaint (director-checked, `evidence/n33-fight/03-matrix/before/cells/hand_cannon_patrol_cop.png`)
TOP strip (non-lethal hand-cannon hit): the cop is blown flat on his back. BOTTOM strip (the KILL): the cop stays
STANDING in his alive aim drawing, a wound on his chest, and slides right along a blood trail to rest, upright.
The table says death style `blowback hand_cannon_blowback`, settle 102 ticks, on all five human kinds
(`before/table.md`). A player sees the killing shot do less than the wounding one: the dead man skates away standing.
Death score 0 on all five humans (`scores_before_notes.md`). Check `after-03c/cells/` and HEAD first: it may differ.

## Goal and bars
1. Cause, from the code: `project/features/combat/kills/**` (the `hand_cannon_blowback` style), `react/death_pose.gd`,
   `death_pipe.gd`: which drawing the blown-back body uses and why the fall/death cells are not shown. Write it in
   `evidence/n33-fight/03-matrix/03k-cause.md`.
2. Fix: the killing hand-cannon shot throws the body along the shot and lands it in a fallen/death drawing (the
   existing fall or thrown cells of that kind; no new art), with a short airborne/stumble part, then a settle.
   Bars at 64 px/m in the matrix strip: from kill tick +6 on, the body is drawn fallen (not the alive/aim cell) on all
   five human kinds; travel along the hit (cos >= 0.9) at least as far as the non-lethal knockdown's; settle <= 110 ticks.
   No change to damage, cadence or reach.
3. LOOK before commit: re-run `node tools/fight_n33/react_matrix.mjs --weapons=hand_cannon --label=03k --ppm=64`
   (read `tools/fight_n33/README.md`; use a build-dir label, `--rev=<your commit or HEAD pinned>`), Read the five human
   cells yourself; one sentence on what a player sees. Copy the five cells to `evidence/n33-fight/03-matrix/03k/`.
4. Take in play: `node tools/fight_n33/gauntlet_take.mjs` with the hand cannon (find the wave/seed where Rivet holds
   it, or the take tool's weapon flag if it has one; else state what you used), base beside yours at the same seed and
   ticks, 15-25 s, 1920x1080 side by side to `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/hand_cannon_kill_before_after.mp4`;
   `ffprobe` duration; delete raw .avi.
5. Tests: a unit test that the blowback kill selects a fallen drawing; `node tools/tests/run_unit.mjs --changed` green;
   lint clean (fix lint and format findings in your own edit and go on); mutate the main changed file
   `--max=20 --tests=<your tests>`; quote it. A moved digest (reaction digest, replays, scenario pins): say which,
   re-pin deliberately, one dated line appended to `docs/decisions.md`.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` before every
Godot run. ONE Godot process at a time, through the repo tools; close what you start (by PID); never by name.
Windowed runs at `--position 0,1440`. `mem-budget: waiting` = wait. No mutate while a take runs.

## Owned files (allowlist)
`project/features/combat/kills/**`, `project/features/combat/react/**`, `project/features/combat/decay/**`,
`project/dev/fight_n33/**`, `tools/fight_n33/**`, tests `project/tests/unit/test_*blowback*.gd`, `test_death_*.gd`,
`test_kill_*.gd` (+ `.uid`), scenario/test digest pins that your change moves, `evidence/n33-fight/03-matrix/03k*`,
`build/n33/03k/**`, `docs/decisions.md` (append one line), `tools/debt/baseline.json` (tool only).
Forbidden: `features/combat/ai/**`, `squad/**`, `enemies.json`, alive enemy cells, `souls/**`, `boot/prologue/**`.
Other path: stop, NEED.

## Report: branch, commits, cause, fix, bars measured, look sentence, film path + duration, tests, mutate. END.

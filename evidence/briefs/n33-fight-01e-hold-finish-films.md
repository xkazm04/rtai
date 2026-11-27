# n33 fight 01e: finish item 1 (probe, commit, mutate), then the wave-end films

You are a builder in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first.
You work in YOUR OWN worktree, never in `C:\Users\kazda\kiro\gtai-wt\n23-street` (the director's and other builders' tree).

## Step 0 (minutes 0-8): your worktree
1. `git -C C:/Users/kazda/kiro/gtai-wt/n23-street worktree add -b n33-fight-01e C:/Users/kazda/kiro/gtai-wt/n33f-01e n33-fight`
2. `node tools/dev/wt_init.mjs C:/Users/kazda/kiro/gtai-wt/n33f-01e --donor=C:/Users/kazda/kiro/gtai-wt/n23-street`
   (DLLs + godot-cpp; donor DLLs are current). Copy `project/.godot` from the donor if wt_init does not.
3. Copy every item 1 path listed below from `n23-street`'s WORKING TREE (not its index) into yours, same relative
   paths (incl. `.uid` files and `project/dev/fight_n33/gauntlet_take.{gd,gd.uid,tscn}`), then one Godot `--import`
   (makes `last_kill_hold.gd.uid`). Everything below runs in YOUR worktree; `build/n33/01e/...` paths are yours.
   Do not copy `tools/debt/baseline.json`: run the debt tool in your worktree.
Hard stop: **60 minutes** from your start: report and END. **Commit the code by minute 25**, films by minute 55.

## Where it stands (read first)
- Item 1: the gauntlet pick cards wait while the wave's last death plays, world running.
  01a (fixed 96 ticks) + 01d (hold by death) are in the tree, **NOT committed** (staged `A` or unstaged):
  `project/dev/gauntlet/{gauntlet.gd,gauntlet_pick_view.gd}`, `project/dev/fight_n33/last_kill_{need,probe,rec,run,table,hold}.gd`
  (+ `.uid`; `last_kill_hold.gd` has no `.uid` yet: a Godot `--import` makes it), `last_kill_probe.tscn`,
  `project/tests/unit/test_gauntlet_pick_hold.gd` (+`.uid`), `evidence/n33-fight/01-last-kill/{before,after}.md`.
  01d's report: `LastKillHold` = last kill's remaining ticks + 10 grace, floor 36, cap 150; `PICK_HOLD_TICKS` -1 =
  by death, `--pick-hold=0` base, `>0` fixed. `test_gauntlet_pick_hold` 9/9 green.
- 96-tick result (40 seeds x 3 waves): **113/119** fully visible (`build/n33/01c/probe40.md`; misses katana_split
  107-112 ticks, hand_cannon_blowback 99).
- Film tool: `tools/fight_n33/gauntlet_take.mjs` + `stage_project.mjs` (committed, `5e2db0119`; read its README in
  `tools/fight_n33/README.md`) + the scene `project/dev/fight_n33/gauntlet_take.{gd,tscn}` (NOT committed: its lint
  fails: 4 lines > 100 chars at `gauntlet_take.gd:2,3,4,12` + gdformat; fix them and commit it with your code).
  Earlier film `C:\Users\kazda\kiro\gtai-masters\n33\fight\01-last-kill\wave_end_tonnage_before_after.mp4` is 11 s
  (too short) and its last kill is a claw, not Tonnage: replace it.

## Part 1 (by minute 25): probe, commit
1. `node tools/dev/run.mjs last_kill_probe --timeout=1500 -- --out=C:/Users/kazda/kiro/gtai-wt/n33f-01e/build/n33/01e/probe40 --seeds=40 --waves=3`
   Bar **119/119**. If not, raise the grace (15) and re-run once. Write `evidence/n33-fight/01-last-kill/after-01d.md`
   (summary lines, mean/max hold, beside 96-tick 113/119 and base 0/30).
2. `node tools/lint/lint.mjs` clean on these files (fix lint and format in your own edit and go on); debt:
   `node tools/debt/debt.mjs --update --accept-regression="n33 fight 01d hold by death"`.
3. ONE commit on your branch `n33-fight-01e` of all the paths above + `gauntlet_take.{gd,gd.uid,tscn}` + `tools/debt/baseline.json`:
   `git add <paths>` then `git commit -m "n33 fight 01d: pick cards wait for the last death ..." -- <paths>`, run with
   the Bash tool's `run_in_background: true`, log `build/n33/01e/commit.log`, poll it (the hook runs all tool tests
   because of the baseline: ~10-20 min; a foreground Bash call dies at 10 min and leaves a stale lock).
4. `node tools/mutate/mutate.mjs --file=project/dev/gauntlet/gauntlet_pick_view.gd --max=20 --tests=test_gauntlet_pick_hold`
   and the same for `project/dev/fight_n33/last_kill_hold.gd`; quote killed/(killed+survived).

## Part 2 (by minute 55): films (the owner judges by these)
Real gauntlet play, default wheel controls, `--pick-view`, its bot, 32 px/m, tilt 70, 1920x1080, 60 fps, **15 to 40 s**
(check with `ffprobe`): before (`--pick-hold=0`) | after (default) side by side at the same seed and ticks, the window
from ~6 s before the last kill to ~6 s after the cards open. Choose seeds from the probe table: one wave whose last
kill is Tonnage's stomp (`tonnage_wave`, e.g. seed 1 wave 2), one whose last kill is a katana split (seed 15 wave 2)
or a chainsaw kill. Plus one 64 px/m still pair of the katana-split death mid-play (after) vs the cards (before).
To `C:\Users\kazda\kiro\gtai-masters\n33\fight\01-last-kill\` and update its `frames.json`
(`[{ "file", "title", "ppm", "before", "note" }]`, best first). LOOK at 3 frames of each film yourself (kill, mid
death, cards) and say in one sentence what a player now sees.

## Machine law
- Before every Godot run: `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
  `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
  Godot only through the repo tools (runGodot), ONE Godot process at a time, close what you start (by PID). Do NOT
  use `tools/melee/with_lock.mjs` (you have your own worktree; another builder runs beside you). Windowed runs: `--position 0,1440`. `mem-budget: waiting` = machine full, wait.
- Never path-commit a file another builder edits. Banned: `git add -A/./-u`, `git commit -a`, `git stash`,
  `reset --hard`, amend, rebase, push. Never skip the hook.
- Typed GDScript, `Log` not `print`, files about 200 lines (hard 300), functions <= 40 lines.

## Owned files (allowlist)
The item 1 paths above, `project/dev/fight_n33/gauntlet_take.*`, `tools/fight_n33/gauntlet_take*.mjs`,
`tools/fight_n33/stage_project.mjs`, `tools/debt/baseline.json` (tool only), `evidence/n33-fight/01-last-kill/**`,
`build/n33/01e/**`, the masters folder above. Forbidden: `project/features/**`, `project/dev/fight_n33/matrix/**`,
`tools/melee/**`, wave composition, the wave 5 stomp. Any other path: stop and report a `NEED`.

## Report
Worktree + branch, files, commit hash, probe numbers, mutate scores, film paths + durations, your look sentences, what is left. END.

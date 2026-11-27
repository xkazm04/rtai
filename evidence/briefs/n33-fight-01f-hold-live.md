# n33 fight 01f: the card hold keys off the last death in real play, then the katana/chainsaw wave-end film

You are a builder in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first.
**Unattended run: never ask a question, never wait for approval; decide and go on.** Hard stop: **70 minutes** from
your start: report and END. **Commit the code by minute 35**, the film by minute 65. Never amend, rebase, push, stash,
`reset --hard`, `git add -A/./-u`, `git commit -a`; never skip the hook.

## Step 0 (minutes 0-8): your own worktree (never work in `C:\Users\kazda\kiro\gtai-wt\n23-street`)
1. `git -C C:/Users/kazda/kiro/gtai-wt/n23-street worktree add -b n33-fight-01f C:/Users/kazda/kiro/gtai-wt/n33f-01f n33-fight`
2. `node tools/dev/wt_init.mjs C:/Users/kazda/kiro/gtai-wt/n33f-01f --donor=C:/Users/kazda/kiro/gtai-wt/n23-street`
   (copy `project/.godot` from the donor if wt_init does not), then one Godot `--import` through the repo tools.

## The fault (measure it first: this is the item's number)
Item 1 is committed (`44e8f0a79`, merged `1b3614b3a`): the gauntlet pick cards wait while the wave's last death plays.
`project/dev/fight_n33/last_kill_hold.gd` (`LastKillHold.ticks()`) predicts the hold AT the clear tick from kill records
(`LastKillNeed.last_before(now)`, `last_kill_need.gd:122-133`): owed ticks + 10 grace, floor 36, cap 150. The 40-seed
probe (`last_kill_probe`) gives 118/118, mean hold 75. BUT in the real take
(`C:\Users\kazda\kiro\gtai-masters\n33\fight\01-last-kill\wave_end_tonnage_seed1_before_after.mp4`, seed 1, Tonnage
stomp) the hold was **36 = the floor**, so in real play the prediction found no record (or a spent one). The cause is
unverified. Mutate of `last_kill_hold.gd` scored **25 %** (2/8): lines 39-43 (the record path) are never pinned.
1. Find the cause (read first, then log): in the real gauntlet path (`project/dev/gauntlet/gauntlet.gd:136-142`,
   `hold_est.attach(session)`), for seed 1 wave 2 and two more wave ends, log at the clear tick: record count,
   `last_before(now)` (tick, serial, needed), now. Name the cause in one sentence (e.g. the stomp kills through a path
   that emits neither `kills.killed` nor `arena.kill_landed`; the record lands after the clear tick; the probe drives a
   different session than the take).
2. Fix it the robust way: the cards wait **while the last death is still playing, judged live each held tick** (any
   body of the wave still in its dying/fall/ragdoll state, or any gib of its kill still moving, per the death pipe /
   GibSim `at_rest`), from a floor of 36 ticks to a cap of 150, + the grace once it settles. Keep the prediction only if
   the live check cannot be had from dev code. `--pick-hold=0` stays the base, `>0` a fixed hold. Dev code only.
3. Bar: on the real gauntlet path (not only the probe), **seed 1 wave 2 hold >= the death's need** and the 40-seed probe
   still **118/118** (or better), mean/max hold quoted. Write `evidence/n33-fight/01-last-kill/after-01f.md` (cause, the
   three logged wave ends before|after, probe line).
4. Unit tests in `project/tests/unit/test_gauntlet_pick_hold.gd` that pin the live path (a dying body holds; a settled
   one releases; floor; cap). `node tools/tests/run_unit.mjs --select=test_gauntlet_pick_hold` green, `node tools/lint/lint.mjs`
   clean (fix lint and format findings in your own edit and go on; a dev_loc debt rise: `node tools/debt/debt.mjs --update --accept-regression="n33 fight 01f live hold"`).
5. ONE code commit on `n33-fight-01f`: `git add <paths>` then `git commit -m "n33 fight 01f: ..." -- <paths>`, run
   in the background (PowerShell `Start-Process` or Bash `run_in_background`) with a log `build/n33/01f/commit.log`,
   polled (the hook takes 5-15 min). Then mutate:
   `node tools/mutate/mutate.mjs --file=project/dev/fight_n33/last_kill_hold.gd --max=20 --tests=test_gauntlet_pick_hold`
   bar > 60 %; quote killed/(killed+survived).

## The film (after the commit; the owner judges by this)
Tool: `tools/fight_n33/gauntlet_take.mjs` (read `tools/fight_n33/README.md`) + `project/dev/fight_n33/gauntlet_take.tscn`.
Real gauntlet play, default wheel controls, `--pick-view`, its bot, 32 px/m, tilt 70, 1920x1080, 60 fps, **15 to 40 s**
(`ffprobe`): before (`--pick-hold=0`) | after (default) side by side at the same seed and ticks, from ~6 s before the
last kill to ~6 s after the cards open.
1. A wave whose last kill is a katana split or a chainsaw kill (the 40-seed table `probe40.md` in
   `C:/Users/kazda/kiro/gtai-wt/n23-street/evidence/n33-fight/builder-out/01e/`, or seed 15 wave 2): `wave_end_blade_seed<N>_before_after.mp4`.
2. Re-make the Tonnage seed 1 one with the fixed hold: `wave_end_tonnage_seed1_before_after.mp4` (replace).
3. One 64 px/m still pair: the last death mid-play (after) vs the cards already up (before), same tick.
To `C:\Users\kazda\kiro\gtai-masters\n33\fight\01-last-kill\`, update its `frames.json` (`[{ "file", "title", "ppm",
"before", "note" }]`, best first; delete the old 11 s `wave_end_tonnage_before_after.mp4` and its entry). LOOK at 3
frames of each film yourself (kill, mid death, cards up) and say in one sentence what a player now sees.

## Machine law
- Before every Godot run: `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
  `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
  Godot only through the repo tools (runGodot), ONE Godot process at a time, close what you start (by PID, never by
  name). Do NOT use `tools/melee/with_lock.mjs`. Windowed runs: `--position 0,1440`. `mem-budget: waiting` = machine
  full, wait. Never mutate while a film renders.
- Typed GDScript, `Log` not `print`, files about 200 lines (hard 300), functions <= 40 lines, <= 5 params.

## Owned files (allowlist)
`project/dev/fight_n33/last_kill_*.gd` (+`.uid`, + a new `last_kill_*.gd` helper beside them), `project/dev/gauntlet/gauntlet.gd`
and `gauntlet_pick_view.gd` (pick-card timing ONLY), `project/tests/unit/test_gauntlet_pick_hold.gd`,
`project/dev/fight_n33/gauntlet_take.*`, `tools/fight_n33/gauntlet_take*.mjs`, `tools/debt/baseline.json` (tool only),
`evidence/n33-fight/01-last-kill/**`, `build/n33/01f/**`, the masters folder above. Forbidden: `project/features/**`
(read only), wave composition, the wave 5 stomp, `project/features/gauntlet/bot/**`, `project/dev/fight_n33/matrix/**`,
other worktrees. Any other path: stop and report a `NEED`.

## Report
Worktree + branch, the cause sentence, commit hashes, the three wave ends before|after, probe line, mutate score, film
paths + durations, your look sentences, what is left. END.

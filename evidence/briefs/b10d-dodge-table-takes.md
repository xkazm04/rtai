# Brief b10d (foes n33, item 2): the dodge table, and sidestep takes in an uncrowded wave

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. Hard stop 50 minutes after launch: report and END; commit each part as it lands (pathspec commits,
message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`). Before every Godot run
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at a
time (Astra holds the lane's other slot). Astra edits code in this tree: never stage or revert its files.

**Processes: free only the PID you started. Never `taskkill /IM`, never `Stop-Process -Name`: other lanes run Godot on this
machine.**

## Where it stands

`3eca422c7`: `DodgePilot` (`project/dev/foes_n33/dodge_pilot.gd`, `--dodge` through `play_takes.mjs`) sidesteps 30 ticks
when the followed foe's `swing_left` <= 24. b10c's take (`evidence/n33/foes/item2/takes.md`, seed 3 wave 7) was a clump of 11
foes: no single dodge or miss could be seen, no hit table; the riot take was void (no riot cop in seed 3 wave 5).

## Do

1. **The table.** Log per swing of the followed foe: strike tick, dodge start tick, Rivet-to-foe distance at strike, hit
   (did Rivet's HP drop from THAT foe's strike: read where a melee strike lands, `foe_attacks.gd`, and log the attacker id).
   A dev-only log in the pilot or the take (`project/dev/foes_n33/**`) behind an env var or the existing `--dodge`; no game
   code. 3 seeds x the thug and the riot cop (pick waves from `evidence/n33/foes/item1/base/runs/*.json` where the kind is
   present and the wave has the fewest foes). Also the same seeds with the plain bot (no `--dodge`): hits per swing.
   Bar: dodged swings hit <= 10 %; plain-bot swings hit rate reported. Write the table in `item2/takes.md` ("b10d").
2. **The takes** (64 px/m, 20 s, the uncrowded wave from step 1, the window where the followed foe swings): right = HEAD
   with `--dodge`, left = HEAD without it (the bot that does not dodge): `--left=flags:` / `--right=flags:--dodge` if
   play_takes passes the flag per side (else extend the side spec by a few lines in `tools/gauntlet/play_takes.mjs`).
   Names `sidestep_thug64b`, `sidestep_riot64b`. ffprobe; frame 0 / middle / last show Rivet and the followed foe; Read 4
   frames per take inside a swing yourself: tell drawn, Rivet out of the swing on the right, hit on the left. One honest
   sentence per take. frames.json: one row each, and delete b10c's `sidestep_thug64_*` files and row if yours reads
   better. Delete raw avis.

## Owned files

`project/dev/foes_n33/**` (dev log only), `tools/gauntlet/play_takes.mjs` (per-side flag only), `tools/debt/baseline.json`
(through `node tools/debt/debt.mjs --update --accept-regression="n33 foes dodge log"` if the ratchet trips),
`evidence/n33/foes/item2/**`, `C:/Users/kazda/kiro/gtai-masters/n33/foes/sidestep_*` + their frames.json rows, `build/**`.
Forbidden: game code and data, `docs/decisions.md`, JOURNAL, REPORT, other worktrees. No stash, amend, rebase,
`add -A/./-u`, reset, push.

## End

Report: commits, the table (per kind: swings, dodged, hit after dodge; plain bot hits), take paths + ffprobe, per-frame
reading, sentences, what you could not do. END.

## Addendum (23:05): this call is PART 1 only (b10d1)

Do only the code of step 1: the per-swing dev log (strike tick, dodge start tick, distance at strike, attacker id, hit
y/n) in `project/dev/foes_n33/**`, behind `--dodge` or an env var, with a GUT test if the pilot has one
(`project/tests/**` test for the dodge pilot only: allowed), lint and format clean, committed. **No Godot until
`C:/Users/kazda/kiro/gtai-n33/logs/foes/gate-2.log` has a `gate exit` line** (the lane gate holds the slot); then only
`tools/godot/check.mjs` on your files, one short smoke run of one seed (<= 3 min) to see the log lines appear, and your
unit test via `node tools/tests/run_unit.mjs --select=<your test basename>`. **Hard stop 23:48 local time** (check `date`):
committed by 23:45 or report exactly what is uncommitted. Steps 1's table runs and step 2's takes are the next call.
Never `taskkill /IM`, never `Stop-Process -Name`: free only a PID you started.

## Addendum part 2 (b10d2, next call, 60 min)

Part 1 landed `6abd6e43e` (`SwingLog`, untested in Godot). First, in order: (a) run a Godot `--import` through the repo
runner and commit `project/dev/foes_n33/swing_log.gd.uid`; `tools/godot/check.mjs` on the three files;
`node tools/tests/run_unit.mjs --select=test_dodge_pilot`. (b) **Tie the hit to the foe**: `hit` now means Rivet's hp
dropped on the strike tick from ANY source (a round landing that tick counts). Read where the melee strike lands
(`foe_attacks.gd`) and record the attacker (an event, a field, or the damage delta equal to the strike damage with no
round hitting that tick); check in a smoke run that the strike lands on the tick `swing_left` returns to 0 and not one
tick later (if later, read hp one tick on). (c) A no-dodge mode: the log also runs for the plain bot (an env var
`GTAI_SWING_LOG=1` read in the dev take, `project/dev/foes_n31/play_take.gd` feeding the log without steering: allowed
for this call, a few lines). Then step 1's table (3 seeds x thug and riot, dodge | plain) and step 2's takes, as above.
Hard stop 60 min after launch; commit each part as it passes.

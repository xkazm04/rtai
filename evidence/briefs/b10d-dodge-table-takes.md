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

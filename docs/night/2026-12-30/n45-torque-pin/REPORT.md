# n45 torque-pin: report

**Now against before** (`--torque-pin-n45=on`, off by default)
1. Beside a parked car or the kerb Torque circles off the way out while he keeps hitting. Before, his body shut the corner.
2. Rivet no longer sticks in the metre between a prop and the kerb wall: his feet go when one pushes.
3. The longest time without any way out: 5.8 s before, 0.67 s now. The goal of half a second is missed in one fight of ten (seed 210, twice).

**Expected, and whether it held.** I expected that the bot had mostly just not tried. Wrong: there was no way. I also expected
one cause; there are two, and the longest stands were not Torque's body but the guard in Rivet's own walk.

**Earlier work used.** `n45-together` (seeds 206 and 210, its flood fill), `n45-torque-walls` (`TorqueGround`: room, clear ways, the
street's solids), the vent slide of n40 (he moves on his feet in a state where he used to stand).

## The count
Every fifth tick: a way on foot, else by dodge, else by vault, else none. Street: boss wave, the hunt's random player. All of
today's switches on (`--armed-body-n45=off`), only `--torque-pin-n45` differs.
| | off | on |
|---|---|---|
| street, seeds 206-210: times without a way | 22 | 9 |
| their ticks in all / the longest | 1585 / 350 (5.8 s) | 115 / 40 (0.67 s) |
| street, seeds 211-215: times without a way | 7 | 1 |
| their ticks in all / the longest | 604 / 294 (4.9 s) | 5 / 5 (0.08 s) |
| Torque's blows a minute, mean of the ten | 39.9 | 40.2 |
| his own arena, seeds 1-5, human-like duel bot | none | none |
| blows a minute there | 33.5 | 33.3 |

- **Did the bot not try, or was there no way?** Replays of the same tick with a roll held in 16 directions: seed 206 tick 2110,
  4 got out within a second; seed 210 tick 1600 (behind the prop), 1; seed 207 tick 3450, 1.
- **Seed 210 of the earlier report:** he could walk out only straight along the kerb; any slanted push held his feet.
- Every "on" number is from the form that is committed.
- Cost, measured on a version before the last: 44 microseconds a tick, at most 3.7 ms in one tick.

## What landed
- `TorquePin`, `TorqueWaysOut`: walks to the nearest spot that frees a way, at his prowl; his spin lands beside it.
- `PlayerVault.guard_move`: lets go of a Rivet who already stands in a gap narrower than he is (same switch).
- `torque_pin` (dev): the count, `--try` (the replays), `--trace`. **Taken back:** nothing landed that lost; see the journal.

**See it:** `node tools/dev/run.mjs torque_pin --part=street --first=206 --seeds=5 --gauntlet-boss=on --n45=on --armed-body-n45=off --torque-pin-n45=on`

## Checks, and what is missing
- Lint: all 23 checks green, by the commit hook. Unit: `test_torque_pin` (7) and `test_torque_way`: 17 passed. `test_torque_moves`,
  `test_torque_footwork`, `test_rivet_vault` passed on the same game code; the one red test then was mine and counted his opening.
- **Not run:** unit `--changed=int-n45` and scenarios `--changed=int-n45`. The runs queued at the gate and my time was up.
- **Switch off, no hash compared.** The code returns early with it off; seeds 206 and 211 to 215 came out with the same ticks and
  blows as before the change. The scenarios have to confirm it.
- **No film, no stills.** I filmed the fuzz hunt's seed 206 off and on: the two files were identical to the byte, because that
  hunt is another fight than the counted one and Torque never has to give way in it. I deleted them. A true pair needs a tape
  written from `PinFight`, then `tools/film/take.mjs` on `tape_gauntlet` from tick 2050.
- So nobody has yet seen him circle off, on film or at full speed.

**Outside my folders:** `player_vault.gd` (two lines), `launch_flags.json` (the row was missing, I added it), `test_torque_pin.gd`,
`docs/decisions.md`, `tools/debt/accepted.jsonl` (dev only: the probe, 856 lines).

## Found, not mine
- `pocket_probe --part=fights` carries what a boss learned from one seed into the next, so its seeds 207 to 210 are not the
  fights of those seeds alone. Mine starts each without a memory.
- The kerb gap is in the street data: props of block 4 (`gauntlet.json`, segment 3) stand 1.0 m off the kerb wall, Rivet is 1.2 m wide.

## For the owner
On by default? Not before the scenarios have run and somebody has seen it; then I recommend yes. Health and damage are untouched, but he is easier to get away from.

## Still weak
- Seed 210: twice 0.67 s, once by Torque in an alcove of two props, once by the walls alone.
- Random player and one bot; nobody played it by hand. Whether he looks timid or slides when he circles off has not been looked at.
- A vault counts as a way out; in seed 213 it is the only one for up to 1.2 s.
- Street enemies who stand in the way are counted, not mended.

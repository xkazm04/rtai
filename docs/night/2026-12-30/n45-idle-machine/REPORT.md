# n45 idle-machine: report

**No fault in the game. Nothing was changed in it, and there is no switch.**

## How it is now against before
- The idle war machine of the war-stomp report stood **behind the street's end wall**, where only that dev scene can put it.
- In 18 fights that nobody arranged, **no foe of any kind** stood near Rivet for 3 s without a reason.
- New is a small count without a window that finds such a foe if one ever appears.

## Why that one did nothing
The street begins at x = 0 and Rivet starts at x = 2. The scene put the machine 2.3 m to his left and the spawner's spread took it to x = -2.78, outside the street.
A wave moves each of its men to free ground after the spawn (`GauntletLiveWave._foe`, `BodySettle.entry`); the scene leaves that out.

| Seed 1, Rivet standing, 900 ticks | Put as the scene did | Put as a wave does |
|---|---|---|
| Stands at x | -2.78 | 0.45 |
| Ticks in which it sees Rivet | 0 | 900 |
| Ticks in a tell | 0 | 356 |

## Expected, and whether it held
That the scene had left out a step of a real spawn: yes. I had also thought the machine might stand planted between its stomp (3.5 m) and 6 m, when it is not
its turn to fire. No stand of 3 s came from that.

## Measured
Wave 5 with the game's own spawns, seeds 1 to 3, street and survival, 18 fights. Within 12 m of Rivet, alive and unstunned:

| | Average bot, normal start | Average bot, `--n45=on` | Novice, normal start |
|---|---|---|---|
| Foe ticks watched | 47143 | 49022 | 51303 |
| of these the war machine | 12517 | 12708 | 13217 |
| Stands of 3 s or more | 9 | 3 | 3 |
| Their ticks | 1851 | 606 | 591 |
| - after its own attack (cooldown) | 639 | 213 | 213 |
| - **waiting for its attack turn** | 1008 | 381 | 354 |
| - has its turn, waits for the beat | 204 | 12 | 24 |
| Longest stand | 4.0 s | 3.7 s | 3.4 s |
| **Stands with no reason** | **0** | **0** | **0** |

- All 15 stands are the war machine's, 1.3 m from Rivet; it turned with him in over half of those ticks. Riot cop, patrol cop, contractor and rocket trooper: none.
- **Most of the data comes after Rivet would have fallen.** On seed 2 he falls in every run, and the novice also on survival seed 3; `--rivet-floor=1` kept him at 1 hp
  so the watching went on. Before that point: 11782, 9630 and 7934 foe ticks, and **one** stand (average bot, street seed 2, tick 722, 3.3 s: 71 ticks cooldown, 103 waiting, 24 for the beat).
- The count finds the planted fault: the machine behind the wall is one stand of 899 ticks, 868 of them without a line to Rivet.
- The fights start at wave 5 with full health and the cards of the skipped waves dealt (`WaveCase.start_wave`); waves 1 to 4 were not played.
- No frame times were measured. The load on the computer does not change the counts: they are ticks of the simulation.

## Earlier work found and used
The war-stomp report; n40's play-watch (its idle rule: 1.6 m, 3 s) and n33's idle probe, which give no reason for a stand near Rivet; n45 still-feet, which already
mended the war machine that walked against a prop; `WaveCase` from the fuzzer, which opens wave 5 directly.

## Landed, and taken back
Landed: `project/dev/idle_machine/` (dev only, not in a release). Nothing taken back.

## See it
`node tools/dev/run.mjs stand_probe --out=<abs .json> --rivet-floor=1` (six fights, about 35 s; `--place=raw --wave=1 --bot=none --mode=gauntlet --seeds=1` for the planted fault)

No films: the brief asked for runs without a window, and nothing on the screen changed.

## Checks
- **Lint:** all checks pass, after one signed debt rise (the new dev folder).
- **Unit:** `test_crowd_readback`, 4 passed. The probe has no unit test of its own; the planted fault stands in for it.
- **Scenarios:** none run. No file the game or a scenario loads was changed.
- **Quest check:** no quest file touched.

## Written outside my own folders
One line in `docs/decisions.md`, one debt line.

## What a player will not notice
All of it.

## Found, not mine
Nothing a player would see. For scene builders: `spawn_member` alone may put a foe outside the street; follow it with `arena.settle.entry(...)`.

## For the owner
Nothing to decide.

## Still weak
- Three seeds. A stall that comes once in fifty fights would not have shown.
- A machine that waits its turn 1.3 m from Rivet for 3 to 4 s may still look idle to a player, though it turns with him. That is the squad's turn rule, which the
  brief says is not a fault. I did not look at it on film.

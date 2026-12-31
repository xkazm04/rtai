# n45 chase-hitch: the long freeze is not the game's; the first fight on foot no longer jolts

## How it is now against before
- **The freeze of most of a second did not come back.** Tick 1741 of chase seed 2 took 9 ms in all three window runs, and nothing is read or built there. No frame over 100 ms after the first ones in any of my 18 timed window runs.
- **One long frame does come every time, and it is mended:** his car blows up, he stands on foot, the first officers open the fight (seed 2, tick 1557). 36 to 39 ms before, 18 to 19 now.
- **What a player will not notice:** much of this. It is one frame, once, of about two screen refreshes' length.

## What I expected, and whether it held
- **That the freeze is a first use of something.** It did not hold. I take it for the machine: it was in one of three pairs then, in none of the five runs of that seed now that went past that tick. That is not proof; the old logs are gone, so the two frames themselves cannot be taken apart.
- **That tick 1557 was the squad's tables being parsed.** Wrong. I built that first and it changed nothing (0.1 ms). Timing the parts showed the cause.

## The cause
On foot, Rivet's walls and his vault each generated the 128 m chunk of city he stands in, and the officers' route map did it for the chunks round the fight. The city holds those same chunks already, read ahead on
worker threads. Now they are borrowed (`StageCells.borrow`). The same happened wherever he first walked into a new chunk, so that is gone too; I did not time it separately.

No switch: the borrowed bytes are the generator's own (`test_stage_cells_borrow`), and the state hashes are equal every second.

## Measured
Chase seed 2, in a window, whole frame at tick 1557 in ms, old and new code in turn in one slot (03:17 to 03:21, CPU 34 to 39 % at the two moments I looked):

| pair | before | now |
|---|---|---|
| 1 | 38 | 19 |
| 2 | 36 | 19 |
| 3 | 36 | 18 |

Before the pairs: 39, 36, 39 in three runs of the old code. Without a window, the sim's step at that tick: 44 ms before, 14 now (one run each).

**Six runs of the old code**, frames over 100 ms: seed 2 none in three rounds; seeds 1, 3 and 5 none, one round each, longest frame 11 to 13 ms.

**The brief's list**, longest frame in ms:

| what | ms | where |
|---|---|---|
| getting into the first car | 12, 13 | seed 2, tick 91, `--n45=on` |
| wanted level 3 | in the same frame | he is seated and wanted at once there |
| first police car | 4 to 5 | seed 2, tick 315 |
| first person run over | 5 to 8 | seed 2, tick 682 |
| first explosion | 18 to 19, was 36 to 39 | seed 2, tick 1557, the fight opens in the same frame |
| first officers killed (14 in one fight) | 35 and 37 at the worst | on foot, seed 1, `--n45=on`, two rounds |

**Each kind's death was not timed by itself.** The fight on foot has patrol, riot and SWAT officers in it; I have its longest frames, not one row a kind.

## What landed (`a9804f8e1`)
- `stage_cells.gd`: `borrow` and `chunk`. `vault_city.gd` asks it instead of the generator. `roam_stage.gd` lends it the city's chunks. Quest 1 lends nothing and generates as before.
- `tools/perf/long_frames.mjs`: the counter the brief asked for. It drives a seed several times and lists every long frame with its phase, its cause, the files read in it and what happened for the first time,
  then the ticks that come again. Only those are the game's.
- `city_frames` learned `--say-ticks` and `--enter-at=<tick>`; `bench_world` names the tick of each system's worst step.

**Taken back:** the squad made at the load.

## Earlier work found and used
`n45-first-poses` (the two frames, its seed), `n45-first-hitch` (long frames never twice at one tick), the game's own hitch log, `street_ab.mjs`, and `n40-roam`, which had written down the route map as a small hitch.

## See it
`node tools/perf/long_frames.mjs run --out=build/lf --seeds=2 --rounds=3 --secs=28`, then `node tools/perf/long_frames.mjs list --out=build/lf --ms=20`

The pair is in `C:/Users/kazda/kiro/gtai-masters/n45/chase-hitch/`: chase seed 2, tick 1560. Over the whole drive 40 of 40 stills are equal, old against new, so the pair shows that nothing is drawn differently, not the jolt.

## Checks
- **Lint:** all 24 pass.
- **Unit:** 94 passed, 0 failed, 18 files beside the change, `test_crowd_readback` among them; 56 passed in nine files before that.
- **Scenarios:** 20 passed, 0 failed: city_chase, arena_city, moves_street and the 17 others that name a quest, autosave or the prologue.
- The full suites did not run; they are the merge's.

## Written outside my own folders
`project/dev/bench/` (`city_frames.gd`, `bench_world.gd`, new `drive_marks.gd`), one row in `tools/README.md`, one decision line, two accepted debt lines (`city_frames.gd` 222 lines, the dev folder's size).

## Found, not mine
- **Officers' sheets as the first of a kind comes near:** chase seed 2, ticks 1567 to 1570 (riot) and 1588 to 1592 (SWAT), mostly 20 to 29 ms, once 39, in every run, old and new. About forty sheets a kind are fetched in two or three frames.
- **Fight on foot, seed 1, `--n45=on`, ticks 927 to 951:** 25 to 37 ms in both rounds, spread over scripts, redrawing and presenting. Command: `node tools/dev/run.mjs project/dev/n40_roam/roam_probe.tscn --windowed --fixed-fps=60 --roam-take=chase --roam-seconds=35 --seed=1 --n45=on`.

## For the owner
Nothing to decide.

## Still weak
- The route map is still laid in one frame, 4 to 8 ms, each time a fight moves 16 m (13 times in 35 s in one fight).
- The frame at tick 1557 is still the drive's dearest single step of the sim.
- One seed for the pairs, on a shared machine. A cold disk was not tested.

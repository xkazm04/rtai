# n45 riot-ready: the first shield or SWAT officer who comes near costs no jolt

## How it is now against before
- **Before:** 3 to 5 long frames (19 to 30 ms) when the first shield officer came near on foot, and again a third of a second later for the first SWAT rifle.
- **Now:** none. The longest frame at either moment is 8 to 14 ms, in six runs of six.
- **A player notices little:** two short stutters are gone, once a session, in the second his car blows up. The picture is the same.

## What I expected, and whether it held
I expected sheets read on the drawing thread. That was wrong: workers read them already. But `FightWarm` asked for all of a kind's kill sheets at once, and while some twenty large ones unpacked side by side, every other part of the frame ran two to three times slower.
So reading earlier was only half of it; they also had to be read one after the other.

## What landed (`15cf7ccd7`), no switch
- **`RoamSquadAhead`:** from wanted level 3, the level that sends such a crew, it reads the 39 missing sheets one at a time. In free roam only. It took about two seconds. If officers arrive sooner, `FightWarm` asks for the rest at once, as before.
- **The route map** reads the city by whole rows (`StageCells.solid_row`): the same map in about a third of the time, so I did not lay it in parts. This also serves the arena, the gauntlet and quest 1.

**Taken back:** nothing.

## Memory
About 500 MB of textures (1100 to 1595 MB in the drive). It is the same amount as before and is kept until the game closes, as before; it now comes with the first wanted level 3, not with the first fight on foot.
**New cost:** who reaches level 3 and never fights on foot now holds it too.

## Measured
Window, 1080p, old and new code in turn, 06:38 to 06:46; CPU 32 % at the one moment I looked. Longest frame in ms, and how many over 16.7:

| seed, pair | shield, before | now | SWAT, before | now |
|---|---|---|---|---|
| 2, 1 | 23.1 (4) | 8.1 (0) | 25.9 (4) | 10.5 (0) |
| 2, 2 | 23.1 (3) | 9.5 (0) | 29.8 (5) | 9.6 (0) |
| 2, 3 | 27.7 (4) | 12.6 (0) | 19.4 (3) | 11.9 (0) |
| 7, 1 | 28.9 (3) | 10.3 (0) | 25.5 (4) | 11.9 (0) |
| 7, 2 | 26.4 (4) | 13.4 (0) | 25.0 (4) | 11.2 (0) |
| 7, 3 | 29.6 (4) | 13.5 (0) | 27.9 (5) | 11.4 (0) |

- **Where the sheets are read now** (ticks 61 to 300): longest frame 9 to 12 ms, was 6 to 9. No long one.
- **Route map**, headless, four fields after the first two: 3.3 to 6.1 ms before, 1.1 to 1.9 now. The first two also generated city and say nothing.
- **Same game:** state hashes equal every second in all six pairs; 28 of 28 stills of seed 2 equal.
- **`--n45=on`, one run each of seeds 2 and 7:** no frame over 14 ms, the sheets are read by tick 177 and 167. He never leaves his car there, so the arrival itself was **not** seen with all switches on.
  The brief asked for one such run; I added the second because the first showed no fight.

## Earlier work found and used
`n45-chase-hitch` (the ticks, the tool), `n45-first-poses` (`SheetsAhead`; it had rejected asking for kill sheets at the load because of their memory, and asking at the wanted level because it can come too late: at level 3 there were 23 seconds), `FightWarm`'s own lists.

## See it
`node tools/perf/long_frames.mjs run --out=build/lf --seeds=7 --rounds=1 --secs=28`, then `node tools/perf/long_frames.mjs list --out=build/lf --ms=16`

The still pair is in `C:/Users/kazda/kiro/gtai-masters/n45/riot-ready/`: seed 2, tick 1620, from the same camera. It shows that the picture is unchanged, not the jolt.

## Checks
- **Lint:** all 25 pass on the final code.
- **Unit:** 77 passed, 0 failed, in 12 files beside the change, `test_crowd_readback` among them.
- **Scenarios:** 24 passed, 0 failed: city_chase, arena_city, arena_squad, rivet_city_fight and 20 that name a quest, autosave or the prologue.
- **Quest files:** `nogo.mjs` says "no quest file touched".
- The full suites did not run; they are the merge's.

## Written outside my own folders
`project/boot/roam_world.gd` (the hook), `project/features/arena/guard_route_map.gd`, `project/features/city/stage_cells.gd`, tests with one shared double (`project/tests/support/planted_cells.gd`), one decision line.

## Found, not mine
- **The first patrol officer** should cost the same jolt: his 31 sheets are still asked for at once. I read that from the code and did not measure it. Reading them from wanted level 1 would hold up to 260 MB more in every small chase.
- **The frame his car blows up in** (seed 2 tick 1557, seed 7 tick 1563) is still 16 to 21 ms, was 18 to 22.

## For the owner
Nothing to decide.

## Still weak
- A squad that arrives within two seconds of level 3 still costs part of the jolt.
- `roam_probe` mounts its own `FightWarm`, so by the code nothing is read ahead there; not run.

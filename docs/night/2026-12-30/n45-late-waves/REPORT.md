# n45 late-waves: report

## How it is now against before
- **Seed 1, before:** 66 and 125 frames over 25 ms in two runs of 90 s, of them 53 and 65 in waves 3 to 5.
- **Seed 1, now:** 16 and 16, of them 4 and 4 in waves 3 to 5. The picture and the fight are the same.
- **Seed 7 is not proven better:** 19 and 42 before, 22 and 23 now; in waves 3 to 5, 3 and 10 before, 5 and 1 now. Its slow frames are mostly in wave 2, and I have not mended those.

**The proof is short of what the brief asked:** two pairs a seed, not three. The wait for the window slot was 20 to 35 minutes a turn.

## What I expected, and whether it held
- **I expected** one thing that grows from wave to wave. **It did not hold:** the slow frames bunch where a wave walks in, and nothing single causes them.
- **I expected** the dead to be the dearest. They do grow, but the soul on the street cost far more: up to 2.9 ms in a slow frame.
- **The goal**, slow frames in waves 3 to 5 halved on both seeds, is met on seed 1. On seed 7 the two pairs disagree, so I do not claim it.

## Where the 28 ms go
Old code in a window, seed 1, five waves: 113 slow frames against 5434 others. A slow frame has 12.6 ms of script (5.2 in the others), 11.9 of redrawing (4.1) and 4.1 of rendering (2.0). They bunch in the first four seconds of waves 2, 3 and 4. What is dearer in them:

| what | ms more | share |
|---|---|---|
| the fight itself (`world.gd`) | 3.0 | 21 % |
| the soul on the street: his shadow, his debris, his tail | 2.9 | 20 % |
| bodies and cards of people and robots (`character_rigs.gd`, `arena_robot_rigs.gd`) | 1.5 | 10 % |
| steam, passers-by and their shadows | 1.1 | 7 % |
| everything else, no row above 0.4 | 5.8 | 42 % |

There is no single culprit, and part of it is the machine: rows with nothing to do with the moment double too.

- **Grows with the waves:** the dead. Laying their parts goes from 0.02 to 0.33 ms, their shadows were redrawn every frame, nodes 1860 to 2260, drawing calls 420 to about 1000.
- **Comes in stretches:** the soul for about 100 ticks after each landing; steam and birds; a wave walking in.
- **Always the same, for nothing:** the soul's strip, the bond ring, the depth sort and the cast shadows, each walking or drawing what had not changed.

## What landed
- **The soul:** his shadow and tail go out as single shapes. The debris of Tonnage's landing was 16 chips of 5 shapes and 7 puffs, sent anew every tick; now 2 shapes a chip and one for the puffs.
- **The dead:** settled parts keep their shadows; these are drawn again only when something moves.
- **The strip and the ring:** drawn again only where they change.
- **Depth sort and cast shadows:** one list of the actors, renewed only when someone comes or goes.
- **The next block of street:** its shadow strokes and furniture are worked out during the wave before. Its paint on a wave's first frame went from 4.5 to 6.5 ms to 0.2 to 0.6, at all eleven wave starts.

**Taken back:** my first try at that last one (`c33adeb81`) hid the new block while preparing it. It never took effect, because the block comes in at the very edge of the picture. I had written that it worked before measuring it; `7b905f6d7` replaces it.
**Left alone:** caching the launch flags (tests write them directly); freezing settled bodies (eight kinds of art, each with its own end, for 0.3 ms).

## Measured
**Redraws a frame by wave**, headless, the same fight in old and new:

| wave | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|
| seed 1, old | 41.6 | 48.5 | 53.4 | 64.4 | 59.7 | 73.8 |
| seed 1, new | 37.6 | 40.8 | 41.0 | 46.3 | 37.3 | 48.4 |
| seed 7, old | 41.5 | 45.2 | 44.7 | 43.9 | 44.1 | ended in wave 5 |
| seed 7, new | 37.5 | 41.2 | 40.7 | 39.9 | 39.2 | |

**Frames over 25 ms** in the same 90 s, five waves, in a window, old and new in turn:

| | old: all / waves 3 to 5 | new: all / waves 3 to 5 | load, old | load, new |
|---|---|---|---|---|
| seed 1, pair 1 | 66 / 53 | 16 / 4 | cpu 69 %, 4 engines | cpu 64 %, 5 engines |
| seed 1, pair 2 | 125 / 65 | 16 / 4 | cpu 72 %, 7 engines | cpu 56 %, 2 engines |
| seed 7, pair 1 | 19 / 3 | 22 / 5 | cpu 65 %, 4 engines | cpu 70 %, 2 engines |
| seed 7, pair 2 | 42 / 10 | 23 / 1 | cpu 68 %, 3 engines | cpu 72 %, 3 engines |

- **Pair 2 of seed 1 flatters the new code:** the old run had seven engines beside it. Pair 1 is the fair one.
- **A frame on average:** seed 1 (pair 1) 11.9 ms before, 9.4 now; seed 7 9.9 and 12.0 before, 10.5 and 10.0 now.
- **Only seed 7's pair 2 ran on the code as it is now.** The other three are older than the last two steps (the next block worked out ahead, the exact debris).

**The same game:** a state hash every second is equal in old and new: seed 1, 123 of 123 to the end of the run in wave 6; seed 7, 128 of 128, all in waves 1 to 5; final hashes and inputs too.
**The same picture:** stills every 40 ticks in a window, waves 1 to 6: seed 1, 182 of 182 equal to the last pixel; seed 7, 227 of 227 (taken just before the debris was redone, and not again). An earlier form of the debris differed by a shade on up to eight pixels in 21 stills of seed 1; it was redone, and the 182 are from the code as it is now. (Taken with `street_ab.mjs run --shots=40` from two trees: `pixel_ab.mjs` tells its two arms apart by launch flags, and here there is none.)

## Earlier work found and used
- `n45-frame-cost` (this morning): its way of counting rows and its bench; the first two waves were its work.
- d40 frames (14 December) already kept the street's paint block by block and the scorch marks until they fade; I followed the same rule.
- n39 and n40 impact: the art of a first death is read in ahead by a worker; the idea behind the next block.

## See it
`node tools/perf/street_ab.mjs waves --out=build/pairs1 old new` prints slow frames by wave for two runs made with `street_ab.mjs run --out=build/pairs1 --arm=<old|new> --seeds=1 --waves=5 --play --bare`, the old one from a tree at `caf308fa8`.
Stills: `C:/Users/kazda/kiro/gtai-masters/n45/late-waves/`, two pairs of seed 1. They look the same; that is the point.

## Checks
All on the last code commit, `94084c1d3`, against my base `caf308fa8` (`int-n45` has moved on since):
- **Lint:** all 23 checks pass.
- **Unit:** 2368 passed, 0 failed, 2 skipped.
- **Scenarios:** 11 passed of 11.

## Written outside my own folders
- `project/features/souls/`: `ghost_bond_ring`, `ghost_deploy_effects`, `ghost_form_strip` (new), `ghost_morph_fx`, `ghost_shadow`, `ghost_tail`, `soul_ride_view`, `slam_debris`, `slam_chips` (new), `hauler_marks`.
- `project/features/characters/`: `layer_cast` (new), `rig_cast_shadows`, `rig_depth_sort`. `project/features/combat/weapons/`: `gun_fx_art`, `gun_fx_marks`.
- `project/features/gauntlet/`: `gauntlet_block_ahead` (new), `gauntlet_floor`, `gauntlet_landmarks`, `gauntlet_prop_art`, `gauntlet_prop_shadows`. Not `gauntlet/route/`.
- `gauntlet_block_ahead` looks at the street's random stream and puts its state back in the same call. A test and the hashes show the sequence of blocks does not move.
- `tools/debt/accepted.jsonl`: nine lines, reasons in them.

## Found, not mine
- The fight's own step (`world.gd`) is the largest part of a slow frame; the squads' share of it belongs to another piece.
- `VehicleTuning` and `CarsN39.on` ask the launch flags about 56 times a tick (vehicles).
- Steam and birds are up to 14 redraws a frame as a wave walks in (street_life).
- `fx_ground_mark` and `fx_view` redraw every frame, 0.4 to 0.8 ms in wave 3 (their files are off limits to me).
- Seed 7 plays a different fight in my headless runs (with a tape) than in a window: wave 3 begins at tick 3493 in one and 3172 in the other, in the old code too. I did not look for the cause; old and new agree within each kind.

## For the owner
Nothing to decide.

## Still weak
- **Wave 2 still stutters:** about 10 slow frames on seed 1 and 15 to 21 on seed 7. In them it is the fight's own step and the bodies walking in, mostly not drawing.
- **Wave 6 has no window timing:** the 90 s end in wave 5. Its redraws are down by a third.
- **Single hitches remain:** a robot kind's first rig 11 to 14 ms, `foe_ordnance_view` 9 to 12, the first damage numbers 6.
- **A road chosen on the route map** is still worked out as it comes in, in the pause between two waves.
- **The change to Ohm's held bolt** has a unit test, but no fight measured here shows it: the soul in seed 1 is Tonnage.

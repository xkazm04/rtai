# n45 block-men: report

Switch `--block-men-n45`, off by default, on under `--n45=on`, `sim: true`. Worked 19:26 to 20:30 on 30 December 2026.

## Now against before
1. When Rivet drives at a roadblock, an officer gets out behind each cruiser about 1.5 s before he arrives, holds his gun at him, and fires.
   Before, the two officers strolled off along the pavement with their backs to him.
2. Officers at a block who neither faced him, aimed nor fired: 28 of 112 before, **0 of 105** now (thirty chases).
3. It looks like a manned roadblock, but **it does not bite harder**: he loses no more health there than before.

## What I expected, and whether it held
- *The brief: they stand like posts.* Half right. They did nothing, but they walked: the block posts them without any order (`city_cordon.gd`, `stood`).
- *Expected: a price in Rivet's health.* No. It fell, 34.9 to 24.8 a chase on seeds 1 to 20 and 26.9 to 21.6 on 21 to 30. I do not know why;
  the two arms play different chases from the first block on. An officer's round hurts his car only when it is pinned with a crew at the door
  (`vehicle_round_hits.gd`), so shots at a passing car are a threat to the eye only.
- *Expected: nobody is run over any more.* Not held, see below.

## Earlier work found and used
- n39 city cordon (the block follows the chase), chase-clean (two cruisers in one line), free-spot (getting out at the door), the aim before a
  round from `--cop-fire`. All four are used as they are; `native/` and the sim folder are untouched.

## Landed
- `BlockMen` and `BlockSteps` (`project/features/police/`). While he drives, a block's officers wait in its cruisers. They get out on the side away from him, aim
  0.45 s, fire, leap out of his car's way and run after him. Same two officers, same time between rounds.
- While they are out, every other officer near his car leaps too, and every city officer aims before he fires.
- Drawing: an aiming officer in the city is drawn aiming, and one who leaps does not fade as if he came out of a car.
- `block_men_probe` (`project/dev/block_men/`): the count.

## Rejected or taken back
- Ordering the officers on the pavement into the chase from the start: rejected from reading, not built. They would leave the block at a run, into the road.
  So the brief's comparison of two built ways was not done.
- A leap that chose its side anew every tick: two men jittered until the car had them.

## See it
`node tools/dev/run.mjs project/dev/n39_vehicles/chase_probe.tscn --windowed --seed=5 --n45=on` (the block comes about 20 s in; before: add `--block-men-n45=off`).
The count: `node tools/dev/run.mjs block_men_probe --block-out=<abs .json> --block-seeds=1-10 --block-arms=off,on --n45=on`.

## Measured
Bot chases by car, wanted 3, 62 s, `--n45=on` on both sides. A passage: his car within 12 m of a block, until it is 16 m away. Officers: all within 10 m of the block.

| | off, 1-20 | on, 1-20 | off, 21-30 (new) | on, 21-30 (new) |
|---|---|---|---|---|
| passages (seconds) | 25 (123) | 24 (94) | 12 (55) | 13 (45) |
| passages with no officer there | 3 | 4 | 1 | 0 |
| officers / who had him in sight | 74 / 69 | 60 / 59 | 38 / 38 | 45 / 44 |
| **neither faced, aimed nor fired** | **21** | **0** | **7** | **0** |
| fired at least once | 30 | 59 | 26 | 38 |
| aimed first | 0 | 53 | 0 | 37 |
| of their time: facing him | 44 % | 86 % | 74 % | 90 % |
| of their time: standing idle | 21 % | 31 % | 24 % | 22 % |
| longest stand | 2.1 s | 1.7 s | 2.1 s | 1.6 s |
| **dead** | 9 | 2 | 4 | 4 |
| Rivet's car: health lost at blocks, a chase | 34.9 | 24.8 | 26.9 | 21.6 |
| his drive ended at a block | 6 | 2 | 3 | 2 |
| length of a chase, mean | 34.0 s | 38.4 s | 36.1 s | 41.3 s |

- They stand idle as much as before, but now facing him, between two rounds.
- **Run over: not proven better.** 9 to 2 on the seeds I built on, 4 to 4 on the new ones. The two I traced (seed 7, before the leap kept its side) stood in a crowd round his jammed car.
- Chases last 4 to 5 s longer with the switch on. That may be chance at thirty chases; I cannot rule out an effect.
- Off: the state hash of every second equals the game before my change on seeds 1 to 10, the only ones I had from before.
- Cost of a tick (median of the chases): 1.7 to 1.9 ms on both sides; the computer was busy, so read no difference from it.

## The takes
`C:/Users/kazda/kiro/gtai-masters/n45/block-men/`: `city_s5_on.mp4` and `city_s5_off.mp4` (720p, 10 s, seed 5 from tick 1170), a still pair at tick 1248, two frame sheets.
I looked at sheets of 4 to 9 pictures a second and at close-ups, not at every frame. What is wrong in them:
- **The run after him is hardly seen.** He leaves at 11 m/s and the camera leaves the block within a second. The officers mostly stand and fire.
- **The two officers bunch up** at the seam between the cruisers, one half over the other, and step into the drawing of the cruiser that Rivet has shoved round.
- One of the two is drawn as a riot officer with a shield. The drawing picks that look by itself, before as well.

## Checks
- Lint: all 23 checks pass (commit hook).
- Unit: ten files, 54 passed, 0 failed, on the final form, `test_crowd_readback` and the native-against-reference police test among them. The full suite was not run.
- Scenarios: 15 of 15: `city_chase`, `city_replay`, `arena_city`, `vehicle_drive`, `vehicle_carnage` and the ten that name a quest.
- **Quest 1 is not reached:** `project/features/police/city_heat.gd:90` mounts the switch only where `quest_meter == null`, and quest 1 always sets that meter.

## Written outside my own folders
`project/boot/city_feed_rows.gd` (one condition), `project/boot/crew_fade.gd` (the leap), `project/data/tables/launch_flags.json` (the switch's row was missing), `docs/decisions.md`
(one line), `tools/debt/accepted.jsonl` (five lines), `project/tests/unit/test_block_men_n45.gd` (seven tests).

## Found, not mine
- An officer of a crew that has just arrived is run over when he stands round Rivet's jammed car and it breaks free (seeds 7, 22, 25).
- In 8 of 74 passages (4 off, 4 on) no officer was within 10 m of the block. I did not look into why.

## For the owner
Turn it on? **I recommend yes.** A roadblock now looks defended, and it cost him no more health. If it should also bite, that is a separate decision:
whether an officer's round may hurt a car that is moving.

## Still weak
- What the takes show: the bunching, and the run that nobody sees.
- Not measured: Rivet leaving his car at a block set while he drove. A block set while he is on foot posts its officers as before.

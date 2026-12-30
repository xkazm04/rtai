# n45 chase-clean: report

Switch `--chase-clean-n45`, off by default, on under `--n45=on`. Worked 13:11 to 14:32 on 30 December 2026.

## Now against before
1. On foot, no police car stops inside another any more: 4 such pairs over ten chases became 0. Before, two cruisers often read as
   one long car in the middle of the fight.
2. A roadblock's two cruisers stand on their own ground, in one flush line; before, they always stood 17 % in each other.
3. Officers of the fight walk round cars somebody left, Rivet's too; before, they stood up to 1 m inside them. By car that is 39
   faults down to 20 over thirty chases, so better, not gone.

## What I expected, and whether it held
- *Expected: the doctor's list for seeds 1 to 4 is empty.* Nearly. The first count was 3, 0, 1, 2; two of
  those six were the doctor's own error. With the mended doctor it is 2, 0, 1, 1 off and 1, 0, 0, 0 on: all three merged pairs are gone.
  The one left is a riot officer who slides 1.1 m when Rivet's body pushes him at arm's length (seed 1, tick 1094); he slides with the switch off too.
- *Expected: no two police cars share ground.* Held on foot. By car not quite: 48 pairs became 5. The 5 are a hunting cruiser,
  driven by other code, that touches a waiting one.
- *Not expected:* the officer "suddenly there" was no fault of the game. The doctor paired him with the wrong man.

## Earlier work found and used
- no-standoff (`CityCarCells`) had already made a parked car solid for the crowd. Item 2 of the brief was open only for the fight's officers.
- scene-doctor and its reports named the faults. Its count is the measure here.
- The sim already brakes for points given from outside (`set_obstacles`); I used that instead of changing `native/`.

## Landed
- `CruiserRoom` (`project/features/police/cruiser_room.gd`): a police car that could soon no longer stop short of a standing or
  braking one gets a point to brake for. Speeds and braking are as they were.
- Roadblock: one flush line, 5 m from middle to middle, on the first piece of road wide enough (up to 24 m on). It waits while a car is on the place.
- A called car is sent only to a free piece of lane.
- Cars that were left are solid for the fight's officers and for Rivet, but never hold him: he gets in and out as before.
- Scene doctor, two errors of its own mended (tool, no switch): it pairs a man who changes hands with the nearest body, and a number
  given to the next man is no jump.

## Taken back
- A roadblock staggered 2.6 m along the road. Rivet's car ran into the notch and stuck: 3 faults of 6 s in all became 23 of 125 s in thirty chases.

## Not done
- Item 4 of the brief: the officer's slide, and the dead who vanish in view.
- Item 3 needed no change of the game (see above), so officers still arrive exactly as before.

## See it
`node tools/dev/run.mjs n40_roam/roam_probe --windowed -- --roam-take=chase --seed=1 --n45=on`
(before: add `--chase-clean-n45=off`). The count: `node tools/doctor/doctor.mjs city_chase --seconds=22 --seed=1 -- --n45=on`.

## Measured
Both arms ran with `--n45=on`; the off arm adds `--chase-clean-n45=off`.

| | off | on |
|---|---|---|
| Doctor (mended), windowed, 22 s, seeds 1 / 2 / 3 / 4 | 2 / 0 / 1 / 1 | 1 / 0 / 0 / 0 |
| **On foot, seeds 1 to 10, 22 s**: police cars in each other | 4 | 0 |
| person in a car | 1 | 0 |
| "suddenly there" or gone (see note) | 2 | 3 |
| **By car, seeds 1 to 30, 62 s**: police cars in each other | 48 | 5 |
| person in a car | 39 | 20 |
| Rivet's car in a waiting cruiser | 3 (6 s) | 7 (10 s) |
| Rivet's car in a car at the kerb | 11 (155 s) | 14 (325 s) |
| slides | 32 | 37 |
| cruisers sent a chase | 3.17 | 3.77 |
| rams a chase | 2.97 | 2.33 |
| ends: wrecked / caught / undecided at 60 s | 25 / 3 / 2 | 22 / 5 / 3 |
| length, mean (spread) | 31.7 s (12.3) | 32.1 s (13.7) |
| health lost | 98.2 | 98.0 |

- Note: on foot, one of the 3 was the doctor's reused number, mended after that run. The other two are dead who vanish in view (seeds 6 and 7).
- The brief asked for ten chases a side; ten said too little, so I ran thirty. Seeds 1 to 10 alone: wrecked / caught / undecided 9 / 1 / 0 off,
  5 / 2 / 3 on.
- **"None stuck" is not proven.** 3 of 30 chases with the switch on and 2 of 30 with it off were undecided at the end of the take. After
  a crash Rivet's car can wedge among parked cars, for longer in total with the switch on.
- Fewer rams and more cruisers sent may be chance at thirty chases; I changed neither count nor rule. I cannot rule out an effect.
- Fight on foot, first form of the switch, ten seeds: cruisers called 28 / 28, roadblocks 11 / 11, officers out 56 / 58, kills 62 / 62, Rivet's
  deaths 0 / 0.
- Frame time, seed 1, 31 s, windowed, in the order off, on, on, off: mean 7.13, 6.00, 6.73, 6.21 ms; 99th percentile 11.6, 10.5, 13.1, 11.5 ms; no frame
  over 25 ms. No difference beyond the noise. The two arms play a slightly different chase.
- Switch off: the state hash of every second equals the one from before my change (foot seeds 1 to 4, car seeds 1 to 3).

## Checks
- Lint: all 23 checks pass.
- Unit, `--changed=int-n45`: 8971 passed, 0 failed, 3 skipped. It ran the whole suite, because `int-n45` has moved on since my base (`aea0bb688`).
- Scenarios, `--changed=int-n45`: 55 passed, 0 failed.
- After these two runs only the wording of the switch's note and these documents changed.
- The branch merges with `int-n45` at `5ee186760` without a conflict (tried, not committed). The checks ran on my branch, not on the merge.

## Written outside my own folders
- `project/boot/city_vehicle_world.gd` (11 lines: hands the points to the sim).
- `project/data/tables/launch_flags.json` (the switch's row), `docs/decisions.md` (one line).
- `project/dev/scene_doctor/doctor_motion_rules.gd` and `project/tests/unit/test_scene_doctor.gd` (the doctor's two errors).
- `project/dev/chase_clean/` (the count over many seeds), `project/tests/unit/test_chase_clean_n45.gd`.
- `tools/debt/accepted.jsonl` (7 lines, each with its reason).
- Quest 1 is not reached: `CityVehicleWorld` runs only in free roam, and the shared police classes get the new settings only where there is no quest meter.
  No quest file is touched.

## Found, not mine
- The dead vanish in view: on foot seed 6 tick 917 (a passer-by), seed 7 tick 1223 (an officer).

## For the owner
- Turn `--chase-clean-n45` on? **I recommend yes.** Merged police cars are gone on foot and rare by car, at no cost in frame time. Play one car
  chase first: the wedging below is the one number that got worse.

## Still weak
- Rivet's car wedged in parked cars after a crash: 155 s became 325 s over thirty chases. It is few crashes, so perhaps chance, but it is not shown to be.
- A hunting cruiser can still touch a waiting one.
- When many officers climb out at once, one can be jammed inside his cruiser for seconds (car seed 7, tick 1259).

Takes: `C:/Users/kazda/kiro/gtai-masters/n45/chase-clean/` with `frames.json`. The pair for a card is `card_before.jpg` and `card_after.jpg` (seed 1,
same start and camera). The roadblock films show the block at the lower left, partly behind the health display, so they are proof, not a card.

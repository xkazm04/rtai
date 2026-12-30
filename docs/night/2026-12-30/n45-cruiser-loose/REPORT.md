# n45 cruiser-loose: report

Switch `--cruiser-loose-n45`, off by default, on under `--n45=on`; it needs `--car-loose-n45`. 30 December 2026, four rounds: 16:02, 17:58, 18:57 to 20:07, 21:10 to 21:45.
Rounds one and two are merged (`ff56b8aca`, `20a8eccbc`). Round four (the lamps) comes first, then round three; the older rounds stand below.

## Round four: the lamps lie on the car
1. Brake lamps and reversing lamps now lie on the lenses the drawing has, at every heading; before, they hung behind it on the road at most headings.
2. Where the car's back is turned away from us, only the glow on the road behind it is left.

- **Where the place comes from:** `tools/art/vehicle_tails.py` measures the amber lenses and the drawing's end in every cell of both car atlases and writes `project/data/tables/vehicle_tails.json`; `--check` says when the art has changed. No number is set by eye per car. `VehicleTails` (new) reads it, and follows the card's lean and brake dive.
- All nine car rows are measured, so pickup and ambulance are mended too. The taxi seen exactly from the side shows only its glow: its lens cannot be told from its paint.
- Brake lamps: no switch. Reversing lamps: still only with `--cruiser-loose-n45`.
- **Only the drawing changes:** the state hash of every second is round three's on seeds 1 and 2 (89 s), with tonight's three newer simulation switches off.
- **Seed 21 is another chase on the merged tree.** With `--n45=on` alone the police car never comes to that house: something under `--block-men-n45`, `--king-cars-n45` or `--cult-apart-n45` changes the course (I did not try them one by one). The new `seed21_on.mp4` and still are filmed with those three off, same tick, camera and crop.
- Proof: `tail_lamps_sheet.jpg` in the masters folder: eight headings, before and after, police car braking and reversing, sedan, taxi, van and pickup braking. The scene is `project/dev/chase_clean/tail_lamps_sheet.tscn`.
- Checks: 8 unit files with `test_crowd_readback`, 48 passed; `city_chase`, `vehicle_carnage`, `vehicle_drive` pass; lint by the commit hook. New: `test_vehicle_tails` (2 tests).

## Now against before (round three)
1. A police car that has rammed something goes **straight back about a car's length** with its reversing lamps lit, turns with less than half the wheel, and drives on. Before, it turned nearly on the spot.
2. Hunting cruisers no longer stand in other police cars: over forty chases 9 pairs, 21.1 s became 1 pair, 1.4 s, and that one is two of the street's own cars.
3. None is stuck for good any more (21 became 0), and the chase is as hard as before.

## Measured
Bot chases by car, wanted 3, 62 s, `--n45=on` on both sides, off = `--cruiser-loose-n45=off`, all on tonight's merged tree. "In each other" is chase-clean's own count of police cars.

| | off, 1-30 | on, 1-30 | off, 31-40 (new) | on, 31-40 (new) |
|---|---|---|---|---|
| **stuck: no stick frees it** | 15 (93 s) | **0** | 6 (27 s) | **0** |
| all stays of 2.5 s and more | 48 (246 s) | 40 (142 s) | 16 (75 s) | 16 (56 s) |
| **police cars in each other** | 7 (12.2 s) | **1 (1.4 s)** | 2 (8.9 s) | **0** |
| wrecked / caught / still running | 27 / 0 / 3 | 28 / 0 / 2 | 10 / 0 / 0 | 9 / 0 / 1 |
| rams, mean | 3.07 | 3.23 | 4.70 | 4.20 |
| way driven, mean | 504 m | 504 m | 438 m | 434 m |
| health lost, mean | 98.0 | 97.3 | 100.0 | 95.9 |

- Round two's form had 7 pairs, 24.3 s on seeds 1 to 30.
- Of 94 ways out over the forty chases 82 begin straight back (68 of them 4.6 m), 9 turn where they stand as before (no room behind), 3 find no open line.
- People in hunting cruisers (the same count): 14 cases, 669 samples off; **17, 915 on**. The long ones are officers on foot beside a standing cruiser. Not looked into.
- Simulation of a tick in that count: 1.49 ms off, 1.62 ms on, not measured in turn on a quiet machine, so no more than a hint.

## What I expected, and whether it held
- *Your guess that the rule exists and is only not asked: right.* chase-clean's `CruiserRoom` brakes the street's police cars for standing ones, and the pack's `VehiclePursuitGap` looks only at fellow hunters. No hunter ever asked about a street police car, and a hit there does not push it out again.
- *"Straight back, then the gentle wheel, then go" was not enough by itself.* My test stayed red: from further back the 10 m of open line ended before the block. The line now reaches as much further as it went back.
- *"Standing" was too narrow.* With standing cars only, 9 pairs became 3, one of them 25 s long: a street police car pulled up into the same place. Those under 8 m/s now count where they will be.

## Landed
- `VehicleWayOut`, `VehiclePursuitBack`: 4.6, 3.0 or 1.5 m straight back, the longest there is room for, then 45 % of the wheel, in reverse or on the gas. No room, or no open line from there: the old way.
- `VehiclePursuitRoom` (new, `project/features/vehicles/vehicle_pursuit_room.gd`): the hunter brakes in time for a police car in its way, forwards and backwards, and then goes round it.
- `VehicleMotion`: reversing lamps, paper white. The brake lamps are as they were.
- `cruiser_loose_probe` also writes the police cars round a watched cruiser and every way out taken.

## Seen on film
- **Seed 21**: off, its nose stays in a house front; on, it backs straight out over the kerb, turns and goes on. **Seed 5**: off, stuck behind a parked car; on, back a car's length (4.6 m at 4.5 m/s, 6 degrees of turn) and past it. I saw no turn on the spot and no slide.
- **Seed 2, the crash you asked for, is no longer the same crash.** The chase runs differently with the new rule: the cruiser stops beside Rivet's stopped car and has nothing to back out of. Its film is there, but it does not show the reversing; that is why I took 5 and 21.
- The reversing lamps floated behind the drawn tail when a car points up the picture. Mended in round four.

## See it
`node tools/dev/run.mjs project/dev/chase_clean/cruiser_loose_film.tscn --windowed --seed=21 --chase-film-at=925:898 --chase-film-from=985 --n45=on` (before: add `--cruiser-loose-n45=off`; it crashes about 16 s in).
Takes in `C:/Users/kazda/kiro/gtai-masters/n45/cruiser-loose/`, listed in its `frames.json`.

## Checks
- `test_cruiser_loose_n45` is unchanged and green. New: `test_cruiser_room_n45` (3 tests).
- Units: 17 car files and `test_crowd_readback`, 94 passed. Run again on the final bytes: 94 passed, 0 failed.
- Scenarios: `city_chase`, `vehicle_carnage`, `vehicle_drive` pass, before the reversing lamps got their last size (drawing only). The quest scenarios were not run: quest 1 is not reached (`project/features/vehicles/vehicle_night.gd:36`).
- Lint: all 23 checks pass (commit hook).
- Off nothing changes: the state hash of every second is the one from before this round's change on seeds 1 to 12 (458 s).

## Written outside my own folders
- `project/tests/unit/test_cruiser_room_n45.gd`, one line in `docs/decisions.md`, one in `tools/debt/accepted.jsonl` (dev lines). Nothing in `police/` or `roam_fight/`.

## Found, not mine
- Two of the street's own police cars stand 28 % in each other in seed 20, tick 399, off and on alike.

## For the owner
- Turn it on? **Yes.** The two prices of round two, the tight turn and the police cars in each other, are gone.

## Still weak
- A cruiser with no room behind it still turns nearly on the spot (9 of 94).
- Officers on foot stand in the cruisers a little more often than before.

# Rounds one and two, as they were written then

Switch `--cruiser-loose-n45`, off by default, on under `--n45=on`; it needs `--car-loose-n45`. Worked 16:02 to 17:30 on 30 December 2026.
Second round 17:58 to 18:43. The code is the form merged in `ff56b8aca`; round two adds a film scene and this text, no change of the game.

### Round two: seen on film
1. **Does it back out like a driver? Half.** Seed 2, one crash, looked at every 3rd to 12th tick, off and on. It rams the parked cars, steams, stands about 0.6 s,
   then goes backwards out of the gap and drives on. But it **turns nearly on the spot**: 52 degrees over 2.1 m in 0.6 s, a radius of about
   2.3 m for a car 4.6 m long. I saw no sideways slide. There is **one jerk**: between ticks 1225 and 1226 the drawn car changes from its front view to
   its side view and the picture jumps by some 20 degrees. The view is chosen in the drawing, which I did not touch. No reversing lamps light.
2. **Cruisers standing in each other: worse in time, not in number.** chase-clean's count, by car, seeds 1 to 30, final form: 7 pairs off, 7 on; 12.2 s off,
   **24.3 s on**, 12.1 s of that seed 14 alone. In the two cases I traced (seeds 8 and 14) it is not the reversing: a cruiser drives *forwards* into the gap between
   Rivet's stopped car and a standing police car and stays there. The other five pairs were not traced. Nothing mended.
   The same count: cruisers sunk in kerb cars 6 off, 1 on; people in cars 12 cases off, 15 on (not looked into).
3. **Quest 1 is not reached** because of `project/features/vehicles/vehicle_night.gd:36`, `if not svc.world.open_city(): return`: it stands before
   `pursuit.track(svc)`, the only place that sends a cruiser. `open_city()` is false in `project/features/vehicles/vehicle_world.gd:107` and true only in
   `project/boot/city_vehicle_world.gd:177`, the free roam. (Quest 1 does have a car service, through `ArenaCars`; it has no hunting cruiser.) Read, not run.
4. **Tried and taken back: a gentler wheel** (45 % of the lock first). On film it is the better arc: 33 degrees over 2.4 m, radius about 4.2 m. But it failed
   `test_it_backs_out_goes_round_and_hunts_on`: two tries instead of one, and it did not get past the block. Police cars in each other rose to 31.6 s.

Film and stills, same seed, tick and camera: `seed2_on.mp4`, `seed2_off.mp4` (720p, 9 s), `seed2_still_on.jpg`, `seed2_still_off.jpg`, `frames.json` in the masters folder.

### Now against before
1. A cruiser that has driven into parked cars steams for its 1.8 s, backs out, goes round them and hunts on. Before, it stood on the gas until
   Rivet was 110 m away and it was taken off the street.
2. Cruisers that no stick could free: 25 in sixty chases (154 s) became 2 (7 s).
3. The chase is about as hard as before: 57 of 60 ended with his car wrecked before, 54 now, and 1 with him caught.

### What I expected, and whether it held
- *The brief: the old hull holds them.* Only part of it. It held a cruiser for 6 % of the hunting time, but cruisers stood for 16 %. The rest was the driver, who had no reverse.
- *Expected: 0 held.* On seeds 1 to 30 yes. On 31 to 60 two are left (seeds 34 and 45): a cruiser between a wall, the second cruiser and Rivet's stopped car.
- *Expected: a harder chase.* Not seen.

### Earlier work found and used
- car-loose: its hull (`VehicleHull`), its chases and its six held sticks. chase-clean: its count of cars in each other.
- n39: the stall after a crash is what a brake-check pays, so it is not shortened. n40: the cruiser's look at the kerb.

### Landed
- The hunting cruisers meet solid ground as one whole box, like Rivet's car.
- `VehiclePursuitBack` and `VehicleWayOut` (`project/features/vehicles/`): on the gas for half a second and getting nowhere, a cruiser looks once
  for the stick that brings its nose onto an open line, takes it, drives about 7 m down the line and hunts on. Beside his stopped car it stays, so
  its crew gets out. Speeds, numbers and rams are unchanged.
- `cruiser_loose_probe` (`project/dev/chase_clean/`): the count.

### Taken back
- Reversing blindly until the road ahead is open: it hit the same parked cars again.
- Round two: the gentler wheel (above). Round one's film camera stayed on Rivet because the kick is rewritten every frame; the new scene leans the city camera instead.

### See it
`node tools/dev/run.mjs project/dev/n39_vehicles/chase_probe.tscn --windowed --seed=2 --n45=on` (a cruiser crashes near him 17 s in; before: add
`--cruiser-loose-n45=off`). The film is `project/dev/chase_clean/cruiser_loose_film.tscn` with `--chase-film-at=953:901 --chase-film-from=975`.
The count: `node tools/dev/run.mjs cruiser_loose_probe --loose-out=<abs .json> --loose-seeds=1-15 --n45=on`.

### Measured
Bot chases by car, wanted 3, 62 s, `--n45=on` on both sides. A stay is 2.5 s or more within 1.5 m. Held: none of six sticks, 2 s each, takes a copy of the car 3 m away.

| | off, 1-30 | on, 1-30 | off, 31-60 | on, 31-60 |
|---|---|---|---|---|
| **held** | **15 (93 s)** | **0** | **10 (61 s)** | **2 (7 s)** |
| share of the hunting time | 6.8 % | 0 % | 4.9 % | 0.5 % |
| all stays | 48 (246 s) | 31 (111 s) | 33 (167 s) | 43 (155 s) |
| wrecked / caught / still running | 27 / 0 / 3 | 28 / 1 / 1 | 30 / 0 / 0 | 26 / 0 / 4 |
| way driven, mean | 504 m | 468 m | 420 m | 484 m |
| health lost, mean | 98.0 | 99.2 | 100.0 | 94.6 |
| rams, mean | 3.07 | 3.37 | 4.03 | 3.80 |
| cruisers in each other, my count | 8 (2.7 s) | 9 (8.9 s) | 19 (6.4 s) | 28 (4.7 s) |

- I looked at seeds 1 to 45 while building. Only 46 to 60 were never looked at: held 2 (20 s) off, 0 on.
- On 31 to 60 the standing time hardly fell (167 to 155 s). Much of what is left is the 1.8 s stall plus backing out, now more often.
- The two halves disagree on whether he gets further or less far, so I read no change in difficulty from them.
- **Cruisers in each other: not proven clean.** My count rose from 27 to 37 over sixty chases (9.1 to 13.6 s). Most are touches of under half a second; 7.5 s
  is one pair at the end of seed 15, bumper to bumper behind the caught Rivet. chase-clean's own count (seeds 1 to 30) gave 6 police pairs off and 6 on,
  but with an earlier form of the switch; round two repeated it with the last one (above).
- Simulation of all cars, mean a tick, headless, up to two hunters: 1.02 ms off, 1.00 ms on (45 chases a side); no difference beyond noise. **Six cruisers were not measured**: the
  pursuit never sends more than two at once. Nor did I time the one look after a crash by itself.
- Off: the state hash of every second equals the one from before my change on seeds 1 to 15, in the last form.
- The first count said 0.2 % held, which would have ended the work: my probe gave the cruiser's copy Rivet's new hull. Mended before anything was built. A trial
  of the mended count on Rivet's own car covers seeds 1 to 15 only (5 held).

### Checks
- Unit, `--changed=int-n45`: every test ran and GUT's own summary says 9012 passed, 4 pending, none failed. But the runner hit its 600 s limit while GUT was
  closing and wrote no result file, so by the runner this is no pass. The seven car test files alone, afterwards: 45 passed, 0 failed.
- Lint: all 23 checks pass (the commit hook, full).
- Athena's gate over this same code at the merge: 9075 units, 73 scenarios with quest 1's, lint, all green.
- Round two, after taking the wheel back: `test_cruiser_loose_n45` 6 of 6; `city_chase`, `vehicle_carnage`, `vehicle_drive` 3 of 3; **`test_crowd_readback` is red on this tree**, not from me (next section).
  I did not run the quest scenarios again.

### Written outside my own folders
- `project/data/tables/launch_flags.json` (the switch's row, which was missing), `docs/decisions.md` (one line), `tools/debt/accepted.jsonl` (4 lines),
  `project/tests/unit/test_cruiser_loose_n45.gd` (6 tests). Nothing was needed in `police/` or `roam_fight/`.

### Found, not mine
- `test_no_shipped_script_reads_a_viewport_back_synchronously` fails since `n45-crowd-upright` was merged: `project/features/characters/crowd_upright_baker.gd` calls
  `get_texture().get_image()`, which only `crowd_readback.gd` may.
- Two cruisers stop bumper to bumper when they reach a stopped Rivet, partly in each other (seed 15, tick 1960): `project/features/vehicles/vehicle_pursuit_gap.gd` eases off only while closing.

### For the owner
- Turn it on? **Yes, I would.** A police car that frees itself beats one that spins its wheels until he is gone, and that is what the film shows. The price is a
  turn that is too tight, and cruisers that stand in each other longer beside his stopped car.

### Still weak
- Some cruisers crash again after getting out and stall a second time (seeds 4, 14, 19).
- The tight turn. The gentler wheel is the way, but it then needs a longer way back before it goes forward, or it does not get past a wide block.
- One crash of one seed was filmed; the others are numbers.

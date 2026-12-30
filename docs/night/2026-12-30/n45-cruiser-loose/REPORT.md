# n45 cruiser-loose: report

Switch `--cruiser-loose-n45`, off by default, on under `--n45=on`; it needs `--car-loose-n45`. Worked 16:02 to 17:30 on 30 December 2026.
**Not finished: there is no film or still pair, the scenarios did not run, and the wide unit run timed out at its end (see Checks).**

## Now against before
1. A cruiser that has driven into parked cars steams for its 1.8 s, backs out, goes round them and hunts on. Before, it stood on the gas until
   Rivet was 110 m away and it was taken off the street.
2. Cruisers that no stick could free: 25 in sixty chases (154 s) became 2 (7 s).
3. The chase is about as hard as before: 57 of 60 ended with his car wrecked before, 54 now, and 1 with him caught.

## What I expected, and whether it held
- *The brief: the old hull holds them.* Only part of it. It held a cruiser for 6 % of the hunting time, but cruisers stood for 16 %. The rest was the driver, who had no reverse.
- *Expected: 0 held.* On seeds 1 to 30 yes. On 31 to 60 two are left (seeds 34 and 45): a cruiser between a wall, the second cruiser and Rivet's stopped car.
- *Expected: a harder chase.* Not seen.

## Earlier work found and used
- car-loose: its hull (`VehicleHull`), its chases and its six held sticks. chase-clean: its count of cars in each other.
- n39: the stall after a crash is what a brake-check pays, so it is not shortened. n40: the cruiser's look at the kerb.

## Landed
- The hunting cruisers meet solid ground as one whole box, like Rivet's car.
- `VehiclePursuitBack` and `VehicleWayOut` (`project/features/vehicles/`): on the gas for half a second and getting nowhere, a cruiser looks once
  for the stick that brings its nose onto an open line, takes it, drives about 7 m down the line and hunts on. Beside his stopped car it stays, so
  its crew gets out. Speeds, numbers and rams are unchanged.
- `cruiser_loose_probe` (`project/dev/chase_clean/`): the count.

## Taken back
- Reversing blindly until the road ahead is open: it hit the same parked cars again.
- A film scene with the camera on the cruiser: the camera stayed on Rivet and I did not find out why.

## See it
`node tools/dev/run.mjs project/dev/n39_vehicles/chase_probe.tscn --windowed --seed=2 --n45=on` (a cruiser crashes near him 17 s in; before: add
`--cruiser-loose-n45=off`). I have not watched this myself.
The count: `node tools/dev/run.mjs cruiser_loose_probe --loose-out=<abs .json> --loose-seeds=1-15 --n45=on`.

## Measured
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
  is one pair at the end of seed 15, bumper to bumper behind the caught Rivet. chase-clean's own count (seeds 1 to 30) gave 6 police pairs off and 6 on, and
  cruisers sunk in kerb cars 6 off and 1 on, but with an earlier form of the switch; I did not repeat it with the last one.
- Simulation of all cars, mean a tick, headless, up to two hunters: 1.02 ms off, 1.00 ms on (45 chases a side); no difference beyond noise. **Six cruisers were not measured**: the
  pursuit never sends more than two at once. Nor did I time the one look after a crash by itself.
- Off: the state hash of every second equals the one from before my change on seeds 1 to 15, in the last form.
- The first count said 0.2 % held, which would have ended the work: my probe gave the cruiser's copy Rivet's new hull. Mended before anything was built. A trial
  of the mended count on Rivet's own car covers seeds 1 to 15 only (5 held).

## Checks
- Unit, `--changed=int-n45`: every test ran and GUT's own summary says 9012 passed, 4 pending, none failed. But the runner hit its 600 s limit while GUT was
  closing and wrote no result file, so by the runner this is no pass. The seven car test files alone, afterwards: 45 passed, 0 failed.
- Lint: all 23 checks pass (the commit hook, full).
- **Scenarios: not run**, quest 1 included. That quest 1 is not reached rests on reading only: the pursuit acts only where `open_city()` is true.

## Written outside my own folders
- `project/data/tables/launch_flags.json` (the switch's row, which was missing), `docs/decisions.md` (one line), `tools/debt/accepted.jsonl` (4 lines),
  `project/tests/unit/test_cruiser_loose_n45.gd` (6 tests). Nothing was needed in `police/` or `roam_fight/`.

## Found, not mine
- Two cruisers stop bumper to bumper when they reach a stopped Rivet, partly in each other (seed 15, tick 1960): `project/features/vehicles/vehicle_pursuit_gap.gd` eases off only while closing.

## For the owner
- Turn it on? **Not yet.** First the scenarios, chase-clean's count with the last form, and a look at it in the window. If those are clean, yes.

## Still weak
- Some cruisers crash again after getting out and stall a second time (seeds 4, 14, 19).
- Nobody has seen it move: everything here is numbers.

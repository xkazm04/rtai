# n45 chase-bites: report

`--chase-bites-n45` works and is committed on `n45-chase-bites`: off by default, on under `--n45=on`, free roam only. Worked 22:15 to 23:50.

## Now against before
1. **When Rivet is stopped, the police stop round him:** one car at his nose, one at his tail. Before, they rolled past and parked nine metres off.
2. **Then he has 2.7 seconds.** The crews get out, aim and hold their fire, and one officer runs to his door. If he drives out he is away; if he stays he is pulled out and stands on foot among them.
3. **Catches with `--n45=on`:** 0 of 60 chases before, 12 of 60 now (good driver 5 of 30, average driver 7 of 30).

## What I expected, and whether it held
- **More catches, fewer for the good driver:** held with the two older switches on. With them off it is the other way round: 14 for the good driver, 7 for the average one.
- **Break-outs from under the pistols:** rarer than I wanted. With `--n45=on` the bots were held at gunpoint 14 times and drove out twice. The bots do not know what the officers mean; a player may do better.
- **The chase ends less often in a wreck:** only slightly. Most chases still end that way (44 of 60, before 47).

## Earlier work used
- **d40:** its side-street junctions and timing.
- **n39:** the crews, and the owner's no to a "busted" card. An arrest here is a fight on foot.
- **free-spot, block-men, cruiser-loose:** officers getting out at the doors, the aim before a round, and braking for standing police cars.

## Two ways on ten seeds
- **Lead:** a cruiser ahead of him stays ahead and slows him. Alone it lost, because hardly any cruiser was ever ahead of him.
- **Cut:** a cruiser that has lost him comes out of a side street ahead. It won, because it brings the cars.
- I kept cut, and "lead" as what a car does once it is ahead. So this is not a clean "keep one".

**About cut:** the cruiser does not really drive the parallel street. Once it has been 46 m or more behind for 2.5 s, it is moved to a side street at least 40 m from him, out of his view. It is the same car, not one more.

## See it
`node tools/dev/run.mjs project/dev/n39_vehicles/chase_probe.tscn --windowed --seed=18 --chase-driver=careful --chase-calm=60 --n45=on`

The arrest comes at about 33 s. Add `--chase-bites-n45=off` for before; `--seed=19` shows the break-out at about 44 s.

## Measured
Thirty bot chases a cell, seeds 1 to 30, 62 s, wanted 3. I looked at seeds 1 to 20 while building.

| `--n45=on` (both older switches on) | good, off | good, on | average, off | average, on |
|---|---|---|---|---|
| **caught** | 0 | **5** | 0 | **7** |
| wrecked / still running | 21 / 9 | 23 / 2 | 26 / 4 | 21 / 2 |
| boxed in over 2 s | 10 | 12 | 16 | 17 |
| of those, got out | 4 | 4 | 6 | 6 |
| longest time without a police car within 25 m, mean | 6.0 s | 4.4 s | 5.0 s | 4.4 s |
| **police cars in each other** | 14 (14.1 s) | 10 (10.6 s) | 11 (19.1 s) | **18** (13.7 s) |
| police cars in walls | 0 | 0 | 0 | 0 |
| rams | 75 | 92 | 122 | 130 |
| officers run over | 41 | 26 | 47 | 20 |

| Normal start (both older switches off) | good, off | good, on | average, off | average, on |
|---|---|---|---|---|
| **caught** | 5 | **14** | 0 | **7** |
| wrecked / still running | 22 / 3 | 14 / 2 | 24 / 6 | 22 / 1 |
| boxed in over 2 s | 17 | 20 | 18 | 18 |
| of those, got out | 4 | 5 | 6 | 8 |
| longest time without a police car within 25 m, mean | 5.5 s | 4.8 s | 5.3 s | 4.6 s |
| police cars in each other | 37 (37.2 s) | 28 (24.7 s) | 73 (28.5 s) | 28 (40.0 s) |
| police cars in walls | 53.6 s | 25.8 s | 94.8 s | 56.6 s |
| rams | 70 | 77 | 116 | 123 |
| officers run over | 62 | 19 | 69 | 47 |

- **"Caught"** is a car pulled empty, or one that stood 5 s with a police car beside it. The off columns can only have the second kind.
- **"Must not rise" is not fully met:** for the average driver with `--n45=on` the pairs rose from 11 to 18, though their time fell. In a normal start their time rose from 28.5 to 40.0 s, though their number fell. I did not trace them.
- **Switch off:** the state hash of every second equals the one from before my change on seeds 1 to 6.
- **Cost:** the cars' step took about 1.1 ms a tick on both sides. I took no frame times in a window.

## Checks
- **Lint:** all 23 checks pass, full run on the final code.
- **Unit:** 77 passed, 0 failed, in thirteen files: the seven new tests, the pursuit's neighbours and `test_crowd_readback`. No full suite.
- **Scenarios:** `city_chase`, `vehicle_carnage` and `vehicle_drive` pass. `city_chase` first missed its time budget while other runs were going; alone it passed.
- **Quest scenarios not run.** Quest 1 is not reached by reading the code: only the free-roam world answers `open_city()` with true, and quest 1 has its own way into `CityHeat`.

## Outside my folders
- `project/boot/`: `city_chase.gd`, `city_crew_exit.gd`, `crew_fade.gd`
- `launch_flags.json`: the switch's row was missing, so I added it
- `project/dev/chase_clean/car_chase.gd` (it can take the average driver), the count in `project/dev/chase_bites/`, the new unit test, `docs/decisions.md`, `tools/debt/accepted.jsonl`

## Found, not mine
- When he gets out, the officers are gone for a moment (under 0.1 s), and the block's two shield officers come back as plain ones (seed 18, tick about 1985). It looks like the hand-over from the crowd to the fight on foot. I did not check it on an ordinary exit.
- A taxi stands visibly on top of a cruiser in the arrest film (seed 18, from about tick 1700). My count covers police cars only.

## For the owner
**Turn it on? Yes, together with `--car-loose-n45` and `--cruiser-loose-n45`.** With those two off his car still wedges, and the good driver is then caught in 14 of 30.

## Still weak
- **The officer at the door is not always there.** In 4 of the 9 arrests on seeds 1 to 20 (`--n45=on`) none had a clear way to it, and Rivet is pulled out with the officers a few metres off.
- **At a roadblock with no hunting cruiser near** nobody arrests him, however long he stands there.
- **A player will not notice** the lead by itself, nor the shorter time without a police car.
- **Nobody has played it by hand.** The 2.7 seconds are my guess.

Takes are in `C:/Users/kazda/kiro/gtai-masters/n45/chase-bites/` with `frames.json`: the arrest off and on (seed 18, 12 s, the same ticks), the break-out (seed 19, 8 s, no before because that chase is over by then), a still pair and an enlargement.

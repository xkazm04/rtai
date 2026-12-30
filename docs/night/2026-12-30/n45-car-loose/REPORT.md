# n45 car-loose: report

Switch `--car-loose-n45`, off by default, on under `--n45=on`. Worked 14:35 to 15:57 on 30 December 2026.

## Now against before
1. After a crash into parked cars, a prop or a house, gas or reverse always takes Rivet's car away again. Before, 13 crashes in thirty
   chases left it wedged for 90 s in all, and nothing the player could hold for 2 s freed it.
2. The car stops at what it hits, or turns off it, where its nose used to sink in between two parked cars.
3. A chase gets further: 504 m on average against 410 m. No chase of the thirty ended with him caught at the kerb; before, 5 did.

## What I expected, and whether it held
- *The brief's guess: two cars push him at once and each push undoes the other.* Half right. The pushes do undo each other, but they come
  from the solid square metres under parked cars and props. In none of the 13 cases was it a cruiser or a car in traffic that held him.
- *Expected: 0 held cases with the switch on.* Held, also on seeds 31 to 60, which I had not looked at while building.
- *Is it the bot?* In the other 10 of the 23 stays, yes: some stick frees the car and the bot does not find it. I left the bot as it is,
  so that both sides of the count drive alike.

## Earlier work found and used
- n45-chase-clean: its take, its thirty seeds and its finding that the gap is the weak place. My off side replays its chases hash for hash.
- `torque_pin` (n45 together): the idea to play a moment again and hold one input.
- n40 vehicles had met the same solid metres for the cruisers and taught them to steer round; how a car leaves them was never touched.

## Landed
- `VehicleHull` (`project/features/vehicles/vehicle_hull.gd`): the car Rivet drives meets solid ground as one whole box. Only an edge with
  open ground before it pushes, and a step that would end inside something is not made. Bounce, damage rule and spin are the old ones.
- `car_loose_probe` (`project/dev/chase_clean/`): the count, with six held sticks tried at every stuck moment.

## Taken back, not built
- Nothing was taken back.
- Not built: parked cars that give way when rammed. The city's chunks draw and stamp them, which is outside this lane, and no held case is
  left that needs it. So the brief's "two ways compared" was not done; I had one way.

## See it
`node tools/dev/run.mjs project/dev/n39_vehicles/chase_probe.tscn --windowed --seed=2 --n45=on` (the crash comes 12 s in;
before: add `--car-loose-n45=off`).
The count: `node tools/dev/run.mjs car_loose_probe --loose-out=<abs .json> --loose-seeds=1-5 --n45=on`.

## Measured
Both arms with `--n45=on`; the off arm adds `--car-loose-n45=off`. A "stay" is 2.5 s or more within 1.5 m of one spot in a car that can still
drive. "Held": none of six sticks (gas or reverse, with left, straight, right), held for 2 s, took it 3 m away.

| Bot chases by car, wanted 3, 62 s | off, seeds 1-30 | on, seeds 1-30 | on, seeds 31-60 |
|---|---|---|---|
| **held stays** | **13 (90 s)** | **0** | **0** |
| all stays | 23 (139 s) | 18 (79 s) | 14 (65 s) |
| time driven | 935 s | 1042 s | 929 s |
| wrecked / caught / still running | 22 / 5 / 3 | 27 / 0 / 3 | 30 / 0 / 0 |
| health lost, mean | 98.0 | 98.0 | 100.0 |
| rams, mean | 2.3 | 3.1 | 4.0 |
| way driven, mean | 410 m | 504 m | 420 m |
| largest shift in a tick beyond his speed | 0.15 m | 0.06 m | 0.08 m |
| most turned in a tick when nearly still | 2.4 degrees | 3.6 degrees | 3.8 degrees |

- There is no off side for seeds 31 to 60, so only their "held" row says something.
- The turn is the old spin from a hit; its cap (4 rad/s, 3.8 degrees a tick) is unchanged.
- This is not chase-clean's count (11 times, 155 s): that one counted cars drawn over each other, this one counts a car that does not get away.
- Frame time, seed 2, 20 s chase, windowed with vsync, in the order off, on, on, off: mean 16.69, 16.68, 16.68, 16.68 ms; 99th percentile 19.5, 20.3, 19.9,
  19.8 ms; frames over 25 ms: 1, 0, 0, 1. The simulation alone: 0.86, 0.92, 0.94, 0.81 ms, so about 0.1 ms more with the switch on.
- Switch off: the state hash of every second equals the one from before my change on all 30 seeds.

## Checks
- Lint: all 23 checks pass (the commit hook, full).
- Unit, `--changed=int-n45`: 8998 passed, 0 failed, 3 skipped.
- Scenarios, `--changed=int-n45`: all 54 ran and none failed, but the run ended "contended": `corpse_horde` missed its time budget (24.5 ms
  against 3.0) while three other runs were going. Alone afterwards it passed. It has no car in it.
- After these runs only documents changed. The branch merges with `int-n45` at `7449635d1` without a conflict (tried, not committed);
  the checks ran on my branch, not on the merge.

## Written outside my own folders
- `project/data/tables/launch_flags.json` (the switch's row), `docs/decisions.md` (one line), `tools/debt/accepted.jsonl` (the probe's size).
- `project/tests/unit/test_car_loose_n45.gd` (5 tests; one drives 60 random crashes and asks for a way out of each).
- Quest 1: not reached. Its world starts without the free-roam systems, so it has no `VehicleService`; no quest file is touched. A parked car in a fight that he sits in (`--car-seat`) gets the
  same hull; I tested that nowhere but in the unit tests of the class.

## Found, not mine
- The hunting cruisers wedge in the same gaps: they still have the old six points (film `seed2_on.mp4`, right of the taxi). I left them, because the
  police were to stay as they are.
- In the film passers-by stand and read the paper two metres from the crash and from a dead man.

## For the owner
- Turn `--car-loose-n45` on? **I recommend yes.** It takes away a dead end and costs about 0.1 ms.
- Should the cruisers get the same hull? I would try it next, with a count of catches: fewer wedged cruisers means a harder chase.

## Still weak
- The police catch him less: the 5 "caught" ends became 0. The wedge did much of the catching. Whether a chase is now too easy to
  keep going, a person has to feel; the bot is wrecked as often as before or more.
- A parked car does not move when rammed. He no longer sticks, but the hit has no give.
- After a head-on hit gas alone does nothing; one has to reverse. That is as a car should be, but nothing tells the player.

Takes: `C:/Users/kazda/kiro/gtai-masters/n45/car-loose/` with `frames.json`; the card pair is `card_before.jpg` and `card_after.jpg` (seed 2, same tick;
the camera follows his car).

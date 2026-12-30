# n45 car-manners: braking is ready for the owner's card, the queue needs more than a number

## Now against before
- **The game drives exactly as before.** No line of the simulation changed; what is new is two counters, a film scene and this answer.
- **Braking for Rivet (`--traffic-yields`, still off):** standing in the road of ten streets for 75 s each, he is hit 90 times today
  and never with braking on. The street behind him gets slower, but it does not lock up.
- **The queue behind a parked car:** I left the 56 m as they are. A shorter stretch gets few more cars past and makes more of them meet
  nose to nose. The real cause is another one, found and tried out below.

## For the owner: shall city cars brake for Rivet on foot?
**I recommend yes.** Ten streets, seed 1, the traffic of a normal launch, off -> on:

| Rivet | time in all | hit by a car | health lost to cars | cars that get through | longest wait of a car |
|---|---|---|---|---|---|
| stands in the lane | 750 s | 90 -> 0 | 1766 -> 0 | 212 -> 151 | 13 s -> 56 s |
| walks across and back | 250 s | 7 -> 0 | 136 -> 0 | 69 -> 57 | 10 s -> 18 s |
| runs up and down the lane | 250 s | 21 -> 0 | 411 -> 0 | 68 -> 45 | 12 s -> 21 s |
| fights in the road, wanted 2 | 400 s | 13 -> 3 | 256 -> 24 | 71 -> 70 | 29 s -> 35 s |

- **Does the street lock up behind him?** No. Cars go round him: 151 get through instead of 212, at 4.0 instead of 4.6 m/s on average. Waits
  over 10 s go from 10 to 92, and the longest wait is 13 to 37 s on nine streets and 56 s on one.
- **Is the road a shield?** Not against the police: they cost him 168 health off and 167 on, he beats 104 and 100 of them, and 30 police
  cars come both times. It does protect him from traffic, so a fight in the road costs him 424 health today and 191 with braking.
- **What still hits him:** in the fights two police cars pulling up at 5.3 and 5.8 m/s, and one car he ran in front of.
- I found no plain fault in the rule and changed nothing in it.

## The queue: why the number does not do it
A parked sedan in the lane, ten streets, 90 s each, seeds 1 to 3 (45 minutes of city a row; the last three rows have fewer seeds):

| free road asked for | cars past | stand-offs over 5 s | near misses | touches |
|---|---|---|---|---|
| **56 m (today)** | 94 | 8 | 5 | 0 |
| 44 m | 102 | 12 | 12 | 0 |
| 50 m, seed 1 | 35 (56 m: 24) | 4 (4) | 5 (1) | 0 |
| 40 m, seeds 2 and 3 | 58 (56 m: 70) | 13 (4) | 9 (4) | 0 |
| 36 m, seed 1 | 25 (56 m: 24) | 7 (4) | 2 (1) | 1 |

Near miss: under 2 m of air, or under 0.7 s to contact, on the same lane line. **No length is free of cars that meet head-on, today's 56 m
included**, so there is no shorter one to take.

**The cause.** A car that has passed swings back into its lane 10 to 11 m beyond the sedan. If a car comes towards it, it stops 8 m
before that car although its own lane is free. The other one stops too. Both stand, up to 73 s, and the queue stands behind them
(`project/features/city/sim/sim_car_tidy.gd`, `_behind`, the facing case, and `tidy_behind` in `native/sim_core/src/car_tidy.cpp`).
**So `--traffic-n45` does have a long standstill left**, behind a car parked in a lane.

**Tried, not kept:** in a trial library the returning car rolls on at 4 m/s (one line). Seeds 1 and 2 at 56 m: stand-offs 6 -> 1, cars past
68 -> 83, no touch, but near misses 2 -> 10. Your brief says to leave it when it needs more than the number, so it is out again.
**I recommend a short brief for it,** with both twins, and the near misses looked at on film first.

## Expected, and did it hold
- *A stretch between 36 and 56 m would be safe and quicker.* No.
- *Braking might make the road a safe place in a fight.* Not against police.

## Earlier work used
d9 (`--traffic-yields`), n9 (cars hit Rivet), the reports of n45 traffic, no-standoff and yes-live, `TrafficOverlapTally`. `docs/decisions.md` had
nothing on where the 56 m come from.

## Landed, taken back
- Landed: `project/dev/car_manners/` (`pass_probe`, `yield_probe`, `yield_film`), two lines in `docs/decisions.md`.
- Taken back: the trial build. `native/` is unchanged; the libraries are the stamped ones of `n45-int`, copied, and
  `node tools/native/build.mjs --check` says FRESH.

## See it
`node tools/dev/run.mjs project/dev/car_manners/yield_film.tscn --windowed -- --seed=1 --film-street=3 --traffic-yields`, and the same without the
last flag. Films of 10 s and stills at tick 522, same seed and camera: `C:/Users/kazda/kiro/gtai-masters/n45/car-manners/`.

## State of the checks
- **Lint:** all 23 checks pass. Two debt lines signed for the new dev folder.
- **Unit:** `test_crowd_readback` and `test_traffic_n45`: 16 passed, 0 failed.
- **Scenarios:** 13 passed, 0 failed: `traffic_yields_rivet`, `vehicle_yield`, `car_knocks_rivet`, and ten that play quests. **Quest 1's hash does not
  move.** The full suites were not run, as told.
- **Parity:** bit for bit over 1200 steps, planted fault caught. The passing counter gives the same ten hashes with the restored library as the
  trial library did at 56 m.

## Written outside my own folders
`docs/decisions.md`, `tools/debt/accepted.jsonl` (two lines for the new dev folder). No quest file. Images used: 0.

## Found, not mine
- A dev scene that builds the city without the wanted system has police cars that ram through everything at 17 m/s. `vehicle_yield` and
  `traffic_yields_rivet` build it so too, but ask for no police cars.

## Still weak
- The braking table is one seed on ten streets, with a scripted stick and the average test player; nobody played it by hand.
- Three seeds show that shorter is not better; they do not settle small differences.
- I looked at the films as sheets of 20 frames and at the stills, not at full speed.

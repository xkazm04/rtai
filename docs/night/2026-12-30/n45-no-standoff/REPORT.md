# n45 no-standoff: a crossing sorts itself out, and Rivet's car is solid

**Now against before** (`--traffic-n45=on --free-spot-n45=on` on both sides; both still off by default)
- Before: at 338,1606 four cars waited for each other for up to 102 s. Now the longest wait in that run is
  under 10 s, and the street drives 5.3 m/s instead of 2.6.
- Before: officers in the chase ran through Rivet's parked car. Now nobody does, in six runs of six.
- No car is taken away for it: cars that vanish in view stay at 0.

**What I expected, and whether it held.** The brief guessed at a full exit, or each seeing the next as "inside". Neither:
all four had a free exit. They waited for a fifth car that had been let in and could not move. A passer-by crossing
the road walked on the spot against its side, and the car took him for somebody before its nose. The 110 s jam at Toner
Room, seed 1, has the same pair at its head. A second cause showed only once that was gone: a car's waiting clock
went back to zero whenever its exit was full for a moment, so the longest waiting was not served first.

**Earlier work used:** the traffic piece's junction rule and its probe, free-spot's findings with ticks, the doctor, `with_solids`
(n9) for the cells. `docs/decisions.md` had nothing on people and standing cars.

## Landed

1. `--traffic-n45`, both twins: a car is held only by who stands before its nose; somebody crossing stops short of a car and
   goes back after 3 s; a car let in but held outside the junction gives its turn back after 3 s; the longest waiting
   keeps its place, and one with a full exit holds nobody up.
2. `--free-spot-n45`: the ground under a car somebody left on the street counts as a prop, like a kerb car's: for passers-by,
   officers, rounds and Rivet. It ends when he drives off. A test gets in from the pavement side.
3. The probe can say how long cars wait at a junction and why (`--probe-waits=on`, `--probe-watch=<x,y>`), and
   `city_drive --drive-look=<x,y>` films a place away from Rivet.

**Taken back:** nothing. **Not done:** item 3, the two cruisers that stand 17 % in each other (chase, seed 3, tick 820).

## Measured

Rivet standing at the start, seeds 1, 2, 3, 120 s each, before -> after:

| | Toner Room | Dock 9 | Turf A |
|---|---|---|---|
| Longest wait at a junction, s | 110, 17, 24 -> 12, 12, 10 | not measured -> 19, 22, 32 | 21, 102, 29 -> 18, 10, 10 |
| The part of it with a free exit, s | 110, 16, 13 -> 10, 10, 9 | not measured -> 9, 7, 11 | 14, 99, 17 -> 10, 10, 9 |
| Junctions entered, all seeds | 921 -> 981 | 146 -> 133 | 908 -> 1030 |
| Mean speed, m/s | 2.8, 5.0, 4.9 -> 3.8, 3.6, 4.8 | 4.6, 3.7, 3.6 -> 4.1, 4.5, 5.0 | 4.5, 2.6, 4.2 -> 4.6, 5.3, 4.7 |
| Pairs of cars in each other (seconds) | 1 (2.2) -> 1 (0.4) | not measured -> 1 (2.4) | 1 (2.8) -> 1 (0.2) |
| Cars that vanished in view | 0 -> 0 | 0 -> 0 | 0 -> 0 |

The Dock 9 "before" run was cut off by my own time limit; its speeds and junctions are from the free-spot report.

People inside Rivet's car (0.3 m or more), chase, 25 s, counted headless every tick:
- without the solid cells: seed 1 two officers (ticks 269 to 310), seed 2 one (1218 to 1254);
- with them: nobody, seeds 1 to 6.

The scene doctor, both switches on: city_toner seed 2 has 0 findings (before 1, Rivet in his own car); city_chase seed 3 has the two
cruisers, as before. Chase seeds 1 and 2 and Toner Room seeds 1 and 3 have **no valid doctor run**: the capture queue was too
long, and one chase run fell into minutes when I had the cells off for a comparison. The headless count stands in for the chase.

## State of the checks

- Parity: bit for bit over 1200 steps, tidy traffic and free spot too; planted fault caught. The probe also gives the same
  numbers on both twins over 7200 steps (Toner Room, seed 1).
- Unit, against the commit this branch was cut from: 1474 passed, 0 failed, in four parts. (`int-n45` itself has moved on.)
- Scenarios, `--changed=int-n45`: 71 of 71, in four parts; the switches are off there.
- Lint: all 23 checks pass; eleven debt rises accepted (longer files, the probe).

## Outside my folders

`project/features/city/stream/city_residency.gd` (the cars' cells), new `project/boot/city_car_cells.gd`, `project/dev/sim/`,
`native/SConstruct`, two unit tests, `docs/decisions.md`.

**After the merge the native DLLs must be rebuilt:** `node tools/native/build.mjs`.

## See it

`node tools/film/take.mjs city_drive --out=<file.mp4> --unit=tick --from=2400 --seconds=15 -- --seed=2 --drive-start=turf_a
--drive-look=332,1609 --traffic-n45=on --free-spot-n45=on`

Take: `C:/Users/kazda/kiro/gtai-masters/n45/no-standoff/junction_after.mp4` with `frames.json`: that junction, seed 2, seconds 40 to 55.
**The film of the same junction before is missing:** the capture queue did not get to it in my time. The picture stands a
little north-east of the junction, so its southern arm is out of sight.

## Found, not mine

- Dead passers-by vanish in view (chase, seed 1, ticks 552 and 918), and one slides 1.7 m on one drawing at tick 268. Known.

## For the owner

Nothing new to decide. I recommend turning `--traffic-n45` and `--free-spot-n45` on together; the jam was the last
reason I know of against it.

## Still weak

- Toner Room seed 2 is slower than before (5.0 to 3.6 m/s) with a third more cars near Rivet. No car there waits over 12 s, and
  about as many get through (331 to 317). It may be the price of letting the longest waiting go after 4 s; 8 s is worth a try.
- At Dock 9 a car can still wait 32 s when its exit is full.
- Somebody held by a car simply turns round after 3 s; he does not walk round it.
- On `run.mjs`, `--drive-look` is reported as an unknown argument by the World's own check, though it works.

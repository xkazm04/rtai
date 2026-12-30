# n45 swing-back: two cars no longer stand nose to nose behind a parked car

Switch `--swing-back-n45`, off by default; it works on top of `--traffic-n45`.

## Now against before
1. **The stand-offs are gone.** Ten streets, seeds 1 to 3, 90 s each: 8 stand-offs over 5 s, the longest 73.5 s; with the switch none.
2. **No scrape and no new touch.** Scrapes 3 -> 0, touches 13 -> 6. All 6 also happen with the switch off.
3. **The queue is not shorter.** 94 -> 95 cars get past, and the longest wait stays 88 s: a car that has hardly pulled out now lets the
   oncoming one by, which costs what the end of the stand-offs brings.

## The near misses of the earlier trial: not fine
The trial let the returning car roll on at 4 m/s without a look. On seed 1 it made 6 scrapes: five with 0.08 to 0.17 m of air at 8 to
10 m/s, one with 0.76 m on a meeting course. The oncoming car set off while the other's tail still stood out. On film
(`trial_near_misses.mp4`): two scrapes by luck, 0.11 m and 0.08 m, and one plain close pass, 0.54 m.
The counter (`PassClose`) now tells them apart. *Scrape*: under 0.25 m at speed, or under 1 m after a course that would have met within
0.7 s. *Close pass*: under 2 m and neither.

## The rule, the same in both twins
- **The returning car** rolls on at 4 m/s while its next 1.2 m keep 0.4 m of air to the other car and its own lane is free.
  It turns in 5 m past the parked car (7 before), and steeper.
- **The oncoming car** waits 24 m off (16 before) while the other is still out, and until it is clear of its way.
- **One that has moved less than 1 m out** and sees a car within 34 m goes back in: the oncoming car has the right of way.
- It applies only round an obstacle standing in the lane. The 56 m are as they were.

## Expected, and did it hold
- *The look at the next metre is enough:* no. It was safe, but the car stopped with its nose already straight and stayed wedged.
- *The trouble is a car that was in sight all along:* no. It is one that turns into the street after the first has pulled out.

## Earlier work used
car-manners (its counters, streets and trial; my off side gives its 94 cars and 8 stand-offs again), no-standoff (the longest waiting does
not simply go first), chase-clean's probe.

## Landed, taken back
- **Landed:** `CitySimCarBack` and `native/sim_core/src/car_back.cpp`, their hooks, the switch's row (the brief said it existed; it did
  not), a parity run of the rule with a planted fault of its own, 5 unit tests, and in `project/dev/car_manners/` the counter, a
  two-car lab (`swing_lab`) and a film scene.
- **Taken back:** the trial's mode, which was in the library only for the comparison.

## See it
`node tools/dev/run.mjs project/dev/car_manners/pass_film.tscn --windowed -- --seed=1 --film-street=1 --swing-back-n45=on`

The meeting is 15 s in. Takes in `C:/Users/kazda/kiro/gtai-masters/n45/swing-back/`: `standoff_off` and `standoff_on` are the same meeting,
4 s against 1 s. `meet_off` is a stand-off that lasts the whole take; in `meet_on`, same seed and ticks, the two never meet.

## Measured, off -> on
| | off | on |
|---|---|---|
| cars past the sedan | 94 | 95 |
| stand-offs over 5 s | 8 | 0 |
| longest | 73.5 s | 0 |
| touches between cars | 13 | 6 |
| scrapes | 3 | 0 |
| close passes | 57 | 45 |
| lab: 22 meetings, those that stand | 16 | 0 |
| ten chases by car, seeds 1 to 10, 30 s: faults of the scene doctor | 28 | 23 |

- In the chases Rivet's health is the same in nine and 58.0 against 56.8 in one; no deaths on either side.
- **Switch off:** the library from before this work and the new one give the same hash in 6 of 6 runs. Quest 1's hash does not move.
- The ten streets ran just before the trial's mode came out; 12 of those runs repeated on the final library gave the same hashes.

## State of the checks
- **Unit:** 46 passed, 0 failed (the new file, traffic, free spot, night umbrella, flags, `test_crowd_readback`).
- **Scenarios:** 19 passed, 0 failed: every one that names a quest or the prologue, and six of the city and its cars.
- **Parity:** bit for bit over 1200 steps, with the rule on both sides too; both planted faults are caught.
- **Lint:** all 23 checks pass, with every tool test.
- The full suites were not run, as told.

## Written outside my own folders
`project/features/city/city_system.gd` (one line), `project/tests/parity/`, `tools/tests/run_parity.mjs`, the unit test,
`docs/decisions.md`, `tools/debt/accepted.jsonl`. No quest file, no images made.

## For the merge
**Build the libraries.** `native/` changed, so every tree needs `node tools/native/build.mjs`; with an old library the switch does nothing.
I built only the debug one, so the build check here says STALE for the release one. A first build in a fresh worktree took about
15 minutes on one worker, because it compiles godot-cpp.

## Found, not mine
- On street 9 cars drive past a standing one with their boxes 0.06 to 0.09 m into each other (seed 1), and two moving cars overlap by
  0.34 m (seed 2), switch on or off.
- A blind spot in the count: it sees cars only within 60 m of the parked one.

## For the owner
Turn it on? **I recommend yes**, with the other mends of the traffic: it takes away a visible fault and costs nothing I could measure.

## Still weak
- The wait behind a parked car itself is as long as before.
- Nobody played it by hand, and I looked at the films as sheets of frames, not at full speed.
- Three seeds; a car that turns in just as the other is beside the sedan could still meet it there. It did not happen in 45 min of city.

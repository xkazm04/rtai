# n45 traffic: city cars that keep a gap

**Now against before**
- Before: the cars at the start of free roam stood inside each other and across the road, in one frozen jam. Now they
  queue with a gap, go round Rivet's parked sedan and drive on.
- Overlapping pairs (over 0.3 m, within 80 m, 5 seeds x 60 s at three places): 4901 before, 3 now, each under 0.5 s.
- Behind `--traffic-n45`, off. Off, the traffic is the old one, number for number.

**The row in Athena's take** was not parked cars. It was moving traffic jammed behind Rivet's own sedan, which the start
leaves in the west-bound lane. The game dropped cars on top of each other, cars further than 80 m from Rivet did not see
each other, and junctions locked up. That needed the simulation, so both twins changed (GDScript and C++).

**What I expected, and whether it held.** Near zero overlaps and faster traffic: held at Toner Room and turf A with the
first version. Not at Dock 9: its streets end at the city's edge, both lanes filled up and nobody could turn back. That
took a second round, and the film showed a standoff there that my counter had missed.

## Measured

Seeds 1 to 5, 60 s each, Rivet standing at the start, off -> on:

| | Toner Room | Dock 9 | Turf A |
|---|---|---|---|
| Overlapping pairs within 80 m | 1153 -> 0 | 2355 -> 2 | 1393 -> 1 |
| Seconds they overlapped, summed | 15720 -> 0 | 18880 -> 0.2 | 17256 -> 0.4 |
| Overlapping pairs in Rivet's view | 12 -> 0 | 59 -> 0 | 11 -> 0 |
| Cars standing over 15 degrees askew for over 3 s | 133 -> 2 | 171 -> 0 | 134 -> 0 |
| Mean speed, m/s | 0.4-0.9 -> 3.6-4.5 | 2.1-2.7 -> 4.0-7.6 | 0.5-0.7 -> 3.5-5.2 |
| Junctions entered, all seeds | 258 -> 815 | 219 -> 103 | 281 -> 814 |
| Cars that vanished after standing | 159 -> 8 | 37 -> 5 | 166 -> 4 |
| Cars within 80 m, mean | 59-80 -> 35-40 | 44-51 -> 5-13 | 64-74 -> 33-41 |

- Four minutes at seed 11: 3253 overlapping pairs before, 5 now (1.7 s in all), none askew. No jam builds up slowly.
- Cost: a sim step 81 -> 133 us, spawning 18 -> 27 us a tick (Toner Room, 30 s, two runs each, busy machine).
- Police chases: they still work. Ten seeds a side, off and on: one chase undecided after 60 s on each side, the rest ended in a
  wreck or a catch; 3.4 and 3.7 cruisers sent, 2.4 and 2.3 roadblocks, 3.8 and 2.5 rams a chase. Fewer rams may be
  chance, ten runs cannot tell. The bot hit walls more often (2 and 19 HP a chase), traffic about as often (13 and 16).

## Landed

- `project/features/city/sim/sim_car_tidy.gd`, `sim_car_cross.gd` and their C++ twins `native/sim_core/src/car_tidy.cpp`,
  `car_cross.cpp`: the gap, passing, turning, who may enter a junction, turning back where a street ends.
- `project/features/city/city_spawn_spots.gd`: a car appears only where none stands, thinly in streets that end, and not
  at all there while a car is parked in a lane.
- `project/tests/unit/test_traffic_n45.gd` (8 tests) and the counter `project/dev/sim/traffic_overlap_probe.gd`.

**Taken back:** a 36 m spacing at the city's edge (too empty; 24 m now).

**Earlier work used:** w07's passing rule and obstacles, n39's traffic thinning, n40's kerb cars (left alone), t-4's
routes and dead ends, n18's police rules, the wk04 jam probe's flow numbers.

## See it

`node tools/dev/run.mjs city_drive --windowed --timeout=120 --seed=1 --traffic-n45=on`; add `--drive-start=dock_9` for
Dock 9. Takes: `toner_off/on.mp4` and `dock9_off/on.mp4`, each pair one seed and one camera, in
`C:/Users/kazda/kiro/gtai-masters/n45/traffic/`.

## State of the checks

- Lint: all checks pass. One debt rise accepted: `project/dev/sim` grew by the counter.
- Unit, `--changed=int-n45`: 8693 passed, 0 failed, 3 skipped (it chose the whole suite).
- Scenarios, `--changed=int-n45`: 62 of 62 passed. They run with the switch off.
- Twins: exact over 1200 steps with the old and the new traffic; the planted fault is caught.

## Outside my folders

`project/boot/city_vehicle_world.gd` (tells the spawner where service cars stand), `project/tests/parity/city_parity.gd`,
`project/tests/parity/run_parity.gd` and `tools/tests/run_parity.mjs` (parity also runs the new traffic),
`tools/gen_constants/sim_constants.json`, `tools/debt/accepted.jsonl`, `docs/decisions.md`, `project/dev/sim/`, one unit
test. No quest file touched, no images made.

## For the merge

**Rebuild the native DLLs after merging** (`node tools/native/build.mjs`, then `node tools/native/sync.mjs`). With an old
DLL the switch changes only where cars appear, not how they drive.

## For the owner

Turn `--traffic-n45` on? I recommend yes. The price is a quieter street: about half as many cars near Rivet, and only 5
to 13 at Dock 9, because the old numbers were the jam itself. The city's total is unchanged.

## Still weak

- A car that stands 20 s is still taken away, sometimes in view: 9 to 14 in four minutes at each place, 49 to 204 before.
- A car coming back into its lane behind a queue can stand at about 23 degrees until the queue moves (2 in 15 runs).
- Dock 9 is quiet now. More cars there need a road that goes on, not a rule.
- All counts were taken with Rivet standing still; only the chases had them driving.

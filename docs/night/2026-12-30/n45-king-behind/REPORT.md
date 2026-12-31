# n45 king-behind: report

Switch `--king-behind-n45`, off by default, drawing only. 31 December, 02:04 to 03:14. The computer was full most of the time.

## Now against before
1. The King stands before a parked sedan and one sees all of him: crown, face, the raised cannon. At tick 2800 of look-whole's film too.
2. Before, the sedan was painted over his upper half, in one fight for 138 ticks (2.3 s), while he wound up and struck.
3. Who stands behind a car stays behind it, also when somebody else stands before it.

## What I expected, and whether it held
- *That a car always wins over a boss (the brief's reading):* **no.** A car already dropped under whoever stood before it, but only within
  3.2 m of its middle. The King was asked for by the middle of his own car, 6.6 m long, which stands further off than that.
- *That every boss has it:* no. Torque's four cars: 2 ticks in five fights. It is the King's fault above all.
- *That some wind-ups would be hidden by a car he truly stands behind:* **none** in 157 of the King's and 165 of Torque's. So nothing was
  built for the raised arm; his crown and arm stand well over a sedan.

## Earlier work found and used
look-whole number 6 (film, seed, ticks); draw-order (its card reader and its rule "follow the car's outline"); free-spot; king-cars;
`DentJabOrder`'s way of giving a z back; the King's far-side order (`KingCarStack`).

## Landed
- `ArenaOrder`: who is painted over whom, from the outlines on the ground. `ArenaDepth`: lays it on the z of cars, boss, guards, Rivet
  and his weapon. `ArenaCarFront`: the cars' question goes there. One line in `PropOcclusion` hooks it in.
- `project/dev/king_behind/`: the counter, on the picture as it is set, tick by tick.

**Taken back:** my first rule for two cars that stand *in* one another (the fault `--king-cars-n45` mends). It chose a side at random:
341 ticks wrong one way and 179 the other, where the switch off had 3 and 268. Now their middles decide.
**Not compared in play:** a longer box in `VehicleFront`. It is the city's too, and it paints more people over the car they stand behind.

## See it
`node tools/dev/run.mjs arena --windowed -- --rigs --boss=king --boss-brain=on --duel-kit=on --stance=on --bot=boss --bot-human --seed=5 --king-behind-n45=on`
(46 s in). The count: usage line in `project/dev/king_behind/behind_count.gd`; it also runs without a window.

## Measured: the King, seeds 1 to 7, 48 s each, ticks painted on the wrong side of a car
| | off | on |
|---|---|---|
| the King, before it and under it | 447 | **0** |
| his own car, before it and under it | 268 | 10 |
| his own car, behind it and over it | 3 | 3 |
| a guard, before it and under it | 62 | 3 |
| a guard, behind it and over it | 0 | 2 |
| Rivet, behind it and over it | 2 | 0 |
| wind-ups with 10 or more such ticks | 5 of 157 | **0 of 157** |

What is left lasts 4 ticks at most. All seven fights end in the same state hash off and on.

**The others, off -> on:** Servo (his van), one fight of 40 s: 17 -> 0 ticks. Kronk, two of 40 s: 0 -> 0. Torque, five of 45 s: 2 -> 1,
counted in the form before the last change. Same hashes everywhere. The brief asked for five fights each: Servo and Kronk fell short.
Krump's yard has no cars.

- **Seeds:** 1 to 5 as asked; of the five new ones only 6 and 7 in the last form. Seed 8 ran in the form before it (nothing wrong, off or on); 9 and 10 not at all.
- **My counter was wrong first:** it said the King was covered 63 ticks later than the film shows. Mended, and the King's numbers above are all from after that.
- The off column was counted with a window, the on column without one.

## Films
`C:/Users/kazda/kiro/gtai-masters/n45/king-behind/`: 8 s off and on, seed 5, and pairs of ticks 2800, 2880, 2935. **Both films are from
the form before the last change** (two cars in one another); seed 5 counts 0 in both forms. I did not film the last form.

## What a player will not notice
The guard's and Rivet's rows: a tick or two here and there. What one sees is the King.

## Checks
- **Lint:** all 24 checks pass (the commit hook, on this commit).
- **Unit:** `test_arena_order`, `test_prop_occlusion`, `test_rig_depth_sort`, `test_vehicle_stage_cards`, `test_crowd_readback`,
  `test_arena_cars`: 38 passed, 0 failed.
- **Scenarios:** `arena_pit` and `arena_stations` pass; they run without a picture and with the switch off. Full suites not run, as told.

## Written outside my folder
`project/dev/king_behind/`, `project/tests/unit/test_arena_order.gd`, one row in `launch_flags.json`, one line in `docs/decisions.md`,
four in `tools/debt/accepted.jsonl`.

## For the owner
Turn it on? I recommend yes: drawing only, and it shows the blow one has to answer.

## Still weak
- A man pressed against a car that stands askew (within about 5 cm) goes by the middles and can be drawn on the wrong side; not seen in the count.
- A van is longer than the outline I use (2.3 m to each end, as the game's own contact has it).
- Rivet as a ghost is moved with it, but no fight I counted had him as one before a car.
- Not tried with `--n45=on`; frame time not measured.
- The gauntlet's boss waves on the street are not touched (the city was not mine).

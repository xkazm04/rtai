# n45 city-spell: passers-by go by each other

Switch `--city-spell-n45`, off by default.

## Now against before
1. **The cars are good now, the people were not.** In 30 minutes of walking through ten streets one car stood in another. But 82 times
   somebody walked on the spot: two who met on one line pressed against each other, legs going (on a new street once for 156 s).
2. **With the switch they step aside and go on.** 82 -> 3 on those streets, 31 -> 1 on five new ones.
3. **The first fault a player would notice** came after 32 s (median of ten walks of 180 s); now six of the ten walks have none at all.

## Expected, and did it hold
- *Expected (brief): the queue behind a parked car, or cars in cars, is the worst thing left.* No. With nobody hunted no car stood
  across the road, turned on the spot, stood in a wall or came out of nothing, and there was no stand-off over 10 s.
- *Expected: a sidestep is enough.* No. Alone it made people turn round and round in the corners (4 -> 16), and two were run over in
  the picture. So they also look where they go.

## The rule, the same in both twins
- **Meeting:** a walker steps to his own right 2.6 m before he touches, or away from one who is not on his line; also round one who
  stands or is slower, and round Rivet when he stands still. He never leaves the pavement for it.
- **At the kerb** he turns to where the pavement goes on longer.
- **The road:** he starts over it when no car comes, and lets one by that would be on him.
- **Left as it was:** who runs, flees or riots, and everybody near a Rivet who moves, so tackles stay the same.

## Earlier work used
traffic, no-standoff (its rule for people who cross is what mine adds to), free-spot, chase-clean, swing-back, car-manners' ten streets,
the overlap counter. `docs/decisions.md` had nothing on people who meet.

## Landed, taken back
- **Landed:** `CitySimPeopleAside` and `CitySimPeopleLook` with `people_aside.cpp` and `people_look.cpp`, their hooks, the switch's row (it was
  missing), a parity run with a planted fault of its own, 6 unit tests, and `project/dev/city_spell/`: the probe and its film scene.
- **Taken back:** nothing that was committed. The sidestep alone was tried and not kept.

## See it
`node tools/dev/run.mjs project/dev/city_spell/spell_film.tscn --windowed -- --seed=1301 --film-street=13 --film-walk=14 --city-spell-n45=on`

`run.mjs` ends with FAIL for "unknown arg" on the `--film-*` flags, though they work (the World warns about a scene's own flags).
Look right of the parked pickup in the first 5 s; without the last flag the two men stay there. Takes in
`C:/Users/kazda/kiro/gtai-masters/n45/city-spell/`: `street_off` and `street_on`, and a still of each at tick 330, same camera.

## Measured, off -> on
| | ten streets, 3 min each | five new streets, 3 min | five busy spots, standing 1 min |
|---|---|---|---|
| walks on the spot, times | 82 -> 3 | 31 -> 1 | 5 -> 0 |
| the same, seconds | 66.7 -> 1.2 | 345.0 -> 0.2 | 2.0 -> 0 |
| turns to and fro | 4 -> 2 | 3 -> 0 | 2 -> 0 |
| a car over 0.3 m in another | 1 -> 0 | 1 -> 0 | 0 -> 0 |
| a car 5 to 30 cm in another | 2 -> 0 | 0 -> 0 | 0 -> 0 |
| run over in the picture | 0 -> 0 | 0 -> 1 | 0 -> 0 |
| killed by cars, picture and round it | 26 -> 3 | 15 -> 7 | 2 -> 1 |
| seconds to the first fault, median | 32 -> none in 180 | 18 -> none in 180 | 32 -> none in 60 |
| runs without any | 1 -> 6 of 10 | 0 -> 3 of 5 | 2 -> 5 of 5 |

- Seed 1. **Seed 2**, two of the new streets: walking on the spot 16 -> 2 times (71 -> 0.5 s), first fault 3 and 22 s -> 65 s and none.
- **With `--n45=on`**, five of the ten streets: 51 -> 1 times, first fault 36 s -> none in 180. The five busy spots: as in the table. The other
  five streets were not run with it, for time.
- The two sides are not the same traffic for long: once one man steps aside the street takes another course. Rivet waits for cars
  too, so his walk differs. The counts compare streets, not moments.
- **Cars that stand over 10 s:** 5 off, 7 on, all 7 in one queue at a junction in street 14, the longest 17 s. With seed 2 that street has none on
  either side, so I take it for chance.
- **Switch off:** the library and code from before this work and mine give the same hash in 15 of 15 streets.
- **My counter was wrong twice** (one who turned round, and one who had just stood, counted as walking on the spot). Both sides were
  counted again; the numbers here are from the last form.

- **Frame time off against on: not measured.** Only the off run came through the queue (street 13, windowed, 12 s: mean 4.44 ms, 99th percentile 9.46 ms, no frame
  over 25 ms, sim step 175 us); the on run waited until my time was up. To do: the command below with `--film-cost=12`, off and on in turn.

## State of the checks
- **Unit:** 27 passed, 0 failed: the new file, traffic, swing back, `test_crowd_readback`. One test of mine was red first; its own street was wrong.
- **Parity:** bit for bit over 1200 steps, with the rule on both sides too; its planted fault is caught.
- **Lint:** all 23 checks pass. Eight debt rises signed (the new dev folder, files a few lines longer).
- **Scenarios:** 8 passed, 0 failed: `quest1_input`, `quest1_city_cover`, `city_replay`, `city_parity_ref`, `bodies_crowd`, `bodies_tackle`,
  `traffic_yields_rivet`, `vehicle_yield`. **Not run:** the other scenarios that name a quest, and the full suites.
- **Libraries:** debug and release are built here from the committed `native/` (07055ad4); `node tools/native/build.mjs --check` says FRESH.
- The street counts ran on the build before the last one; after it only a line break in a C++ header and the shape of two GDScript
  functions changed. Parity ran on the last form. The switch-off hash was not taken again on the final library; the replay and quest 1
  scenarios are what checks it there.

## Written outside my own folders
`project/features/city/city_system.gd` (one line), `project/tests/parity/`, `tools/tests/run_parity.mjs`, the unit test, `project/dev/city_spell/`,
`docs/decisions.md`, `tools/debt/accepted.jsonl`. No quest file, no images made.

## What a player will not notice
Who gives way to whom, and that people wait at the kerb. What they will notice is that nobody is stuck any more, and fewer dead in the road.

## For the owner
Turn it on? **I recommend yes.** One thing to know: fewer passers-by are killed by traffic. If the dead in the road were part of the joke, say so;
the sidestep can stay without the look at the road.

## Found, not mine
- Two cars crossed a junction through each other at 11 and 12 m/s, 1.1 m deep, for 1.9 s: normal start,
  `--spell-streets=1 --spell-seed=1`, second 66 (tick 3970), at 653,394.

## Still weak
- People are still run over now and then, most likely by cars that turn: the look takes a car's way as straight. I did not check this.
- He sidesteps facing forward, at 0.7 m/s to the side. I saw it as stills only, not at full speed.
- Two men who meet where neither has room still press against each other; it did not show in these walks.
- The counts read the city's own people. Bystanders of the little street scenes are drawn by other code and were not counted.

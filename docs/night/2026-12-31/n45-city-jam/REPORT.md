# n45 city-jam: a street cannot jam for good at its junction

Under the switch that is there already, `--city-spell-n45` (off).

## Now against before
1. **Before,** with the switch on, two queues beside a parked car could stand nose to nose for ever: nobody got past in 7 of 300 streets.
2. **Now** nobody is stuck in any of 500 streets, and all three waiting cars get past in every one.
3. **The jam is in today's game too.** With the switch off nobody got past in 8 of the 500. The switch only changed which streets it hits.

## Expected, and did it hold
- *Expected (brief, as a guess): a walker who turns back for ever between the queues.* No. No walker stands there.
- *Expected: one cause.* No, three in one ring. The car behind the parked one waits for a gap in the other lane. That lane is a queue that
  cannot get into the junction 30 m on. The junction is shut by the first car's own queue: one car that wants to turn left stands in its
  mouth and keeps its whole way over it, one that is half out keeps its whole way too, and one that waited longest but cannot go
  keeps everybody else out.

## The rule, the same in both twins
- Who stands in the junction and cannot leave shuts only the part he stands on.
- Who cannot go does not hold up those who can.
- Whose way is stood on takes another way after 5 s, as he did already when his exit was full.

## Earlier work used
traffic (`car_cross.cpp`, whose rule for a full exit mends the last case), swing-back, city-spell's street walks, the street of `scenario_vehicle_yield`.

## Landed, taken back
- **Landed:** `car_jam.cpp` and `CitySimCarJam`, three hooks in `car_cross.cpp` and its twin, 4 unit tests, `project/dev/city_jam/` (the count, and who stands where).
- **Taken back:** two earlier forms that were not enough, see the journal.

## See it
Counted: `node tools/dev/run.mjs city_jam_probe --jam-out=C:/tmp/j.json --jam-seeds=48,53,109,161 --jam-arms=off,on --jam-seconds=90`
(`passed` is empty where nobody got past). I made no film and did not look at it in a window.

## Measured, 90 s a street
| the street of `vehicle_yield` | switch off, 500 | on before, seeds 1-300 | on now, 500 |
|---|---|---|---|
| nobody got past | 8 | 7 | **0** |
| all three got past | 490 | 291 | **500** |
| seconds queued, the three together, mean | 38.3 | 38.8 | 34.0 |
| the same, worst street | 263 | 263 | 111 |
| killed by cars in the whole bubble | 37 | 4 | 9 |

- Off, nobody past: seeds 48, 109, 159, 161, 299, 306, 414, 435. On before: 20, 48, 53, 109, 155, 161, 202.
- Seeds 301 to 500 were not looked at while I made the rule.
- In most of these streets something moved again within the 90 s, but nobody had got past; seed 53's knot held for 240 s (yes-two's own check).

**City-spell's street walks, on before -> on now** (ten streets of 3 min with seeds 1, 2 and 3; five new streets and five busy spots with seed 1):

| | seed 1 | seed 2 | seed 3 | new and busy |
|---|---|---|---|---|
| walks on the spot, times | 2 -> 9 | 3 -> 7 | 26 -> 11 | 0 -> 0 |
| the same, seconds | 0.7 -> 3.9 | 1.1 -> 3.9 | 85.9 -> 51.3 | 0 -> 0 |
| killed by cars, picture and round it | 6 -> 3 | 7 -> 5 | 4 -> 3 | 6 -> 0 |

- Together 31 -> 27 times and 88 -> 59 s. **But not better everywhere:** without the one bad street (9, seed 3) it is 9 -> 21 short ones, mostly under
  a second. I take it for chance: ten of the 21 are in street 7, all in different places with no standing car near, and Rivet saw 1.6 to 3 times as many
  people there because his walk went another way. The rule touches cars only. Off it was 82 in ten streets.
- **Cars standing crooked in a junction** for some seconds: 1 -> 2 times.
- **Switch off:** the same hash with the library from before and with mine in 13 of 13 street walks and in the 11 streets of the count I compared.
- **Quest 1 with the switch on:** its hash changes, as yes-two wrote. It is the same new hash (9e2de166...) with the old library and with mine, so this
  piece does not move it further. Turning the switch on means blessing that hash.
- Load: one engine at a time through the governor; builds with 4 jobs.

## State of the checks
- **Unit:** 46 passed, 0 failed: the new file, traffic, city spell, swing back, cop fire, in-picture, `test_crowd_readback`, `test_night_umbrella_n45`.
- **Parity:** bit for bit over 1200 steps; besides, three of the jammed streets (20, 53, 161), 60 s each, same hash in both twins.
- **Scenarios, switch off:** 16 passed, 0 failed, all that name a quest among them. **Switch on for all** (for the test only): 7 of 8,
  `vehicle_yield` green (red with the old library); `quest1_input` red for its hash, see above.
- **Lint:** the last full run was red for two things only, the probe's line breaks (mended) and debt rises (signed); the commit hook ran it all again.
- **Libraries** are not in git; debug and release are built here from the committed `native/`. Not run: the full suites.

## Written outside my own folders
`native/` (`SConstruct`, `car_cross.cpp`, `city_core.h`), `features/city/sim/sim_car_cross.gd`, one unit test file, `docs/decisions.md`,
`tools/debt/accepted.jsonl`, and one line in `n45-in-picture/REPORT.md` (a count I could not vouch for). No quest file, no images.

## What a player will not notice
Which car goes first. What they may notice: a street that jammed now clears.

## For the owner
Nothing to decide here; the yes to city-spell stands. **I recommend turning it on**, with quest 1's hash blessed.

## Found, not mine
- **The jam in a normal launch** (8 of 500 of these streets) goes only when the switch is on.
- **Street 9, seed 3** (`--spell-streets=9 --spell-seed=3 --city-spell-n45=on`): people walk on the spot there for 50 s in all, 85 before.

## Still weak
- One kind of parked car on one map street was counted, not the whole city; a knot over two junctions in a row was not looked for.
- A car in the mouth of the junction whose exit stays full does not look for another way; it waits.

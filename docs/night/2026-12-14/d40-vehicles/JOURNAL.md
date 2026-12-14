# d40 vehicles: journal (2026-12-14, day run)

## Design note

- Read: VERDICT (vehicles call 2 "the box", shared call 4 "more parked cars"), the n40 vehicles,
  souls and squad REPORTs, and the code: `VehiclePursuit` (`_send` spawns every cruiser 44 m back
  on his trail), `VehiclePursuitDrive._box` (the flank must pass him from behind: it cannot outpace
  a sedan at top speed, so `box_s` was 0.0 in every n39/n40 run), `CityRoadblock.find` (the sim
  already finds the first junction ahead of him by tile kind), `GauntletCars` + `vehicle_combat.json`
  `street_cars` (6 cars in 3 of the 8 gauntlet segments; 5 segments park none: crosswalk,
  barricade_line, alley_neck, underpass, market_stalls), and `KerbDresser` (the city curb parks a
  car on 40 % of kerb tiles, baked into the GTCH chunks with a golden hash).
- Worst things, in order: (1) the box never happens, so the flank is a second tail; (2) Dent's
  throw and the squad's car cover have no car in reach in most of the street (5 of 8 segments
  empty); (3) the city curb is baked and already parks 1.5 cars / 30 m, and the cruisers' own
  crashes come from those kerb cars.
- Chosen: (1) under `--cars-n40` the SECOND cruiser is dispatched into a side street at the first
  junction 45-110 m ahead of him, timed to pull into his street just before he reaches it, then it
  runs the existing box (`_box`); when no junction fits within a few seconds it falls back to the
  trail spawn (n39/n40). No cruiser gets faster, MAX_CARS and damage stay. (2) a `street_cars_n40`
  table (per segment, read only under `CarsN40.on()`) adds cars to every segment, each checked by a
  unit test against the segment's props, spawns, the zebra crossing and a clear middle lane.
  (3) the city curb stays as baked (see the decision): more kerb cars there would be more for the
  cruisers to hit and would move the golden bake; the souls/squad limits were measured in the
  gauntlet.

## Cycle 1 (09:10-09:50): the rows and the head-in, built and unit-tested

- `ee90de39f` street cars: `street_cars_n40` (18 cars) added after each segment's own rows under
  the n40 cars, `VehicleCombatRules.street_rows(more)`, one hook line in `GauntletCars`. The
  geometry test checks only the added rows: a w07 row (loading_bay's pickup at x 24) already sits
  1.2 m from a foe spawn, and it stays as it was.
- Head-in: `VehiclePursuitHeadIn` (send, aim, step) + `VehicleHeadInSpot` (where). First try read
  junctions from the sim's 8 m tiles through a new `VehicleWorld.tile()`; the commit hook refused
  it (gdlint max-public-methods 20 on `VehicleWorld`). Now the junction is read from the 1 m cells
  `surface()` already gives: asphalt 7 m beside his street's centre line. The unit drive test (a
  grid street, him at 18 m/s) shows the cruiser start 30 m down the side street, turn in ahead of
  him and hold the box.
- The machine was at 85-100 % CPU from 09:10; the first baseline chase sat in the memory gate and
  was stopped (it would have run the new code anyway). The A/B is now one binary:
  `chase_probe --chase-head-in=off` is n40's trail spawn.

## Cycle 2 (10:00-): the box measured, round 1

`chase_probe`, escape driver, `--n40=on`, wanted 3, 60 s, seeds 1-5, pairs back to back
(off = `--chase-head-in=off`, n40's trail spawn), machine at 50-100 % (other lanes):

| per chase | off | head-in r1 |
|---|---|---|
| box held (s) | 0.0 in 5 of 5 | 0.4 mean; 2 of 5 chases (0.4, 1.6 s) |
| head-in sent / turned in / taken back | - | 11 / 6 / 2 |
| pressure (a cruiser within 15 m) | 0.27 | 0.33 |
| his hp to cruisers | 42.7 | 66.2 |
| cruisers' own losses (hp) | 44.3 | 97.7 |

The box happens now, but the cruisers lose twice as much on their own. Read of seed 1's trace:
the turn began 4 m from his centre line, so a car at 8-10 m/s swung out into the far kerb strip.
Round 2: the turn starts 10 m out on a right turn and 6 m on a left one, at 7 m/s, aimed 12 m into
his near lane; the probe now writes `head_in_ids` so a head-in cruiser's own losses are counted
apart.

Round 2 (same seeds, same machine state class):

| per chase | off | r1 | r2 (kept) |
|---|---|---|---|
| box held (s) | 0.0 | 0.40 (2 of 5) | 0.70 (2 of 5: 2.7, 0.8 s) |
| head-in sent / turned in / taken back (5 chases) | - | 11 / 6 / 2 | 14 / 7 / 4 |
| pressure | 0.27 | 0.33 | 0.33 |
| his hp to cruisers | 42.7 | 66.2 | 33.6 |
| cruisers' own losses | 44.3 | 97.7 | 86.1 (57 of it head-in cruisers) |
| cruisers sent | 2.6 | 3.4 | 4.4 |

Own losses per cruiser sent: off 17, r2 20. The rise is mostly more cruisers in the chase: the
second cruiser now always comes (n40's trail spawn often never found its 44 m of trail). Traced:
the head-in cruisers' losses after the turn are the n40 kind (kerb props and traffic at 13-20 m/s
on the trail); "near" losses are his rams into a boxing cruiser. Kept r2.

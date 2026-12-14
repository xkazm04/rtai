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

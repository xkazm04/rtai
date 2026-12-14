# n40 vehicles: journal (flag `--cars-n40`, also on under `--n40=on`)

## Design note

- What I saw at `--n40=on` (the chase probe, seed 2, the escape driver, wanted 3, 60 s, n39's
  thinned street): two cruisers lost 256 hp on their own against 18 hp near Rivet. A new dev trace
  (`dev/n39_vehicles/cruiser_trace.gd`: the 1 s before each cruiser loss, its stick's reason and the
  1 m cells in front of it) shows every big loss is the cruiser driving STRAIGHT (steer under 0.4) at
  15-22 m/s along the kerb into a block of `C_PROP` cells: the kerb dresser's parked cars (5 x 2 m)
  and 1 m props (lamps, bins). One was on the pavement.
- The cause in the code: `VehiclePursuitAvoid` never looks at walls straight ahead ("walls are the
  trail's business"), and its swerve lines and the trail's corner cut (`VehiclePursuitTrail.run`)
  sample solids every 2.5 m on two thin lines, so a 1 m prop slips between samples. Rivet's own
  trail hugs the kerb (he hits it too), the cruiser cuts along it, and on n39's thinned street
  nothing slows it first: at 20 m/s a parked car is 50-66 hp. That is why round 4 got worse (90 ->
  182 hp a chase): faster, not a new bug.
- The worst things a player would notice: cruisers that crash themselves out (the chase dies on
  its own); a chase that starts in broad day although the gfx lane gave it its own dusk (unused);
  then the car feel (to be filmed).
- Weighed for the kerb: (a) slow cruisers globally near kerbs (dull, loses pressure); (b) a
  separate kerb planner (too big); (c) let the avoid walk the hull's width every metre on all three
  lines, straight ahead included while the cruiser is not turning (steer < 0.5), so a parked car
  ahead makes it take the open lane or brake, and the trail cut checks the same way. Chose (c): the
  smallest change in the place the cause is, measurable on the same probe.
- Chase dusk: the place `city_chase` exists; a `VehicleChaseSky` node beside the car lamps enters
  it when wanted 2+ finds Rivet at a wheel, the grade falls over 2.5 s (every light reads the grade
  live, so lamps and headlights come on half-way), and rises back 3 s after the heat is gone.

## Cycle 1 (00:38-): the cruisers' own losses

- Probe: `chase_probe`, the escape driver, `--n40=on`, wanted 3, 60 s, seeds 1-5; before =
  `--cars-n40=off` (n39 exactly: 217.7 hp a chase of their own, walls 140.7, the same as n39's
  round-4 tally of 218 / 141, so the measure reproduces).
- Built: `VehiclePursuitSense` (the hull's width every metre: `open_m` straight ahead on a line,
  `run` for the trail's cut), wired into `VehiclePursuitAvoid.around` (all three lines, the straight
  one only while |steer| < 0.5) and `VehiclePursuitTrail.run`, both under `CarsN40.on()`.
- Five seeds, before -> after (means a chase):

  | | n39 (`--cars-n40=off`) | n40 |
  |---|---|---|
  | cruisers' hp lost on their own | 217.7 | 99.9 |
  | of it into walls / props (first 16 hits) | 140.7 | 33.8 |
  | per minute of chase | 297 | 140 |
  | a cruiser within 15 m of him (share of the time) | 0.17 | 0.30 |
  | rams on him / officers let out | 2.0 / 0.0 | 4.8 / 2.4 |
  | his hp to cruisers + sim police / traffic / walls | 44 / 28 / 13 | 72 / 7 / 5 |
  | seconds until it ends (the ended ones) | 31.6 | 27.6 |

  The cruisers that used to crash out now stay in the chase: the pressure nearly doubles and the
  police, not the kerb, decide it. Every seed lost less per minute (290->88, 406->240, 239->54,
  335->203, 214->113).
- What is left (trace of the after runs): cruisers bumping each other (28 hp), traffic (31), and a
  few wall hits while steering hard off the trail at his car (`open` mode, steer >= 0.5, where the
  straight look is off by design). Next layer if time.

- Filmed seed 2, before (`--cars-n40=off`) | after (`--n40=on`), 25 s each, and looked at the frames:
  after, the road darkens from 1 s to 3.5 s, every car carries its cones and the cruisers glow
  blue (the colour law's police blue) beside his car; before, broad day. Takes in
  `gtai-masters/n40/vehicles/` (`r1_chase_before_after.mp4`, `r1_chase_day_vs_dusk_8s.png`).
- Committed `5c43679ec`.

## Cycle 2 (01:37-): the cruiser off its trail

- The after-trace's remaining wall hits came in `open` mode: the cruiser leaves the trail for his
  car when the thin sight line (`VehiclePursuit.clear`, 2.5 m steps) is clear, then steers hard at
  him past a corner its hull clips. Built: `VehiclePursuitSense.open_to` (n40: the hull's width up
  to his tail) in `VehiclePursuitDrive._aim`.
- Five seeds, n39 | cycle 1 | cycle 2: their own losses 217.7 | 99.9 | 74.2 hp a chase (per minute
  297 | 140 | 95), walls 140.7 | 33.8 | 26.4, cruiser on cruiser 14.4 | 28.1 | 15.6; pressure 0.17 |
  0.30 | 0.27; one chase now ends caught (pinned 5 s) instead of wrecked. Kept (less self-damage,
  pressure held within noise: two seeds lower, one higher).
- Committed `bd061b0a3`.

## Cycle 3 (01:45-): the worst car feel on film, the blow

- Filmed the car reel's `crash` take at `--n40=on` (aim at a wall at speed: crash, the fuse's burn
  line, char, blow, wreck) and looked at it frame by frame (`r2_blast_before_seq.png`). The crash and
  the burn read well (glass, smoke, the burn line crawling, the amber flame). The worst moment: when
  the car blows, Rivet appears standing INSIDE the wreck's flame and smoke (the n39 exit puts him at
  the driver's door, 2 m from the centre, 1 m off a hull the fire and smoke cover) and stands there
  untouched for seconds while it burns. A car exploded under him and nothing happened to him.
- Verified in the code: `VehicleService._step` calls `exit()` on a WRECK, the plain door exit.
- Built `VehicleBlastExit` (sim, under the flag): he lands 3.4 m from the centre on the first side
  with open ground from the hull (driver's, passenger's, behind, ahead; `VehicleDoorPath.clear`, so
  never into a wall or a car), and is flung: the world hook `fling_driver` -> `CityChase.fling` sets
  the city body's existing car-hit knockdown (bodies.json `car_hit`: slide, 1.2 s down, the knock
  pose) with no hp. Tests: `test_cars_n40_blast_exit` (3).
- Film after (`r2_blast_after_seq.png`, `r2_blast_before_after.mp4`): the blast, and in the same
  frame Rivet is out on the road in the knock pose, slides a metre, lies 1.2 s, gets up 4-5 m from the
  burning wreck. It reads as an explosion that threw him. (The before half is the same take at the
  cycle-1 build, whose exit is n39's.)
- Committed `2b3961b16`.

## Cycle 4 (01:56-): why the box never holds (diagnosis only, nothing kept)

- After the kerb fix the flank lives longer, but `box_s` is still 0.0 in all 15 runs. A temporary
  trace of the flank (role, branch, `_want`, the stick before and after the avoid; open road, seed 2;
  reverted) shows two causes, neither of them the box's brake-check that n39 tried:
  1. On open road the escape driver floors it to the sedan's top speed (28 m/s); the cruiser's top
     is about 31, so the flank sits 12 m behind his rear quarter wanting +7 m/s it cannot make.
  2. When he slows (a corner), the flank's pass line, 3 m to his side, runs along the kerb lane on
     the city's two-lane streets: the props and parked cars shut it (the avoid lifts / brakes), and
     in this take it hit the kerb at 13.8 m/s and stalled.
- So a box needs a pass line chosen on the road's real lanes (the cell map's `C_LANE`, not a fixed
  3 m) and a cruiser that can outpace him only when he is below top speed. That is a design change
  to the chase, not a fix: written down for the owner instead of half-built tonight.

## Cycle 5 (02:02-): the flank passes only in an open lane

- From cycle 4's cause 2: `VehiclePursuitBox` (sim, flag): a side counts for the pass only when a
  hull's width at 3 m out is free of solids from 8 m behind his centre to 18 m ahead; with neither
  side open the flank shadows him 11 m back on his line instead of driving the kerb lane.
  Tests: `test_cars_n40_box` (4).
- Five seeds in traffic, cycle 2 -> 5: the cruisers' own losses 74.2 -> 44.3 hp a chase (walls 26.4
  -> 11.8, cruiser on cruiser 15.6 -> 7.1); pressure 0.27 -> 0.27; three seeds identical to the
  metre (the flank never reached a pass there), two changed (180 -> 8 and 0 -> 58 hp a minute).
  Small evidence, sound rule: kept.
- The box itself still never holds (0.0 s, five seeds in traffic and three on open road): the flank
  cannot outpace a car at its top speed and the escape driver rarely slows with a flank beside him.
  Cause 1 stays: not fixed tonight (a design call, see the report).
- Committed `c32f66a70`. `run_scenarios --changed=int-n40`: 52 of 52 passed, no digest moved.

## Cycle 6 (02:25-): loose ends of the chase dusk

- Found reading `SkyN39`: the place's sky is a static; a world that goes mid-chase (a restart, the
  menu, a quest's game over in a burning car) would leave the next world mounting at dusk.
  `VehicleChaseSky._exit_tree` leaves the place. Test added (the chase sky file: 4 tests).
- Committed `f7113ae93`.
- Careful driver (`--chase-driver=careful`, BotHand `average`), five seeds, n39 | n40: the cruisers'
  own losses 178.7 | 104.3 hp a chase (273 | 154 a minute; walls 114.5 | 33.9); pressure 0.33 |
  0.36; ends wrecked 3 caught 2 | wrecked 4 running 1; seconds to the end (the ended ones) 39.1 |
  25.0. With cruisers that stay in the chase the careful driver loses sooner (his hp to cruisers 22
  -> 41). Noted for the owner: the chase is harder now, by the police's moves, not by a number.
- The dusk's rise had no film: `chase_probe --chase-calm=<s>` (dev) lets the heat go at a second and
  runs to the end. Filmed seed 3 (`r4_chase_dusk_falls_and_rises.mp4`): wanted 3 at 1 s, dusk by
  3.5 s, the heat let go at 10 s, the rise from 13 s, day again by about 19-21 s, the cones off.
- Committed `63e13cecc`.

## Cycle 7 (02:45-): the swerve that cancels itself (tried, REVERTED)

- The biggest cruiser losses left (careful driver, seed 4: 41, 64, 70 hp) traced with a temporary
  stick log: the trail steers at about -0.5, right on the straight look's gate (|steer| < 0.5). One
  tick the look is on, sees the parked car, swerves +0.65 and lifts; the next tick the steer is
  -0.52, the look is off, full throttle. Chattering, the car holds its heading and hits at 21 m/s.
  In the other two the trail's hard turn and the swerve to the other side cancel.
- Tried A: walk the straight line along the arc the steer makes (no gate; radius about 0.04 v^2).
  Tried B: the straight look always on, no arc. Five seeds, the escape driver, own losses a minute
  (gate | A | B): 73 | 106 | 142; pressure 0.27 | 0.26 | 0.28. Careful driver with A: 154 -> 145
  a minute (noise). Neither is better: both reverted, the gate stays. Written down as still weak.
- Tried C: hysteresis on the gate (once the avoid acted, the look stays on up to |steer| 0.75).
  Five seeds: own losses 73 -> 112 a minute, pressure 0.27 -> 0.34. Worse on the measure this lane
  is fixing, so reverted. With five seeds a small change moves the chases chaotically (one seed
  went 58 -> 208); the main fix is the only change clearly above that noise.

## Check on fresh seeds (03:14)

- Seeds 6-10, the escape driver, n39 (`--cars-n40=off`) | the final build: the cruisers' own losses
  146.2 | 21.1 hp a chase (walls 104.7 | 5.8); every seed lower per minute (105 -> 0, 139 -> 21,
  308 -> 6, 361 -> 0, 428 -> 100); pressure 0.36 | 0.42; his hp to cruisers 26.6 | 72.7, to walls
  21.4 | 0.0; all ten end wrecked (28.4 | 29.5 s). The main fix holds on seeds it was not built on.
- Note for the report: most n39 cruiser crashes happened 25-35 m behind him, off screen at the
  speed camera. What a player sees is the result: cruisers that keep up (the pressure line).

## Close (03:30-03:50, early: the lane's items are done and the last three tries were noise)

- A traffic hit traced (careful seed 1, 40 hp at 15 m/s): the cruiser on its trail at full lock
  holds its heading (the wheel lags), the straight look is off by its gate, it meets a crossing car.
  Left as still weak with the chatter case; temporary trace reverted.
- Free-roam smoke (`main.tscn --n40=on --drive-start=toner_room`, 900 frames): no script error.
- lint 23/23; `run_unit --changed=int-n40` 1147 passed 0 failed; `run_scenarios --changed=int-n40`
  52 ran, no digest moved, `city_chase.nav_max_us` CONTENDED (7 other runs), not judged.
- REPORT.md written; takes and `frames.json` in `gtai-masters/n40/vehicles/`.

## After the close (03:52-04:00): the held swerve (tried, REVERTED)

- The report's "next" for the chatter: once the avoid starts a swerve, hold it 0.5 s even when the
  straight look switches off. Ten seeds against the final build: the cruisers' own losses 32.7 ->
  106.7 hp a chase (49 -> 179 a minute), pressure 0.35 -> 0.26. Clearly worse: a held swerve carries
  the cruiser into the next lane's traffic and kerb; the flicker, ugly as it reads in a trace, works
  as a soft brake. Reverted; the report's "next" line is corrected.

## Correction (04:08)

- My summary script averaged `end_s` with -1 for a chase still running at 60 s, so every "seconds
  until it ends" above that includes a running chase is too low. Recomputed over the ended chases
  only: escape seeds 1-5, n39 39.7 (4 of 5 ended) | kerb sense 34.8 (4) | open_to 35.1 (4) | final
  34.8 (5 of 5); careful seeds 1-5, n39 39.1 | n40 31.5 (4 of 5), not 25.0. The REPORT uses the
  recomputed figures.
- Careful driver on fresh seeds 6-10, n39 | n40: own losses 85.5 | 46.8, pressure 0.41 | 0.50, his hp
  to cruisers 56.8 | 31.0, ended ones 26.1 | 24.0 s. So "harder for the careful driver" holds for
  pressure, not for his hp: the owner call is reworded.

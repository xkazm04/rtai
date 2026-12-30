# n45 scene-doctor: journal

- 02:47 What I saw: Athena's `city.mp4` (toner_room, no flags) shows two pairs of dark sedans with a
  second sedan standing in them, for the whole take. The hunt (`tools/fuzz`) reads the simulation
  only, without a city; the play watch reads the arena only. Nobody asks what the *picture* holds.
- The worst thing: the city draws cars from three books (sim traffic, `VehicleService.cars`, the kerb cars of
  `VehicleParked`) and nobody compares them; each book is clean by itself.
- What will be different: one command plays a scene, puts everything drawn in one list a tick and asks
  the rules of that list. One can tell by it naming that pair by itself.
- 02:58 First run, toner_room, seed 1, 20 s: five findings, all cars in cars; Athena's two pairs are numbers 3 and 4.
- 03:02 Gauntlet: 10 `car_in_wall` were false (each parked car is its own cover box in `stage.walls`) and 5 of 7
  `pops` (a kill hides its victim's rig and draws him itself). Both kinds are now known to the eyes; the other two are real.
- 03:06 Arena: 12 `pops` were Kronk's scrap halo, hostiles by class, no people. Left out. Two findings stay, both real.
- 03:14 The same seed again: the same five findings with the same ticks and places.
- 03:15 A fault first seen at the picture's edge had a still nobody can judge: it is taken again farther in.
- 03:20 Gauntlet and survival, seeds 1 and 2: all 11 `pops` real (officers appear in the open). 3 `glides` false: a
  pouncer in the air. An attack's phase now counts as busy. Far officers' cards are read too.
- 03:25 All eight cases with the final eyes: 30 findings, each case 42 to 59 s. The pouncer's glides are gone. The chase
  makes `person_in_car` and `painted_over` fire for the first time.
- 03:36 The chase filmed frame by frame through `tools/film/take.mjs`, for the findings a still cannot settle. "swat is suddenly there" is
  real: a squad of four stands beside its cruiser from one frame to the next, and two of them are missing for one frame when
  they change from crowd to fighter.
- Two ways compared for where the rules live: in the hunt (`project/dev/fuzz`, headless, thousands of waves) or on the list
  of what is drawn (a window, half a minute). The hunt never builds a view, and the overlapping cars come from different
  books, each right by itself. The list of drawn things was taken.
- 03:41 Two more chase findings settled by film: officers walk through a parked sedan, a passer-by moves on one frozen step.
- 03:49 Seed 3, never tuned on, all eight cases: 24 findings, 21 real by eye, 3 not settled (cut off by the picture's
  edge, under the ghost strip, a glide not filmed), none seen to be false.
- 03:52 Unit 8702 passed, 0 failed, 3 skipped; scenarios 44 of 44. Report written.

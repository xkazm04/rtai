# n45 all-on: journal

- 16:40 Read: the report of `n45-together` (11:00), `mends-live`, and those merged since: torque-pin, bar-clear, chase-clean,
  car-loose, seen-helper, small-faults, umbrellas, first-hitch. This is a round of looking, not of building.
- Expected worst: two pieces that both move a body (torque-pin and seen-helper push foes; street-wrecks, car-loose and
  chase-clean all change what is solid), and the light mends in the normal launch, which no scenario plays.
- One can tell by: the doctor's list off and on, the play pass (idle foes, error lines, slow frames), and six films from equal starts.
- 16:46 Play pass, everything on, 60 s each: street, King, Krump: no idle foe, no error line, 10 frames over 25 ms in the street, all after warm-up counted.
- 16:46 Boss-wave hunt, 25 runs: one fault, three thugs killed in one tick and one body 1.2 m further on (seed 921). The tape breaks with `--n45=off` too: older.
- 16:48 Street pair, seed 1, tick 225: filmed, good. 16:53 King pair, seed 1, tick 300: his car charges into a parked sedan and stands in it for seconds.
  No file under `features/bosses/king/` asks for parked cars, so it is older than this run.
- 16:54 Chase on foot, seeds 1 to 5, everything on: no fault counted (chase-clean's own counter, after small-faults was merged).
- 16:56 Chase by car, seed 2, everything on: his car stands among parked cars for 12 s in the film. Held-stick test: gas right or reverse
  frees it, the same in rain and dry. The bot does not find it; no clash.
- 17:00 Athena: the owner said yes to all eight cards; sixteen switches go on tonight (yes-live). From here "tonight's set" means `--n45=on` without
  stumble, seen-helper and car-loose. The Torque patch is already the first step of yes-live, so no stop file for it.
- 17:12 Page takes are in: street seed 1, Kronk seed 1, city seed 5 (rain, chase), off and on. Seed 2 was thrown away: the bot sat among parked cars.
- 17:16 Doctor, city, seed 1, 20 s a scene, off -> tonight's set: chase 7 -> 0, dock 6 -> 0, start street 5 -> 0.
- 17:16 Stuck car (no stick held for 2 s frees it), seeds 1 to 10, car-loose off: chase-clean on 3 (19 s), off 1 (8 s). Too few to call.
- 17:26 The same ten chases with `--n45=off`: stuck for good 2 times, 25 s. Tonight's set 3 times, 19 s. Not worse: no stop file for chase-clean.
- 17:30 Quest 1 played by its own scripted pad (`quest_street`), off, everything on, tonight's set: all six beats at the same ticks, done at tick 19109.
  The end states differ, so the switches do reach it; that driver plays one route.
- 17:32 Doctor, fights, seed 1, off -> tonight's set: King 2 -> 0, Kronk 3 -> 0, Torque 1 -> 1, gauntlet 2 -> 0. Merged `int-n45` at 4b4e93b50.
- 17:43 Frame times, three pairs each: no cost to speak of in the street and with King; the city's median 0.2 to 2.9 ms higher.
- 18:03 Seed 2: 8 -> 1. A launch without flags: street 0, but Kronk 3, Torque 1, chase 7, as with the night off, until yes-live is merged.

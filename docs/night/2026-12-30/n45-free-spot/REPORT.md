# n45 free-spot: cars and crews where they belong

**Now against before**
- Before: a cruiser stopped and four officers stood beside it in the same frame. Now they get out at its front and rear door,
  one after the other, and all four are at work within a second.
- Before: a car stuck for 20 s vanished before the player's eyes. Now it goes only out of the picture: 19 vanished in view
  in 18 minutes of street, now 0.
- Before: Rivet's own car waited in the driving lane and the street queued behind it. Now it waits at the kerb.

Behind `--free-spot-n45`, off. Off, the simulation is the old one, number for number.

**What I expected, and whether it held**
- The crew: held. The film shows one officer, then two, then four, and nobody missing at the turn into a fighter.
- The stuck cars: only half. With the first version nobody vanished any more, but the street slowed by about a quarter. The
  head of the jam was Rivet's sedan, parked in the lane; removing cars had hidden that. At the kerb the flow is back.
- The traffic piece had not settled item 2: it still removed 9 to 14 cars in four minutes, some in view.

## Measured

Street, seeds 1 to 3, 120 s each, Rivet standing at the start, `--traffic-n45=on` on both sides, off -> on:

| | Toner Room | Dock 9 | Turf A |
|---|---|---|---|
| Cars that vanished in his view | 11 -> 0 | 3 -> 0 | 5 -> 0 |
| Cars that vanished standing, anywhere | 17 -> 1 | 5 -> 1 | 8 -> 5 |
| Junctions entered | 916 -> 921 | 119 -> 146 | 946 -> 908 |
| Mean speed, m/s, by seed | 3.1, 4.0, 4.1 -> 2.8, 5.0, 4.9 | 3.8, 5.1, 5.2 -> 4.6, 3.7, 3.6 | 3.2, 5.1, 4.5 -> 4.5, 2.6, 4.2 |

- First rounds of the squad of four, 6 seeds, ticks after the car stops: 59, 59, 59, 59 -> 59, 60, 61, 62. At most 0.05 s later.
- Without `--traffic-n45` the switch works too (Toner Room, seeds 1 and 2, 60 s): 5 -> 0 vanished in view, the old jam stays.

The scene doctor, 25 s each, `--traffic-n45=on` on both sides, findings off -> on:

| | seed 1 | seed 2 | seed 3 |
|---|---|---|---|
| city_toner | 0 -> 0 | 0 -> 1 (Rivet in his own car) | 0 -> 0 |
| city_dock | 6 -> 4 (bystanders slide) | 5 -> 5 (the same) | 6 -> 4 (the same) |
| city_turf | 0 -> 0 | 0 -> 0 | 1 -> 1 (other ones) |
| city_chase | 11 -> 4 | 0 -> 1 (an officer in Rivet's car) | 1 -> 1 (two cruisers, the same) |
| arena_kronk | 2 (that crash, sedan in the planter) -> 1 (the crash: a van on a small car) | 2 (the same) -> 1 (the crash) | 1 (sedan in the planter) -> 0 |
| city_downtown | 1 (sedan in a planter) -> 0 | not run | not run |

The brief's findings by name:
- Sedan on the planters at downtown_court: gone. At toner_room seed 1 and turf_a seeds 1 and 2 the traffic piece had already
  freed it.
- Dock, seed 3, tick 1200, a stuck car vanishing: not listed by the doctor on either side in 25 s. The counter above is the proof.
- Chase, seed 1, tick 778 (officers suddenly there) and 886 (a SWAT man missing for a frame): gone, both on the film.
- Ambulance at 995.6,1031.1 painted over an officer: gone.
- Kronk's sedan at 80,-26: gone.
- Two cruisers 99 % in each other (chase, seed 1, tick 1498) are gone too, but by chance: nothing I did is aimed at that.

## Landed

1. **Start place.** `CitySpawnSpots.free_near` (the traffic piece's class, not a second one) finds the nearest free piece of
   kerb; the lane only when no kerb is free; never planters, never a place a roof is drawn over. `drive_start.gd` asks it.
2. **Stuck cars** leave only outside a box of 100 x 72 m round the picture (`sim_cars.gd`, `car_route.cpp`).
3. **The crew.** A new state "getting out" in both twins (`sim_car_crew.gd`, `car_crew.cpp`), and the same for the cruisers that
   hunt a driven car (`vehicle_crew_doors.gd`, `city_crew_exit.gd`). An officer fades in from under the roof (`crew_fade.gd`),
   and is not drawn into the fight before he is out.
4. **Cars painted over people.** The list "who stands in front of this car" knew the crowd and Rivet, not the foes of the
   roam fight. Now it does.
5. **Kronk's yard.** The sedan stood in a planter of another boss fight on the same floor. It moves along the kerb.

**Taken back:** the sedan's first free place, in the lane (see above); a place on a roof's drawn edge at downtown_court.

**Earlier work used:** the traffic piece's `CitySpawnSpots` and overlap probe, the scene doctor, n8's `VehicleFront`.

## See it

`node tools/dev/run.mjs n40_roam/roam_probe --windowed -- --roam-take=chase --seed=1 --traffic-n45=on --free-spot-n45=on` (the
squad stops after about 13 s). Films and `frames.json`: `C:/Users/kazda/kiro/gtai-masters/n45/free-spot/`.

## State of the checks

- Parity: bit-identical over 1200 steps, with a run of its own for this switch (heat 3, six police cars, 708 officer ticks of
  getting out); the planted mutation is caught.
- Unit, `--changed=int-n45`: 1474 scripts, no failure, 3 pending (assets this machine lacks). The one run went over its 9.5
  minutes, so it is two runs: up to `test_street_quest_dead_plan` and from there on.
- Scenarios, `--changed=int-n45`: 65 of 65 pass, also in two runs for the same reason.
- Lint: all 23 checks pass. Debt: nine rises accepted (files a few lines longer, the parity run, the doctor's one line).

## Written outside my folders

- `project/boot/`: `city_characters.gd`, `city_vehicle_world.gd`, `roam_world.gd`, new `crew_fade.gd`, `city_crew_exit.gd`.
- `project/features/`: `roam_fight/roam_cops.gd` (waits for officers still getting out), `characters/character_rigs.gd` and
  `arena/arena_rigs.gd` (a figure once up stays up to 17.5 m; now exactly 300 lines, the limit), `bosses/boss_floor.gd`.
- `project/dev/scene_doctor/doctor_crowd.gd`: someone getting out of a car counts like someone coming out of a house door, so
  the doctor no longer calls him "suddenly there". Read the chase numbers with that in mind; the film is the proof.
- `project/dev/sim/traffic_overlap_probe.gd` (counts cars that vanish in view), the parity run, `tools/gen_constants/`.

**After the merge the native DLLs must be rebuilt:** `node tools/native/build.mjs`.

## Found, not mine

- People walk through Rivet's parked car: officers in the chase (seed 1, tick 242 before and 288 now; seed 2, tick 1238, only
  now) and, in the plain city without the roam fight, Rivet too (Toner Room, seed 2, tick 1098, only now). The fault is old,
  but at the kerb the car is more in people's way. Kerb cars are solid for the crowd, his is not.
- Two waiting cruisers stand 17 % in each other (chase, seed 3, tick 820), with and without the switch.
- Dead passers-by vanish in view (chase, seed 1, ticks 552 and 918). Bystanders slide on one drawing at Dock 9.

## For the owner

Turn `--free-spot-n45` on, together with `--traffic-n45`? I recommend yes, and making Rivet's parked car solid for people next.

## Still weak

- A jam in view now stays until it clears or the player leaves. Five of nine runs were slower than before, Turf A seed 2 by
  half (5.1 -> 2.6 m/s); four were faster. I looked into that one only: at the junction at 338,1606 one car on each of the four
  arms waits for the others, three of them for 80 to 100 s. Next step: one of them must go after a few seconds
  (`sim_car_cross.gd` and its twin, the traffic piece's rule).
- No door is drawn opening: an officer fades in from under the roof over about a quarter of a second.
- Dock 9's street stays thin while Rivet's car is parked there; that rule is the traffic piece's and I left it.

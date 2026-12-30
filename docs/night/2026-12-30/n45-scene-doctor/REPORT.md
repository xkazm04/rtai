# n45 scene-doctor: report

**Now against before.** Before, cars standing in each other were found by a person looking at a film.
Now one command plays a scene for half a minute and lists what looks broken, with a marked picture of each fault.
It finds both pairs of cars from Athena's film by itself, at the same seed and place, in 45 s.

**Expected, and whether it held.** I expected cars in cars to be nearly everything. In the city they are the most common
fault. The surprise was people: officers appear out of nothing in the gauntlet, in survival and in the police chase. I also
expected the first rules to be mostly right, and they were not (see "Taken back").

**Earlier work used.** The n43 hunt's report ("sees only the gauntlet and survival, not the city") and its habit of
naming what a rule never got to look at; the way `tools/film/take.mjs` hosts any scene; `play_watch`.

**Landed.** `tools/doctor/doctor.mjs`, its eight cases (`tools/doctor/cases.json`) and `project/dev/scene_doctor/`. No
game file is changed and there is no switch.

**Taken back.** Four kinds of false finding, all fixed before the counts below: a gauntlet car "in a wall" that was its
own cover box (9), a killed man "suddenly gone" (5), Kronk's floating scrap counted as people (12), a pouncer's leap
counted as a glide (3). No rule had to go.

**See it**
`node tools/doctor/doctor.mjs city_toner --seconds=25` (needs a window), then open the `index.html` it names.

## What it found, worst first
Seeds 1 to 3, 20 to 40 s each. The causes are read in the code; I did not test a fix for any of them.

1. **Traffic stands in traffic** (city, all three seeds; up to 96 %, a motorbike under a van; many last 5 s and more). Seed 3 at the dock,
   around 2027,1035, is a heap of six. `CitySpawner.try_car` in `project/features/city/city_spawner.gd` never asks
   whether a car is already there, and cars also drive into each other. The lane n45-traffic works on this.
2. **Officers appear in full view**, three ways:
   - gauntlet: groups of 1 to 5 at the block's fixed points (seed 1 at 50,-4.5, tick 257);
     `project/features/gauntlet/gauntlet_live_wave.gd`;
   - survival: one by one on a ring around the yard (seed 3, ticks 1429 to 1443);
     `project/features/survival/survival_ring.gd`;
   - police chase: a squad of four beside its cruiser in one frame, nobody climbs out (seed 1, tick 778);
     `car_unload` in `project/features/city/sim/sim_police_cars.gd`. Two of them are then missing for one frame when they turn
     from crowd into fighters (tick 886).
3. **The player's own car starts inside a traffic car** (toner_room seed 1: 50 %; turf_a seeds 1 and 2: 59 and 62 %).
   `DriveStart.place_at` in `project/boot/drive_start.gd` does not look for a free spot.
4. **A van vanishes in plain view** (dock, seed 3, tick 1200). `project/features/city/sim/sim_cars.gd` removes a car that was
   stuck for 20 s, seen or not.
5. **Officers walk through a parked sedan** (chase, seed 1, tick 242).
6. **Bystanders slide aside standing still**, 1 to 2.4 m, when Rivet walks past (dock, all three seeds). `_walk` in
   `project/features/street_life/street_person.gd` snaps to a goal that moves with Rivet and keeps the standing drawing.
7. **Kerb cars and cruisers are painted over people in front of them** (chase, seed 1: ambulance at 995.6,1031.1;
   cruiser at 1044.6,1035.6).
8. **A dead passer-by vanishes at once**, the blood stays (chase, seed 1, ticks 552 and 918).
9. **Passers-by move on one frozen step** for a quarter to half a second (chase, seed 1, ticks 268 and 1482).
10. **Kronk's arena**: a van comes to rest on a small car (seed 1, 123,-4.5, tick 1213), and a sedan stands in a stack of
    crates from the start (80,-26).
11. **The sedan at downtown_court starts on a row of planters** (943,1076.5). Mild.

## Measured
| Run, final rules | Findings | Real by eye | Not settled | False |
|---|---|---|---|---|
| Seed 1, eight cases | 30 | 29 | 1 | 0 |
| Seed 3, eight cases, never tuned on | 24 | 21 | 3 | 0 |

- I looked at every still. Three stretches of the chase I also filmed frame by frame, because a still could not settle them. "Not
  settled": one car hides the other whole, the picture's edge or the ghost strip covers it, or a glide I did not film.
- The dock's glides are judged from the standing drawing in the still and from the code, not from film.
- Time: 38 to 59 s a scene for 25 to 30 s of play, against the two minutes allowed.
- The toner_room case run twice at seed 1 gave the same findings, ticks and places.

**State**
- Lint: all 23 checks pass. `dev_loc` rose by the new folder and is accepted in `tools/debt/accepted.jsonl`.
- Unit `--changed=int-n45` (it chose the full suite): 8702 passed, 0 failed, 3 skipped.
- Scenarios `--changed=int-n45`: 44 of 44 passed.

**Written outside my folders.** One row in `tools/README.md`, one line in `docs/decisions.md`, the debt ledger, and
`project/tests/unit/test_scene_doctor.gd`.

**For the owner.** Nothing has to be decided. My order for the next pieces: 1 with 3 (the same missing question, "is this
spot free?"), then 2, then 4 and 6, which look small.

**Still weak**
- Bosses' and some robots' drawings are not read, so a sliding boss is not found. The report says so under NOT READ.
- It cannot tell a planned entrance from a pop.
- `person_in_wall` has never fired in a real scene, only in its unit test.
- Bodies are plain boxes, so an overlap under 6 % is left out.
- Findings merged at one spot name only the first pair.
- It needs a window, so on a shared night it waits for the capture slot.

Pictures: `C:/Users/kazda/kiro/gtai-masters/n45/scene-doctor/` with `frames.json`. `before_city.jpg` and the two `after_`
stills are the same seed and place.

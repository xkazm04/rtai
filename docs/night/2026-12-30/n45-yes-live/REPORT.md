# n45 yes-live: what the owner said yes to is on for everybody

## Now against before
- **Before**, a normal launch had nine pieces of the day. **Now it has twenty-five:** all sixteen of the list went on, none stayed off.
- The scene doctor names 29 faults in twelve scenes with `--n45=off` and 3 in a normal launch (seed 1, 15 s a scene). The 3 are in the claw
  course, which has them with the night off too.
- Quest 1 still comes to its end, on the same tick and with the same checkpoint ticks. What happens in between is not quite the same (below).

**One thing to know before driving or walking about:** traffic moves now, and no city car brakes for Rivet on foot. See "For the owner".

## Expected, and did it hold
- *Many tests would go red (brief: eight change the sim).* Three scenarios of 73 did, no unit test, golden or tape.
- *Torque's patch mends the cars.* Held. The doctor names nothing in his lot; it named one fault before.
- *Not expected:* one red scenario said "the creeping car drove through Rivet". I took it for a new fault of the traffic. It is an old one (below).

## Earlier work used
mends-live and arms-live (how a row goes on), small-faults' patch, all-on's report (no stop file came) and its frame-time script, the reports of the lanes.

## Landed
1. **Torque's parked cars** (`boss_floor.gd`, `boss_hook.gd`): each car's place is settled once, so the drawn car, its solid box and the room's lamps
   agree. The test gives back the input actions it adds, so `leak_allow.json` has no new line.
2. **On, drawing only:** bar-clear, bystander-steps, cult-walk, guard-poses, gunner-tell, kings-men, kronk-seen, roam-health.
3. **On, changing the sim:** boss-beat, chase-clean, free-spot, guard-room, road-ahead, small-faults, torque-pin, traffic.

Off stays reachable: `--<id>-n45=off`, `--n45=off`, a named older night, the comparison profile. The unit test checks each of them for each piece.
stumble, seen-helper, car-loose, cruiser-loose, crowd-upright and painted-neck are off as before. `night_umbrella.gd` is unchanged. Taken back: nothing.

## What moved, and what I did with it
| test | cause | done |
|---|---|---|
| `scenario_quest1_input`, final hash | `--traffic-n45`: passers-by wait for cars and appear elsewhere. With `--n45=off` the old hash comes out exactly | blessed anew, cause and numbers written beside it |
| `scenario_traffic_yields_rivet`, creeping arm | it was green because a jammed car stood on Rivet's place; without the jam nothing brakes for him | it tests the old jam, so it names `--traffic-n45=off` |
| `scenario_vehicle_yield` | two of its three cars now turn off at the junction instead of queueing | cars placed past the junction, 60 s instead of 40. **That makes the test milder: the new traffic really waits longer, see question 1** |

**Athena's two questions**
1. *Does traffic wait longer behind a parked car?* **Yes.** On the old layout the first car is past after 11.2 s off and 15.6 s on; the second after 12.7 s off, while on it and the third turn off at the
   junction before they queue (off, the third turns off too). With three cars that do queue (new layout, 60 s): off 8.3 and 14.6 s and the third not at all, on 14.3, 45.0 and 58.2 s. `--traffic-n45`
   alone does it: a car pulls out only with 56 m of free road against it, before 36 m. One scene, one seed.
2. *What shows that quest 1 stays on its ticks?* The checkpoints: b2 at 755, b3 at 5564, b4 at 12932, b5 at 15331, b6 at 16172, paid at 19109, the same off and on. For kills (49), shots (64) and
   deaths (0) I compared **the totals only, not their ticks**. The pad's input changed 1071 times on and 1057 off, so the play in between does differ a little.
   My first wording ("every kill and shot on its tick") said more than I had measured; it is corrected in the scenario and in `decisions.md`.

**Quest 1, scripted pad, headless:** it comes to its end in a normal launch and with `--n45=off`; nobody blocks the way. It has no traffic cars of its own. One route only.

## See it
`node tools/dev/run.mjs arena --windowed -- --rigs --boss=king --phase=2 --bot=boss --boss-brain=on --duel-kit=on --stance=on --seed=1`, and the same with `--n45=off`.

## Measured
**Doctor**, seed 1, 15 s a scene, `--n45=off` -> normal launch: King 2 -> 0, Kronk 3 -> 0, Torque 1 -> 0, Krump 0 -> 0, gauntlet 2 -> 0, survival 0 -> 0,
claw course 4 -> 3, police chase 6 -> 0, start street 5 -> 0, dock 3 -> 0, downtown 1 -> 0, turf 2 -> 0.

**Frame time**, ms: median / 99th percentile / frames over 25 ms, first second left out, seed 1, the two arms in turn:

| scene | pair | `--n45=off` | normal launch |
|---|---|---|---|
| street | 1 | 6.9 / 16.8 / 4 of 2911 | 6.8 / 13.7 / 3 of 2978 |
| street | 2 | 6.8 / 17.3 / 5 of 2844 | 7.4 / 15.4 / 7 of 3003 |
| street | 3 | 10.4 / 26.0 / 44 of 2921 | 15.1 / 30.0 / 155 of 3088 |
| king | 1 | 6.7 / 11.4 / 0 of 2280 | 6.2 / 8.6 / 0 of 2278 |
| king | 2 | 7.5 / 13.8 / 0 of 2289 | 6.3 / 10.1 / 0 of 2293 |
| king | 3 | 7.8 / 13.8 / 0 of 2300 | 11.0 / 17.5 / 0 of 2352 |
| city | 1 | 4.0 / 6.3 / 0 of 1231 | 4.5 / 6.5 / 0 of 1236 |
| city | 2 | 4.3 / 7.6 / 0 of 1251 | 4.9 / 8.2 / 0 of 1249 |
| city | 3 | 4.2 / 6.2 / 0 of 1256 | 4.7 / 7.9 / 0 of 1246 |

- **City:** the median is 0.5 to 0.6 ms higher in all three pairs, far under 16.7 ms, no frame over 25 ms.
- **Street and King are not settled.** Pairs 1 and 2 show no clear cost (King faster in both, the street once faster and once slower). In pair 3 the normal launch is clearly slower: street 15.1 against 10.4 ms with
  155 slow frames against 44, King 11.0 against 7.8 ms. My scenario runs and other builders were on the machine at the same time, so it may be load; I cannot show that it is.
  Three pairs of the street on a quiet machine would settle it.

## Films
`C:/Users/kazda/kiro/gtai-masters/n45/yes-live/`, a normal launch, 720p, 14 s, seed 1: `king_s1.mp4`, `kronk_s1.mp4`, `city_s1.mp4`. They are single takes; the pairs off and on are in
`all-on/`. They were filmed before I merged gun-steps and crowd-upright. I looked at sheets of 12 to 24 frames a film, not at the films at full speed.

**What is still wrong in them:**
- **City: Rivet's health card flickers.** In the last three seconds it goes see-through and back several times while hardly anything is under it (`hud_vitals.gd`, `_process_city`; `HudSee`).
  It is new for everybody with `--roam-health-n45`, and it is what I would mend first.
- **King: the guards bunch up** as soon as Rivet is cornered at the crates (last three seconds). On open ground they follow behind King in a row rather than around Rivet.
- King's arena: Rivet and King walk off the road onto blank paper.
- Kronk: Rivet is hard to find when he stands in front of him (seconds 10 to 13). No cultist comes in this take; all-on's film has them.

## State of the checks (on the merge of `int-n45` at `a31e1b481`; after it came comments in two scenarios, a decision line and this report)
- **Lint:** all 23 checks pass.
- **Unit,** full suite in six parts: 9084 passed, 0 failed, 3 skipped.
- **Scenarios:** all 73 in six parts: 73 passed, 0 failed. After that only comments in two of them changed.
- **Parity:** **not run.** Athena stopped further suites at 19:04. No line of `native/` or of its GDScript twin changed on this branch.

## Written outside my own files
`project/tests/scenarios/` (the three above), `project/tests/support/state_guard.gd` (a comparison run records the eight as off), `project/tests/unit/test_parked_car_n45.gd`,
`docs/decisions.md`. No quest file. Images used: 0.

## Found, not mine
- No city car brakes for Rivet standing in its lane: 12 m/s, knocked down (`car_tidy.cpp` and `car_drive.cpp` know people and cars, not him).
- Claw course: dummies jump up to 10.8 m in one tick (seed 1, ticks 825 to 869), with the night on and off.

## For the owner
**Shall city cars brake for Rivet on foot?** Today a car on a free lane runs a standing Rivet over, and it always did; the old jams hid it, and now cars move.
The rule is built (`--traffic-yields`, off): the car stops 3 m before him and does not knock him down. A car that cannot stop in time still hits him.
**I recommend yes.**

## Still weak
- Everything here is one seed and bots; nobody played it by hand.
- A queue behind a parked car can stand for most of a minute (question 1). Next step: a shorter free stretch than 56 m in `sim_car_tidy.gd` and its C++ twin.
- The unit suite plays the comparison profile, where all of this is off unless a test names it.

# The scene doctor

Finds what a player would call broken at a glance, and shows a picture of it.

```
source <gov>/env.sh                                       # on a shared night
node tools/doctor/doctor.mjs city_toner --seconds=25      # one case: about 45 s
node tools/doctor/doctor.mjs all                          # every case of cases.json
node tools/doctor/doctor.mjs res://dev/x/y.tscn -- --bot=average   # any scene with a World
```

The report is `build/doctor/<stamp>/index.html` (the stills, worst first) and one `findings.json` a scene
(`gtai.scene-doctor/1`: rule, who, place in metres, first and last tick, how often, how bad from 1 to 100).
Same scene, seed and flags: the same findings. Findings do not fail the run.

## Off against on: what a director reads before a merge

```
node tools/doctor/doctor.mjs compare city_toner city_dock --seed=1..3 -- --traffic-n45=on
```

Every case and seed is played without and with the flags; the list says NEW, GONE and STILL there, by kind and place,
and `compare.html` shows the two stills side by side. While both runs take the same course (the sim's hash, second by
second) a fault is the same one only within 4 m. A sim switch parts the courses: then places say nothing, faults are
matched by kind and count (the nearest first) and the report names those runs. A case and seed cost two runs, about
90 s; `--reuse --out=<dir>` keeps what already ran, so a long comparison can be made one capture slot at a time.

`night close` runs the doctor on the merged night with `--<night>=on` after the smoke (`tools/night/doctor_step.mjs`):
the count and the three worst stills go into `close.md`. It only tells; it never stops the close.

Bosses are read by `doctor_boss.gd`, each the way its view draws. The `rivet_claw` case (`--walk=brawl`) has Rivet
run and claw in all eight ways, so that his two halves and the slam's raise are drawn.

| Rule | What it says | It does not count |
|---|---|---|
| `car_in_car` | 6 % or more of a drawn car lies in another for 20 ticks | bumper to bumper, a shunt |
| `car_in_wall`, `car_in_prop` | the body, 0.45 m smaller all round, stands in a building or a solid prop | the kerb's parked cars |
| `person_in_car`, `person_in_wall` | his feet are 0.3 m (0.4 m) inside | the dead, the thrown, a vault |
| `painted_over` | a car's card is drawn over somebody who stands in front of it | somebody behind it |
| `glides` | a body goes 1 m or more on one drawing at 0.5 m/s or faster | a roll, a blow, a throw, a leap |
| `pops` | somebody or something is there or gone from one tick to the next, or jumps, inside the picture | a change of hands (crowd to fighter), a door, a corpse |
| `torn` | 4 px or more of air between Rivet's two drawn halves (upper body, running legs), for two samples | a whole figure; a narrow slit at one side of the waist, which it cannot see |

A new rule goes into `project/dev/scene_doctor/doctor_solid_rules.gd` (one tick) or `doctor_motion_rules.gd` (over
time), with a picture it must find and one it must leave alone in `project/tests/unit/test_scene_doctor.gd`, and its
name into `RULES` in `doctor.mjs`. Look at its first ten findings: more than a quarter false, and it goes.

`tools/fuzz` asks what may never happen in the simulation, headless, over thousands of waves. This asks what the
picture shows, in a window, for half a minute: three parts of the city draw cars, and each of them is right by itself.

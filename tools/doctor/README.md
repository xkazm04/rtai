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

| Rule | What it says | It does not count |
|---|---|---|
| `car_in_car` | 6 % or more of a drawn car lies in another for 20 ticks | bumper to bumper, a shunt |
| `car_in_wall`, `car_in_prop` | the body, 0.45 m smaller all round, stands in a building or a solid prop | the kerb's parked cars |
| `person_in_car`, `person_in_wall` | his feet are 0.3 m (0.4 m) inside | the dead, the thrown, a vault |
| `painted_over` | a car's card is drawn over somebody who stands in front of it | somebody behind it |
| `glides` | a body goes 1 m or more on one drawing at 0.5 m/s or faster | a roll, a blow, a throw, a leap |
| `pops` | somebody or something is there or gone from one tick to the next, or jumps, inside the picture | a change of hands (crowd to fighter), a door, a corpse |

A new rule goes into `project/dev/scene_doctor/doctor_solid_rules.gd` (one tick) or `doctor_motion_rules.gd` (over
time), with a picture it must find and one it must leave alone in `project/tests/unit/test_scene_doctor.gd`, and its
name into `RULES` in `doctor.mjs`. Look at its first ten findings: more than a quarter false, and it goes.

`tools/fuzz` asks what may never happen in the simulation, headless, over thousands of waves. This asks what the
picture shows, in a window, for half a minute: three parts of the city draw cars, and each of them is right by itself.

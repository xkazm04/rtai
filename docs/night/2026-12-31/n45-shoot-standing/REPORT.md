# n45 shoot-standing: after a car knocks him down he shoots only once he stands

Switch `--shoot-standing-n45`, off by default. Owner's yes, 31 December.

## Now against before
1. **Before,** he could fire for 23 ticks (0.38 s) while he was drawn lying or kneeling: in 49 of 56 falls he did.
2. **Now** no round leaves before he is drawn on his feet: 0 of 56 falls.
3. **A finger still on the trigger fires then without a new press,** in the very tick he stands. He lies no longer than before.

## The rule
- Both ways a car knocks him down: a city car hits him, and his own car blows and throws him out. Both go through the same place
  (`CarKnock`), so quest streets with city cars have it too. Nothing else puts him on the ground.
- Only the fire button of a gun waits. He walks, rolls, guards and swings a blade or the claw as soon as before.
- A bottle he was winding up when the car hit him is dropped; before, it left his claw while he lay flat. Free roam only, see below.
- A press he lets go of before he stands is not kept.

## Expected, and did it hold
- *At most about 7 flames, 3 or 4 fast rounds a fall (roll-fire counted this with a simulated knock-down):* yes, with real cars 8 flames, 4 machine pistol, 3 plasma.
- *Not expected:* guns that fire once a press were worse off than the fast ones. The one round of a held trigger left from his knees,
  and nothing came after.

## Measured
`fall_fire`, real cars in free roam as it launches: 14 guns, city car and own car's blast, trigger held and tapped every other tick: 56 falls an arm.

| | off | on |
|---|---|---|
| rounds while he lies | 1 (molotov) | **0** |
| rounds while he is drawn getting up | 111 | **0** |
| rounds in the next 1.3 s on his feet | 339 | 357 |
| falls with a round from the ground | 49 of 56 | **0 of 56** |
| ticks drawn down after the lying | 23 | 23 |

**First round after he is up, on:** in the same tick in 45 of 56 falls. The others:
- **Molotov, 13 ticks,** 4 falls: its wind-up.
- **Gatling held, 29 ticks (0.5 s), 6 before,** 2 falls: its barrels turn up to speed only from when he stands. It is the gun that pays most.
- **Homing shard 1, rocket launcher 2 and mini nuke 38 ticks,** one fall each: the gun was not ready yet (reload or cooldown).
- **Gatling tapped,** 2 falls: never fires, with the switch off neither.

## State of the checks
- **Unit:** 7 new tests, two of them with a real city car; with the rule taken out 4 fail.
  Beside them 509 passed, 0 failed: everything about cars, chases, knock-downs, roam, flags, `test_crowd_readback`, `test_night_umbrella_n45`.
- **With the switch on for real** (arm, default on, `NightUmbrella.comparison` false; a throw-away scenario and test printed that the
  switch was seen on): `quest1_input`, `vehicle_carnage`, `_doors`, `_drive`, `_yield`, `city_chase`, `car_knocks_rivet` green. `prologue_pilot`,
  `prologue_checkpoint` and `test_cast_prologue_tracks` red, as they are without it, with the same messages to the last byte. **None changes.**
  In none of them does he hold a gun while a car knocks him down, as far as I can tell, so they do not prove the rule.
- **Lint:** the full run was red for three lines that were too long (mended) and for the debt rises (signed); the commit hook ran again. Not run: the full suites.

## See it
`node tools/dev/run.mjs project/dev/rivet_motion/fall_fire.tscn --ff-out=C:/tmp/f.txt --ff-guns=pistol,flamethrower --shoot-standing-n45=on`
(lying / rising / up rounds, ticks drawn down, ticks to the first round). It reads the drawn figure, without a window. No film.

## Earlier work used
roll-fire (the finding, the counting), impact-n44 (`CarKnock`: the switch needs it, it is on), the scenario `car_knocks_rivet`.

## Outside my folders
`features/bodies/car_knock.gd`, one line in `rivet_body.gd`, two in `roam_stage.gd`; the flag row; the decisions file.

## For the owner
**Turn it on for good?** I recommend yes. It is the same rule as in the roll, and it gives the slow guns their round back.

## Still weak
- **The bottle in quest streets:** a molotov wound up before the knock still leaves there while he lies; the place to stop it is in a
  quest file I may not touch.
- **Dent's grab** is on the fire button too. If he has a gun with him it waits the same 0.38 s.
- The wait is worked out from the drawing's own numbers (`RigClips`); if somebody changes how fast he gets up, it follows.
- A player will notice it mostly with the pistol and the shotgun; with fast guns it is 0.4 s.

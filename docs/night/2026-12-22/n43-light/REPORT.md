# n43 light: REPORT

Flag `--light-n43` (render only). Branch `n43-light`, journal beside this file.

## How it looks now against main

- On main all five boss rooms are one flat grey floor. Now each has its own light, and it changes with every phase:
  Torque's lot goes from headlights to car alarms to fires.
- At dusk and in rain, people threw a smudge to the lower right whatever lamp they stood by. Now up to eight of them throw
  their own hatched outline away from the lamp, headlight, fire or shot that lights them, and it swings as either moves.
- Lamp pools and headlights reach further, and a light no longer washes the ink lines out of the ground.

## Prediction

"A player can tell where the lamp is from a shadow alone, and can tell rooms and phases apart with the boss cropped out;
attack poses stand out at least as much as on main."
Shadows: held on the turntable, close up in street fights; weaker in the wide city view. Rooms: held on the sheet by my own
eye, not tested on anyone. Contrast: held for most poses, not all (below).

## What landed

- `1ea9ce456` hatched figure shadows, one light and one strip a body, at most eight bodies
- `7ff1397eb` a room light per boss and phase (`boss_rooms.json`)
- `47301287b` the dusk lifts over both fighters; nothing flashes fast; reduced motion holds every room light steady
- `c8f4bd1a1` a passing headlight or a shot takes the shadow over from a street lamp
- `f1b1dd99d` pools stop short of white, so swing arcs stay readable; a leap keeps its shadow under him
- `3807b1764` a rolling Rivet keeps only the shadow under him

Rival that lost: a cut-out peg left dark by the ground shader. It looks the same behind everybody and costs a loop per pixel.
Taken back: a first dimming of the pools (0.5 / 0.42) that put two of Kronk's wind-ups under main.

## See it

`node tools/dev/run.mjs res://dev/light/room_sheet.tscn --windowed --rigs --clean --view=combo --boss=torque --bot=boss --seed=1 --bot-human --bot-style=duel --boss-cam --boss-brain=on --duel-kit=on --stance=on --light-n43=on`
(Torque's three phases, 270 ticks each; `off` gives the same fight on main's floor.)

## Measured

How far a body stands out from the ground round it (mean Lab distance), seed 1, 37 wind-ups and strikes a pitch. "Before" is
the same run and tick with the room light switched off, not a separate run of main.

| | bosses, median | Rivet, median |
|---|---|---|
| 70 degrees (play) | 31.6 -> 36.9 | 29.5 -> 36.8 |
| 55 degrees | 31.5 -> 35.4 | 29.7 -> 36.9 |

**Below main by more than 3 %**, so the "every phase" limit is not fully met:
- Rivet behind Torque, phase 2, two poses: -7 % and -10 % at 70 degrees, -16 % and -21 % at 55. The worst case, and real:
  the ground round his legs is the thrown shadow.
- Rivet under Kronk's magnet foot, one strike: -9 % at 70, -10 % at 55.
- The King: three drawings at 70 and two at 55, because his empty car goes dark behind him. Measured on his own body
  (42.5 -> 43.8 at 70) one pose, the royal charge, is 4 % under.
- At 55 only: Krump's fist jab and Servo's backstep, 4 % each.
- The three cells the director named (King board swat 44 to 42, King royal charge 36 to 34, Krump fist jab 32 to 31): left.
  They hang on the light strength shared by all rooms in `lights.json`, not on a number in `boss_rooms.json`.

A blind reader, five unlabelled pairs, before the last fixes: he would rather play the lit version in 2, the flat one in 3,
each narrowly. All his faults were checked and answered in `f1b1dd99d`. **Nobody has re-judged the fixed version.**

No frame time was measured (the brief rules it out). Cost by design: no new pass or viewport, at most eight strips, twelve
lights a room.

## Shared edits (each gated by the flag)

- `features/bosses/boss_view.gd`: one hook line, `BossRoom.mount`
- `features/characters/rig_cast_shadows.gd`: one hook line, `LampShadows.attach`; a two-line comment folded into one
- `features/combat/weapons/arena_combat_lights.gd`: one line, muzzle lights that reach the ground round them
- `core/render/street_wear.gd` and `.gdshader`: `ink_keep`, 0 with the flag off
- `core/render/light_layer.gd`: `_pool` and `_last_tick` are public now; four existing tests follow the new name

No other lane changed a file of mine when I checked at 05:10; the hunt merged all ten heads without a conflict.
Digests moved: none.

## Gates

On `3807b1764` (only this report came after):
- Unit, `--changed=int-n43`: 1643 passed, 0 failed, 2 skipped.
- Scenarios, `--changed=int-n43`: 6 of 6 passed. A wider set of 38 also passed, in pieces between 03:45 and 04:44, on earlier
  commits of the night.
- Lint, full: all 23 checks pass. Debt: `dev/light` grew, signed in `accepted.jsonl`.

## Takes

`C:\Users\kazda\kiro\gtai-masters\n43\light\` with `frames.json`, best first. `room_torque_*` and `street_dusk_*` match the final
code. `car_crowd_after`, `boss_on_street` and `turntable_kick` were shot before `f1b1dd99d`: there shadows start 9 px further
out and the boss's pool is slightly brighter.

## Calls for the owner

1. **Turn `--light-n43` on for the boss rooms?** Recommendation: yes. They are the strongest part of the lane.
2. **Turn it on for the dusk and rain streets too?** Recommendation: yes. The blind reader narrowly preferred main's quieter
   street in the one street-fight pair, so look at `street_dusk_before` and `_after` first.

## Still weak

- Rivet's legs behind Torque (above). Next step: thinner ink under the feet, where the contact shadow already is.
- In the wide city view the headlight shadows are small; you see the beam first.
- The King on foot throws only a small shadow for his size.
- Reduced motion is covered by unit tests; I did not look at it on screen.

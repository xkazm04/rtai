# n44 stand: report

**Now against main.** Bare-clawed, Rivet stands as the robot who runs: same helmet, same metal, same
build, in all eight facings and both views; on main he turned grey-olive and grew when he stopped, and
at the boss pitch became another, boxier robot. His collar, standing, is a flat striped hazard plate.
With a gun he now keeps that same metal, standing, running and reloading (two weapons excepted at the
boss pitch), but **his armed stands keep main's boxier build and round collar.**

**Prediction.** "Helmet width 1.00 in every facing, metal within 5 %, a reader told nothing says one
robot, and the boss pitch gains most." Width held within 5 %. The boss pitch did gain most. "One
robot" held only as "nearly": nobody says no any more, but most pairs get "nearly", not "yes".

## What landed

- `5e68cb8e0` design note, and the prompt wording for `roll` and `slide`
- `f91aac50e` the repainted stand at both pitches; one metal and size for every bare sheet; hips over legs up-left
- `d537d9f9a` the first blind reading, and a correction of that wording (I had told them "stocky"; he is lean)
- `5d2a9970b` a leaner boss-pitch stand; the up-right run colour-graded
- `b58eda7f7` he keeps his size in a block and a hit (a fault of `f91aac50e`, never on main)
- `2eeb4addd` the flat collar on the stand; every armed and reload sheet levelled to the bare stand

**Rival that lost:** the walk's own passing step as the stand. Right metal and size for free, but his boots
are together, and up-left he balances on one leg.
**Replaced or reverted:** the first boss-pitch stand (too stocky); a colour factor of its own for the up-right
row (too bright); a 22 degree turn for the up-left claw (18 ships); three earlier rules for the armed metal,
which matched on the sheets and missed on screen; rounded collar ends (no gain at game size).
Drawings: 5 of the 6 calls.

## See it

`node tools/dev/run.mjs res://dev/rivet_motion/halves_course.tscn --windowed --act=none:claw,claw --view=tilt --change=stop --pair --lane=--stand-n44`
(main first, then the lane; `--view=tilt70` for the street)

## Measured (the course, its fixed seed, same camera; each of the eight facings)

| | main | now |
|---|---|---|
| Helmet width, standing over walking and running, street | 1.02 to 1.28 | 0.95 to 1.05 |
| the same, boss pitch | 0.92 to 1.14 | 0.97 to 1.02 |
| Bare: metal standing to running, rgb distance in captured frames, mean (worst), street | 17 (23) | 11 (15) |
| the same, boss pitch | 7 (11) | 5 (8) |
| Pistol stand to bare stand, street | 7 (15) | 3 (6); 10 (13) before the armed levelling |
| the same, boss pitch | 15 (28) | 5 (12); 16 (21) before it |
| Pistol stand to pistol run, street | 10 (16) | 5 (11) |
| the same, boss pitch | 7 (13) | 4 (8) |
| Blind reader, "same robot?", street (before the new collar) | 1 yes, 7 nearly, 0 no | 3 yes, 5 nearly, 0 no |
| Blind reader, boss pitch (before the new collar) | 0 yes, 4 nearly, 4 no | 1 yes, 7 nearly, 0 no |

**The metal rows replace my first report's** (14.1 to 4.2 and 7.9 to 4.5). That measure used a fixed brightness
limit and flattered the street; the new one is checked against captured frames.

All 18 weapons, both views, captured and looked at beside main; none looks worse to me:

- Street: gun to bare stand 3 to 22 on main, 3 to 6 now. Every weapon is closer but the hand cannon (3 to 4).
- Boss pitch: 8 to 28 on main, 2 to 7 now, for 16 weapons.
- **Left as they are, boss pitch: mini-nuke and chainsaw.** Levelled, their stand moved further from their
  run (8 to 13, 9 to 13). Left alone they hold main's gap (7.7 to 7.3, 9.1 to 8.8), and their seam to the bare
  stand is as on main (9 and 12).
- Stand to run, mean over the facings: no weapon is further apart than on main. In the single worst facing
  some are, by 1 to 8, most the rocket launcher at the boss pitch (24 to 32).

The readers were sub-agents whose context may hold the project's note on the collar, so not strictly blind;
one reader a set. The helmet width is matched drawing to drawing and was not measured again after the collar.

## Shared edits (all do nothing with the flag off)

- `project/features/player/player_guard_pose.gd`: metal and size of the block and hit poses
- `project/features/characters/rivet_frames.gd` (`set_strip`, one line; not the ROLL branch) and
  `project/features/characters/rivet_no_flash.gd` (one line): the graded run's texture
- `project/features/characters/rivet_halves.gd` (also: a reload's halves take the bare run's metal), `rivet_beats_draw.gd`, `rivet_strips.gd`, `rivet_res.gd`,
  `rivet_strip_warm.gd` beside it: a hook each
- `project/dev/rivet_motion/halves_course.gd`: `--lane=<flag>` and the act `none`
- `tools/debt/accepted.jsonl`: one line, `dev_loc` of `project/dev/rivet_motion` 2946 to 3286

Digests moved: none. On `2eeb4addd`: lint, all 23 checks pass over the whole tree. Unit `--changed=int-n44`: 3884 passed, 0 failed. Scenarios `--changed=int-n44`: 71 passed, 0 failed. Not run: the full suites, any performance measure, and this
lane together with the other lanes' branches.

## Calls for the owner

1. **Turn `--stand-n44` on with the run?** I recommend yes: it is look only, and every facing is better or equal.
2. **Draw the armed stands next?** The metal is level now; the build is not: with a gun he still stands boxier and
   larger than he runs. I recommend it as the next lane, pistol first (about one call a weapon and view).
3. **Bring the flat collar to the street walk and run too?** They still wear the round, twisted one, so the collar
   changes when he sets off. I recommend yes, with `roll` and `slide`: one edit a sheet.

## Still weak

- The collar is flat and mostly read as stiff, but the last reader still said "neckerchief" for the two side views,
  where its ends come to a point, and found no rivet, rim or shine that says metal.
- Standing plate, running tube: see call 3. Armed stands have the old collar too.
- Switching between gun and bare claw while standing still changes his build. On main it did not.
- One factor colours the gun with the man: guns are a shade warmer or darker than on main.
- Running down-left at the boss pitch his body shrinks under the head. It is in the shipped run drawing.
- The street run is still 11 off the bare stand: rustier, with more contrast.
- The up-left turn of the claw was judged by eye on three cells; the other facings were not turned.
- The extra run sheet is 2 MB for one corrected row.

# n44 stand: report

**Now against main.** Bare-clawed, Rivet stands as the robot who runs: same helmet, same metal, same
build, in all eight facings and both views. On main he turned grey-olive and grew when he stopped in
the street, and at the boss pitch became another, boxier robot. With `--stand-n44` on, his strikes,
blocks and hits are drawn in that metal and size too, his hips sit over his legs when he claws
up-left, and the up-right run is no longer pink. **With a weapon in his hand nothing has changed yet.**

**Prediction.** "Helmet width 1.00 in every facing, metal within 5 %, a reader told nothing says one
robot, and the boss pitch gains most." Width held within 5 %. The boss pitch did gain most. "One
robot" held only as "nearly": nobody says no any more, but most pairs get "nearly", not "yes".

## What landed

- `5e68cb8e0` design note, and the prompt wording for `roll` and `slide`
- `f91aac50e` the repainted stand at both pitches; one metal and size for every bare sheet; hips over legs up-left
- `d537d9f9a` the first blind reading, and a correction of that wording (I had told them "stocky"; he is lean)
- `5d2a9970b` a leaner boss-pitch stand; the up-right run colour-graded
- the commit with this report: he keeps his size in a block and a hit (a fault of `f91aac50e`, never on main)

**Rival that lost:** the walk's own passing step as the stand. Right metal and size for free, but his boots
are together, and up-left he balances on one leg.
**Replaced or reverted:** the first boss-pitch stand (too stocky); a colour factor of its own for the up-right
row (too bright); a 22 degree turn for the up-left claw (18 ships).
Drawings: 3 of the 6 calls.

## See it

`node tools/dev/run.mjs res://dev/rivet_motion/halves_course.tscn --windowed --act=none:claw,claw --view=tilt --change=stop --pair --lane=--stand-n44`
(main first, then the lane; `--view=tilt70` for the street)

## Measured (the course, its fixed seed, same camera; each of the eight facings)

| | main | now |
|---|---|---|
| Helmet width, standing over walking and running, street | 1.02 to 1.28 | 0.95 to 1.05 |
| the same, boss pitch | 0.92 to 1.14 | 0.97 to 1.02 |
| Metal over the whole body in captured frames, standing to running, rgb distance, mean (worst), street | 14.1 (19) | 4.2 (10) |
| the same, boss pitch | 7.9 (17) | 4.5 (8) |
| Blind reader, "same robot?", street | 1 yes, 7 nearly, 0 no | 3 yes, 5 nearly, 0 no |
| Blind reader, boss pitch | 0 yes, 4 nearly, 4 no | 1 yes, 7 nearly, 0 no |

One reader a set, so the yes/nearly split is soft; the four "no" that went are the solid part. The
width is matched drawing to drawing; on main's old stand those matches are weak (scores 0.35 to 0.8).

## Shared edits (all do nothing with the flag off)

- `project/features/player/player_guard_pose.gd`: metal and size of the block and hit poses
- `project/features/characters/rivet_frames.gd` (`set_strip`, one line; not the ROLL branch) and
  `project/features/characters/rivet_no_flash.gd` (one line): the graded run's texture
- `project/features/characters/rivet_halves.gd`, `rivet_beats_draw.gd`, `rivet_strips.gd`, `rivet_res.gd`,
  `rivet_strip_warm.gd` beside it: a hook each
- `project/dev/rivet_motion/halves_course.gd`: `--lane=<flag>` and the act `none`
- `tools/debt/accepted.jsonl`: one line, `dev_loc` of `project/dev/rivet_motion` 2946 to 3286

Digests moved: none. Lint: all 23 checks pass. Unit `--changed=int-n44`: 3883 passed, 0 failed. Scenarios
`--changed=int-n44`: 38 passed, 0 failed. Not run: the full suites, any performance measure, and this
lane together with the other lanes' branches (lint's merge-clash check found no new conflict).

## Calls for the owner

1. **Turn `--stand-n44` on with the run?** I recommend yes: it is look only, and every facing is better or equal.
2. **Do the armed Rivet next?** He holds a gun most of the time, and those stands have the same fault: the
   pistol stand is boxier and larger than the pistol run. I recommend it as the next lane, pistol first; the
   levelling tool takes new sheets as rows, the stands need drawing (about one call a weapon and view).

## Still weak

- Armed, as above: a player who never puts the gun away sees none of this. And it adds a seam:
  on main the armed and the bare stand matched, now switching between gun and bare claw while standing
  changes his metal and build.
- Running down-left at the boss pitch his body shrinks under the head. It is in the shipped run drawing.
- The runs are a little rustier and more contrasty than the calm new stand, most of all up-right.
- One of the four readers called the collar a "scarf", standing and running alike. It is drawn as a rigid
  ring, but at game size its stripes read soft.
- The up-left turn of the claw was judged by eye on three cells; the other facings were not turned.
- The extra run sheet is 2 MB for one corrected row.

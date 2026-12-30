# n45 gun-steps: report, second round

**Before:** walking left with a small gun the planted boot jumped 26 to 42 cm at each new drawing; diagonals jumped too.
**Now:** walking left it stays put, as walking right does: 0.0 to 3.2 cm, three guns, both cameras.
**Still:** diagonals are as before, and they are most of a fight's gun walk.

## Walking left
The left profile took the general step length, not the drawn one. `rivet_stride.gd` now reads it from the boot table
(`rivet_soles.json`, row 6). No new numbers, no new art.

| greatest jump a step, cm (film) | before | now |
|---|---|---|
| left, boss camera | 42 | 1.7 |
| left, street camera | 26 to 33 | 0.8 to 3.2 |
| right, both cameras (re-filmed) | 27 to 41 | 0.0 to 2.8 |

The one 3.2 (Gloria, street camera) is two screen pixels, the meter's step being 1.6 cm.

## Diagonals: planted, filmed, taken back
- In the planted half-strides the jump fell from 9 to 41 cm to 3 to 4 cm, but the "planted" boot still dragged 22 to
  36 cm. The other half-strides kept their jumps (up to 53 cm, down-right at the street camera).
- The passing drawings crushed the legs up under the body. Worse than the jump, so they are unbent again.
  See `diagonals_tried_and_taken_back.png`.
- The art is part of it: in three of the four camera and direction pairs one half-stride draws the carrying boot going
  forward (down-right at both cameras, down-left at the street camera).
- Up-diagonals and straight up or down are not planted for any walk, bare or armed.

## The fight take (`pistol_fight_10s.mp4`, pit, bot, street camera, 600 frames, looked at in stretches)
- Gun walk drawn in 124 frames, 9 stretches of 5 to 28. Sideways 26, down-diagonal 80, straight down 17, up-diagonal 1.
  So **the mend reaches 26 of 124** in this fight.
- Planted frames are clean: no seam, no folded leg. No leftward walk occurred; left is proven in the walk scene only.
- Starting and stopping, seen there, not mine to mend in this round: stopping while facing down-left holds one
  mid-stride drawing for 28 frames (t427 to t454) as he coasts from 2.5 to 0.1 m/s, then turns to the front-facing stand
  in one frame; a run becomes the walk in one frame.

## Test
`test_rivet_plant_walk`: pistol, Gloria, machine pistol, both cameras, right and left within 3 cm; diagonals left
unbent. Gloria failed before because the test did not switch on the armed body: at the boss pitch she and the machine
pistol have a walk sheet only with it (the pistol's, lent).

## Checks
- Full lint: all 23 checks pass.
- Unit: 95 passed, 0 failed, in twelve files (the walk, plant, stride, halves and armed-body tests, and `test_crowd_readback`).
- Scenarios: `gunplay_fight`, `gunplay_fire`, `rivet_city_fight`: 3 passed.
- State hashes with the views running, old code against new on the same tree: equal (pit seed 1 `d818505b`, Torque
  seed 2 `e381421c`; 34 and 108 frames of leftward walk in them).

## See it
`node tools/dev/run.mjs walk_slide --windowed -- --view=tilt --ppm=64 --out=<absolute dir>` (walks right; leftward is in the takes).
Takes: `C:/Users/kazda/kiro/gtai-masters/n45/gun-steps/` (`frames.json`): leftward before/after pairs, the fight, the diagonals.
Outside my files: `rivet_stride.gd`, one line in `docs/decisions.md`.

## For the owner
The down-diagonal gun walk needs drawings whose boot goes back under him (both cameras, three guns); code cannot do it
without crushing the leg. I recommend it: it was 80 of 124 gun-walk frames in the fight.

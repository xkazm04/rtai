# n45 neck-stand: Rivet standing, from all sides, with the stripes painted on his neck

## Now and before

- Before: a striped band wider than his chest, with a black outline of its own, lying over shoulders and hose. It looks worn.
- Now: bare metal runs from under the helmet into the shoulders. Bright stripes are painted on it and end chipped on the slope of the
  shoulders. The chest is bare rusty metal with its riveted plates. All eight sides, street and boss camera.
- Only the stand, and only with `--painted-neck-n45=on`. Off, the game draws what it drew.

**The price: there is less orange to find him by.** On the street about 62 % of today's orange pixels are left, at the boss camera about 39 %.

## Expected, and did it hold

- Expected: one sheet with all sixteen busts keeps size, metal and light alike. It held: no bust moved by a whole pixel.
- Expected: the prompt of `n45-painted-neck` works again. The kind did, at once. The lower edge did not, and took both retries.

## The three images (one, and two retries: none left)

| Image | Asked for | Fault |
|---|---|---|
| 1 | the empty place painted, all sixteen busts | the stripes stop at a clean inked line above the chest plates: a painted plate |
| 2 | the lower edge chipped | the paint still runs onto the chest: 0.24 helmet widths under the chin; the picture the owner saw had 0.27 |
| 3, in the game | the paint about half as long | less orange |

## Readers who were told nothing

`Explore` agents, one picture each (the street stand, five times enlarged), neutral file names. Question: "What is orange and black in this
picture, and is it a separate object or part of the body?"

Front:
> The orange and black area is a band of diagonal hazard stripes across the robot's upper chest and shoulders, just below the helmet. It is
> part of the body, not a separate object: it reads as paint on the torso plating. Its lower edge is ragged, as if the paint has chipped or
> worn away to the rusty brown metal, and it follows the chest's shape with no outline of its own, unlike a scarf or collar.

Side:
> The orange and black area is a band of diagonal hazard stripes across the robot's upper chest and shoulders, just under the big round head.
> It looks like part of the body, not a separate object: it reads as warning paint on the torso plating, with a worn, chipped lower edge that
> fades into the rusty brown metal. It has no outline or thickness of its own, as a scarf or collar would. The head overlaps its top edge, so I
> can't see how far up it goes.

Back:
> The orange and black area is a band of diagonal hazard stripes across the robot's upper chest and shoulders, just below the round head. It
> reads as part of the body, not a separate object: it looks like worn paint on the torso plating, with a ragged, chipped lower edge that fades
> into the rusty brown metal and no outline of its own separating it from the torso. Because it fills the whole shoulder area right under the
> head, it could be mistaken at a glance for a scarf or collar. The only other orange and black detail is the thin zigzag seam or crack running
> down the middle of the head, which is also part of the robot.

- Three of three: paint, part of the body. The reader of the back adds "could be mistaken at a glance".
- All three still say "upper chest and shoulders", not "neck". The helmet hides nearly all of the neck; there is little else to paint on.
- They name "scarf or collar" unasked, so they may see project notes. The three readers of image 2 said the same as these.

## Measured

Bright orange pixels in the drawn cell, today > now, by facing (right, then clockwise from the front diagonal as the sheet has them):

| | cells 0 to 7 | mean colour, today > now |
|---|---|---|
| street | 745>465, 639>420, 641>354, 650>486, 777>514, 665>383, 672>358, 656>411 | 240,93,1 > 213,90,10 |
| boss | 278>107, 267>105, 249>81, 267>93, 305>134, 260>105, 222>87, 212>85 | 248,104,1 > 237,95,3 |

The brief asked for near 226, 93, 13. The changed rows lie between the chin and the top of the chest plates; a test holds every other row and
the six older cells to the shipped pixels.

## Seen in the game

- Street, both cameras, all eight sides, off and on: `game_all.png`. No scrap, ghost line or cut hose at 100 %.
- Kronk's fight, seed 1, same tick: `game.png`. He stands at the same place to the centimetre in both runs. **Only one side was seen there**;
  the other seven at the boss camera were seen on the street. My first take used the boss bot, which never stands still.

## Earlier work used

- `n45-painted-neck`: its prompt (only neck, metal, paint) and its warning about dark scraps and the cut hose.
- `tools/art/rivet_plate.py` before 43342053a: lay the painting over the cell again and take only what was cut out.
- `n45-armed-body`: its hook, and its dev scene for the street stills.

## Landed, and taken back

- Landed: `rivet_frames_paint.png` for both cameras; `RivetPaint`, which draws any sheet of the bare body that has a twin
  `stand/<name>_paint.png`; `tools/art/rivet_paint.py`; the switch, held out of `--n45`; a test.
- Taken back: images 1 and 2. Image 2 is kept as `longer.png` for the owner's choice.

## See it

`node tools/dev/run.mjs res://dev/rivet_motion/rivet_armed_body_strip.tscn --windowed --view=tilt70 --painted-neck-n45=on`

He turns through all eight sides. Only standing bare-handed has the new neck; walking, running and with a gun he has the old band.

## What is left, sheet by sheet

Sixteen busts an image came out clean. For the close-ups I plan 32 an image for walk and run, where one sees him longest, and up to 64 for the rest.
The numbers are my plan, not measured.

| Sheets | Cells | Images |
|---|---|---|
| Walk | 128 | 4 |
| Run | 128 | 4 |
| Claw strikes and heavy blows | 98 | 2 |
| Guard; hit, deflect and fall | 80 | 2 |
| Roll | 128 | 2 |
| Knock-down and hold | 60 | 1 |
| Katana cut | 60 | 1 |
| HUD face and the three card sheets | about 17 | 1 |
| **Together** | | **17, and about 4 retries** |

- Pistol, Gloria and machine pistol on the bare body need no image: they are made again from the bare sheets by one command.
- All other weapons keep the old band (3255 cells). The dialogue faces are quest art and stay.
- Guard, hits and falls are drawn by `PlayerGuardPose`, which sets its own texture: there one more line of code is needed, not only a file.

**What I would do differently:** give the finished stand as the reference and ask for the short, chipped paint in the first prompt; that would have
saved both retries. Cut the band out with the packer's final mask, so no scrap is ever shown to the painter. Queue the film before the art is done.

## Checks

- Lint: all checks pass.
- Unit, `--changed=int-n45` (it chose the full suite): 8946 passed, 0 failed, 3 skipped.
- Scenarios, `--changed=int-n45`: still running when this was written; the final state is in the last message. The change is drawing only.

## Written outside my own folders

`project/boot/night_umbrella.gd` (held), `project/data/tables/launch_flags.json` (one row: the switch was not there yet),
`project/features/characters/rivet_strip_warm.gd` (one line: load the painted stand early), `project/tests/unit/test_night_umbrella.gd`,
`project/tests/unit/test_rivet_paint.gd`, `docs/decisions.md`, `steam/ai-provenance/2026-12.jsonl`.

## Found, not mine

- Today's street stand has thin grey scraps beside the band and a piece of the band behind the chin on the front diagonal. The new cells do not.
- In Kronk's fight Rivet's stripes and the magnet's hazard stripes look alike when he stands in front of it, with the switch off as well.

## For the owner

1. **Is this the neck?** I recommend yes, for all other poses.
2. **How long may the paint be?** `now.png` keeps to "less far down". `longer.png` has 92 % of today's orange on the street, but runs onto the
   chest. I recommend `now.png`; if he gets lost in fights, make the paint brighter before making it longer.

## Still weak

- At the boss camera the stripes are only a few pixels tall. That is where one could lose him.
- The strip between paint and chest plates is a little smoother than the rest of his metal.

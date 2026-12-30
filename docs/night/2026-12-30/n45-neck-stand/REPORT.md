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

## After a yes: only the painting is left (second task, 13:26 to 14:20)

No image was made and no pose is painted. Everything lies ready twice, for the short paint and for the longer one, in
`C:/Users/kazda/kiro/gtai-art/n45-neck-poses/short` and `.../longer`: 17 pictures with the old band cut out (`refs`), what the script takes
back in blue (`masks`), and `jobs.json` with the prompts, in the order below.

| Order | Images | Cells | What one has then |
|---|---|---|---|
| 1, 2 | `run_70a`, `run_70b` | 64 | he runs on the street, also with pistol, Gloria and machine pistol |
| 3, 4 | `run_55a`, `run_55b` | 64 | the same in boss fights |
| 5, 6 | `walk_70a`, `walk_70b` | 64 | he walks on the street, armed too, and reloads |
| 7, 8 | `walk_55a`, `walk_55b` | 64 | the same in boss fights. **From here it is worth switching on** |
| 9, 10 | `strikes_70`, `strikes_55` | 98 | claw strikes and heavy blows |
| 11, 12 | `guards_70`, `guards_55` | 80 | guard, deflect, hit and fall |
| 13, 14 | `katana_70`, `katana_55` | 60 | the katana's cut |
| 15, 16 | `roll_70`, `roll_55` | 105 | the roll; in 23 more cells his neck is hidden |
| 17 | `falls` | 60 | knock-down and hold |

- Run and walk need both images, a and b, before they are packed. Switched on after image 2 he would change his neck between running and walking.
- The katana takes two images, not one: in one, the slots were too flat. The HUD face and the cards (about 17 cells) are **not** prepared.
- Allow about 4 retries on top; that number is a guess.

The three commands, for the short paint (for the longer: folder `longer`; first pack the longer stand with `out/stand_b.png`):

1. `node C:/Users/kazda/kiro/gtai-art/gen.mjs C:/Users/kazda/kiro/gtai-art/n45-neck-poses/short run_70a,run_70b`
2. `python -W ignore tools/art/rivet_paint_poses.py pack C:/Users/kazda/kiro/gtai-art/n45-neck-poses/short run_70a run_70b`
3. `python -W ignore tools/art/rivet_paint_armed.py`, then the import run

**The trial with no image.** I laid the stand's own neck into every hole, a little shifted, blurred and tinted, and packed all pictures.
No orange of the old band was left in any cell. It showed nine faults, eight in the script and one in my prompt; all are mended:

- the chest was pulled towards orange, because his rust is warm too;
- arms: highlights on the black stripes were taken for an arm and left specks; a real arm, hose or claw now stays in front;
- tears: a hose link broke off beside the neck, and small crumbs hung loose;
- the band's far end stayed behind his ear, rust on the helmet was taken for the band, and in some strides an eye was cut out;
- clear texels lost their colour;
- the prompt said the neck is as wide as the hole. The old band was wider than his neck, so there the background has to stay.

**Guard, hit and fall:** done. They take a painted sheet as soon as it exists.
**Found with it:** his foot travel is looked up by the drawn picture's path. A painted walk would have missed that table without an error, and his
feet would have slid. That table, tint, size, cut and the weapon in his guard now all ask for the shipped sheet's name.

**The armed sheets:** the command of armed-walk would *not* have worked. It looks for his neck above the stripes' lower edge; the paint is shorter than the
band, so the lower half of the old one would have stayed. `rivet_paint_armed.py` needs neither that command nor the painted arms: the armed
sheets hold his bare cells texel for texel, so it puts the new neck in wherever the old bare texel still shows. All 50 sheets were dressed in
the trial. All other weapons keep the old band (3255 cells).
**The katana:** `rivet_cut_neck.py` would stretch the short paint to the old band's height. So its cut is painted like the other poses.

**Open, before `walk_70b` is painted:** in the left view of the street walk (cells 48, 49, 51 and 55, perhaps 54) the cut still takes the eye at the
helmet's edge for the end of the old band. Seen at 14:23, no time left to mend it. The place is `behind` in `upright_band`, `rivet_paint_poses.py`.

**How far this is proven:**

- At 14:20 I put the neck search back to its earlier, measured form (a keener one had moved the neck up in side views) and made the
  pictures again. The eight run and walk pictures are done for both paints. The other nine were still being made when I wrote this;
  `... rivet_paint_poses.py sheets <folder> strikes_70 ...` makes them again.
- So the way back has run on every picture, but not once more after that last change.
- A stand-in is not a painting. How well the painter keeps 36 small figures in place is not known; the stand had 16 larger ones.
- No painted pose has run in the game, because there is none.

**What I would do differently:** give the finished stand as the reference and ask for the short, chipped paint in the first prompt; that would have
saved both retries. Cut the band out with the packer's final mask, so no scrap is ever shown to the painter. Queue the film before the art is done.

## Checks

First task:

- Lint: all checks pass.
- Unit, `--changed=int-n45` (it chose the full suite): 8946 passed, 0 failed, 3 skipped.
- Scenarios, `--changed=int-n45`: 59 passed, 0 failed. No digest moved.

Second task:

- Lint: all 23 checks passed at 14:15; after that only `rivet_paint_poses.py` and documents changed. The stand packs byte for byte as before.
- Unit, `--changed=int-n45`: no result. The run waited for memory on the shared computer from 14:16 until I had to stop. The tests of the changed
  lookups did run: `test_rivet_paint` 6 passed; stride, guard weapon and walk files 20 passed (that run was red only because
  `test_rivet_paint` did not parse then).
- Scenarios: not run again. The change only looks up which sheet's numbers count for a drawn picture; no sim or combat code moved.

## Written outside my own folders

`project/boot/night_umbrella.gd` (held), `project/data/tables/launch_flags.json` (one row: the switch was not there yet),
`project/features/characters/rivet_strip_warm.gd` (one line: load the painted stand early), `project/tests/unit/test_night_umbrella.gd`,
`project/tests/unit/test_rivet_paint.gd`, `docs/decisions.md`. Second task: `rivet_halves.gd`, `rivet_guard_prop.gd`, `rivet_stride.gd`,
`player_guard_pose.gd` and `stride_match.gd` (one or two lookups each), `tools/art/rivet_armed_reload.py` (it keeps where it laid him), `steam/ai-provenance/2026-12.jsonl`.

## Found, not mine

- Today's street stand has thin grey scraps beside the band and a piece of the band behind the chin on the front diagonal. The new cells do not.
- In Kronk's fight Rivet's stripes and the magnet's hazard stripes look alike when he stands in front of it, with the switch off as well.

- The boss camera's bare run has been drawn from `stand/rivet_run8.png` since n44, and `StrideMatch` has no row for that path. So running
  sideways there he uses the general step length, not the measured one. Read in the code, not looked at in the game.

## For the owner

1. **Is this the neck?** I recommend yes, for all other poses.
2. **How long may the paint be?** `now.png` keeps to "less far down". `longer.png` has 92 % of today's orange on the street, but runs onto the
   chest. I recommend `now.png`; if he gets lost in fights, make the paint brighter before making it longer.

## Still weak

- At the boss camera the stripes are only a few pixels tall. That is where one could lose him.
- The strip between paint and chest plates is a little smoother than the rest of his metal.

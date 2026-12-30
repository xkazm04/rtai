# n45 crowd-upright: journal

**Seen first** (umbrellas' still, and 40 s runs counted by the new `project/dev/bench/crowd_lie.gd`, switch off): the far layer draws one
facing, walking east, and turns that drawing with the walker's heading. Living far figures with their feet in the picture, per tick:

| | far, living | turned more than 30 degrees |
|---|---|---|
| drive, seed 1 | 7268 | 4718 (65 %) |
| drive, seed 2 | 4386 | 2522 (58 %) |
| foot, seed 1 | 5595 | 4926 (88 %) |
| foot, seed 2 | 3420 | 2182 (64 %) |
| together | 20669 | 14348 (69 %) |

**The worst thing:** two far people in three lie on the pavement or stand on their heads, and get up when Rivet comes near.
**A second fault, not in the brief:** the far layer knows eight looks, the near one eleven people. Near by a "jacket" is a man in a suit
or a punk by his number, far off always the same one, so half the people of three looks change clothes at 14 m.

**What will be different:** everybody alive stands, faces his way, and is the same person before and after 14 m. One can tell from a
sheet that sets the near rig and the far figure of one slot side by side.

## Two ways
1. Turn the one baked facing back in the shader and mirror it for west. Cheapest, but people walking north and south would all be seen
   from the side, moving sideways like crabs, and would turn round at 14 m. Not built: the atlas sheet shows it plainly.
2. An atlas of the near people's own cards, five facings (what the near ones have), rendered once at load; the shader turns the card
   back, reads the facing from the turn and the person from the slot. Built.

## Did it hold
- Yes for the living: same outline, size, facing, clothes and tone near and far. The ground shadow still comes in at 14 m (the owner's choice).
- Not expected: far bodies lay on other headings than near ones, and officers' planted steps had to be left out (they lurch at the far cadence).
- Not expected: the near cards' one-pixel paper outline appeared at 14 m; it is now drawn by the far crowd's shader too.

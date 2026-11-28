# n33 foes item 2: robot thug claw strike, drawn width before | after (art r1)

Method = n32 b6/b9's (`tools/art/claw_width.py`, reproduces 112 px -> 0.57 m and p55 8.4 deg on the base sheet):
strike row (2) of the 5 x 4 attack sheet, ink alpha > 128, registration = cell centre x; front: claw-side
edge lateral = centre - leftmost ink; back: rightmost ink - centre; side: claw tip forward. Metres: 1.14 m per
112 p70 sheet px (b9), p55 scaled by the side tell body height; half-width = lateral m / 2 (b9's 0.57 rule).
Raw: `claw_width_before.json`, `claw_width_after.json`.

| art | direction | before px | before half m | after px | after half m |
|---|---|---|---|---|---|
| p70 | front (lateral, the n32 number) | 112 | **0.57** | 49 | **0.25** |
| p70 | back (lateral) | 127 | 0.65 | 69 | 0.35 |
| p70 | 3/4 front (left / right edge) | 62 / 181 | - | -9 / 181 (no ink left of the registration) | - |
| p70 | 3/4 back (left / right edge) | 89 / 148 | - | 88 / 89 | - |
| p70 | side (tip forward) | 161 | - | 161 (unchanged cell) | - |
| p55 | front (lateral) | 30 | 0.16 | 33 | 0.17 |
| p55 | back (lateral) | 64 | 0.34 | 22 | 0.12 |
| p55 | 3/4 front (left / right edge) | 80 / 128 | - | 87 / 138 | - |
| p55 | 3/4 back, side | unchanged (3/4 back redraw rejected: the arm came out a thin pole) | | | |

Strike edge angle off the facing (atan front lateral / side forward): p70 34.7 -> 16.9 deg, p55 8.4 -> 9.2 deg.
After: the claw half-width by the n32 rule is **0.25 m** (p70 front, the binding art). The 3/4 cells now
thrust along their facing (down-right / up-right) instead of across the body; the front cell pushes the
closed claw at the viewer in front of the chest; the back cell drives it away over the right shoulder.

## Sidestep lab (n32 probe `project/dev/foes_n32/foe_sidestep.gd` + `tools/gauntlet/foe_sidestep.mjs`, before = n32 capsule_after)

| claw half-width m | sidestep hits / 51 | straight-on/standing hits / 34 | unfair | file |
|---|---|---|---|---|
| 0.57 (n32, shipped) | 16 | 34 | 0 | `evidence/n32/foes/melee/capsule_after.md` |
| 0.25 (art r1 drawn) | 11 | 34 | 0 | `sidestep_claw_025.md` |
| 0.01 (a line: the floor) | 7 | 34 | 0 | `sidestep_claw_floor001.md` |

Bar (<= 5 of 51) not met even by a zero-width line: the remaining hits are steps started in the last
0.25 s of the 48-tick tell (3 m/s from tick 42, 5 and 6.75 m/s from 45), where Rivet's 0.6 m body still
overlaps the aim line at the strike. So `enemies.json` stays 0.57; the width alone cannot reach the bar.

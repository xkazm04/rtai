# 05a: plasma sword `--plasma-wide`, cause (read-only, no Godot)

Product at the worktree HEAD. Helper: `05a_measure.py` -> `05a_measure.json`, `mask_cells_5_6.png`, `view_*.png`.
Octant 0 = right, 1 = down-right, 2 = down (camera), 3 = down-left, 4 = left, 5 = up-left, 6 = up, 7 = up-right.

## 1. Hit arc (code)
- Table row `plasma_sword.swing` (`project/data/tables/melee_weapons.json:313-335`): windup 8, active 6, recovery 19, reach 2.2 m, `sweep_arc_deg` [-48, 41], `sweep_arc_wide_deg` [-101, 101], `cone_dot` -0.2.
- Flag off: the sweep sector clamps to [-48, +41] = 89 deg (`melee_hit.gd:68-69`). Flag on: [-101, +101] = 202 deg (`melee_hit.gd:70-71`). Both are widened by each target's body half-angle (`melee_sweep.gd:83-86`) and reach 2.2 m + body radius. The sector is relative to the aim, so it does not depend on facing.
- Sweep ticks (tick_in) 6..16 (`melee_sweep.gd:31-35`; phases.md measured 5-15).
- Sim blade angle (`melee_sweep.gd:57-61`) calls `MeleeSwing.angle` with NO swing_style (default shape 1.3 / -1.35 x arc, then clamped to +-101). The view passes style `sweep` (1.0 / -1.0) (`rivet_swipe.gd:125-127`, `rivet_swipe_view.gd:115`). Same extent, different timing at the two ends. Note for later, not measured.

## 2. What draws the sweep, per facing
Flag OFF (baked): the equipped strip `p70/rivet_eq_plasma_sword.png` (8 cells of 243 px): cell 5 FIRE_SIDE (facings 0, 4 via the left strip), cell 6 FIRE_CAM (facing 2), `..._left_strike.png` (facing 4); the other facings (1, 3, 5, 6, 7) show the facing cell plus the code crescent `RivetSwipeView` (`rivet_swipe.gd:75-77`, `BLADE_DRAWN` = oct 0, 2, 4). Painted arc is a thin cream swoosh.
Flag ON (all 8 facings the same path): the figure is the BLADELESS claw grid `p70/rivet_strike.png` (3 cols x 8 rows, row = facing, col = wind-up / strike / follow) from the cut start (`rivet_windup.gd:83-88`, `rivet_swipe.gd:96-100`). The blade is the held sprite (`held_long.png`, 538 px) rotated through `MeleeSwing.angle` about the aim from the claw (`CLAW_AT`, `rivet_swipe.gd:30-39`), with a code glow (`rivet_swipe.gd:16-19`, halo 8 px amber + 2.6 px white core). The fan is `MeleeSmearView._plasma_fan` (`melee_smear_view.gd:173-181`). `RivetSwipeView` stays OFF under the flag while the grid shows (`rivet_swipe.gd:86-87`). So no baked cell draws the sweep; the 04a "one baked strike drawing" is the flag-off cell 5/6.

## 3. Table (flag on; model: grip = `CLAW_AT[o]` / 64 px per m, blade 1.1 m (table length) and 1.44 m (art length), ground_k 0.94, drawn blade +-101 about the aim)
Overlap % = drawn extent as seen from Rivet's ground point, intersected with the hit arc +-101, over 202. Amber share = share of fan fill that is the plasma amber. "Cover" = share of the hit sector's AREA (to 2.2 m + 0.35) the fan fill covers (loose = inner edge 0.35 blade, tight = 0.7).

| facing | hit arc (on / off) | drawn arc from the grip | drawn extent from Rivet (1.1 m / 1.44 m) | overlap % | hit area covered (1.1 / 1.44) | amber share |
|---|---|---|---|---|---|---|
| 0 right | +-101 / 89 deg | +-101 (202) | -75..+64 / -79..+74 | 68 / 76 | 17 / 30 % | 100 % fill (+ amber halo, white-cream rim) |
| 1 down-right | same | same | -101..+102 / -101..+101 | 100 / 100 | 17 / 30 % | same |
| 2 down | same | same | -107..+99 / -105..+100 | 99 / 99 | 17 / 29 % | same |
| 3 down-left | same | same | -102..+101 / -101..+101 | 100 / 100 | 17 / 30 % | same |
| 4 left | same | same | -64..+75 / -74..+79 | 69 / 76 | 17 / 30 % | same |
| 5 up-left | same | same | -52..+55 / -62..+63 | 52 / 61 | 17 / 30 % | same |
| 6 up | same | same | -57..+57 / -66..+66 | 57 / 65 | 18 / 30 % | same |
| 7 up-right | same | same | -55..+52 / -63..+62 | 52 / 61 | 17 / 30 % | same |

Reading: the drawn arc about the grip is the full 202 deg, but the grip sits 0.7-1.0 m off the pivot in facings 0, 4, 5, 6, 7 (CLAW_AT), so from the body the blade covers only +-55..+75 deg there; cops beside Rivet on those facings are hit by an arc with no fan over them. Radially the hit reaches 2.55 m, the fan at most claw offset + blade (about 1.8-2.1 m forward), and the fan fills only 17-30 % of the hit area (a wedge, not the area).
Flag-off baked cells, about the feet pivot (crude; n32's "~99 deg painted" was about the grip and is not re-verified): cell 5 swoosh -33..-3 deg (31 deg span, below the blade); left strike +13..+37 (24 deg); cell 6 is two separate crescents at the left and right of the blade (the 313 deg raw span is both). Amber share in these swooshes: 0 % (cream; the amber is the blade only). Hit arc there: [-48, +41].
Not measured: the actual on-screen held scale (`held_k`, 1.2 x `held_scale`), so both blade lengths are shown.

## 4. Why "a wide amber flash, not a clean crescent" (lines)
- `melee_smear_view.gd:179`: each fan step is a filled sector band from `PLASMA_IN.x` = 0.35 (`:35`) of the blade to the tip (`:36`, 1.0): a 65 % thick wedge, thinning only to 30 % at the trailing end. A crescent needs a thin band (about 15-25 %).
- `:20` fill amber alpha 0.8, `:37` `PLASMA_TAIL_A` 0.45, so the oldest part is still alpha 0.36 over its full width; no taper to zero.
- `:32` `PLASMA_MAX_SPAN` 210 deg and `:31` `PLASMA_KEEP` 40: the whole cut stays as one fan (a half disc around him).
- `:33-34` `PLASMA_LINGER` 8 + `PLASMA_WIPE` 4: 12 frames (0.2 s) standing after the ~10-tick cut, ~0.3 s total (`fade()` `:88-91`).
- `:179` has no ink band or ink rim (the other weapons' fans draw one, `:156-159`, `:169`); the only edge is the 3 px cream `HOT` lead line (`:181`). Amber on amber/pavement has no dark contrast edge, so no clean outline.
- `rivet_swipe.gd:16,18` glow halo amber alpha 0.95, 8 px, over the blade adds more amber at the same radius.
- Centre: the fan turns about the claw (`rivet_muzzle.gd:43-62` root = held sprite), so it reads as a disc beside the body.

## 5. Levers, smallest first (all view-only except 5/6)
1. `melee_smear_view.gd:35` `PLASMA_IN` (0.35, 0.7) -> about (0.78, 0.9): band 65 % -> 22 % thick; fan cover in the table 17-30 % -> about 7-10 %; the crescent look.
2. `:37` `PLASMA_TAIL_A` 0.45 -> 0.1 and `:20` alpha 0.8 -> 0.65: the trailing end tapers out.
3. `:179-181` add the ink outer edge as the other weapons do (`draw_polyline` Ink.INK, `BOLD_EDGE_PX`): a clean outline.
4. `:32` 210 -> 150 deg and `:33` 8 -> 3: shorter standing, about 0.15 s.
5. `melee_weapons.json:329` `sweep_arc_wide_deg` +-101 -> about +-75 (sim): overlap in facings 0, 4, 5, 6, 7 rises (53-76 % -> about 70-100 %), hits change, moves gauntlet digests.
6. `melee_sweep.gd:61` pass `h`'s table `swing_style` like the view (sim): matches timing; digests move.
Art round if wanted: a transparent tapered amber crescent sprite with an ink rim (one row, one job, rotated by code, so no per-facing cells); or three painted cells in `p70/rivet_eq_plasma_sword.png` (cell 5 side, cell 6 camera) and `rivet_eq_plasma_sword_left_strike.png` (4), +-101 about the grip, the flag-off path only. The flag-on figure needs no art (`rivet_strike.png` is bladeless).

## Recommendation
Fix-then-on: levers 1-4 are view-only (no digests) and remove the flash; keep the +-101 hit arc (the group-of-4 gain is the point), and re-look at 32 px/m on facings 0, 2, 5 afterwards.

Files: `05a-cause.md`, `05a_measure.py`, `05a_measure.json`, `mask_cells_5_6.png`, `prep_view.py`, `view_rivet_eq_plasma_sword.png`, `view_rivet_strike.png` (all in `evidence/n33-fight/05-plasma/`).

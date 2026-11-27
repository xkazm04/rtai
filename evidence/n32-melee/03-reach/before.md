# n32 melee 03b: the drawn reach in eight facings, before (no product change)

Code at `f367fc36c` (blade_pixels `--facings`), product files as at `82a54255e`. Run: `node tools/melee/blade_volume.mjs --label=n32-03b-katana|n32-03b-rest --facings=0,45,90,135,180,225,270,315 --weapons=...`;
raw data `evidence/n31-melee/01-volumes/n32-03b-katana/` (katana) and `.../n32-03b-rest/` (plasma_sword, chainsaw, electro_baton, hands). All five weapons finished.
Facing is degrees on screen (0 = right, 90 = down/toward the camera, 180 = left, 270 = up), 64 px/m, tilt 70.

**Metric.** Drawn reach = max over the strike's cut ticks (`cut_ks`) of the per-tick `reach_p95` (ground metres from Rivet's start, mask at gun height, the pixel to ground
inverse in `tools/melee/blade_volume_pixels.mjs:51` `screenToGround`). **Hit reach** = the reach_m the hit model carries (`before-model/<weapon>.json`: katana 2.1,
plasma 2.2, chainsaw 1.65, baton 1.55, claw 1.4; the table's `sweep_reach_m` where set, with `--melee-sweep`: katana 2.25, baton 2.2, plasma 2.2) plus the hurt body radius 0.45
(`MeleeSweep.crosses`, `melee_sweep.gd:79`: `d > reach_m + f.radius_m`). Bar for the fix: all eight facings within +-10 % of hit reach + body.

| weapon | 0 | 45 | 90 | 135 | 180 | 225 | 270 | 315 | hit reach_m | min | max | spread | within +-10 % of hit+body |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| katana | 3.38 | 1.82 | 1.97 | 2.97 | 3.31 | 2.72 | 2.63 | 2.63 | 2.1 (+0.45 body = 2.55) | 1.82 | 3.38 | 86 % | 3/8 |
| plasma_sword | 2.53 | 2.38 | 1.99 | 2.95 | 3.05 | 3.02 | 2.80 | 2.25 | 2.2 (+0.45 body = 2.65) | 1.99 | 3.05 | 53 % | 2/8 |
| chainsaw | 2.53 | 2.39 | 2.15 | 2.38 | 1.97 | 2.11 | 2.06 | 2.24 | 1.65 (+0.45 body = 2.10) | 1.97 | 2.53 | 28 % | 5/8 |
| electro_baton | 2.18 | 1.80 | 1.60 | 2.61 | 2.90 | 2.98 | 2.40 | 2.20 | 1.55 (+0.45 body = 2.00) | 1.60 | 2.98 | 86 % | 2/8 |
| hands | 1.76 | 1.74 | 1.71 | 2.26 | 2.08 | 2.22 | 2.49 | 1.90 | 1.4 (+0.45 body = 1.85) | 1.71 | 2.49 | 46 % | 4/8 |

Spread = max/min - 1. **Every weapon exceeds 15 %**: katana 86 %, electro_baton 86 %, plasma_sword 53 %, hands 46 %, chainsaw 28 %.
Worst pairs: katana 3.38 m at 0 vs 1.82 m at 45; baton 2.98 at 225 vs 1.60 at 90. No weapon is inside +-10 % of its hit reach in all eight (best: chainsaw 5/8).
Pattern: the left half (135, 180, 225) draws LONGER than the right/down half for the baton, plasma and hands; the katana is longest at 0 and 180 (3.3-3.4) and shortest at 45 and 90 (1.8-2.0).

## Cause (by reading code)
Not the projection. The pixel to ground conversion already undoes the tilt at gun height (`blade_volume_pixels.mjs:51`, `lift_m`), and a 1/sin(70) = 1.06 stretch cannot make 3.38 vs 1.82 (0.54).
The length is painted/chosen per octant, by which view draws the swing there:
- `RivetSwipe.BLADE_DRAWN = [1,0,1,0,1,0,0,0]` (`project/features/characters/rivet_swipe.gd:11`): only octants 0, 2, 4 (right, toward the camera, left) show the baked strike cell; each cell's blade length is whatever its art has (no per-octant scale anywhere; the held sprite scale `arsenal.held_k` at `rivet_held_view.gd:113` is one number per weapon).
- Every other octant (1, 3, 5, 6, 7) hides the cell's held part and draws the `RivetSwipeView` crescent instead, whose radius is `_r = clampf(reach_m, ARM_MIN_M 1.1, reach_max_m)` (`rivet_swipe_view.gd:57`, `reach_max_m` 1.35 unless `--melee-sweep`, `:104`): one code length, independent of the baked cells and of the facing.
So three different lengths meet: the baked cell art per drawn octant (long, side-on 0/180), the crescent radius (1.35 or the hit reach) in the others, and the held blade sprite where visible; the hit reach is a fourth, single number. 45 and 90 are shortest because 90's cell is drawn foreshortened toward the camera and 45 is a crescent at a short radius.

## Smallest lever
A per-octant length on the drawn side only: (1) the crescent radius `_r` in `rivet_swipe_view.gd:57` set from the hit reach (+ the body reach the sweep tests) in all facings (one line, code only; fixes octants 1, 3, 5, 6, 7); (2) a per-octant scale table applied to the strike cell card in `rivet_strike.gd:64` (`card.global_scale`) for octants 0, 2, 4 (the long art shrunk to the hit reach). Changing the hit reach per octant is the biggest change (sim, parity, tests) and the wrong place: the sweep tests one disc.

## Not done
- No per-tick view of why 135/180/225 are long for the baton/plasma/hands (left-strip arm and held blade under `RivetWindup.BLADE_LEFT` are the suspects, `rivet_windup.gd:34`); lever (2) needs those measured per octant first, from the same drawn_ticks (`polar` per tick).
- `blade_pixels.gd` was not parse-checked with `node tools/godot/check.mjs` (it ran fine in the eight-facing runs, which is the stronger check). Default three-facing output was not re-run for identity (the default path is `DEFAULT_FACINGS` unchanged).

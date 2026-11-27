# n33 fight 02e: the swoosh centred on Rivet's feet (goal 1 of the brief)

- [2026-11-27] DECISION swoosh centre: the band's arc is centred on Rivet's feet, the rig root's ground
  point (`RivetSwipeView.band_root(view, rig)` = `view.to_local(rig.global_position)`), no longer on the
  ShotLift gun-height point 0.36 m above them. Why: the hit reach (and `reach_rig_p95`) is measured from
  the feet, so a band about the lifted gun read lift-longer wherever it points up the screen (02d: katana
  135 +10.4 %, 225 +10.7 %). The drawn tip's lead angle and length are now taken about the feet too, so
  the band still starts on the drawn blade. Rejected: keeping the gun-height centre and shortening the
  radius by the lift's share along the band's direction (two corrections instead of one, and the lead
  angle would still be measured about a point the reach is not). Re-check trigger: the reach metric moves
  off the ground point, or ShotLift's height changes.
- Test: `test_rivet_swipe_reach.gd::test_the_band_is_centred_on_his_feet` (feet in the view's space, not
  the gun-height point).
- Checks: `run_unit --select=test_rivet_swipe_reach,test_melee_sweep,test_plasma_wide` 30/30 passed.
  `node tools/godot/check.mjs` FAILS on these files in this worktree, but the same way on an untouched file
  (`rivet_swipe_tip.gd`: `implicit_initializer is null` / `Array[StringName]` Nil), so it is the tool's
  environment here, not this edit; the GUT run compiles and runs both files.

## Katana re-measure after the centre (label n33-02e-a, code `1aa829143`, 64 px/m, `reach_rig_p95`)
`blade_volume.mjs --facings=135,225` crashes (the tool reads facing 0 unconditionally: `f0.ticks`
undefined), so it ran with `--facings=0,135,225 --weapons=katana --label=n33-02e-a`, then
`reach_table.mjs --labels=n33-02e-a`:

| weapon | 0 | 135 | 225 | bar 2.70 +-10 % |
|---|---|---|---|---|
| katana 02d | 2.73 | 2.98 | 2.99 | 135/225 over |
| katana 02e-a | 2.69 | **2.98** | **2.99** | 135/225 still over (+10.4 %, +10.7 %) |

Verdict: the feet centre moved facing 0 (2.73 -> 2.69) but NOT 135/225, so 02d's guess (the gun-height
centre makes the band lift-longer where it points up) does not explain the excess there. Crude split on
the raw frames (`build/n33/02e/split.py`: `k - k_nw` = held view + swoosh, `k_nw - bg` = figure, ground
ellipse 64 x 60.1 px/m about `rivet_screen`; not the tool's metric, so only compare across facings): the
swoosh+held layer reaches the same at 0, 135 and 225 (p95 3.06-3.14 in that crude scale, every cut tick),
so the 135/225 excess is not in the swoosh's radius either. Next: split with the tool's own mask
(blade_volume_clean / reach_rig_p95 per layer) to find which pixels set 135/225's p95 (candidates: the
held view's left-diagonal pixels, or the mask clip window at those facings).

## The 135/225 excess, split with the tool's own mask (02e-b)
`evidence/n33-fight/02-reach/layer_split.mjs` reads the raw frames through blade_volume's own `read()` (clean mask + body cut,
the mask `reach_rig_p95` is taken on) and splits each cut tick's mask by `cleanMask`'s layers: `layer`
(k vs k_nw: the held view + the swoosh band) and the rest (the drawn strip cell). On label n33-02e-a:

| facing | drawn reach (max over cut ks) | at k | band's p95 there | cell's p95 there | band's best tick |
|---|---|---|---|---|---|
| 0 | 2.69 | k7 | 2.54 | 2.88 | 2.55 (k4) |
| 135 | **2.98** | **k4** | none drawn | **2.98** | 2.70 (k8) |
| 225 | **2.99** | **k4** | none drawn | **2.99** | 2.67 (k8) |

Verdict: the 135/225 excess is the **baked strip cell**, not the band. At k4 the drawn figure shows the
katana's left wind-up cell (the blade cocked up behind him; the band is not drawn on a wind-up cell,
`RivetSwipeTip.winding`), and that cell alone reaches 2.98/2.99 m off his ground point, +0.28/+0.29 m
(+10.4/+10.7 %) past hit reach + body (2.70). Every band tick at 135/225 stays at 2.62-2.70. Per the brief
the art is not redrawn here. NEXT (art): the left-facing wind-up cell (`p70/rivet_eq_katana_left_windup.png`,
octants of facings 135 and 225) overshoots by about 0.3 m at 64 px/m; shorten its raised blade by that
much (k4 is in the tool's cut_ks 4..10, so the metric counts it).

## Goal 2: the crescent (02e-b)
- [2026-11-27] DECISION swoosh shape: the band is a thin crescent (`RivetSwipeTip.crescent`): outer edge a
  circle about his feet just past the drawn tip (`out_of_tip`: tip + `TIP_OUT_M` 0.1 m; no tip known: the
  hit reach + body radius as before), width 0 at the trailing end growing as `pow(t, 1.4)` to its greatest
  just behind the tip, at most `THIN` 0.24 of the radius and `LEN_K` 0.15 of the arc's length (a short
  trail stays a sliver: facing 0's short thrust trail was a fat comma at 94 % of 02d's area without it),
  rounded lead; alpha fades from 0 at the trailing end (`TAIL_A` 0) to full at the lead. Rejected: keeping
  the outer edge at hit reach + body on the drawn blade (02d: the band hung up to 1.5 m past a short blade:
  the "paper flag"); a fixed metre width (a short reach got a blob). Consequence: on the katana the drawn
  reach is now the drawn blade + 0.1 m, not hit reach + body (see the table). Re-check trigger: the owner
  wants the band to show the hit reach again, or a tip table lands for another weapon.
- Area per look tile at 64 px/m (`evidence/n33-fight/02-reach/area.py`: pixels where k differs from k_nw by > 30 =
  held view + band; raw labels n33-02d-look vs n33-02e-look, code as committed with this file):

| tile | 02d px | 02e px | share (bar <= 45 %) | band max past the figure's farthest pixel (crude, m) |
|---|---|---|---|---|
| 0 k7 | 3559 | 1424 | 40 % | 0.14 |
| 0 k8 | 3282 | 375 | 11 % | 0.13 |
| 45 k7 | 8916 | 472 | 5 % | -0.13 |
| 45 k8 | 5864 | 172 | 3 % | -0.13 |
| 90 k7 | 8799 | 339 | 4 % | -0.26 |
| 90 k8 | 6265 | 136 | 2 % | -0.51 |
| 135 k7 | 7778 | 637 | 8 % | 0.06 |
| 135 k8 | 4978 | 259 | 5 % | 0.06 |
| 315 k7 | 7425 | 451 | 6 % | -0.09 |
| 315 k8 | 4760 | 177 | 4 % | -0.09 |

  Radially past the drawn tip: by construction 0.1 m + the 2 px ink edge (0.03 m) = 0.13 m (bar 0.3 m);
  the crude pixel check (band's farthest pixel vs the figure's farthest, ground ellipse 64 x 60.1 px/m)
  agrees: at most 0.14 m in any tile.

## Goal 3: LOOK (`evidence/n33-fight/02-reach/look_02e_katana.png`, katana 0/45/90/135/315, top k7, bottom k8)
A player now sees a thin bright sliver leave the katana's tip and curve back along the way the blade
came, fading out behind it, in every tile (at 90 only a short flick off the downward blade's point): a cut
mark, no pale fan or blob.

## Goal 5: five-weapon table (label n33-02e, code `0623c39af`, `reach_rig_p95`, 64 px/m)
`blade_volume.mjs --facings=0,45,90,135,180,225,270,315 --weapons=katana,electro_baton,plasma_sword,chainsaw,hands
--label=n33-02e`, then `reach_table.mjs --labels=n33-02e`:

| weapon | 0 | 45 | 90 | 135 | 180 | 225 | 270 | 315 | hit reach_m | min | max | spread | within +-10 % |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| katana | 3.17 | 2.19 | 2.44 | 2.98 | 3.41 | 2.99 | 2.73 | 1.86 | 2.25 (+0.45 = 2.70) | 1.86 | 3.41 | 83 % | 2/8 |
| electro_baton | 2.32 | 1.89 | 1.68 | 2.68 | 3.00 | 3.08 | 2.51 | 1.76 | 2.2 (+0.45 = 2.65) | 1.68 | 3.08 | 83 % | 2/8 |
| plasma_sword | 2.72 | 2.94 | 1.89 | 3.02 | 3.02 | 3.09 | 2.90 | 2.58 | 2.2 (+0.45 = 2.65) | 1.89 | 3.09 | 63 % | 3/8 |
| chainsaw | 2.11 | 2.15 | 1.73 | 2.23 | 2.23 | 2.25 | 2.13 | 2.11 | 1.65 (+0.45 = 2.10) | 1.73 | 2.25 | 30 % | 7/8 |
| hands | 1.85 | 1.84 | 1.84 | 2.36 | 2.17 | 2.29 | 2.58 | 1.97 | 1.4 (+0.45 = 1.85) | 1.84 | 2.58 | 40 % | 4/8 |

02d for comparison: katana 6/8, baton 7/8, plasma 8/8, chainsaw 8/8, hands 4/8.

Verdict: the reach bar (+-10 % of hit reach + body) and the crescent bars cannot both hold with today's art.
02d met the reach bar because its band's outer edge sat AT hit reach + body in every facing and its
thousands of band pixels set the p95. The thin crescent has a few hundred pixels and sits on the drawn
blade, so the p95 now follows the drawn figure (layer split, `evidence/n33-fight/02-reach/layer_split.mjs` on n33-02e):
- katana 0 (3.17) and 180 (3.41): the drawn thrust cells' tips lie about 3.1-3.3 m off his ground point
  (the band, 0.1 m past the tip, is the farthest layer: band p95 3.21 / 3.44, cell bulk 2.75 / 2.49):
  the thrust art itself is longer than hit reach + body. 135/225 unchanged (2.98/2.99: the left
  wind-up cell, above). 45 (2.19), 90 (2.44), 315 (1.86): the drawn blade is shorter than the reach, and the
  band now stays on it (that is the director's look bar: no band past a short blade).
- electro_baton / plasma_sword (no tip table: the band stays at hit reach + body but now thin): fewer band
  pixels, so the p95 swings with the baked cell (baton 90: 1.68 at k1, the cell alone; baton 225: 3.08,
  band 3.10 and cell 3.02 both long). chainsaw 7/8 (90: 1.73), hands 4/8 as in 02d.
NEXT: either the art matches the hit (katana thrust cells about 0.4-0.7 m shorter at 0/180, the left
wind-up cell 0.3 m shorter, the 45/90/315 strike cells' blades longer), or the reach metric measures the
blade tip path rather than a mask p95 that the band's pixel count dominates. Goal 4 (tip tables for
chainsaw, electro_baton, plasma_sword) not done: next.

## Goal 6: tests and mutate (02e-b)
- `run_unit --select=test_rivet_swipe_reach,test_rivet_swipe_frame,test_melee_sweep,test_plasma_wide`:
  39 passed, 0 failed. New: the crescent's taper, width caps, trailing point and lead on the tip
  (test_rivet_swipe_reach), `test_rivet_swipe_frame.gd` (a stub CharacterRigs + StagePilot drive
  `_process`: angles kept per cutting frame, the drawn tip read, trail length, linger then clear, z by
  octant; the pure unwrap/fade/alpha/side/hit helpers). Lint 19/19 on the tree before the commit.
- `mutate.mjs --file=project/features/player/rivet_swipe_view.gd --max=20 --tests=<the four>` on `0623c39af`:
  **8/20 = 40 %** (02d: 5/19), below the 50 % bar. Every `_process` mutant in the sample is now killed (68,
  75, 90, 92, 93, 94; 02d's 79-97 survivors are pinned); the 12 survivors are `_draw` (102, 108, 117, 120,
  126, 128: the trail, radius, alpha and ink-edge lines, which run only in a draw notification), the
  `TAIL_A` literal (44), `_drawn_tip`'s subtraction (84) and `_sweep`'s arc fallback (176). NEXT: move
  `_draw`'s polygon and colour arrays into a pure `RivetSwipeTip` builder a unit test can read, then re-run.

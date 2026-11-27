# 04e-cause: why the 02c katana crescent flickers at 32 px/m (04d items 2 + 4), read only, no Godot

Sources: code at `n33-fight-04b` d57cf7526 (`project/features/player/rivet_swipe_view.gd`, `rivet_swipe_tip.gd`,
`melee_smear_view.gd`, `melee_swing.gd`), katana rows of `data/tables/melee_weapons.json`, and 60 fps frames of
`gtai-masters/n33/fight/04-moves/katana_swing_32_before_after.mp4` t 5.40-5.65 (swing 2; stills under
`build/n33/04e/`, git-ignored). Numbers marked (est) are not measured in a run.

## 1. Lifetime (4 frames vs 7)
- The view draws only while `MeleeSwing.cutting` (`melee_swing.gd:69`: from `cut_start` to `ph.x+ph.y+0.12*ph.z`)
  and the drawn card is NOT a wind-up cell (`_wind`, `rivet_swipe_view.gd:99`, `_drawn_tip` ~:131). Katana hits 1/2:
  windup 5/4, active 3, recovery 9 ticks: the first 2 cut ticks (`CUT_TICKS`) show the wind-up cell, so the band
  is hidden then; it shows for ph.y + 0.12*9 = about 4 ticks, then lingers (`LINGER` 6, line 23).
- 04b did not shorten it: the staged wind-up lives in `rivet_thrust.gd` and only for lunge hits (katana_3); hits 1/2
  go through `RivetWindup.path_or`, unchanged. The wind-up cell (shown to `ph.x`) already hid the band in 02c/02e.
- `fade_of` (`rivet_swipe_tip.gd:137`) holds alpha 1.0 for after = 0..2, then 0.91, 0.69, 0.46, 0.23, 0 (after 7).
  By the code the band should be visible about 4 + 6 = 10 frames, the film shows 4. Not explained by code alone
  (needs a Godot run printing `_after`, `_angles.size()`, `_wind` per frame). Best candidate: `alpha_at`
  (:143, `TAIL_A = 0.0`, view :34) ramps alpha 0 -> 1 along the outer edge, so the trailing half is near
  transparent from frame one and the fade then removes the rest: the visible part shrinks to the lead in 3-4 frames.
- Old swoosh (`melee_smear_view.gd:8-9`): KEEP 4 + LINGER 4, alpha `1 - after/(LINGER+KEEP+1)`, no tail ramp: 7 frames.

## 2. Length and thickness
- Both are in screen px derived from the card's drawn tip, in view px (the card is scaled by the rig's px/m), so
  they scale with px/m; only `EDGE_PX = 2.0` (view :27) is fixed screen px.
- Length = r_out * span. r_out = drawn tip radius + `TIP_OUT_M` 0.1 m (`rivet_swipe_tip.gd:16,148`). span =
  min(sim swept span over the last KEEP = 4 samples, angle back to the wind-up tip) (`trail_of`, :67-72).
  Camera-facing cell: tip ~60 px out, so 50 px = ~0.8 rad (est), and the `alpha_at` ramp makes the VISIBLE part
  about half of the geometric arc.
- Width: `w_max = r * min(THIN 0.24, LEN_K 0.15 * span)` (:85, :15, :19): at span 0.8 -> 0.12 * 60 = 7 px at the
  lead, tapering by pow 1.4 to 0, mean about 3 px, and ~1 px over the visible half. This is the "thin".
- To get >= 80 px long and >= 3 px thick visibly (est): span >= 1.3 rad at r 62 (80 px) with alpha ramp relaxed so
  the whole arc shows, and w_max >= 8 px at the lead (mean 3+). 02e's bar (no band wider than the tip path +
  0.14 m, thickness <= 0.30 r) stays met: 8/62 = 0.13.

## 3. Side (swing 2 draws away from the cop)
- Film (frames 7-9 of the 60 fps strip): the cut cell is the camera-facing cell (blade straight down), the cop is
  to Rivet's right, the crescent hugs the blade tip on the LEFT.
- Cause: `RivetSwipeTip.trail_of` (`rivet_swipe_tip.gd:71-72`). When a wind-up tip was seen it ignores the sim's
  swing direction: `back = wrapf(from - lead, -PI, PI)` is the short way from the drawn strike tip to the drawn
  wind-up tip, and the trailing end goes that way (`lead + signf(back) * min(span, |back|)`). The wind-up cell
  (blade raised, up-left) and the camera strike tip (down) are about PI apart, so the short way is whichever side
  wrapf picks, independent of `side_of(last_index)` (:158) that decides the sim swing. The NAN path (:69-70) does
  use the sim sign. So the arc is anchored to the right tip (the strike CELL's tip, `tip_of`) but is trailed
  toward the WIND-UP cell's side, not the sim's/hit's side. Swing 1 looked right only because the two agree.
- The lead is not the issue (cell's own tip, `_drawn_tip`); no one-tick facing mismatch needed to explain it.

## 4. Levers, smallest first
1. `rivet_swipe_tip.gd:71-72`: trail on the sim's side always: `lead - signf(a1 - a0) * span`, using `back` only to
   shorten (when `signf(back) == -signf(a1 - a0)`: `min(span, |back|)`; when it disagrees, use the sim span).
   Expected: swing 2's crescent on the cop side; length unchanged (~50 px visible) until lever 2.
2. `rivet_swipe_view.gd:34` `TAIL_A` 0.0 -> 0.5: the trailing half stops being transparent. Visible arc
   about 50 -> about 90 px (est, geometric length 100), frames visible 4 -> 6-7 (est); alpha at tail 0.5 not 0.
3. `rivet_swipe_tip.gd:19` `LEN_K` 0.15 -> 0.25 (keeps THIN 0.24 cap): lead width 7 -> about 11 px at span 0.8,
   mean about 5 px; still <= 0.24 r.
4. `melee_smear_view.gd:78` / view `:89`: give katana its own trail length, 4 -> 6 samples (a table `TRAIL` entry or a
   `KEEP` for non-single_swing): span 0.8 -> about 1.2 rad (80 px geometric at r 62). Do after lever 1, since a
   longer trail before the side fix puts more arc on the wrong side.
5. `rivet_swipe_view.gd:23` `LINGER` 6 -> 8 and `fade_of` hold full alpha to after 3: +2 frames. Cheapest last
   resort; it lengthens a band that is already trailing the cut by 4+ ticks, so judge by film.
Verification needs one Godot take (04d's recipe) printing per-frame `_after`, `_angles.size()`, `_wind`,
`a0`, `a1`, `_lead`, `_from`: that settles section 1's gap.

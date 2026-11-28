# 04e-c-c: why the katana crescent still draws low for a swing down the screen (read only)

Read at `C:/Users/kazda/kiro/gtai-wt/n33f-04b` (branch `n33-fight-04e-c`, `4b159771a`; its take commit is `3eeabfb80`). No Godot run;
numbers are arithmetic from the code at tilt70, 32 px/m, so +-5 px. Frames: `04e-c-take_swingB_after_sheet.png` (the ring runs from
left of his feet round the front of them to the cop's legs; the blade at chest height, left, floats well above it).

## 1. Why
- The lift IS applied, in every facing: `rivet_swipe_view.gd:76` `_root = band_root(self, rig)`, `:168-172` feet + `ShotLift.up_m()` * PX_PER_M.
  It is just small. `shot_lift.gd:23` -> `view_mode.gd:168-171` `lift_px(1.0)` = 1 m * 32 * lift_k (cos 70 * height_k 1 = 0.342)
  / ground_k (sin 70 = 0.940) in world px; on screen (canvas y scaled by ground_k, `view_mode.gd:121`) that is 0.342 * 32 = 10.9 px up.
  At tilt 70 one metre of height is only 11 px, so the centre moves 11 px against a radius of about 50 px.
- It is the projection (cause c), not a bad radius. The crescent is a circle about `_root` in view/world space
  (`rivet_swipe_tip.gd:93-107` `root + Vector2.from_angle(a) * r_px`), and the canvas squashes world y by 0.94. That circle is a HORIZONTAL
  ring at 1 m height; its near half (bearing toward +y, the camera) lands at root.y + 0.94 * r on screen. With r about 50 px
  (`out_of_tip`, `rivet_swipe_tip.gd:111-113`: the drawn tip's distance from the lifted root + 0.1 m = 3.2 px) the near point is
  -11 + 47 = about 36 px BELOW the feet. Physically right for a 1.6 m reach at 1 m height, but the drawn art never shows a blade there.
- The radius is not oversized for a sideways cut: it is the tip's distance (`rivet_swipe_view.gd:144-147` `_tip_r`), 0.1 m past the tip. For a
  facing down-left the trailing end (`rivet_swipe_tip.gd:69-76` `trail_of`, back along the sim swing by the span, up to 180 deg when
  held `_peak`, `rivet_swipe_view.gd:101-106`) runs the circle through the bottom bearings (sin a near 1), so the near half is exactly
  the part held for the linger. 04e-c made it longer: the hold keeps the longest arc, the low part included.
- The drawn blade path is also low in the camera strike cell, which is a second cause for facings near 90 deg: `rivet_swipe_tip.gd:34`
  cell 6 tip = (206, 253) of a 256 px cell, and `rivet_cell_feet.gd:16` puts that cell's boots 120 strip px above the cell bottom, so the
  tip is about 117 strip px below the boots (about 37 px at 32 px/m with the 0.48 figure scale `rivet_frames.gd:129` / RES 1.5, +-8 px:
  the strip's RivetRes not read). There the arc passes THROUGH the tip, so no root lift can raise its lowest pixel above the tip
  (the lowest point of a circle with the tip at the bottom bearing is the tip). Which cell the down-left facing draws I did not verify
  (the sheet looks like the left strip, `rivet_swipe_tip.gd:36-38`, tip y 161, at chest height); there the arc's low part is the
  trailing end alone, cause c.
- Nothing wrong with the lead: `_lead` is the tip bearing (`rivet_swipe_view.gd:146-147`), unchanged by 04e-c.

## 2. Smallest view-only lever
Raising the centre further (e.g. 1.0 -> 2.0 m = 22 px) cannot fix it where the tip is low (above) and would put sideways arcs over his
head (the figure is 1.65 m = 53 px tall). Instead limit how far below the feet the arc may go:
- Clamp the arc in `RivetSwipeView._draw` (or in `RivetSwipeTip.shape_of`, `rivet_swipe_tip.gd:162-168`): drop the part of the trail
  whose point y (root.y + r * sin a) exceeds a floor of FEET + 4 px (0.12 m at 32 px/m, scaled with PX_PER_M). With r 50 and root at -11 that keeps
  sin a <= (4 + 11) / 50 = 0.30, i.e. bearings within 17 deg below horizontal, so a down-left cut shows the part from the tip back to
  that bearing: the far half of the ring only. The tip's own bearing stays the lead (one blade, 02b), so when the tip is itself below the floor
  (camera cell 6) the arc becomes the tip's neighbourhood only, or hide it: pick `MIN_SPAN` (0.1 rad) and let `_draw` return.
- Alternative: compress the trailing end's y: y' = y * k for y > 0 with k = 0.3, fading to k = 1 at the lead (bottom -11 + 0.3 * 47 = +3 px).
  Keeps an arc length for the down facings but bends the circle into an ellipse; the 02e "thin crescent through the tip" shape is kept.
- Tests moved: `test_the_band_is_centred_at_the_blade_height` (`test_rivet_swipe_reach.gd:180`) does NOT move (band_root unchanged).
  If the clamp lives in `shape_of`: `test_rivet_swipe_hold.gd:46` (peak longest: its `_arc` angles 0..1.8 at r 40 reach sin a > 0.3, so the
  arc_px values shrink), `:59`, `:71`; and `test_rivet_swipe_reach.gd:125,143` (tip/trail shapes) if their angles go below the floor.
  If it lives only in `_draw`, none of them move; add a new test (the floor, one case per facing). Prefer `_draw` (peak and `longer()` stay).

## 3. A bar to measure by
With `project/dev/fight_n33/moves/crescent_probe.gd` (`KNOWN_FLAGS --out --ppm --strips --facings`; `--ppm=32 --facings=0,45,90,135,180`),
add per frame to `crescent_metric.gd` `of()` the arc's lowest pixel y and Rivet's feet and hips y (feet = rig ground point; hips = 0.78 m up
the card, `rivet_walk` hip, about 8 px of lift + body; use the card hip line, 24 +-4 px above feet). Bar, over the frames of every swing with
arc length >= 60 px (the 04e-c bar): lowest crescent pixel <= feet + 4 px (0.12 m) in all five facings, and its median y between
hips and feet - 40 px for facings 0/45/180; 90/135 are judged by lowest pixel only. Before (arithmetic here, to confirm by probe): 135 and 90
at about feet + 37..40 px, 45 about +30 px, 0 and 180 about -11..+5.

Answer in short: (1) lift applied, only 11 px at tilt 70; the near half of a horizontal ring lands about 36 px below the feet, plus the
drawn tip in camera cell 6 is itself about 37 px low; (2) cap the arc at feet + 4 px (sin a <= 0.30) in `_draw`, moves no existing test
if kept in `_draw`; more lift does not help; (3) lowest pixel <= feet + 4 px at 32 px/m in facings 0/45/90/135/180 with `--facings=0,45,90,135,180`.

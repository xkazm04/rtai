# 04e-c: why the katana crescent lives 11 frames in the probe but about 3 in the fight (read only)

Read at `C:/Users/kazda/kiro/gtai-wt/n33f-04b` (branch `n33-fight-04b`, 1a88781c6). No Godot run. Frames from
`C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/katana_swing_32_before_after.mp4` (right half, 60 fps, every
consecutive frame differs, so it is a true 60 Hz render, not 30 fps doubled), scratch in `build/n33/04e-c/`.

## 1. Count in play (right half)
Frame n of a window = window start + (n-1)/60 s.
- Swing 1 (hit flash at 5.15 s; 4.9 s window frames 20-23): window frame 20 flash, the card still the wind-up (no crescent);
  frames 21, 22, 23 a cream crescent (3 frames, about 50 ms); frame 24 on: nothing, although the blade is still held out.
  Seen low and to his left, round and under the feet line, the cop on his right.
- Swing 2 of that combo (flash 5.37 s, window frames 28-): frames 29-32 a clear crescent (4), 33-37 a thinning hook at the
  blade (about 5 faint), so about 9 in all. This one is the left-facing cut.
- 8.5 s window, the swing at 8.57 s (hit flash frame 4): a crescent frames 5, 6, 7 (3 frames) at head height over his
  shoulder (cop above him), then only a small hook on the blade for a few frames (faint). So swing 2 at 8.7 s is NOT
  empty: the 04e take read at 10 fps missed 3 frames. (Brief premise corrected.)
So play: 3 clear frames for a right/up cut, 4 plus a faint tail for the left one. The probe's "11" is real but counts a stub.

## 2. What differs: not the fight, the probe's yardstick
`evidence/n33-fight/04-moves/04e/crescent_32.json` facing 0, per frame (t, len_px): t5 139, t6 182, t7 129, t8 63, t9 28,
then t10-t14 a constant 28.2 px stub, t15 8.8, t16 gone. "visible" there is any arc with alpha*fade > 0.2
(`crescent_metric.gd` ALPHA_MIN, `of()`), so a 28 x 7 px hook counts for 6 frames. Frames of 60 px or more are t5-t8 = 4,
and only t5-t7 (3) are the 130-180 px crescent: the same 3 as the film. The probe and the fight agree.

None of the suspected causes applies: no restarted clip (the second press in a combo gets its own cut, the trail is kept),
no hit-stop dependence (the view ticks per render frame and `_after` counts render frames, `rivet_swipe_view.gd:94`), the
fade is keyed to nothing a hit changes (`rivet_swipe_tip.gd:141` `fade_of(_after)`), `smears()` is true for the katana in
every facing (`rivet_swipe_view.gd:143-148`).

The path that decides each frame:
- Cutting window: `rivet_swipe_view.gd:76` `MeleeSwing.cutting(strike_t, strike_ph)`; `melee_swing.gd:69-70`: from
  `cut_start` (windup 5 ticks minus 2 = tick 3) to windup + active + 12 % of recovery (5+3+1.08 = tick 9.08). `strike_t`
  starts at `late` ticks (`rig_input.gd:56,66`).
- Hidden while the card is the wind-up cell: `rivet_swipe_view.gd:100,140-142` (`_wind`; the cell lasts until strike_t >= 5).
  So the crescent can only exist for strike_t 5 to 9.08: 4-5 render frames at 60 Hz, then the 6 linger frames.
- Length is the span of the LAST `MeleeSmearView.trail_frames` = 4 sim angles (`melee_smear_view.gd:78-79`, katana is not a
  single_swing style so KEEP 4; kept at `rivet_swipe_view.gd:90`), `trail_of` returns `lead - dir*span`
  (`rivet_swipe_tip.gd:69-76`). `MeleeSwing.angle` (`melee_swing.gd:43-50`) is fast only up to the hit tick (aim line, tick 5)
  and eases out through the active ticks (`1-(1-k)^2`) to a held follow-through. By tick 9 the 4 samples are all in the
  slow part, the span falls to 28 px and stays (frozen, `rivet_swipe_view.gd:92-95`: no append when not cutting), fading
  over the LINGER 6 frames (`fade_of`: 1.0 until after 2, then .91 .69 .46 .23).
- Bottom line: the crescent is a function of the 4 newest swing angles, and the swing is front-loaded, so the long arc
  exists for 3 frames (t5-t7) and what remains is a stub.

Why swing 2 (left cut) lasts longer than swing 1: not proven from the code. Likely its swing arc / side makes the late
samples still move (a_29-32 stay long), but it is a hypothesis; the probe's second press never started a second cut
(04e.md), so there is no probe row to settle it.

## 3. Height
The crescent rides a circle about the FEET, not the blade: `rivet_swipe_view.gd:78` `_root = band_root(self, rig)` is
`view.to_local(rig.global_position)` (`:160-161`), the rig root (ground). Radius = the drawn tip's distance from the feet
`_tip_r` (+0.1 m) (`:109-110,146-147`), the lead angle = the tip's bearing from the feet (`:146`), and the trail then
runs back along the same circle by the span (`rivet_swipe_tip.gd:76`). Under the tilt-70 view the held blade is about
1.0 m up (ShotLift.GUN_H_M = 1.0, `shot_lift.gd`; the ViewMode lift), but the pivot is at ground level, so as the
bearing swings toward the camera (down the screen) the circle through the tip at chest height comes down to the floor: the
crescent lands round his feet while the blade stays at hand height. `test_rivet_swipe_reach.gd:180-190`
(`test_the_band_is_centred_on_his_feet`) pins this on purpose (02e: "where reach is measured, not the gun-height point").

## 4. Smallest view-only levers
Length (>= 6 visible frames of a crescent worth the name, 60 px or more):
- A. Peak hold in `rivet_swipe_view.gd`: while cutting, remember the frame with the longest `|a1-a0|` (a0, a1 after `trail_of`,
  `_lead`, `_tip_r`, `_root` offset); once not cutting, `_draw` that stored crescent for the linger with `fade_of(_after)`
  (instead of the live 4-sample span). Cost about 10 lines in the view, no sim touch. Gives t5-t7 growing, then the peak
  shape at full alpha through after 1-2 and fading to after 6: about 6 frames of a 130-180 px arc, 9-10 frames with the tail.
- B. Weaker alternative: `trail_frames` 4 -> 6 for the katana (`melee_smear_view.gd:78`, a `TRAIL` entry): lengthens the
  first frames only, the final stub still collapses (the last 6 samples cover ticks 4-9, only the early ones are fast).
- Also fix the metric: make the probe judge "visible" at len_px >= 60 so a stub is not counted
  (`crescent_metric.gd` ALPHA_MIN stays, add a length floor), or the next report will claim 11 again.
Height: in `rivet_swipe_view.gd:78` lift `_root` by the gun height (the same `ShotLift.up_m()`-style lift, `ViewMode.lift_px(1.0)`
in view space) or use the shoulder/grip point of the held card; the tip's bearing and radius are then taken from that
point (`_drawn_tip` `to_local(tip) - _root`), so the circle passes through the tip and the arc stays at blade height.
Both are render only.

Tests that pin the current behaviour (would need changing):
- `project/tests/unit/test_rivet_swipe_reach.gd:180` `test_the_band_is_centred_on_his_feet` (lever height; breaks on purpose).
- `test_rivet_swipe_reach.gd:125` `test_the_band_rides_just_outside_the_drawn_tip...`, `:143` `test_the_trail_runs_back_toward_the_wind_up_tip`.
- `project/tests/unit/test_rivet_swipe_frame.gd:43` `..._keeps_an_angle_and_the_drawn_tip`, `:56`
  `test_the_trail_keeps_its_frames_then_lingers_and_clears` (keep count = trail_frames, `_angles` empty past LINGER;
  breaks lever B and may constrain A), `:93` `test_the_finished_arc_fades_out_in_linger_frames`.
- `project/tests/unit/test_rivet_swipe_side.gd:7` (side of the trail; unaffected by A and B).

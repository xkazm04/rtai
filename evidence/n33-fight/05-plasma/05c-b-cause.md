# 05c-b: why the plasma crescent floats beyond the blade tip (read only)

Revision 39c550a74, `--plasma-wide`. Read-only; the line numbers are from that tree.

## 1. Centre and radius versus the drawn blade

- The blade: `RivetMuzzle.feed_smear` (`project/features/characters/rivet_muzzle.gd:43-62`) passes `smear.feed(root, held.global_rotation, len_px, on)`. `root` is the drawn grip, a point on the head card about 1 m up (`rivet_muzzle.gd:57-59`), and `len_px` is the drawn blade length from grip to tip (`:61`). The held claw/grip sits at `rig + CLAW_AT[oct]` (`project/features/characters/rivet_swipe.gd:30-39`; e.g. (-21.2,-0.4) facing 2, (0,-55) facing 6).
- The view stores the grip (`melee_smear_view.gd:56`, `_grip = to_local(grip)`) and the length (`:52`, `_len`), and the angles are the blade's own angles (`:55`, `_feed_plasma(rot - global_rotation)`).
- The crescent ignores `_grip`: `_plasma_band` (`melee_smear_view.gd:213-220`) builds every point as `Vector2.from_angle(a) * r` with `r = _len * 1.35` (`:214`) and inner radius `r - _len*(thickness share)` (`:215`). That is about the node's own origin, which is Rivet's moving ground pivot (the 05b design; the test at `test_melee_smear_plasma.gd:95` reads angles from `rig.global_position`). The non-plasma `_band` (`:228-237`) does add `_grip`; the plasma path dropped it in 05b.
- Result in the tilt-70 view: the blade's tip is at grip + `_len` along the blade, about 1 m up in screen. The crescent is a circle of radius 1.35 `_len` centred on the floor point. Its head therefore sits about 0.35 `_len` beyond the tip along the same bearing, plus the whole grip offset (the grip is displaced from the pivot by CLAW_AT, up to ~55 px at 64 px/m) and the height lift, so the arc runs on the floor around Rivet, not along the tip's path. In `glow_64_on_f2_t10.png` the drawn blade is short (about 60 px at the claw, pointing right) while the amber arc, radius roughly 4x that, lies on the pavement lower right and sweeps away from it with a clear gap. That matches: pivot-centred, 1.35 x blade, while the blade is drawn up near the hand.
- Pure geometry, not a timing or fade fault: the angle samples (`fan()`, `:138-157`, 150 deg cap `MAX_SPAN`) are right; only the centre and radius are wrong.

## 2. Smallest view-only lever

One function, `_plasma_band` (`melee_smear_view.gd:213-220`): centre the polygon on the grip and put the outer edge on the tip's path.

- add `_grip` to all four points (as `_band` does at `:233,:236`);
- set the outer radius to `_len` (not `_len * 1.35`) and keep the inner radius `_len - _len*(share)` the same expression with `r = _len`, so the band trails inside the tip path and its head touches the drawn tip at the current angle.

The angles stay the same (`fan()` untouched), so the 05b -102..+102 range, the 150 deg cap, taper (18 to 6 percent), fade and linger are unchanged. `_plasma_fan`'s ink edge `draw_line(band[0], band[1])` (`:209`) follows automatically. The only other reader of the 1.35 is the dev measure `project/dev/fight_n33/moves/move_shape.gd:64` (`hi = 1.35`, and the `_smear_bands` pivot assumption near `:55-64`); it should change to 1.0 and the grip centre when the lever lands, or its overlap measure drifts. No sim, hit sector or rig code changes. Optional follow-on: if the tip needs a small lead, use `r = _len * 1.0 + a small constant`, but 1.0 is the faithful "follows the tip".

## 3. Tests in `test_melee_smear_plasma.gd` that pin the current centre and radius

- `test_band_is_thinner_than_a_quarter_blade_and_tapers_to_the_tail` (`:52-62`): line 61 `band[0].length() == blade * 1.35` moves to `_len` (with grip `Vector2.ZERO` the centre check is unchanged). Width (`:58-60`) and angle (`:62`) assertions survive.
- `test_drawn_endpoints_follow_the_moving_pivot_in_all_eight_facings` (`:76-107`): lines 96-105 read each band end's bearing from `rig.global_position` (the pivot) and expect +/- `_sweep_arc` about `face_to`. With a grip centre the bearing from the pivot is no longer the arc angle, so those two asserts must read the bearing from `v.to_global(v._grip)` (grip) instead. The grip check at `:106-107` still holds.
- `test_flag_on_plasma_keeps_only_the_trailing_150_degrees` (`:34`), the fade test (`:41`) and the flag-off test (`:109`) use only the angles/fade and should not move; `test_melee_smear_plasma` feeds with `Vector2.ZERO` grip at `:18,:44,:48,:55` so the zero-grip tests are insensitive to the added offset.

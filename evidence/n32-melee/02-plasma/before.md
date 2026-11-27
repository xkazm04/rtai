# n32 melee 02a - the plasma sword's wide sweep: cause and before numbers (HEAD d256cf28a, no product change)

## Cause (code reading, confirmed by the per-tick drawn masks)

The owner sees no `MeleeSwing.angle` sweep on the plasma sword at all. Reading order:

1. `features/characters/rivet_strips.gd:143-153` `hides_held`: the drawn figure owns the weapon
   (`RivetFrames.owns_weapon`, `rivet_frames.gd:87`) and plasma_sword is not in `NO_ARC` (`rivet_strips.gd:34`,
   only `p55: electro_baton`; the comment at :33 says "the katana, chainsaw and plasma sword sheets draw their own
   arc"). So `RivetHeldView` shows nothing for the plasma sword; its rotated sprite and the `MeleeSwing.SHAPES[&"sweep"]`
   curve (`melee_swing.gd:19`, `angle` at :42) are applied to a hidden sprite (`rivet_held_view.gd:157-158`).
2. What is drawn is the baked art: `RivetWindup.path_or` (`rivet_windup.gd:56-80`) shows the wind-up cell
   (`rivet_eq_plasma_sword_windup.png`, side/cam) while `strike_t < strike_ph.x`, then the equipped strip's strike
   cell for the active and recovery ticks (and for BLADE_LEFT blades, `rivet_windup.gd:34`, the left strike cell).
   The strike cell is ONE still image with its arc drawn inside it ("the swing already through", `rivet_windup.gd:4`).
3. `RivetSwipe.BLADE_DRAWN = [1,0,1,0,1,0,0,0]` (`rivet_swipe.gd:11`): only octants 0, 2, 4 have a drawn blade cell;
   `needs_arc` (:34-40) is true in the other five octants, where the cream crescent `RivetSwipeView`
   (`rivet_swipe_view.gd:41-46`) would draw a game arc; it is the gated-off one the director named and not what the
   n31 pixels show at facing 0/90.
4. Evidence: at facing 0 the drawn mask is byte-identical from tick 6 to 11 (976 px, p5-p95 -59.7..+39.2 deg, reach
   2.53 m) and nearly so to tick 15; at facing 90 it is identical for ticks 6-31 (529 px, -34.8..+26.1). A swept
   blade would change every tick. So the "swing" is a 2-cell flip (wind-up cell -> strike cell) with a fixed arc of
   about 99 deg (facing 0) / 61 deg (facing 90); `blade_geom` n31 measured the same -60..+41.
   `MeleeSwing`'s +-101 deg curve, the 6-tick `MeleeSmearView` and `RivetHeldView._arc()` (`:179-184`, SWEEP_MIN)
   never reach the pixels in drawn-figure mode.
5. Consequence: the DRAWN sweep can only be widened by changing art cells (or by showing the held sprite plus the
   smear again for plasma), not by an angle constant. The hit side is separate and already a code number:
   `melee_weapons.json` `plasma_sword.swing.sweep_arc_deg` [-48, 41] (89 deg), read by `MeleeSweep.span`.

## Numbers

Drawn arc, deg off the aim (+ = clockwise on screen), 64 px/m tilt 70, `--melee-sweep` on, window = the strike cell
ticks (k6-k14; k5 is the wind-up cell with the body in it). Source `volumes/drawn_ticks.json` (blade_volume
`--label=n32-02a`, HEAD d256cf28a). min-max includes arm/body leakage behind Rivet, p5-p95 is the blade.

| facing | p5-p95 lo..hi | span | min-max lo..hi | reach p95 (m) |
|---|---|---|---|---|
| 0 | -59.9 .. +39.2 | 99 | -161.7 .. +50.4 | 2.53 |
| 90 | -34.8 .. +26.1 | 61 | -53.0 .. +68.6 | 1.99 |
| 315 | -86.2 .. +44.9 | 131 | -89.8 .. +53.6 | 2.25 (cell changes every tick k6-k10, then collapses to a stub at 1.8 m) |

Hit arc: today `sweep_arc_deg` [-48, +41] = 89 deg (reach 2.2 m edge); old cone (`--melee-sweep=off`) `cone_dot` -0.2 =
-101.5..+101.5 = 203 deg (reach 1.9).

Group probe `project/dev/melee_n32/plasma_group.tscn` (4 standing dummies at 1.6 m, -80/-27/+27/+80 deg, facing 0,
20 first swings, headless; `group_today.json`, `group_old_cone.json`):

| arm | hits per swing (of 4) | swing time | damage per second of swinging |
|---|---|---|---|
| today (sweep, [-48,41]) | 2.0 (20 of 20 swings: the two inner dummies) | 0.533 s (32 ticks) | 2 x 3 / 0.533 = 11.3 |
| old cone (`--melee-sweep=off`) | 4.0 (20 of 20) | 0.533 s | 4 x 3 / 0.533 = 22.5 |

(The probe's `damage`/`dps` fields are meaningless: a lethal hit zeroes the 1e6-hp dummy; use hits x the table damage 3.)
The +-80 deg dummies sit outside [-48, 41] and are never hit today; the 203 deg cone hit all four. A 180-200 deg hit
arc would hit 4 of 4 again.

`play_baseline.mjs --sweep` (today), plasma_sword, seeds 1-20, waves 4 (`baseline-today/`): 594 swings, 569 hits,
kills per swing mean 1.207 sd 0.146 (pooled 1.187), hits per swing 0.962 sd 0.049, damage taken per run 57.8 sd
32.5, 1 death, wave 3.95 mean. The noise band of kills per swing over 20 seeds is about +-0.065 (se).
Old cone arm (`--melee-sweep=off`, `baseline-off/`, same seeds): kills per swing mean 1.227 sd 0.120, hits per swing 0.970 sd 0.034, damage taken per run 61.2 sd 27.7. Difference today vs old cone -0.020 kills/swing, well inside the noise band: the n31 narrowing does not show in the bot's play (it faces one target at a time).

## Not delivered in this commit

The 64 px/m strips (`build/n32/02-plasma/before_strip_f0.png`, `_f90.png`): not rendered; the lane Godot lock was held by the
play baselines and 01c's runs until the stop time.

The probe `project/dev/melee_n32/plasma_group.{gd,tscn,gd.uid}` is lint-clean except `debt-ratchet` (dev_loc +164 for
`melee_n32`, needs `node tools/debt/debt.mjs --update --accept-regression=...`, outside 02a's allowlist), so it is NOT
committed; it is on disk in the worktree.

## Recommendation

Cheapest lever: new art. The strike cell is what the player sees, and it is a still with a ~99 deg arc, so no angle
or cut-window constant can sweep wider. The code-only alternative is to add `plasma_sword` to `RivetStrips.NO_ARC`
(p70 and p55) so the hidden held sprite and `MeleeSmearView` draw again with `MeleeSwing.angle` (+-101 deg by
`SHAPES[&"sweep"]`, raise the half-arc by `cone_dot` -0.2 -> about -0.9 for ~180 deg), keeping the wind-up cell and
hiding the baked strike cell for plasma only; it changes only the plasma sword (NO_ARC is keyed by art + weapon id)
but the held sprite would need to show over the figure's strike cell. Either way the hit arc follows by setting
`sweep_arc_deg` to about [-100, 95] in the one `plasma_sword.swing` row (plasma only), which the group probe then
measures at 4 of 4.

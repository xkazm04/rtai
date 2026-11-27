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

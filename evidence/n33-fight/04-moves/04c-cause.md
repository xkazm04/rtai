# 04c cause: why a gun's kick on Rivet's drawn figure is 1.5 px, the same for every gun, and nil facing up or down

Read from code at `96b084748` (n33-fight), with the 04a trace (`phase_ticks.json`, measured `46f2690ae`) as the witness.

## The kick path, end to end

1. **The round.** `ArenaRigs._put` (row 0, Rivet) sees `gun.shots_fired` rise and writes `Clip.SHOOT` with
   `clip_arg = plan.kick(weapon) if plan != null else 1.0`. `plan` is the `ArenaStage`'s floor plan; in the gauntlet
   street and quest 1 there is none, so **every gun sends 1.0**. `ArenaRigs._rivet_clips` would send the grip class's
   kick (`rivet_arsenal.json` `kick`: one_hand 0.8, two_hand_long 1.0, hip_belt 1.3, shoulder 1.6), but it only
   writes when `f.clip[0] == Clip.NONE`, and `_put` already wrote `SHOOT`: that branch is dead for a fired round.
   The 04a trace agrees: `rig_recoil` is 0.9 on the shot tick for pistol, hand cannon, gatling, rocket, gloria and
   assault rifle alike (shoot(1.0), then one tick of decay).
2. **The clip.** `RigClips.shoot` clamps to 0.4-1.6; `sample` decays it by `RECOIL_DECAY` 6/s: 0.9, 0.8 ... 0.1, 0 at
   shot +9. It drives the hidden parts (`rig_arm` / `rig_grip` `c_recoil`), which are hidden under the drawn figure.
3. **The drawn figure.** `RivetFrames.place` sets `card.global_rotation = sway + roll + RivetLean.rad(rig)`, and
   `RivetLean.rad` returns `deg_to_rad(-KICK_DEG * recoil) * cos(octant * 45 deg)` with `KICK_DEG` 3.0. That is a
   2.7 deg tip about the boots on the shot tick. The bore sits about 35 screen px from the boots at 32 px/m, so it
   moves 2.7 deg x 35 px = about 1.6 px, and the 0.71 / 0 factors give about 1.1 px on the diagonals and **exactly
   0 at octants 2 and 6** (firing toward or away from the camera): a tip about the feet seen end-on.
4. **The cell.** `RivetFrames.cell_of` draws the fire cell (`Eq.FIRE_SIDE`, or `FIRE_CAM` at octant 2 / the
   `RivetFireCam` 3/4 case) while `RivetFireTurn.latched` holds (recoil > `FIRE_RECOIL` 0.25 or a round inside
   `FIRE_TICKS` 7). That swap is the "total bore movement" in 04a (7-19 px), but it is a pose change, not a kick: it
   points the gun, it does not push it back, and it is the same pose for the whole latch.
5. **The camera.** `RivetFireCam` kicks nothing: it only picks the camera fire cell at octant 1. The one camera kick
   on a shot is `hit_feel.json` `fire_kick_px` (the rocket's 3 px launch shove), not on the figure.
6. **The muzzle.** `RivetMuzzle.publish` reads the cell's measured point through the card transform, so whatever
   moves the card moves the flash with it.

## So

The weight a player should read is lost twice (the plan-less gauntlet sends 1.0 for every gun, and the grip kick
never reaches the clip), and the only drawn motion is a 2.7 deg rotation about the feet, which is 1.5 px at
32 px/m and vanishes when the aim runs up or down the screen. Both 04a numbers follow: 1.4-1.7 px for every gun
(the spread is the bore's distance from the boots, not the weapon), 0 at 90 / 270.

Fix scope (render only): the drawn figure gets a per-weapon push along the barrel that does not depend on
`recoil`'s magnitude (only on its clock) and does not vanish end-on. `arena_rigs.gd` (the dead grip branch) is not in
this lane's files; noted as left.

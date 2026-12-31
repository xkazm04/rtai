# n45 roll-fire: journal

- **Looked first** (code and history, 04:15): the brief asks whether rolling and firing is meant. It is answered: owner call r-2 of night
  n10 (`1fb07bb5a`, `StagePilot._fire`, `test_no_fire_in_roll`): a held trigger does **not** fire in the roll, because no gun is drawn in the ball.
  It fires again in the 10 ticks of the recovery. It never got a line in `docs/decisions.md`.
- **So the 96 and 25 rounds of guns-all cannot come from the roll itself.** Suspects: the drawn roll plays 25 ticks, the sim's 22, so the first
  rounds of the recovery meet empty hands; and what is still in the air or still flashing when the roll begins is drawn beside him.
- **Different after:** no round, flash or flame begins where no weapon is drawn. To be told by the count (`roll_fire.tscn`) and a close film.

- **04:25** Counted, 14 guns: no round leaves in the roll. One a roll leaves in the tick the roll ends, over the last tumbling pose. The other half:
  a flash is still drawn for up to two ticks, beside him, when he drops into the roll, and flames in the air jump there.
- **04:28** The gun in the tumbling hand is not needed: no round leaves there. Instead the shot ends the pose. Same state hashes.
- **04:32** A remembered muzzle could be an old one (up-screen poses have none measured): it is now forgotten with the pose.
- **04:56** Film, frame by frame: before, two frames of flash by his leg; now on the gun.
- **04:59** My stand-in for a car's knock-down did nothing at first (wrong place in the tick) and said 0; then the counter took the lying sheet for an armed one.
  Mended, it says: every round he fires in the 0.4 s of getting up leaves from the ground. Left for the owner: either way changes how he gets up or when he fires.
- **05:46** Athena: no quest file may change. The rifle's line in `bare_gun_fx.gd` is back; `WeaponArt.muzzle_fx` names no flash in a roll instead. Counted: 11 rounds and 29 flash ticks > 0.

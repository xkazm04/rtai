# n45 roll-fire: journal

- **Looked first** (code and history, 04:15): the brief asks whether rolling and firing is meant. It is answered: owner call r-2 of night
  n10 (`1fb07bb5a`, `StagePilot._fire`, `test_no_fire_in_roll`): a held trigger does **not** fire in the roll, because no gun is drawn in the ball.
  It fires again in the 10 ticks of the recovery. It never got a line in `docs/decisions.md`.
- **So the 96 and 25 rounds of guns-all cannot come from the roll itself.** Suspects: the drawn roll plays 25 ticks, the sim's 22, so the first
  rounds of the recovery meet empty hands; and what is still in the air or still flashing when the roll begins is drawn beside him.
- **Different after:** no round, flash or flame begins where no weapon is drawn. To be told by the count (`roll_fire.tscn`) and a close film.

# n45 body-jumps: journal

- 21:35 Counted without a window (`project/dev/body_jumps/`): in five fights and two chases nearly every
  man who falls jumps. The worst: from the drawing on his knees to the one flat on his face the body is
  1.4 to 1.8 m further on **in one tick** (62 of 78 lines in two chases). Not the sim: it stands still.
- Second: a body that has lain for six to nine seconds hops 0.56 or 0.72 m when its rig goes back to the
  pool: the blow's slide is added a second time (`StreetDeadRest.adopt` calls `RigCarry.keep` on a rig that
  `RigInput` has not put back on its sim point that tick).
- What will be different: the body in the new drawing starts where the body in the old one was and pitches
  forward to its place over the next ticks; a body that lies does not move again. One can tell by the count
  (a drawn middle over 0.4 m in a tick) and by six pictures of one death.
- 22:05 Taken back: a second part that let a body in a wall step out of it instead of leaping (`BodySettle`,
  `GauntletStreet`). The turret it was written for leaps 4.48 m with it as without it (fight seed 3, tick
  1495), and it moved the sim in two of fifteen fights. The switch is the drawing only.
- 22:05 Riot officers, SWAT and rocket men's falls are in the table; machines' own fall drawings are not.
- 22:12 Final: 563 jumps and slides without the switch, 63 with it, in 30 runs (15 chases, 15 fights). Cost 0.04 ms a frame.
  Seen in the film of fight seed 14: a dead officer stands up again; not mine, in the report.

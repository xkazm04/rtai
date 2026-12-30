# n45 blade-swing: journal

**05:45, what I saw** (halves course, `--act=fire:katana`, standing and running, both pitches). The brief is right: he winds
up from the side or from the camera, and past that only right, left and toward the camera have a blow. In the other five
facings he stands in his guard while a cream arc passes by. The arc is even the wrong way round in the street: the
`cut` style paints it from his left to his right, the sim tests it from his right to his left (+92 to -96 degrees off
the aim, `MeleeSweep.drawn`).

**Worst thing:** a player cannot tell from his body where the cut goes, only from the arc.

**What will be different:** in each of eight facings he draws the blade back on his right, cuts through where he aims and
ends wide on his left, on the ticks the sim tests; the boss chain's second hit runs the same drawings back.
**How one could tell:** single frames without the arc, shown to a reader told nothing: which way does he cut?

**Expected:** the drawings of one image agree in size and metal, those of two images less; mirrored left facings pass
because both hands are on the hilt; the join at the hips on the run will be the weak spot.

**06:45, what the probe found** (`project/dev/rivet_motion/cut_probe.gd`, the drawn tip against `MeleeSweep.drawn`, a tick at a time).
Four mistakes of my first version, none of which showed in a still:
- I took the side of a cut from the hit's number; the sim takes it from the last *finished* hit, so the first cut after
  drawing the blade goes left to right and every later street cut right to left. The rig feed now hands over the sim's side.
- I told the time by the rig's clip minus two ticks. In the dev course the picture lags one tick more than in a fight,
  so tuning on the course would have made the fight wrong. The cut now reads the sim's own tick.
- I picked the pose by the angle I had asked the painter for; the painted ones are up to 18 degrees off it, seen from the arc's
  centre. The table now carries the painted angle of each cell.
- At the boss pitch he stood 5 to 10 px too low, because the armed standing sheet is drawn above his ground point there.

**Blind readers, 06:43.** Both the old and the new drawing get 16 of 16 for "which way is his attack aimed" at the contact
tick: his body and the arc already told it. The brief's stopping question does not tell the two apart. The old set had
three "unsure" and a list of blades that disagree with their arcs; the new set had none.

# n45 dead-stay: journal

**Seen first (16:50 to 17:00).** Counted headless over the lab `chase_clean`, 60 s a chase, `--n45=on`:
- Every body that left the picture (seeds 6 and 7 on foot, 7 by car) was a dead man of the city's crowd, exactly 8.0 s
  after he died: the clean-up of the city sim (`sim_tier.gd`). No pin, no slot and no hand-over among them.
- `CrowdRemains` (bystander-steps) already draws those bodies on, but only behind `--bystander-steps-n45`. The headless lab
  has no pictures, so chase-clean's two cases on foot may have been blind spots of the lab. A window has to say.
- Officers stand inside a parked police car for up to 22 s. The worst thing: three men in one car roof beside Rivet.

**Why they stick, by the code.** A service car that stands counts as solid 1 m cells (`CityCarCells`). A man inside a row
of such cells is put out through the nearest side of his cell, which can be the next solid cell, and that one puts
him back. If he also stands still (he has Rivet in sight), it never ends.

**What will be different.** The dead stay drawn in every launch; an officer inside a standing car walks out on a side that is
free. One can tell by the count: gone in the picture 0, nobody inside a car for over half a second.

**17:00 to 17:42, the officer in the car.** Built `CarLeave`: officers under a standing or slow car are sent out on a free side
through the sim's own "getting out", and the ground under a car closes only when it is empty. My first count was
too wide: it used the 3.2 x 1.6 m box, so men who lean on a cruiser's side counted as inside (that was the "22 s"). Counted
against the car as it is drawn, within 40 m of Rivet, seeds 1 to 12 by car hold one such officer without the switch and
seven with it (three forms of it; the last form, seeds 7 to 12: none against two). No gain: taken back, no switch was made.

**17:42.** Kept: the dead. In a window, normal launch, seed 1: two bodies vanish before, none after. Too many bodies: the
furthest goes, not the oldest. A fade was not built: a body goes only as the furthest of more than 48.

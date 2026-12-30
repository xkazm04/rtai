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

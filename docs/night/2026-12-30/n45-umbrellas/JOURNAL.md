# n45 umbrellas

**Seen:** in the city's rain the crowd's umbrellas lose panels from one tick to the next, now and then the whole cloth, and each loss prints an error line.
**Worst:** thousands of lines in the log, and a canopy that does not keep its look while its walker moves.
**Different:** the carried umbrella of 2d62e6621 (revert of a25a49166). Told by: no error line, the same panels in every frame.

- 13:25 reverted the take-back. No second way tried: the brief names this one and it was already built.
- Headless, rain, seeds 1 and 2: 6913 lines before (6734 on a panel, 179 on the whole cloth), 0 now.
- Films of seed 1, ticks 840..1439, with a throwaway probe for umbrella positions (not committed).
- Found on the way: umbrellas with no walker drawn under them, in both builds.

## Second round: umbrellas with nobody under them, walkers over their umbrella (14:27)

**Seen:** many umbrellas with no one under them; some walkers drawn on top of their own.
**Cause, counted before any mend** (seed 1, drive 41 s, rain, `walker_seen.gd`):
- Nobody is missing from under an umbrella. Far walkers are the crowd layer's figures, **turned with the walker's heading**, so
  north- or south-bound they lie beside the spot and west-bound below it. The umbrella always sat 50 px up, as over an upright
  rig: 4060 of 4060 crowd umbrellas did not touch their walker.
- "Over their umbrella": a rig's parts reach 31 z steps, the umbrella was 1 over the actors (3989 ticks).
- A second, smaller fault that is a person missing: while driving, 602 of 12509 walker ticks (76 spells, 14 ticks at most) are
  not drawn at all, rain or dry, on foot never: the crowd window allowed for the camera's kick, not its look ahead in a car.
- Behind a building (hidden on purpose): 359 umbrella ticks floated over somebody hidden.

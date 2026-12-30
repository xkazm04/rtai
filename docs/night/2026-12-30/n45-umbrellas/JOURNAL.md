# n45 umbrellas

**Seen:** in the city's rain the crowd's umbrellas lose panels from one tick to the next, now and then the whole cloth, and each loss prints an error line.
**Worst:** thousands of lines in the log, and a canopy that does not keep its look while its walker moves.
**Different:** the carried umbrella of 2d62e6621 (revert of a25a49166). Told by: no error line, the same panels in every frame.

- 13:25 reverted the take-back. No second way tried: the brief names this one and it was already built.
- Headless, rain, seeds 1 and 2: 6913 lines before (6734 on a panel, 179 on the whole cloth), 0 now.
- Films of seed 1, ticks 840..1439, with a throwaway probe for umbrella positions (not committed).
- Found on the way: umbrellas with no walker drawn under them, in both builds.

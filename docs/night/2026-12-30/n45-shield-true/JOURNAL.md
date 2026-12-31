# n45 shield-true: journal

**What I saw** (03:44, `shield_probe`, normal start): on seed 1 four of nineteen officers in the picture carried a riot shield they do not have, and three of the shields were gone the moment the fight on foot took the man over.
**The worst of it:** the shield vanishes in the picture, right when he comes near.
**What will be different:** an ordinary officer is drawn as a patrol officer from the start. One can tell by the count: no false shield, no shield gone at the hand-over, the same state hashes.

## The cause
The city makes its foot officers with look 7 (`SimConst.ART_COP`), which is a passer-by's look. Three places then pick patrol or riot by the officer's number:
- `RigVariant.look_for`: the near figures.
- `row_of` in `native/sim_core/src/render.cpp`: the small far figures, written in C++.
- `CitySimClips.row_of`: the dead kept lying by `CrowdRemains`.

In a fight he is what `RoamCops.archetype` says: a patrol officer, except for the squad's looks 6 (riot) and 8 (SWAT).

## Three ways
1. **Change `look_for` and `row_of` for everybody.** Rejected: quest figures use them too, and the far crowd is written in C++, which is not mine.
2. **Give the city's officers look 5 when they are made.** Rejected: `car_unload` makes crews inside the C++ sim with look 7 as well, so half the fault would stay; and it changes what the sim holds.
3. **The street corrects its own officers before they are drawn** (kept). `ShieldTrue` gives the near rows the right look; the far crowd's shader gets one bit a slot for who really has a shield. Quest 1's city never asks for it.

A trap on the way: a kept dead body shares the crowd's material and still carries the number of a slot somebody else may have by now. A dead riot officer would have changed clothes when a new man took his number. His row is marked as settled.

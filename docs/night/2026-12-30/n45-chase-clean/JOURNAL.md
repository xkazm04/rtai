# n45 chase-clean: journal

**Seen first** (doctor, city_chase, 22 s, `--n45=on`, seeds 1 to 4, 13:12): 3, 0, 1, 2 faults. Three are two cruisers in each
other, two a SWAT man who is suddenly there, one a riot officer who slides. Nobody walks through Rivet's parked car any more:
no-standoff made it solid for the crowd after the brief's reports were written. For the *fight's* officers it is still air.

**The worst thing:** two police cars merged into one long car in the middle of the picture, for as long as the fight lasts.

**What will be different:** no two police cars share ground; an officer goes round a car somebody left; and the doctor's own
mistakes are gone from its list. One can tell by the same command: the list for seeds 1 to 4 is empty.

## What the traces say (`chase_clean_probe --clean-watch`)
- Seeds 1 and 4: a called car comes at 17 m/s, looks 12 m ahead and brakes at 14 m/s2. It needs 10.3 m and half of each car.
- Seed 3: not two waiting cars but the roadblock. Two cruisers of 4.9 m stand nose to tail across a road of 8 m: 17 %, always.
- The SWAT man on foot (seeds 1 and 4) is the doctor's error. He stood in the crowd 6 cm away the tick before; the doctor paired
  him with the first man within 2 m, not with the nearest, and one of three was left over.
- By car (a second take I added): officers of the fight stand up to 1 m inside parked cruisers and Rivet's sedan, for seconds.

## Two ways for the stopping car
1. A longer look ahead in the sim itself (both twins). Cleanest, but `native/` is closed to this lane.
2. A point on the car's own line to brake for, given from outside, as the service's cars already give theirs. Taken: no twin
   changes, parity cannot move, and only a car that could no longer stop gets one.

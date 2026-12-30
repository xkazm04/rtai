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

## Taken back: the staggered roadblock
The first mend stood the block's cruisers 2.6 m apart along the road. No car stood in another, but thirty car chases showed the
price: Rivet's car ran into the notch and stuck there (3 faults of 6 s in all became 23 of 125 s), and chases ran longer (38.7 s
against 31.7 s). Now both stand on one flush line, 5 m from middle to middle, on the first piece of road wide enough, up to 24 m on.

## Did it hold
- "The list for seeds 1 to 4 is empty": nearly. With the mended doctor 2, 0, 1, 1 (off) and 1, 0, 0, 0 (on); a riot officer slides 1.1 m on seed 1, pushed by Rivet.
- "No two police cars share ground": on foot yes (4 to 0 over ten seeds). By car not quite (48 to 5 over thirty chases): the hunting
  cruisers are driven by other code and still touch a waiting one now and then.

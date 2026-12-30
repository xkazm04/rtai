# n45 swing-back: journal

**What was there (car-manners, read whole).** A car that has gone round a parked one stops 8 m before the one it meets, 10 to 11 m
past the sedan, its own lane free beside it; the other stops too. Both stand, up to 73 s.
**The worst of it:** nothing is in anybody's way, and still a whole street waits.
**What will be different:** the car rolls on into its own lane and the other one drives on. One can tell by the stand-offs over 5 s
on ten streets, and by a counter that tells a pass in two lanes from a scrape that only luck avoided (`PassClose`).
**Search:** `docs/decisions.md` has the 56 m (car-manners) and no-standoff's rule that the longest waiting must not simply go; both stay.

- 21:19 The first build of the library compiled godot-cpp from nothing on one worker and was cut off at ten minutes, 806 of about
  1090 files done. Finished in the background.
- 21:24 First form of the rule moved the city's hash on a street where nobody passed: a car that turns into a street is off its
  lane line too. The rule now asks for an obstacle in that lane at most 18 m behind the car.
- 21:29 A lab of two cars and a sedan (`swing_lab`, the GDScript twin, 11 distances x 2 speeds) repeats the fault. A car that is in sight
  when the other pulls out (57 m and more) is never a trouble; one that turns into the street behind its back, 16 to 48 m off, is:
  16 of 22 meetings stand for good.
- 21:31 **What the trial's near misses are** (it rolls on at 4 m/s without a look): not fine. The other car sets off as soon as the first is
  1.8 m across, while its tail still stands out: 6 scrapes on ten streets, 0.08 to 0.17 m of air at 8 to 10 m/s, one with 0.76 m on a
  meeting course. Three on film: `trial_near_misses.mp4`, ticks 1001 (0.11 m), 1823 (0.08 m), 1904 (0.54 m: a close pass, fine).
- 21:31 Way 1, only the look at its next metre: safe, but the car stops with its nose already straight and stays wedged.
  Way 2, kept: it also turns in sooner and steeper, and the other one leaves it room. 36 m and more: all get home.
- 21:36 Nearer than that they met beside the sedan, where neither has a way out. So one that has hardly begun goes back in and lets the
  other by, and one that comes stops 24 m off. The lab: 16 stand-offs to 0, no touch, no scrape.
- 21:54 Ten streets, seeds 1 to 3: 8 stand-offs to 0, 94 cars past and 95.
- 22:08 The trial's mode is out of both twins again; the library is built anew and everything below is run on that form.
- 22:13 Switch off against the library from before this work: 6 of 6 runs give the same hash. Final form against the measured one: 12 of 12.
- 22:18 Unit 46, scenarios 19, parity and the full lint are green.

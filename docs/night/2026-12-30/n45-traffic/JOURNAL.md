# n45 traffic: journal

**What the row is (01:55).** Not kerb cars: moving traffic, stuck in the west-bound lane (y 1034) with Rivet's own
parked sedan among it. Counted by `traffic_overlap_probe` (positions only, 5 seeds x 60 s x 3 places, switch off):
1148 / 2265 / 1364 overlapping pairs over 0.3 m within 80 m, 133 / 171 / 134 cars askew, mean speed 0.4 to 2.7 m/s:
the whole street is a jam, not two bad pairs.

**Why.** (a) `CitySpawner` drops cars on top of each other and on the sedan at tick 0 and again on the ring. (b) Cars
past 80 m (tier B) do not see each other and arrive overlapped. (c) The follow rule looks round a point 7 m ahead and
misses a car closer than about 3 m; it stops at 5.5 m centre to centre while a van is drawn 5.8 m long. (d) Junctions:
a car behind can hold the reservation the car ahead of it waits for, and a car enters though its exit is full.

**What will be different.** Cars get a free spot to appear on, one rule for every tier, room at the exit before they
enter, and a gap. Told by: the same probe, near zero overlaps and a higher mean speed.

**First version (02:36, 77f63bb54).** Overlapping pairs 1148 / 2265 / 1364 -> 0 / 13 / 3. Dock 9 stayed slow.

**Dock 9 (02:43 to 02:55, c74685948).** A trace of the standing cars showed two full lanes in streets that end at the
city's edge: nobody can turn back into a full lane. Fewer cars turning in and a stricter exit alone did not help (19
pairs). Cars appearing there 24 m apart did, with a turn back only when the other lane is clear 16 m behind, not onto a
parked car, and the next car keeping off the turning tail: 1 pair, none askew. 36 m left the street too empty (10 cars).

**Seen on the film, not in the counters (03:45).** At Dock 9 the car behind Rivet's sedan waited for the oncoming lane,
and the queue in that lane waited to turn back into its own: both stood until the 20 s removal took them. No car appears
any more in a street that ends while a car is parked in one of its lanes. Vanished there 19 -> 5, cars within 80 m
about 16 -> 9.

**Stopped here.** The brief's line is reached.

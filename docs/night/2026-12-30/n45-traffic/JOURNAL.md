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

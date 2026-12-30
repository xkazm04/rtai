# n45 king-cars: journal

**Seen** (`all-on/king_s1_on.mp4`, seconds 10 to 14): King's car rams along the boulevard, its nose goes into the sedan at the
north kerb, he brakes, turns on the spot and fires from inside it for three seconds. The sedan is painted over his car and does not move.
**The worst of it:** the heaviest thing in the fight has no weight.
**What will be different:** the sedan is knocked away, slides, turns and is dented; where it cannot go, he stops at it.
**How one can tell:** ticks in which the two boxes overlap, over ten fights, off and on, go to about none; no longer fight, no fewer blows.

**Found before starting:** the boulevard has two sedans (`arena_stations/bosses.json`, x 124, y -25 and -5), in the car service. They
are not in the arena's walls, so they are air to everybody, Rivet too. The service already moves a car that is hit
(`VehicleDamage.collide`, `VehicleBody.kick`, the handbrake slide), so shoving needs no new machinery but the contact itself.
But the service knows no walls here (`ArenaCars.solid` is false without a seat): a shoved car would slide through the planters.

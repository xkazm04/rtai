# n45 riot-mill: journal

**Seen first (21:15 to 21:20), as launched normally.** Twenty street fights (seeds 300 to 309, two bots, wave 5 on): 37 times a foe
who can walk stayed out of reach for 3 s and came no nearer, in 6 of the 20 fights; 34 of the 37 were riot cops, nearly all of them
in three fights. Slam course, seed 17: 14 cases, 5176 ticks, a pack of eleven to fourteen riot cops 11 to 20 m off.
**The worst thing:** they do not only stay off, they walk 3 to 5 m *back* while they form up again.
**What will be different:** the rank comes on, whoever has no place in it goes round Rivet, and that count drops in the same fights.
One can tell by `project/dev/riot_mill/mill_gauge.tscn`.

**Cause.** `FoeSigWall` stands the whole rank as far off as its farthest man, less one step (1 m). With n men abreast the outer
place lies w = 0.55 (n - 1) m to the side; for w = 4.4 m (nine men) that place is as far from Rivet as the man already is once he is
about 10 m off, so the farthest man never gets nearer and nobody else may. With twelve men it is about 19 m. And every man of the next wave, who
joins at the end of the street, is the farthest: the rank goes back to him.

# n32 ghost 06: Kerf relocks in gauntlet play, headless scan (no film)

Builder 06, 2026-11-27, tree HEAD 2f145191f. Scene (uncommitted, ratchet: copies in 06-scene/*.txt) `res://dev/ghost_n32/kerf_take.tscn` (new: the n31 take plus the
strike's death log, so a row names who killed the old target and on which tick). Command per seed:
`--headless ... -- --seed=<n> --bot=average --pick=greedy --controls=wheel --waves=3 --pick-view --form=kerf --fit=relaxed --deploys=<abs json>`,
about 10 s a seed. Seeds 1-40, 208 Kerf drops, 18 broke a lock (`whiff_reason` != ""), 7 of those relocked (the cut found a second foe).
Rows of the six seeds with a relock: `evidence/n32/ghost/06-deploys/dep-<seed>.json`.

Death tick vs cut tick: `KerfLockJump` moves the brackets when the locked target dies, i.e. at "death tick", 4 to 13 ticks
(0.07 to 0.22 s) before the strike cuts at "cut tick". That is the window in which the jump is visible. "wall" breaks
have no death (the target is alive behind a wall), so no death tick or killer.

## Relocks (broke and relocked true)
| seed | wave | cut tick | death tick | reason | killed by | dist_m |
|---|---|---|---|---|---|---|
| 1 | 1 | 957 | 953 | dead | claw | 4.0 |
| 8 | 2 | 1706 | ? | wall | ? | 7.3 |
| 20 | 2 | 1609 | 1605 | dead | pistol | 4.4 |
| 28 | 3 | 2912 | ? | wall | ? | 7.6 |
| 29 | 1 | 973 | 964 | dead | claw | 1.3 |
| 29 | 2 | 1604 | 1591 | dead | claw | 1.0 |
| 32 | 1 | 1049 | 1037 | dead | claw | 0.8 |

Death to cut gaps: 4, 4, 9, 13, 12 ticks. Killers of the old target: claw 4 times (Rivet's own claw hit first), pistol once.
Dist_m = Rivet to the old target at the cut.

## Per seed (drops / broke / relocked)
| seed | drops | broke | relocked |
|---|---|---|---|
| 1 | 6 | 1 | 1 |
| 2 | 6 | 1 | 0 |
| 3 | 5 | 0 | 0 |
| 4 | 5 | 0 | 0 |
| 5 | 5 | 0 | 0 |
| 6 | 5 | 1 | 0 |
| 7 | 5 | 0 | 0 |
| 8 | 6 | 1 | 1 |
| 9 | 7 | 0 | 0 |
| 10 | 5 | 0 | 0 |
| 11 | 4 | 0 | 0 |
| 12 | 5 | 0 | 0 |
| 13 | 5 | 0 | 0 |
| 14 | 4 | 0 | 0 |
| 15 | 4 | 0 | 0 |
| 16 | 5 | 0 | 0 |
| 17 | 6 | 1 | 0 |
| 18 | 5 | 0 | 0 |
| 19 | 5 | 0 | 0 |
| 20 | 5 | 1 | 1 |
| 21 | 5 | 0 | 0 |
| 22 | 5 | 0 | 0 |
| 23 | 5 | 0 | 0 |
| 24 | 4 | 0 | 0 |
| 25 | 6 | 0 | 0 |
| 26 | 5 | 1 | 0 |
| 27 | 8 | 0 | 0 |
| 28 | 5 | 2 | 1 |
| 29 | 5 | 2 | 2 |
| 30 | 5 | 0 | 0 |
| 31 | 5 | 0 | 0 |
| 32 | 5 | 1 | 1 |
| 33 | 5 | 0 | 0 |
| 34 | 6 | 0 | 0 |
| 35 | 5 | 0 | 0 |
| 36 | 5 | 2 | 0 |
| 37 | 6 | 2 | 0 |
| 38 | 4 | 1 | 0 |
| 39 | 5 | 1 | 0 |
| 40 | 6 | 0 | 0 |

## Not done
- No film, no contact sheets, so "is the jump visible in the frames" is NOT answered here. 7 relocks in 40 seeds
  (about one per 6 seeds) means the 10-relock reel needs about 60 seeds of play and 3 s windows; this call had 50 minutes.
- Seeds with the most relocks: 29 (2 in waves 1 and 2, death to cut 9 and 13 ticks, both claw kills at 1 m); seeds 1, 8, 20, 28, 32 hold one.
  A filming call should start from seed 29 (`--from=900`, windows cut-90..cut+45 at ticks 973 and 1604) and add 1, 20, 32.
- main | HEAD and the 64 px/m clip: skipped (later call).

## Seeds 41-60 (builder 06b, same scene and flags, HEAD 9ce7d4cde)
Headless scan, about 10 s a seed. Rows of the seeds with a relock: `evidence/n32/ghost/06-deploys/dep-<seed>.json`.
Seven more relocks in 20 seeds (so 14 in 60 seeds, one per ~4.3 seeds).

| seed | wave | cut tick | death tick | reason | killed by | dist_m |
|---|---|---|---|---|---|---|
| 42 | 2 | 1609 | 1596 | dead | claw | 1.0 |
| 44 | 3 | 2801 | 2792 | dead | claw | 1.3 |
| 46 | 2 | 1821 | 1811 | dead | claw | 2.7 |
| 49 | 2 | 1080 | 1068 | dead | pistol | 8.8 |
| 51 | 1 | 940 | 935 | dead | claw | 1.5 |
| 53 | 3 | 2561 | ? | wall | ? | 7.5 |
| 58 | 3 | 2895 | 2884 | dead | claw | 0.6 |

| seed | drops | broke | relocked |
|---|---|---|---|
| 41 | 5 | 0 | 0 |
| 42 | 6 | 2 | 1 |
| 43 | 5 | 0 | 0 |
| 44 | 5 | 1 | 1 |
| 45 | 5 | 0 | 0 |
| 46 | 5 | 1 | 1 |
| 47 | 5 | 0 | 0 |
| 48 | 5 | 0 | 0 |
| 49 | 5 | 1 | 1 |
| 50 | 6 | 0 | 0 |
| 51 | 4 | 1 | 1 |
| 52 | 6 | 1 | 0 |
| 53 | 7 | 1 | 1 |
| 54 | 5 | 0 | 0 |
| 55 | 6 | 0 | 0 |
| 56 | 6 | 0 | 0 |
| 57 | 6 | 0 | 0 |
| 58 | 5 | 1 | 1 |
| 59 | 5 | 0 | 0 |
| 60 | 5 | 0 | 0 |


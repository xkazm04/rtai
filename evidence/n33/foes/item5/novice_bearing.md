# Item 5: novice at share 0.9 + rounds 1.2, and the bearing spread (b27b1: novice half only)

## (a) Novice, waves 1-4, at e4927ff3c (n32 final, shipped 0.9 + 1.2)

Command (APPDATA=gtai-n33/appdata/foes, 2026-11-28 00:55-01:03 local): `node tools/gauntlet/waiting.mjs --rev=e4927ff3c --profiles=novice --seeds=20 --seed0=1 --waves=7 --tag=b27b1 --out=build/n33/nov_wait_e49`, pooled with `node tools/gauntlet/waiting_cause_pool.mjs`. This is the same tool and metric as the n32 novice runs (`evidence/n32/foes/sticky-b5-nov/pool.md`, `base-main/baseline.md`), so the numbers compare. 20 seeds (1-20), 20 of 20 exit 0. `--foe-sig=none` was not passed: it is not a flag at that rev (the rev has no foe signature), so nothing to switch off. A second tool run (`kinds.mjs`, waves 1-4, 20 seeds) is in `novice_e49/kinds.md` for the per-kind view; its damage metric differs and is not used in the table.

| novice, waves 1-4 | main 71ef7a745 | n32 sticky 0.75 | e4927ff3c (0.9 + 1.2) |
| --- | --- | --- | --- |
| damage mean per seed | 70.0 | 78.4 | 89.1 |
| per-seed sd | 31 | 30 | 29.6 |
| 95 % interval of the mean | 55.5..84.5 | 64.4..92.5 | 75.2..102.9 |
| deaths (runs) | 18 of 20 | 20 of 20 | 19 of 20 |
| waves 6 / 7 reached | - | 2 / 1 | 2 / 1 |
| idle share | - | 42.3 % | 34.8 % |
| react in range p50 / p90 s | - | 0.67 / 2.28 | 0.67 / 1.92 |
| firing / s | - | 1.25 | 1.5 |

Verdict (a): **PASS**. 89.1 vs 78.4 is +13.7 %, under the +15 % line (limit 90.2), but only by 1.1 points; the three intervals overlap (the e4927ff3c mean sits inside the sticky one, and vs main it is +27 %, the intervals still overlap at 75.2..84.5). Inside noise, but the direction is up and near the line.

What a player feels: a novice takes about a fifth more hits across the first four waves than on main, because shooters wait less (idle 35 % vs 42 %) and fire 20 % more often; it reads as busier, not as a wall, and the novice still dies in the same waves (19 of 20 runs die).

## (b) Bearing spread at share 0.75 vs 0.9 (b27b2)

Method: no new GDScript. `node tools/gauntlet/kinds.mjs --rev=e4927ff3c --profiles=average --seeds=10 --seed0=1 --waves=6 --tracks-seeds=1-10 --game-flag=--foe-shooters=<0.9|0.75> --out=build/n33/bear_<share>` (average bot, seeds 1-10, waves 1-6, 20 of 20 exit 0, 2026-11-28 01:36-01:47). The tracks (`gtai.foes-tracks/1`) hold every foe's position and class every 6 ticks (0.1 s) plus Rivet's; a foe in class `fire` (shot this tick or inside a burst) is a firing moment. `bearing_spread.mjs` (same folder) takes each foe's bearing from Rivet. Spread = the arc left after removing the largest empty gap (circular spread); `max pair` = largest angle between any two shooters, the rule `test_arena_squad` uses (it takes each shooter's last firing bearing, pairwise max). Windows: the last firing bearing of each distinct shooter inside a window of N samples, windows with at least 2 distinct shooters; wave is not recorded in the tracks, so the table pools waves 1-6. Share 0.75 is the pre-n32 value, 0.9 the shipped one. The dev flag only changes the cap at that rev. Not measured: the 4-cop test line, wave-by-wave split.

| spread, degrees | share 0.75 | share 0.9 | 0.9 / 0.75 |
| --- | --- | --- | --- |
| window 1 s (10 samples): max pair, mean / p50 | 50.2 / 36.5 | 62.1 / 49.9 | 1.24 / 1.37 |
| window 1 s: circular arc, mean / p50 | 50.5 / 36.5 | 62.2 / 49.9 | 1.23 / 1.37 |
| window 0.5 s: arc mean / p50 | 45.1 / 31.7 | 51.1 / 36.2 | 1.13 / 1.14 |
| window 2 s: arc mean / p50 | 62.7 / 49.9 | 77.6 / 63.8 | 1.24 / 1.28 |
| same-sample shooters (>= 2 firing at once), arc mean | 42.3 | 47.0 | 1.11 |
| windows counted (1 s) / distinct shooters per window | 198 / 3.07 | 289 / 3.26 | |
| firing moments with >= 2 shooters at once | 358 | 657 | 1.84 |

Verdict (b): **PASS**. At 0.9 the spread is not smaller than at 0.75 on any cut; in the 1 s window it is 1.24x (mean) and 1.37x (p50), far above the 0.8x line. More shooters fire together at 0.9 (657 vs 358 moments), so the arc is not a single clump. Caveat: the typical arc is 37-64 degrees, not a ring; from the gauntlet bot's line, shooters come from one side of Rivet to wide, at both shares. The earlier 31 degrees in the 4-cop test line was a small standing group, not the gauntlet.

What a player feels: shots at 0.9 come from as wide an arc as before, about a quarter wider, with nearly twice as many simultaneous shooters, so the pressure is heavier but not more one-sided.

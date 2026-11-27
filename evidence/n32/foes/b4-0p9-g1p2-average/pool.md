# Foes baseline

| metric | average |
| --- | --- |
| damage w1-4 (mean per seed) | 66 |
| per-seed damage w1-4 sd | 26.5 |
| 95 % interval of the mean (t) | 53.6..78.4 |
| deaths (runs) | 11 (20) |
| waves 6 / 7 reached | 10 / 10 |
| idle share | 33.3 % |
| react in range p50 / p90 s | 0.7 / 2.55 |
| firing / s | 1.43 |
| never fired / ranged foes | 204 / 1101 |

Per wave (all ranged archetypes):

| profile | wave | reached | idle share | react p50 / p90 s | firing / s | dmg taken mean | deaths |
| --- | --- | --- | --- | --- | --- | --- | --- |
| average | 6 | 10/20 | 25.9 % | 0.88 / 3.73 | 1.19 | 37.4 | 0 |
| average | 7 | 10/20 | 27.2 % | 0.73 / 3.52 | 1.17 | 38.5 | 1 |

TRAVEL by cause, ranged foes with a clear line inside attack_m, waves 1-4, pooled over seeds (ticks, share of TRAVEL):

| cause | average |
| --- | --- |
| urgent_panic | 30028 (43.8 %) |
| urgent_near | 22905 (33.4 %) |
| far_unseen | 459 (0.7 %) |
| escort | 0 (0 %) |
| cover | 1757 (2.6 %) |
| cover_short | 1197 (1.7 %) |
| flank | 72 (0.1 %) |
| route | 4521 (6.6 %) |
| hold | 7602 (11.1 %) |
| **TRAVEL total** | 68541 (23.9 % of clear-line in-range ticks) |
| FIGHT | 218836 |
| **cover-walk share of TRAVEL** = (cover + cover_short) / TRAVEL | 4.3 % |
| long-walk share = cover / (cover + cover_short) | 59.5 % |


# Foes baseline

| metric | average |
| --- | --- |
| damage w1-4 (mean per seed) | 96.7 |
| per-seed damage w1-4 sd | 45.2 |
| 95 % interval of the mean (t) | 74.9..118.4 |
| deaths (runs) | 10 (19) |
| waves 6 / 7 reached | 10 / 10 |
| idle share | 28.6 % |
| react in range p50 / p90 s | 0.7 / 2.33 |
| firing / s | 1.64 |
| never fired / ranged foes | 180 / 1035 |

Per wave (all ranged archetypes):

| profile | wave | reached | idle share | react p50 / p90 s | firing / s | dmg taken mean | deaths |
| --- | --- | --- | --- | --- | --- | --- | --- |
| average | 6 | 10/19 | 30.9 % | 0.75 / 3.72 | 1.09 | 40.6 | 0 |
| average | 7 | 10/19 | 34.2 % | 0.78 / 3.97 | 0.99 | 28.9 | 1 |

TRAVEL by cause, ranged foes with a clear line inside attack_m, waves 1-4, pooled over seeds (ticks, share of TRAVEL):

| cause | average |
| --- | --- |
| urgent_panic | 24995 (39.6 %) |
| urgent_near | 24637 (39 %) |
| far_unseen | 496 (0.8 %) |
| escort | 0 (0 %) |
| cover | 31 (0 %) |
| cover_short | 49 (0.1 %) |
| flank | 0 (0 %) |
| route | 4833 (7.7 %) |
| hold | 8063 (12.8 %) |
| **TRAVEL total** | 63104 (19 % of clear-line in-range ticks) |
| FIGHT | 269378 |
| **cover-walk share of TRAVEL** = (cover + cover_short) / TRAVEL | 0.1 % |
| long-walk share = cover / (cover + cover_short) | 38.8 % |


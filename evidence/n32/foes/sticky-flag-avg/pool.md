# Foes baseline

| metric | average |
| --- | --- |
| damage w1-4 (mean per seed) | 64.4 |
| per-seed damage w1-4 sd | 34.2 |
| 95 % interval of the mean (t) | 48.4..80.3 |
| deaths (runs) | 16 (20) |
| waves 6 / 7 reached | 5 / 4 |
| idle share | 43.2 % |
| react in range p50 / p90 s | 0.68 / 2.25 |
| firing / s | 1.1 |
| never fired / ranged foes | 237 / 999 |

Per wave (all ranged archetypes):

| profile | wave | reached | idle share | react p50 / p90 s | firing / s | dmg taken mean | deaths |
| --- | --- | --- | --- | --- | --- | --- | --- |
| average | 6 | 5/20 | 42 % | 0.83 / 3.87 | 0.9 | 48 | 1 |
| average | 7 | 4/20 | 36.1 % | 0.7 / 4.1 | 1 | 13.8 | 0 |

TRAVEL by cause, ranged foes with a clear line inside attack_m, waves 1-4, pooled over seeds (ticks, share of TRAVEL):

| cause | average |
| --- | --- |
| urgent_panic | 28431 (28.5 %) |
| urgent_near | 22372 (22.4 %) |
| far_unseen | 390 (0.4 %) |
| escort | 0 (0 %) |
| cover | 29943 (30 %) |
| cover_short | 8843 (8.9 %) |
| flank | 589 (0.6 %) |
| route | 3581 (3.6 %) |
| hold | 5513 (5.5 %) |
| **TRAVEL total** | 99662 (39.1 % of clear-line in-range ticks) |
| FIGHT | 155473 |
| **cover-walk share of TRAVEL** = (cover + cover_short) / TRAVEL | 38.9 % |
| long-walk share = cover / (cover + cover_short) | 77.2 % |


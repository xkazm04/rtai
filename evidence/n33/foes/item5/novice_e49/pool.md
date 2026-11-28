# Foes baseline

| metric | novice |
| --- | --- |
| damage w1-4 (mean per seed) | 89.1 |
| per-seed damage w1-4 sd | 29.6 |
| 95 % interval of the mean (t) | 75.2..102.9 |
| deaths (runs) | 19 (20) |
| waves 6 / 7 reached | 2 / 1 |
| idle share | 34.8 % |
| react in range p50 / p90 s | 0.67 / 1.92 |
| firing / s | 1.5 |
| never fired / ranged foes | 154 / 923 |

Per wave (all ranged archetypes):

| profile | wave | reached | idle share | react p50 / p90 s | firing / s | dmg taken mean | deaths |
| --- | --- | --- | --- | --- | --- | --- | --- |
| novice | 6 | 2/20 | 21.2 % | 0.75 / 3.63 | 1.15 | 41.4 | 1 |
| novice | 7 | 1/20 | 14.8 % | 0.4 / 1.95 | 0.86 | 14.4 | 0 |

TRAVEL by cause, ranged foes with a clear line inside attack_m, waves 1-4, pooled over seeds (ticks, share of TRAVEL):

| cause | novice |
| --- | --- |
| urgent_panic | 29980 (44.1 %) |
| urgent_near | 24245 (35.6 %) |
| far_unseen | 393 (0.6 %) |
| escort | 0 (0 %) |
| cover | 1509 (2.2 %) |
| cover_short | 2079 (3.1 %) |
| flank | 171 (0.3 %) |
| route | 3770 (5.5 %) |
| hold | 5898 (8.7 %) |
| **TRAVEL total** | 68045 (25.5 % of clear-line in-range ticks) |
| FIGHT | 198402 |
| **cover-walk share of TRAVEL** = (cover + cover_short) / TRAVEL | 5.3 % |
| long-walk share = cover / (cover + cover_short) | 42.1 % |


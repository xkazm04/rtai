# Foes baseline

| metric | novice |
| --- | --- |
| damage w1-4 (mean per seed) | 78.4 |
| per-seed damage w1-4 sd | 30 |
| 95 % interval of the mean (t) | 64.4..92.5 |
| deaths (runs) | 20 (20) |
| waves 6 / 7 reached | 2 / 1 |
| idle share | 42.3 % |
| react in range p50 / p90 s | 0.67 / 2.28 |
| firing / s | 1.25 |
| never fired / ranged foes | 198 / 920 |

Per wave (all ranged archetypes):

| profile | wave | reached | idle share | react p50 / p90 s | firing / s | dmg taken mean | deaths |
| --- | --- | --- | --- | --- | --- | --- | --- |
| novice | 6 | 2/20 | 40.2 % | 0.8 / 3.23 | 1.32 | 43.5 | 1 |
| novice | 7 | 1/20 | 26 % | 2.08 / 8.67 | 1.08 | 61.8 | 1 |

TRAVEL by cause, ranged foes with a clear line inside attack_m, waves 1-4, pooled over seeds (ticks, share of TRAVEL):

| cause | novice |
| --- | --- |
| urgent_panic | 29351 (35.7 %) |
| urgent_near | 25144 (30.6 %) |
| far_unseen | 315 (0.4 %) |
| escort | 0 (0 %) |
| cover | 11294 (13.7 %) |
| cover_short | 3031 (3.7 %) |
| flank | 977 (1.2 %) |
| route | 3001 (3.7 %) |
| hold | 9057 (11 %) |
| **TRAVEL total** | 82170 (34.3 % of clear-line in-range ticks) |
| FIGHT | 157071 |
| **cover-walk share of TRAVEL** = (cover + cover_short) / TRAVEL | 17.4 % |
| long-walk share = cover / (cover + cover_short) | 78.8 % |


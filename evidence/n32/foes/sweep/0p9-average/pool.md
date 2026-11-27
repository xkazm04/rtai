# Foes baseline

| metric | average |
| --- | --- |
| damage w1-4 (mean per seed) | 84.6 |
| per-seed damage w1-4 sd | 38.3 |
| 95 % interval of the mean (t) | 66.7..102.5 |
| deaths (runs) | 15 (20) |
| waves 6 / 7 reached | 7 / 7 |
| idle share | 32.2 % |
| react in range p50 / p90 s | 0.7 / 2.7 |
| firing / s | 1.53 |
| never fired / ranged foes | 174 / 1037 |

Per wave (all ranged archetypes):

| profile | wave | reached | idle share | react p50 / p90 s | firing / s | dmg taken mean | deaths |
| --- | --- | --- | --- | --- | --- | --- | --- |
| average | 6 | 7/20 | 31.4 % | 0.92 / 4.58 | 1.37 | 45.4 | 0 |
| average | 7 | 7/20 | 23.8 % | 0.82 / 3.97 | 1.43 | 47.9 | 2 |

TRAVEL by cause, ranged foes with a clear line inside attack_m, waves 1-4, pooled over seeds (ticks, share of TRAVEL):

| cause | average |
| --- | --- |
| urgent_panic | 29941 (43.7 %) |
| urgent_near | 22875 (33.4 %) |
| far_unseen | 481 (0.7 %) |
| escort | 0 (0 %) |
| cover | 1724 (2.5 %) |
| cover_short | 1232 (1.8 %) |
| flank | 78 (0.1 %) |
| route | 4308 (6.3 %) |
| hold | 7809 (11.4 %) |
| **TRAVEL total** | 68448 (23.4 % of clear-line in-range ticks) |
| FIGHT | 223726 |
| **cover-walk share of TRAVEL** = (cover + cover_short) / TRAVEL | 4.3 % |
| long-walk share = cover / (cover + cover_short) | 58.3 % |


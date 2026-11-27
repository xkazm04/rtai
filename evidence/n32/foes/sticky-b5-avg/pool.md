# Foes baseline

| metric | average |
| --- | --- |
| damage w1-4 (mean per seed) | 65.5 |
| per-seed damage w1-4 sd | 24.3 |
| 95 % interval of the mean (t) | 54.1..76.8 |
| deaths (runs) | 13 (20) |
| waves 6 / 7 reached | 9 / 7 |
| idle share | 39.6 % |
| react in range p50 / p90 s | 0.68 / 2.47 |
| firing / s | 1.21 |
| never fired / ranged foes | 229 / 1062 |

Per wave (all ranged archetypes):

| profile | wave | reached | idle share | react p50 / p90 s | firing / s | dmg taken mean | deaths |
| --- | --- | --- | --- | --- | --- | --- | --- |
| average | 6 | 9/20 | 30.7 % | 0.68 / 4.08 | 1.05 | 48.5 | 2 |
| average | 7 | 7/20 | 32.3 % | 0.65 / 3.73 | 0.88 | 28.6 | 0 |

TRAVEL by cause, ranged foes with a clear line inside attack_m, waves 1-4, pooled over seeds (ticks, share of TRAVEL):

| cause | average |
| --- | --- |
| urgent_panic | 30432 (35.5 %) |
| urgent_near | 23617 (27.6 %) |
| far_unseen | 409 (0.5 %) |
| escort | 0 (0 %) |
| cover | 12823 (15 %) |
| cover_short | 3020 (3.5 %) |
| flank | 792 (0.9 %) |
| route | 3612 (4.2 %) |
| hold | 10964 (12.8 %) |
| **TRAVEL total** | 85669 (32.2 % of clear-line in-range ticks) |
| FIGHT | 180174 |
| **cover-walk share of TRAVEL** = (cover + cover_short) / TRAVEL | 18.5 % |
| long-walk share = cover / (cover + cover_short) | 80.9 % |


# Foes waiting (n31)

Measured at live tree, gauntlet --controls=wheel --pick=greedy --waves=4.

react = seconds from a first clear line to Rivet (inside the weapon range, or at any distance) to the first round; idle share = enemy-seconds with a clear line inside the weapon range and not engaged / those enemy-seconds, where engaged = a round within the last burst + cooldown + 0.1 s of the weapon it fires, a wind-up, a burst or the FoeGait settle window; strict = the old rule (no round, wind-up or burst this tick), over every clear-line second and inside the range; pressing share = wave seconds with >= 3 ranged alive where engaged + advancing (TRAVEL or legacy, > 0.5 m/s toward Rivet, or walking to a spot inside attack_m with a clear line) >= max(3, ceil(ranged alive / 3)); token share = enemy-seconds holding a squad shooting token / enemy-seconds alive. Wave 5 (the stomp) is measured in waiting.json but left out of this table and the totals.

## average (20 seeds: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20)

| wave | archetype | n | react in range p50 / p90 s | react any dist p50 / p90 s | never fired (clear line, in range) | idle share (strict: any, in range) | token share | shot dist p10 / p50 / p90 m | firing / s mean (max) | ranged alive | pressing share | dmg taken mean | deaths |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | patrol_cop | 260 | 0.28 / 0.73 | 1.43 / 4.15 | 27 (24, 24) | 15 % (84 %, 81 %) | 87 % | 5.5 / 8.8 / 12.3 | | | | | |
| **1** | **all ranged** | 260 | 0.28 / 0.73 | 1.43 / 4.15 | 27 (24, 24) | 15 % (84 %, 81 %) | 87 % | 5.5 / 8.8 / 12.3 | 2.45 (10) | 7.7 | 92 % | 15.6 | 0 |
| 2 | patrol_cop | 280 | 0.28 / 0.48 | 1.25 / 3.68 | 31 (30, 25) | 18 % (85 %, 82 %) | 87 % | 5.4 / 8.7 / 12.6 | | | | | |
| **2** | **all ranged** | 280 | 0.28 / 0.48 | 1.25 / 3.68 | 31 (30, 25) | 18 % (85 %, 82 %) | 87 % | 5.4 / 8.7 / 12.6 | 2.4 (11) | 7.7 | 91 % | 16.6 | 0 |
| 3 | contractor | 42 | 0.27 / 0.37 | 1.42 / 3.98 | 3 (2, 2) | 11 % (88 %, 86 %) | 97 % | 4.9 / 7.8 / 13.3 | | | | | |
| 3 | patrol_cop | 46 | 0.28 / 0.83 | 1.55 / 3.47 | 5 (4, 4) | 16 % (84 %, 82 %) | 90 % | 5.5 / 8.3 / 12.3 | | | | | |
| 3 | rocket_trooper | 38 | 0.83 / 3.9 | 1.68 / 5 | 10 (10, 10) | 35 % (65 %, 64 %) | 60 % | 8.2 / 11.5 / 17.6 | | | | | |
| 3 | swat | 49 | 0.15 / 3.35 | 0.82 / 4.57 | 11 (8, 8) | 25 % (88 %, 87 %) | 97 % | 5.1 / 9.8 / 18.9 | | | | | |
| **3** | **all ranged** | 175 | 0.28 / 2.28 | 1.4 / 3.98 | 29 (24, 24) | 23 % (80 %, 79 %) | 86 % | 5.2 / 9 / 15 | 1.68 (8) | 5.1 | 90 % | 18.7 | 1 |
| 4 (reached 19/20) | contractor | 43 | 0.28 / 1.62 | 1.47 / 3.73 | 4 (1, 1) | 13 % (88 %, 86 %) | 98 % | 4.9 / 8.1 / 13.2 | | | | | |
| 4 (reached 19/20) | patrol_cop | 46 | 0.28 / 0.48 | 1.35 / 3.53 | 7 (4, 3) | 19 % (85 %, 83 %) | 90 % | 5.2 / 8.9 / 12 | | | | | |
| 4 (reached 19/20) | rocket_trooper | 44 | 1.13 / 4.87 | 1.73 / 4.87 | 13 (12, 12) | 33 % (63 %, 62 %) | 49 % | 8.4 / 11.9 / 17 | | | | | |
| 4 (reached 19/20) | swat | 53 | 0.27 / 1.17 | 0.65 / 2.95 | 10 (9, 9) | 24 % (88 %, 88 %) | 97 % | 5.1 / 11.1 / 17.7 | | | | | |
| **4** (reached 19/20) | **all ranged** | 186 | 0.28 / 1.8 | 1.25 / 3.73 | 34 (26, 25) | 22 % (82 %, 80 %) | 83 % | 5.2 / 9.4 / 14.9 | 1.78 (8) | 6.1 | 89 % | 30.6 | 2 |
| 6 | not reached (0/20 seeds) | | | | | | | | | | | | |
| 7 | not reached (0/20 seeds) | | | | | | | | | | | | |
| **1-4, 6-7** | **all ranged** | 901 | 0.28 / 1.25 | 1.32 / 3.73 | 121 (104, 98) | 19 % (83 %, 81 %) | 86 % | 5.3 / 8.9 / 13.2 | 2.09 (11) | 6.6 | 91 % | 20.3 | 3 |

Melee (reported apart):

| wave | archetype | n | never swung | swings | clear-line s |
| --- | --- | --- | --- | --- | --- |
| 3 | riot_cop | 57 | 11 | 83 | 402.6 |
| 4 | riot_cop | 49 | 11 | 113 | 381.9 |

Waves reached: 1: 20/20, 2: 20/20, 3: 20/20, 4: 19/20, 5: 0/20, 6: 0/20, 7: 0/20. Rivet shots probe = run result on 79/79 wave rows.


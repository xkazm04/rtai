# Foes waiting (n31)

Measured at e4927ff3cdab12744925e073416e83847d61bc0f, gauntlet --controls=wheel --pick=greedy --waves=7.

react = seconds from a first clear line to Rivet (inside the weapon range, or at any distance) to the first round; idle share = enemy-seconds with a clear line inside the weapon range and not engaged / those enemy-seconds, where engaged = a round within the last burst + cooldown + 0.1 s of the weapon it fires, a wind-up, a burst or the FoeGait settle window; strict = the old rule (no round, wind-up or burst this tick), over every clear-line second and inside the range; pressing share = wave seconds with >= 3 ranged alive where engaged + advancing (TRAVEL or legacy, > 0.5 m/s toward Rivet, or walking to a spot inside attack_m with a clear line) >= max(3, ceil(ranged alive / 3)); token share = enemy-seconds holding a squad shooting token / enemy-seconds alive. Wave 5 (the stomp) is measured in waiting.json but left out of this table and the totals.

## novice (20 seeds: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20)

| wave | archetype | n | react in range p50 / p90 s | react any dist p50 / p90 s | never fired (clear line, in range) | idle share (strict: any, in range) | token share | shot dist p10 / p50 / p90 m | firing / s mean (max) | ranged alive | pressing share | dmg taken mean | deaths |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | patrol_cop | 260 | 0.63 / 1.63 | 1.72 / 4.38 | 44 (43, 43) | 32 % (89 %, 87 %) | 80 % | 5.2 / 8.3 / 11.6 | | | | | |
| **1** | **all ranged** | 260 | 0.63 / 1.63 | 1.72 / 4.38 | 44 (43, 43) | 32 % (89 %, 87 %) | 80 % | 5.2 / 8.3 / 11.6 | 1.65 (9) | 7 | 77 % | 12.4 | 0 |
| 2 | patrol_cop | 280 | 0.58 / 1.12 | 1.58 / 3.03 | 52 (48, 46) | 37 % (90 %, 88 %) | 78 % | 5.5 / 8.8 / 11.8 | | | | | |
| **2** | **all ranged** | 280 | 0.58 / 1.12 | 1.58 / 3.03 | 52 (48, 46) | 37 % (90 %, 88 %) | 78 % | 5.5 / 8.8 / 11.8 | 1.62 (10) | 7.3 | 76 % | 9.5 | 0 |
| 3 | contractor | 42 | 0.5 / 1.67 | 1.47 / 5.77 | 4 (3, 3) | 33 % (91 %, 90 %) | 94 % | 5.7 / 9 / 12.3 | | | | | |
| 3 | patrol_cop | 46 | 0.57 / 1.93 | 1.6 / 3.85 | 6 (5, 5) | 41 % (90 %, 88 %) | 85 % | 5.4 / 8.6 / 11.2 | | | | | |
| 3 | rocket_trooper | 38 | 0.83 / 2.25 | 1.42 / 2.9 | 10 (10, 10) | 55 % (74 %, 73 %) | 72 % | 8.4 / 13 / 15.3 | | | | | |
| 3 | swat | 49 | 0.73 / 2.28 | 1.28 / 2.83 | 6 (5, 5) | 26 % (89 %, 89 %) | 98 % | 5.4 / 8.9 / 14.6 | | | | | |
| **3** | **all ranged** | 175 | 0.73 / 2.15 | 1.47 / 3.98 | 26 (23, 23) | 39 % (86 %, 85 %) | 88 % | 5.6 / 9 / 13.5 | 1.29 (9) | 5.4 | 75 % | 33 | 1 |
| 4 (reached 19/20) | contractor | 42 | 0.57 / 2.3 | 1.48 / 2.7 | 7 (6, 6) | 32 % (91 %, 89 %) | 92 % | 5.1 / 8.1 / 12.1 | | | | | |
| 4 (reached 19/20) | patrol_cop | 48 | 0.63 / 1.8 | 1.5 / 3.02 | 3 (3, 3) | 32 % (88 %, 86 %) | 87 % | 5.3 / 7.9 / 11 | | | | | |
| 4 (reached 19/20) | rocket_trooper | 46 | 0.83 / 2.25 | 1.27 / 2.47 | 9 (9, 9) | 37 % (67 %, 66 %) | 54 % | 7.8 / 10.6 / 15.1 | | | | | |
| 4 (reached 19/20) | swat | 49 | 0.72 / 2.05 | 1.33 / 3.33 | 8 (7, 6) | 25 % (89 %, 88 %) | 96 % | 5.6 / 9.1 / 15.3 | | | | | |
| **4** (reached 19/20) | **all ranged** | 185 | 0.77 / 2.17 | 1.48 / 3.02 | 27 (25, 24) | 32 % (84 %, 82 %) | 83 % | 5.4 / 8.5 / 13.3 | 1.54 (9) | 6.2 | 87 % | 35.9 | 1 |
| 6 (reached 2/20) | contractor | 2 | 0.47 / 2.33 | 1.9 / 2.33 | 0 (0, 0) | 26 % (88 %, 85 %) | 100 % | 4.6 / 8.1 / 11 | | | | | |
| 6 (reached 2/20) | patrol_cop | 5 | 0.73 / 1.75 | 2.73 / 5.27 | 0 (0, 0) | 22 % (87 %, 80 %) | 100 % | 6.7 / 9.9 / 13.5 | | | | | |
| 6 (reached 2/20) | robot_gunner | 3 | 1.43 / 1.43 | 1.43 / 1.43 | 2 (2, 2) | 62 % (100 %, 100 %) | 35 % | 12.6 / 12.6 / 12.6 | | | | | |
| 6 (reached 2/20) | rocket_trooper | 2 | 2.47 / 2.47 | 2.47 / 2.47 | 1 (1, 1) | 24 % (40 %, 40 %) | 48 % | 13 / 13 / 13 | | | | | |
| 6 (reached 2/20) | sentry_turret | 2 | 3.63 / 3.68 | 4.9 / 4.98 | 0 (0, 0) | 0 % (23 %, 13 %) | 83 % | 1 / 1.9 / 7.7 | | | | | |
| 6 (reached 2/20) | swat | 1 | 0.75 / 0.75 | 0.97 / 0.97 | 0 (0, 0) | 12 % (85 %, 85 %) | 100 % | 8.5 / 8.5 / 13.6 | | | | | |
| **6** (reached 2/20) | **all ranged** | 15 | 0.75 / 3.63 | 2.33 / 4.98 | 3 (3, 3) | 21 % (65 %, 58 %) | 70 % | 1.1 / 6.4 / 11 | 1.15 (5) | 4.4 | 89 % | 41.4 | 1 |
| 7 (reached 1/20) | contractor | 1 | 0.38 / 0.38 | 0.38 / 0.38 | 0 (0, 0) | 38 % (72 %, 72 %) | 98 % | 6 / 6.2 / 6.3 | | | | | |
| 7 (reached 1/20) | patrol_cop | 1 | 0.4 / 0.4 | 1.82 / 1.82 | 0 (0, 0) | 2 % (79 %, 76 %) | 100 % | 8.3 / 9.2 / 11.9 | | | | | |
| 7 (reached 1/20) | rocket_trooper | 4 | 0.82 / 1.95 | 2.37 / 2.48 | 1 (1, 1) | 18 % (59 %, 45 %) | 34 % | 11.9 / 12.8 / 16.7 | | | | | |
| 7 (reached 1/20) | swat | 2 | 0.35 / 0.35 | 0.35 / 0.35 | 1 (1, 1) | 48 % (92 %, 85 %) | 99 % | 5.9 / 6.2 / 6.4 | | | | | |
| **7** (reached 1/20) | **all ranged** | 8 | 0.4 / 1.95 | 1.82 / 2.48 | 2 (2, 2) | 15 % (71 %, 62 %) | 53 % | 6 / 9.2 / 16.1 | 0.86 (3) | 3.6 | 49 % | 14.4 | 0 |
| **1-4, 6-7** | **all ranged** | 923 | 0.67 / 1.92 | 1.6 / 3.65 | 154 (144, 141) | 35 % (87 %, 85 %) | 82 % | 5.3 / 8.6 / 12.3 | 1.5 (10) | 6.4 | 78 % | 22.9 | 3 |

Melee (reported apart):

| wave | archetype | n | never swung | swings | clear-line s |
| --- | --- | --- | --- | --- | --- |
| 3 | riot_cop | 57 | 15 | 131 | 355.8 |
| 4 | riot_cop | 51 | 10 | 83 | 246.6 |
| 6 | riot_cop | 5 | 3 | 2 | 13.6 |
| 6 | robot_thug | 4 | 0 | 6 | 18.8 |
| 7 | riot_cop | 2 | 0 | 4 | 13.4 |
| 7 | robot_thug | 3 | 0 | 5 | 15.7 |

Waves reached: 1: 20/20, 2: 20/20, 3: 20/20, 4: 19/20, 5: 18/20, 6: 2/20, 7: 1/20. Rivet shots probe = run result on 100/100 wave rows.


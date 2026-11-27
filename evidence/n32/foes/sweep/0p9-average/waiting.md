# Foes waiting (n31)

Measured at 116341152c838b9a6107f044a371a4121472d628, gauntlet --controls=wheel --pick=greedy --waves=7.

react = seconds from a first clear line to Rivet (inside the weapon range, or at any distance) to the first round; idle share = enemy-seconds with a clear line inside the weapon range and not engaged / those enemy-seconds, where engaged = a round within the last burst + cooldown + 0.1 s of the weapon it fires, a wind-up, a burst or the FoeGait settle window; strict = the old rule (no round, wind-up or burst this tick), over every clear-line second and inside the range; pressing share = wave seconds with >= 3 ranged alive where engaged + advancing (TRAVEL or legacy, > 0.5 m/s toward Rivet, or walking to a spot inside attack_m with a clear line) >= max(3, ceil(ranged alive / 3)); token share = enemy-seconds holding a squad shooting token / enemy-seconds alive. Wave 5 (the stomp) is measured in waiting.json but left out of this table and the totals.

## average (20 seeds: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20)

| wave | archetype | n | react in range p50 / p90 s | react any dist p50 / p90 s | never fired (clear line, in range) | idle share (strict: any, in range) | token share | shot dist p10 / p50 / p90 m | firing / s mean (max) | ranged alive | pressing share | dmg taken mean | deaths |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | patrol_cop | 260 | 0.63 / 1.73 | 1.77 / 4.23 | 39 (38, 37) | 33 % (89 %, 87 %) | 80 % | 5.3 / 8.6 / 11.6 | | | | | |
| **1** | **all ranged** | 260 | 0.63 / 1.73 | 1.77 / 4.23 | 39 (38, 37) | 33 % (89 %, 87 %) | 80 % | 5.3 / 8.6 / 11.6 | 1.7 (9) | 7 | 79 % | 14.5 | 0 |
| 2 | patrol_cop | 280 | 0.62 / 1.67 | 1.67 / 3.73 | 45 (40, 38) | 31 % (88 %, 86 %) | 82 % | 5.9 / 8.8 / 11.7 | | | | | |
| **2** | **all ranged** | 280 | 0.62 / 1.67 | 1.67 / 3.73 | 45 (40, 38) | 31 % (88 %, 86 %) | 82 % | 5.9 / 8.8 / 11.7 | 1.78 (10) | 7.2 | 81 % | 14.6 | 0 |
| 3 | contractor | 42 | 0.62 / 3.6 | 1.75 / 6.43 | 5 (4, 4) | 25 % (89 %, 88 %) | 93 % | 5.5 / 9 / 12.2 | | | | | |
| 3 | patrol_cop | 46 | 0.63 / 2.55 | 1.7 / 4.23 | 6 (4, 4) | 37 % (89 %, 87 %) | 84 % | 5.6 / 8.6 / 11.9 | | | | | |
| 3 | rocket_trooper | 38 | 0.83 / 5.13 | 1.67 / 5.13 | 9 (9, 9) | 40 % (66 %, 65 %) | 63 % | 7.8 / 10.6 / 16.4 | | | | | |
| 3 | swat | 49 | 0.7 / 2.73 | 1.28 / 2.87 | 12 (10, 10) | 29 % (90 %, 89 %) | 99 % | 5.6 / 10 / 15.9 | | | | | |
| **3** | **all ranged** | 175 | 0.78 / 2.73 | 1.52 / 4.9 | 32 (27, 27) | 33 % (83 %, 82 %) | 85 % | 5.7 / 9.2 / 13.3 | 1.33 (9) | 5.4 | 79 % | 29.8 | 1 |
| 4 (reached 19/20) | contractor | 42 | 0.77 / 1.78 | 1.68 / 3.37 | 4 (4, 4) | 36 % (91 %, 90 %) | 93 % | 5.3 / 8.9 / 12.8 | | | | | |
| 4 (reached 19/20) | patrol_cop | 48 | 0.65 / 3.77 | 1.6 / 3.82 | 9 (7, 7) | 35 % (89 %, 87 %) | 87 % | 5.5 / 8.7 / 11.7 | | | | | |
| 4 (reached 19/20) | rocket_trooper | 46 | 1.62 / 4.72 | 1.93 / 4.72 | 8 (7, 7) | 38 % (64 %, 63 %) | 54 % | 8.2 / 11.3 / 16.8 | | | | | |
| 4 (reached 19/20) | swat | 49 | 0.75 / 3.08 | 1.42 / 4.02 | 7 (7, 7) | 30 % (90 %, 89 %) | 98 % | 5.5 / 10.7 / 16.1 | | | | | |
| **4** (reached 19/20) | **all ranged** | 185 | 0.8 / 3.55 | 1.7 / 4.07 | 28 (25, 25) | 35 % (83 %, 81 %) | 81 % | 5.6 / 9.4 / 14.7 | 1.42 (8) | 6.4 | 83 % | 27.2 | 0 |
| 6 (reached 7/20) | contractor | 14 | 0.77 / 2.47 | 1.6 / 3.3 | 4 (4, 4) | 46 % (92 %, 91 %) | 90 % | 5.2 / 8.6 / 11.7 | | | | | |
| 6 (reached 7/20) | patrol_cop | 20 | 0.73 / 4.58 | 2.58 / 6.52 | 2 (1, 1) | 35 % (88 %, 86 %) | 85 % | 6.2 / 8.9 / 12.1 | | | | | |
| 6 (reached 7/20) | robot_gunner | 12 | 1.23 / 3.97 | 1.5 / 4.27 | 2 (2, 2) | 27 % (99 %, 99 %) | 73 % | 4.9 / 10.7 / 11.3 | | | | | |
| 6 (reached 7/20) | rocket_trooper | 12 | 1.63 / 10.22 | 1.77 / 10.22 | 5 (5, 5) | 41 % (71 %, 70 %) | 45 % | 7.5 / 11.2 / 16.8 | | | | | |
| 6 (reached 7/20) | sentry_turret | 6 | 3.58 / 4.2 | 4.55 / 6.1 | 0 (0, 0) | 0 % (21 %, 13 %) | 73 % | 1.1 / 4 / 11.9 | | | | | |
| 6 (reached 7/20) | swat | 7 | 0.92 / 6.18 | 1 / 6.18 | 4 (2, 2) | 47 % (92 %, 91 %) | 93 % | 10.2 / 11.9 / 14.6 | | | | | |
| **6** (reached 7/20) | **all ranged** | 71 | 0.92 / 4.58 | 2.47 / 6.52 | 17 (14, 14) | 31 % (80 %, 78 %) | 77 % | 1.4 / 8.9 / 12.1 | 1.37 (7) | 6 | 81 % | 45.4 | 0 |
| 7 (reached 7/20) | contractor | 12 | 0.6 / 1.57 | 1.3 / 3.1 | 2 (2, 2) | 28 % (89 %, 87 %) | 96 % | 5.3 / 8.6 / 13.6 | | | | | |
| 7 (reached 7/20) | patrol_cop | 10 | 0.75 / 4.3 | 1.48 / 18.43 | 1 (1, 1) | 16 % (85 %, 82 %) | 85 % | 7 / 8.5 / 11.1 | | | | | |
| 7 (reached 7/20) | robot_gunner | 13 | 0.67 / 5.95 | 0.67 / 7.85 | 3 (2, 2) | 33 % (99 %, 99 %) | 67 % | 5.6 / 8.5 / 11.9 | | | | | |
| 7 (reached 7/20) | rocket_trooper | 8 | 0.82 / 1.83 | 1.63 / 2.72 | 1 (1, 0) | 45 % (76 %, 74 %) | 58 % | 7.8 / 10 / 17.6 | | | | | |
| 7 (reached 7/20) | sentry_turret | 7 | 3.63 / 4.07 | 4.07 / 19.22 | 1 (1, 1) | 0 % (31 %, 17 %) | 64 % | 1.1 / 4.1 / 9.2 | | | | | |
| 7 (reached 7/20) | swat | 16 | 0.72 / 1.93 | 1.47 / 2.72 | 5 (4, 4) | 25 % (89 %, 89 %) | 95 % | 5.1 / 11.3 / 14.7 | | | | | |
| **7** (reached 7/20) | **all ranged** | 66 | 0.82 / 3.97 | 1.57 / 7.85 | 13 (11, 10) | 24 % (78 %, 75 %) | 78 % | 1.4 / 7.9 / 12.1 | 1.43 (7) | 5.8 | 86 % | 47.9 | 2 |
| **1-4, 6-7** | **all ranged** | 1037 | 0.7 / 2.7 | 1.7 / 4.35 | 174 (155, 151) | 32 % (85 %, 83 %) | 81 % | 4.9 / 8.8 / 12.5 | 1.53 (10) | 6.4 | 81 % | 25.2 | 3 |

Melee (reported apart):

| wave | archetype | n | never swung | swings | clear-line s |
| --- | --- | --- | --- | --- | --- |
| 3 | riot_cop | 57 | 16 | 118 | 356.2 |
| 4 | riot_cop | 51 | 20 | 83 | 257.9 |
| 6 | riot_cop | 11 | 4 | 12 | 53.5 |
| 6 | robot_thug | 6 | 0 | 12 | 53.6 |
| 7 | riot_cop | 13 | 6 | 15 | 66.4 |
| 7 | robot_thug | 9 | 3 | 8 | 40.7 |

Waves reached: 1: 20/20, 2: 20/20, 3: 20/20, 4: 19/20, 5: 19/20, 6: 7/20, 7: 7/20. Rivet shots probe = run result on 112/112 wave rows.


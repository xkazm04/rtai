# Foes waiting (n31)

Measured at 116341152c838b9a6107f044a371a4121472d628, gauntlet --controls=wheel --pick=greedy --waves=7.

react = seconds from a first clear line to Rivet (inside the weapon range, or at any distance) to the first round; idle share = enemy-seconds with a clear line inside the weapon range and not engaged / those enemy-seconds, where engaged = a round within the last burst + cooldown + 0.1 s of the weapon it fires, a wind-up, a burst or the FoeGait settle window; strict = the old rule (no round, wind-up or burst this tick), over every clear-line second and inside the range; pressing share = wave seconds with >= 3 ranged alive where engaged + advancing (TRAVEL or legacy, > 0.5 m/s toward Rivet, or walking to a spot inside attack_m with a clear line) >= max(3, ceil(ranged alive / 3)); token share = enemy-seconds holding a squad shooting token / enemy-seconds alive. Wave 5 (the stomp) is measured in waiting.json but left out of this table and the totals.

## average (20 seeds: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20)

| wave | archetype | n | react in range p50 / p90 s | react any dist p50 / p90 s | never fired (clear line, in range) | idle share (strict: any, in range) | token share | shot dist p10 / p50 / p90 m | firing / s mean (max) | ranged alive | pressing share | dmg taken mean | deaths |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | patrol_cop | 260 | 0.63 / 1.73 | 1.77 / 4.23 | 39 (38, 37) | 33 % (89 %, 87 %) | 80 % | 5.3 / 8.6 / 11.6 | | | | | |
| **1** | **all ranged** | 260 | 0.63 / 1.73 | 1.77 / 4.23 | 39 (38, 37) | 33 % (89 %, 87 %) | 80 % | 5.3 / 8.6 / 11.6 | 1.7 (9) | 7 | 79 % | 11.6 | 0 |
| 2 | patrol_cop | 280 | 0.62 / 1.67 | 1.67 / 3.83 | 45 (40, 39) | 32 % (88 %, 86 %) | 82 % | 5.9 / 8.8 / 11.7 | | | | | |
| **2** | **all ranged** | 280 | 0.62 / 1.67 | 1.67 / 3.83 | 45 (40, 39) | 32 % (88 %, 86 %) | 82 % | 5.9 / 8.8 / 11.7 | 1.79 (10) | 7.3 | 81 % | 11.5 | 0 |
| 3 | contractor | 42 | 0.62 / 3.6 | 1.75 / 6.43 | 5 (4, 4) | 26 % (90 %, 88 %) | 92 % | 5.5 / 8.9 / 12.3 | | | | | |
| 3 | patrol_cop | 46 | 0.63 / 2.82 | 1.65 / 5.17 | 6 (5, 5) | 38 % (90 %, 88 %) | 82 % | 5.5 / 8.6 / 12.1 | | | | | |
| 3 | rocket_trooper | 38 | 0.83 / 2.38 | 1.53 / 3.25 | 11 (11, 11) | 42 % (68 %, 66 %) | 60 % | 8.5 / 12.3 / 18.2 | | | | | |
| 3 | swat | 49 | 0.72 / 2.77 | 1.3 / 3.33 | 12 (10, 10) | 28 % (90 %, 89 %) | 98 % | 5.6 / 10 / 15.5 | | | | | |
| **3** | **all ranged** | 175 | 0.78 / 2.77 | 1.52 / 5 | 34 (30, 30) | 34 % (85 %, 84 %) | 85 % | 5.6 / 9.1 / 13.6 | 1.27 (9) | 5.3 | 78 % | 21.1 | 0 |
| 4 | contractor | 45 | 0.8 / 2.4 | 1.85 / 3.97 | 5 (5, 5) | 37 % (91 %, 90 %) | 94 % | 5.1 / 8.5 / 12.3 | | | | | |
| 4 | patrol_cop | 50 | 0.63 / 1.88 | 1.62 / 3.33 | 13 (12, 11) | 43 % (90 %, 89 %) | 91 % | 5.8 / 8.6 / 11.6 | | | | | |
| 4 | rocket_trooper | 47 | 0.88 / 3.87 | 1.92 / 4.72 | 13 (12, 12) | 47 % (67 %, 65 %) | 57 % | 7.8 / 10.7 / 18.2 | | | | | |
| 4 | swat | 53 | 0.75 / 3.55 | 1.42 / 3.78 | 10 (9, 8) | 36 % (91 %, 90 %) | 97 % | 5.8 / 10.3 / 16.1 | | | | | |
| **4** | **all ranged** | 195 | 0.8 / 3.25 | 1.72 / 3.87 | 41 (38, 36) | 41 % (84 %, 83 %) | 84 % | 5.6 / 9.2 / 14.4 | 1.24 (8) | 6.5 | 69 % | 21.8 | 0 |
| 6 (reached 10/20) | contractor | 16 | 0.82 / 1.12 | 1.12 / 3.23 | 4 (3, 3) | 25 % (89 %, 88 %) | 96 % | 6.2 / 9.2 / 13.2 | | | | | |
| 6 (reached 10/20) | patrol_cop | 23 | 0.73 / 2.3 | 2.4 / 5.67 | 6 (5, 5) | 26 % (87 %, 84 %) | 91 % | 6.1 / 9 / 12.4 | | | | | |
| 6 (reached 10/20) | robot_gunner | 15 | 0.82 / 2.45 | 1.63 / 4.92 | 1 (0, 0) | 25 % (99 %, 99 %) | 71 % | 6.1 / 10.6 / 15.5 | | | | | |
| 6 (reached 10/20) | rocket_trooper | 18 | 1.53 / 7.73 | 1.75 / 7.73 | 5 (5, 5) | 44 % (71 %, 70 %) | 58 % | 8.1 / 10 / 16.8 | | | | | |
| 6 (reached 10/20) | sentry_turret | 11 | 3.63 / 4.07 | 4.83 / 17.35 | 2 (2, 2) | 1 % (31 %, 12 %) | 65 % | 1 / 1.5 / 7.5 | | | | | |
| 6 (reached 10/20) | swat | 10 | 0.5 / 1.63 | 1.9 / 3.58 | 3 (2, 2) | 22 % (90 %, 87 %) | 99 % | 6.2 / 12.4 / 17.4 | | | | | |
| **6** (reached 10/20) | **all ranged** | 93 | 0.88 / 3.73 | 2.1 / 5.72 | 21 (17, 17) | 26 % (77 %, 74 %) | 78 % | 1.1 / 7.8 / 12.9 | 1.19 (6) | 4.9 | 86 % | 37.4 | 0 |
| 7 (reached 10/20) | contractor | 19 | 0.6 / 1.05 | 1.75 / 4.08 | 4 (4, 4) | 27 % (90 %, 88 %) | 98 % | 5.6 / 8.2 / 12.3 | | | | | |
| 7 (reached 10/20) | patrol_cop | 18 | 0.72 / 1.17 | 1.17 / 3.07 | 6 (6, 3) | 23 % (86 %, 84 %) | 92 % | 6.3 / 8.6 / 11.4 | | | | | |
| 7 (reached 10/20) | robot_gunner | 14 | 0.72 / 1.75 | 0.78 / 3.93 | 1 (1, 1) | 26 % (99 %, 99 %) | 64 % | 4.1 / 10.3 / 14.9 | | | | | |
| 7 (reached 10/20) | rocket_trooper | 14 | 0.82 / 1.85 | 2.12 / 6.95 | 4 (4, 4) | 29 % (65 %, 60 %) | 48 % | 8.7 / 12.6 / 17.6 | | | | | |
| 7 (reached 10/20) | sentry_turret | 10 | 3.55 / 3.7 | 7.5 / 14.15 | 3 (3, 3) | 9 % (46 %, 22 %) | 50 % | 1.2 / 5.7 / 8.5 | | | | | |
| 7 (reached 10/20) | swat | 23 | 0.62 / 1.95 | 2.12 / 4.12 | 6 (5, 5) | 41 % (92 %, 91 %) | 99 % | 4.9 / 11.3 / 17.4 | | | | | |
| **7** (reached 10/20) | **all ranged** | 98 | 0.73 / 3.52 | 2.08 / 6.95 | 24 (23, 20) | 27 % (81 %, 77 %) | 78 % | 3.7 / 8.2 / 13.3 | 1.17 (6) | 5.7 | 81 % | 38.5 | 1 |
| **1-4, 6-7** | **all ranged** | 1101 | 0.7 / 2.55 | 1.72 / 4.4 | 204 (186, 179) | 33 % (85 %, 83 %) | 82 % | 5 / 8.8 / 12.7 | 1.43 (10) | 6.3 | 78 % | 20.8 | 1 |

Melee (reported apart):

| wave | archetype | n | never swung | swings | clear-line s |
| --- | --- | --- | --- | --- | --- |
| 3 | riot_cop | 57 | 15 | 70 | 278.4 |
| 4 | riot_cop | 53 | 17 | 100 | 287.6 |
| 6 | riot_cop | 16 | 9 | 16 | 99.3 |
| 6 | robot_thug | 13 | 3 | 14 | 75.1 |
| 7 | riot_cop | 18 | 10 | 20 | 78.6 |
| 7 | robot_thug | 13 | 3 | 23 | 80.2 |

Waves reached: 1: 20/20, 2: 20/20, 3: 20/20, 4: 20/20, 5: 20/20, 6: 10/20, 7: 10/20. Rivet shots probe = run result on 120/120 wave rows.


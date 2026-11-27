# Foes waiting (n31)

Measured at 26e1d1aa89e16dd4fafe087d941703cbf137550c, gauntlet --controls=wheel --pick=greedy --waves=7.

react = seconds from a first clear line to Rivet (inside the weapon range, or at any distance) to the first round; idle share = enemy-seconds with a clear line inside the weapon range and not engaged / those enemy-seconds, where engaged = a round within the last burst + cooldown + 0.1 s of the weapon it fires, a wind-up, a burst or the FoeGait settle window; strict = the old rule (no round, wind-up or burst this tick), over every clear-line second and inside the range; pressing share = wave seconds with >= 3 ranged alive where engaged + advancing (TRAVEL or legacy, > 0.5 m/s toward Rivet, or walking to a spot inside attack_m with a clear line) >= max(3, ceil(ranged alive / 3)); token share = enemy-seconds holding a squad shooting token / enemy-seconds alive. Wave 5 (the stomp) is measured in waiting.json but left out of this table and the totals.

## novice (20 seeds: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20)

| wave | archetype | n | react in range p50 / p90 s | react any dist p50 / p90 s | never fired (clear line, in range) | idle share (strict: any, in range) | token share | shot dist p10 / p50 / p90 m | firing / s mean (max) | ranged alive | pressing share | dmg taken mean | deaths |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | patrol_cop | 260 | 0.63 / 1.77 | 1.7 / 4.4 | 61 (60, 59) | 43 % (92 %, 91 %) | 68 % | 5.3 / 8.5 / 11.7 | | | | | |
| **1** | **all ranged** | 260 | 0.63 / 1.77 | 1.7 / 4.4 | 61 (60, 59) | 43 % (92 %, 91 %) | 68 % | 5.3 / 8.5 / 11.7 | 1.24 (8) | 7 | 71 % | 10.4 | 0 |
| 2 | patrol_cop | 280 | 0.6 / 2.18 | 1.75 / 3.72 | 54 (53, 50) | 44 % (92 %, 91 %) | 68 % | 5.4 / 8.7 / 11.6 | | | | | |
| **2** | **all ranged** | 280 | 0.6 / 2.18 | 1.75 / 3.72 | 54 (53, 50) | 44 % (92 %, 91 %) | 68 % | 5.4 / 8.7 / 11.6 | 1.4 (8) | 7.6 | 73 % | 8.6 | 0 |
| 3 | contractor | 42 | 0.5 / 1.17 | 1.73 / 5.33 | 5 (4, 4) | 32 % (92 %, 90 %) | 81 % | 5.8 / 9.1 / 11.7 | | | | | |
| 3 | patrol_cop | 46 | 0.7 / 5.75 | 1.65 / 7.75 | 9 (7, 7) | 42 % (91 %, 89 %) | 74 % | 4.7 / 8.2 / 11.3 | | | | | |
| 3 | rocket_trooper | 38 | 1.02 / 2.05 | 1.65 / 2.82 | 8 (7, 7) | 49 % (74 %, 72 %) | 56 % | 7.9 / 10.1 / 15.3 | | | | | |
| 3 | swat | 49 | 0.72 / 1.92 | 1.27 / 3.32 | 13 (11, 11) | 32 % (91 %, 90 %) | 85 % | 5.5 / 9 / 15.1 | | | | | |
| **3** | **all ranged** | 175 | 0.78 / 2.12 | 1.52 / 4.23 | 35 (29, 29) | 39 % (87 %, 85 %) | 75 % | 5.4 / 9 / 13.5 | 1.18 (8) | 5.5 | 76 % | 35 | 2 |
| 4 (reached 18/20) | contractor | 38 | 0.62 / 0.85 | 1.45 / 4.47 | 7 (6, 6) | 42 % (92 %, 90 %) | 79 % | 5.2 / 8.3 / 12 | | | | | |
| 4 (reached 18/20) | patrol_cop | 46 | 0.6 / 3.03 | 1.5 / 3.3 | 8 (8, 8) | 45 % (91 %, 90 %) | 74 % | 5.7 / 8.5 / 10.6 | | | | | |
| 4 (reached 18/20) | rocket_trooper | 45 | 1.17 / 6.05 | 1.78 / 6.05 | 15 (14, 14) | 53 % (73 %, 72 %) | 49 % | 7.8 / 10.3 / 15.6 | | | | | |
| 4 (reached 18/20) | swat | 46 | 0.73 / 2.37 | 1.47 / 4.13 | 12 (10, 10) | 30 % (90 %, 89 %) | 90 % | 5.1 / 9.2 / 15 | | | | | |
| **4** (reached 18/20) | **all ranged** | 175 | 0.77 / 3.03 | 1.55 / 4.43 | 42 (38, 38) | 43 % (86 %, 85 %) | 72 % | 5.3 / 8.7 / 13.6 | 1.16 (8) | 6 | 81 % | 27.2 | 1 |
| 6 (reached 2/20) | contractor | 4 | 0.7 / 5.48 | 1.72 / 5.48 | 2 (2, 2) | 53 % (95 %, 94 %) | 88 % | 4.8 / 8.1 / 9.4 | | | | | |
| 6 (reached 2/20) | patrol_cop | 5 | 0.78 / 3.23 | 2.73 / 3.23 | 1 (1, 1) | 33 % (90 %, 87 %) | 82 % | 4.9 / 8.8 / 13.3 | | | | | |
| 6 (reached 2/20) | robot_gunner | 2 | 0.42 / 0.45 | 0.42 / 1.5 | 0 (0, 0) | 37 % (99 %, 99 %) | 60 % | 6.5 / 11.6 / 16.4 | | | | | |
| 6 (reached 2/20) | rocket_trooper | 6 | 0.82 / 1.78 | 1.57 / 1.78 | 1 (1, 1) | 50 % (70 %, 69 %) | 63 % | 7.7 / 11.4 / 14.6 | | | | | |
| 6 (reached 2/20) | sentry_turret | 1 | - / - | - / - | 1 (1, 1) | 24 % (24 %, 24 %) | 35 % | - / - / - | | | | | |
| 6 (reached 2/20) | swat | 3 | 0.47 / 0.63 | 0.47 / 0.63 | 1 (1, 0) | 8 % (86 %, 86 %) | 97 % | 8.2 / 9.7 / 11.8 | | | | | |
| **6** (reached 2/20) | **all ranged** | 21 | 0.8 / 3.23 | 1.57 / 3.23 | 6 (6, 5) | 40 % (81 %, 80 %) | 74 % | 5.2 / 9.1 / 13 | 1.32 (4) | 7.3 | 83 % | 43.5 | 1 |
| 7 (reached 1/20) | patrol_cop | 2 | 0.43 / 1.37 | 0.43 / 7.13 | 0 (0, 0) | 47 % (91 %, 87 %) | 98 % | 7.6 / 8 / 12.9 | | | | | |
| 7 (reached 1/20) | robot_gunner | 2 | 0.5 / 2.08 | 0.5 / 2.08 | 0 (0, 0) | 12 % (99 %, 99 %) | 51 % | 3.9 / 6.5 / 8 | | | | | |
| 7 (reached 1/20) | rocket_trooper | 1 | 0.82 / 0.82 | 4 / 4 | 0 (0, 0) | 9 % (63 %, 53 %) | 48 % | 9.8 / 12.8 / 16.1 | | | | | |
| 7 (reached 1/20) | sentry_turret | 2 | 3.73 / 3.83 | 3.73 / 24.5 | 0 (0, 0) | 1 % (67 %, 11 %) | 51 % | 0.9 / 2.3 / 13.5 | | | | | |
| 7 (reached 1/20) | swat | 2 | 4.45 / 8.67 | 4.45 / 12.52 | 0 (0, 0) | 57 % (96 %, 96 %) | 100 % | 6 / 8.2 / 10.9 | | | | | |
| **7** (reached 1/20) | **all ranged** | 9 | 2.08 / 8.67 | 4 / 24.5 | 0 (0, 0) | 26 % (82 %, 76 %) | 67 % | 0.9 / 7.6 / 13.4 | 1.08 (3) | 6.5 | 84 % | 61.8 | 1 |
| **1-4, 6-7** | **all ranged** | 920 | 0.67 / 2.28 | 1.65 / 4.2 | 198 (186, 181) | 42 % (90 %, 88 %) | 70 % | 5.3 / 8.7 / 12.5 | 1.25 (8) | 6.6 | 76 % | 21.2 | 5 |

Melee (reported apart):

| wave | archetype | n | never swung | swings | clear-line s |
| --- | --- | --- | --- | --- | --- |
| 3 | riot_cop | 57 | 11 | 118 | 332.6 |
| 4 | riot_cop | 49 | 16 | 63 | 192.6 |
| 6 | riot_cop | 3 | 1 | 8 | 26.4 |
| 6 | robot_thug | 2 | 0 | 5 | 19.6 |
| 7 | riot_cop | 2 | 1 | 5 | 13.9 |
| 7 | robot_thug | 1 | 0 | 2 | 6.5 |

Waves reached: 1: 20/20, 2: 20/20, 3: 20/20, 4: 18/20, 5: 17/20, 6: 2/20, 7: 1/20. Rivet shots probe = run result on 98/98 wave rows.


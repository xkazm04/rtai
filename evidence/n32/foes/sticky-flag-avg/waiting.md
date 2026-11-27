# Foes waiting (n31)

Measured at live tree, gauntlet --controls=wheel --pick=greedy --waves=7.

react = seconds from a first clear line to Rivet (inside the weapon range, or at any distance) to the first round; idle share = enemy-seconds with a clear line inside the weapon range and not engaged / those enemy-seconds, where engaged = a round within the last burst + cooldown + 0.1 s of the weapon it fires, a wind-up, a burst or the FoeGait settle window; strict = the old rule (no round, wind-up or burst this tick), over every clear-line second and inside the range; pressing share = wave seconds with >= 3 ranged alive where engaged + advancing (TRAVEL or legacy, > 0.5 m/s toward Rivet, or walking to a spot inside attack_m with a clear line) >= max(3, ceil(ranged alive / 3)); token share = enemy-seconds holding a squad shooting token / enemy-seconds alive. Wave 5 (the stomp) is measured in waiting.json but left out of this table and the totals.

## average (20 seeds: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20)

| wave | archetype | n | react in range p50 / p90 s | react any dist p50 / p90 s | never fired (clear line, in range) | idle share (strict: any, in range) | token share | shot dist p10 / p50 / p90 m | firing / s mean (max) | ranged alive | pressing share | dmg taken mean | deaths |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | patrol_cop | 260 | 0.65 / 1.42 | 1.72 / 4.13 | 59 (58, 56) | 45 % (92 %, 91 %) | 59 % | 5.5 / 8.7 / 11.9 | | | | | |
| **1** | **all ranged** | 260 | 0.65 / 1.42 | 1.72 / 4.13 | 59 (58, 56) | 45 % (92 %, 91 %) | 59 % | 5.5 / 8.7 / 11.9 | 1.24 (7) | 7 | 74 % | 8.9 | 0 |
| 2 | patrol_cop | 280 | 0.6 / 1.78 | 1.72 / 4.47 | 74 (70, 67) | 45 % (92 %, 90 %) | 61 % | 5.3 / 8.9 / 12 | | | | | |
| **2** | **all ranged** | 280 | 0.6 / 1.78 | 1.72 / 4.47 | 74 (70, 67) | 45 % (92 %, 90 %) | 61 % | 5.3 / 8.9 / 12 | 1.32 (9) | 7.7 | 79 % | 10.6 | 0 |
| 3 | contractor | 42 | 0.58 / 1.97 | 1.48 / 4.78 | 6 (6, 5) | 38 % (92 %, 91 %) | 79 % | 5.9 / 9.1 / 12 | | | | | |
| 3 | patrol_cop | 46 | 0.72 / 3.92 | 2.03 / 7.8 | 5 (5, 5) | 47 % (91 %, 90 %) | 66 % | 5.5 / 8.1 / 11.4 | | | | | |
| 3 | rocket_trooper | 38 | 0.98 / 2.97 | 1.57 / 3.7 | 8 (8, 8) | 44 % (70 %, 69 %) | 55 % | 8.7 / 12.2 / 17.9 | | | | | |
| 3 | swat | 49 | 0.7 / 3.83 | 1.22 / 5.05 | 11 (9, 9) | 34 % (91 %, 90 %) | 84 % | 5.8 / 10.5 / 15.6 | | | | | |
| **3** | **all ranged** | 175 | 0.8 / 3.57 | 1.48 / 5.67 | 30 (28, 27) | 42 % (87 %, 85 %) | 71 % | 5.8 / 9.2 / 13.9 | 0.93 (8) | 5.2 | 75 % | 22.8 | 0 |
| 4 | contractor | 45 | 0.72 / 1.65 | 1.45 / 2.62 | 8 (8, 8) | 41 % (92 %, 91 %) | 75 % | 5.4 / 8.5 / 12.9 | | | | | |
| 4 | patrol_cop | 50 | 0.6 / 4.48 | 1.53 / 5.67 | 16 (16, 16) | 46 % (91 %, 90 %) | 67 % | 5.5 / 8.9 / 10.9 | | | | | |
| 4 | rocket_trooper | 47 | 1.28 / 4.88 | 1.82 / 4.88 | 18 (17, 17) | 49 % (71 %, 70 %) | 47 % | 8.1 / 10.6 / 15.4 | | | | | |
| 4 | swat | 53 | 0.72 / 1.88 | 1.27 / 3.57 | 8 (7, 7) | 35 % (90 %, 89 %) | 88 % | 5.8 / 10.8 / 15.8 | | | | | |
| **4** | **all ranged** | 195 | 0.78 / 2.22 | 1.47 / 4.12 | 50 (48, 48) | 43 % (86 %, 85 %) | 69 % | 5.9 / 9.4 / 14.4 | 1.04 (8) | 6.2 | 81 % | 22.1 | 0 |
| 6 (reached 5/20) | contractor | 9 | 0.83 / 10.12 | 2.32 / 12.25 | 5 (4, 4) | 68 % (98 %, 97 %) | 70 % | 6.2 / 9.2 / 13.2 | | | | | |
| 6 (reached 5/20) | patrol_cop | 14 | 0.48 / 1.12 | 2.03 / 4.18 | 3 (2, 1) | 43 % (91 %, 90 %) | 66 % | 6.1 / 9.5 / 13.4 | | | | | |
| 6 (reached 5/20) | robot_gunner | 7 | 0.82 / 2.47 | 1.68 / 2.47 | 0 (0, 0) | 31 % (99 %, 99 %) | 80 % | 5.4 / 10.4 / 13.9 | | | | | |
| 6 (reached 5/20) | rocket_trooper | 11 | 0.93 / 2.97 | 1.67 / 2.97 | 5 (5, 5) | 46 % (71 %, 70 %) | 56 % | 8.3 / 12.4 / 17.6 | | | | | |
| 6 (reached 5/20) | sentry_turret | 4 | 3.87 / 4.08 | 4.07 / 15.63 | 0 (0, 0) | 6 % (33 %, 14 %) | 65 % | 1 / 1.2 / 14 | | | | | |
| 6 (reached 5/20) | swat | 2 | 0.55 / 0.55 | 0.55 / 0.55 | 1 (1, 1) | 46 % (91 %, 90 %) | 99 % | 11.2 / 11.3 / 15.8 | | | | | |
| **6** (reached 5/20) | **all ranged** | 47 | 0.83 / 3.87 | 2.03 / 6.97 | 14 (12, 11) | 42 % (84 %, 82 %) | 68 % | 1.1 / 9.2 / 13.9 | 0.9 (5) | 5.4 | 65 % | 48 | 1 |
| 7 (reached 4/20) | contractor | 11 | 0.5 / 0.85 | 0.55 / 4.62 | 2 (1, 1) | 44 % (93 %, 92 %) | 76 % | 4.8 / 9.2 / 14.4 | | | | | |
| 7 (reached 4/20) | patrol_cop | 7 | 0.7 / 2.32 | 0.73 / 3.23 | 2 (2, 1) | 51 % (95 %, 95 %) | 59 % | 5 / 9.1 / 12.1 | | | | | |
| 7 (reached 4/20) | robot_gunner | 5 | 0.7 / 1.57 | 0.78 / 4.88 | 0 (0, 0) | 18 % (99 %, 99 %) | 66 % | 3.2 / 8.5 / 11.2 | | | | | |
| 7 (reached 4/20) | rocket_trooper | 5 | 1.03 / 4.25 | 4.22 / 5.02 | 1 (1, 1) | 32 % (68 %, 65 %) | 45 % | 6.9 / 9.5 / 10.6 | | | | | |
| 7 (reached 4/20) | sentry_turret | 2 | 3.98 / 4.47 | 3.98 / 7.32 | 0 (0, 0) | 2 % (22 %, 15 %) | 67 % | 0.9 / 2.8 / 4.8 | | | | | |
| 7 (reached 4/20) | swat | 12 | 1.63 / 5.03 | 2.25 / 5.63 | 5 (5, 5) | 46 % (92 %, 91 %) | 90 % | 5.8 / 10.4 / 12.6 | | | | | |
| **7** (reached 4/20) | **all ranged** | 42 | 0.7 / 4.1 | 1.63 / 4.88 | 10 (9, 8) | 36 % (83 %, 82 %) | 70 % | 2.5 / 7.7 / 12.2 | 1 (6) | 5.9 | 80 % | 13.8 | 0 |
| **1-4, 6-7** | **all ranged** | 999 | 0.68 / 2.25 | 1.63 / 4.57 | 237 (225, 217) | 43 % (89 %, 87 %) | 65 % | 5.3 / 9 / 13 | 1.1 (9) | 6.5 | 77 % | 17.8 | 1 |

Melee (reported apart):

| wave | archetype | n | never swung | swings | clear-line s |
| --- | --- | --- | --- | --- | --- |
| 3 | riot_cop | 57 | 18 | 73 | 280.8 |
| 4 | riot_cop | 53 | 19 | 59 | 196.8 |
| 6 | riot_cop | 10 | 4 | 14 | 58.1 |
| 6 | robot_thug | 6 | 0 | 14 | 48.2 |
| 7 | riot_cop | 5 | 1 | 8 | 25.2 |
| 7 | robot_thug | 6 | 2 | 6 | 25.7 |

Waves reached: 1: 20/20, 2: 20/20, 3: 20/20, 4: 20/20, 5: 20/20, 6: 5/20, 7: 4/20. Rivet shots probe = run result on 109/109 wave rows.


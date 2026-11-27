# Foes waiting (n31)

Measured at 116341152c838b9a6107f044a371a4121472d628, gauntlet --controls=wheel --pick=greedy --waves=7.

react = seconds from a first clear line to Rivet (inside the weapon range, or at any distance) to the first round; idle share = enemy-seconds with a clear line inside the weapon range and not engaged / those enemy-seconds, where engaged = a round within the last burst + cooldown + 0.1 s of the weapon it fires, a wind-up, a burst or the FoeGait settle window; strict = the old rule (no round, wind-up or burst this tick), over every clear-line second and inside the range; pressing share = wave seconds with >= 3 ranged alive where engaged + advancing (TRAVEL or legacy, > 0.5 m/s toward Rivet, or walking to a spot inside attack_m with a clear line) >= max(3, ceil(ranged alive / 3)); token share = enemy-seconds holding a squad shooting token / enemy-seconds alive. Wave 5 (the stomp) is measured in waiting.json but left out of this table and the totals.

## average (19 seeds: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 19, 20)

| wave | archetype | n | react in range p50 / p90 s | react any dist p50 / p90 s | never fired (clear line, in range) | idle share (strict: any, in range) | token share | shot dist p10 / p50 / p90 m | firing / s mean (max) | ranged alive | pressing share | dmg taken mean | deaths |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | patrol_cop | 247 | 0.65 / 1.83 | 1.75 / 3.8 | 33 (33, 33) | 24 % (86 %, 84 %) | 88 % | 5.9 / 8.6 / 11.3 | | | | | |
| **1** | **all ranged** | 247 | 0.65 / 1.83 | 1.75 / 3.8 | 33 (33, 33) | 24 % (86 %, 84 %) | 88 % | 5.9 / 8.6 / 11.3 | 2.14 (9) | 7.2 | 79 % | 18.9 | 0 |
| 2 | patrol_cop | 266 | 0.6 / 0.9 | 1.62 / 3.12 | 32 (30, 30) | 25 % (86 %, 84 %) | 90 % | 5.9 / 8.8 / 11.6 | | | | | |
| **2** | **all ranged** | 266 | 0.6 / 0.9 | 1.62 / 3.12 | 32 (30, 30) | 25 % (86 %, 84 %) | 90 % | 5.9 / 8.8 / 11.6 | 2.32 (11) | 7.7 | 85 % | 21.6 | 0 |
| 3 | contractor | 39 | 0.6 / 2.17 | 1.72 / 5.25 | 3 (3, 3) | 30 % (90 %, 89 %) | 96 % | 5.4 / 8.7 / 12.7 | | | | | |
| 3 | patrol_cop | 45 | 0.8 / 3.35 | 2.47 / 4.75 | 5 (3, 3) | 34 % (88 %, 86 %) | 89 % | 5.2 / 8 / 10.9 | | | | | |
| 3 | rocket_trooper | 38 | 0.83 / 5.97 | 1.68 / 5.97 | 7 (7, 7) | 29 % (62 %, 61 %) | 57 % | 8.2 / 10.6 / 15.5 | | | | | |
| 3 | swat | 46 | 0.77 / 3.67 | 1.33 / 4.27 | 9 (8, 8) | 31 % (90 %, 90 %) | 99 % | 5.7 / 9.5 / 16.2 | | | | | |
| **3** | **all ranged** | 168 | 0.82 / 3.67 | 1.75 / 5.13 | 24 (21, 21) | 31 % (82 %, 81 %) | 85 % | 5.6 / 8.9 / 13.6 | 1.44 (8) | 5.5 | 86 % | 37.9 | 2 |
| 4 (reached 17/19) | contractor | 37 | 0.68 / 1.53 | 1.43 / 4.2 | 7 (7, 7) | 31 % (91 %, 90 %) | 93 % | 6.3 / 8.4 / 12.4 | | | | | |
| 4 (reached 17/19) | patrol_cop | 40 | 0.65 / 2.67 | 1.47 / 3.92 | 10 (7, 7) | 37 % (89 %, 87 %) | 88 % | 5.2 / 8.3 / 10.9 | | | | | |
| 4 (reached 17/19) | rocket_trooper | 42 | 0.88 / 5.97 | 1.62 / 6.05 | 12 (11, 11) | 40 % (66 %, 65 %) | 53 % | 8.1 / 10.5 / 15.1 | | | | | |
| 4 (reached 17/19) | swat | 47 | 0.72 / 2.8 | 1.42 / 3.72 | 11 (10, 9) | 26 % (89 %, 88 %) | 99 % | 5.4 / 10 / 15.4 | | | | | |
| **4** (reached 17/19) | **all ranged** | 166 | 0.8 / 3.07 | 1.5 / 4.62 | 40 (35, 34) | 34 % (83 %, 81 %) | 82 % | 5.6 / 9.2 / 13.8 | 1.34 (8) | 6.2 | 79 % | 20.3 | 0 |
| 6 (reached 10/19) | contractor | 17 | 0.68 / 2.53 | 2.53 / 3.88 | 6 (4, 4) | 41 % (93 %, 92 %) | 90 % | 6.3 / 9.4 / 12.8 | | | | | |
| 6 (reached 10/19) | patrol_cop | 25 | 0.65 / 2.52 | 1.83 / 6.53 | 2 (1, 0) | 33 % (88 %, 85 %) | 91 % | 6.1 / 9 / 12.4 | | | | | |
| 6 (reached 10/19) | robot_gunner | 14 | 0.5 / 0.77 | 1.02 / 2.13 | 2 (2, 2) | 27 % (99 %, 99 %) | 64 % | 6.1 / 10.7 / 14.8 | | | | | |
| 6 (reached 10/19) | rocket_trooper | 14 | 0.83 / 5.48 | 0.83 / 5.48 | 6 (6, 6) | 41 % (68 %, 67 %) | 57 % | 8.7 / 10 / 16.6 | | | | | |
| 6 (reached 10/19) | sentry_turret | 9 | 3.63 / 7.1 | 4.52 / 17.6 | 2 (2, 2) | 16 % (39 %, 27 %) | 55 % | 1 / 4.5 / 10.1 | | | | | |
| 6 (reached 10/19) | swat | 11 | 0.58 / 1.73 | 0.58 / 2.58 | 3 (3, 2) | 23 % (88 %, 87 %) | 89 % | 6.1 / 11.5 / 14.8 | | | | | |
| **6** (reached 10/19) | **all ranged** | 90 | 0.75 / 3.72 | 1.77 / 5.48 | 21 (18, 16) | 31 % (81 %, 79 %) | 77 % | 1.2 / 8.4 / 12.4 | 1.09 (6) | 4.9 | 79 % | 40.6 | 0 |
| 7 (reached 10/19) | contractor | 19 | 0.63 / 2.15 | 1.88 / 2.9 | 5 (5, 4) | 37 % (92 %, 91 %) | 94 % | 5.4 / 8.4 / 12.1 | | | | | |
| 7 (reached 10/19) | patrol_cop | 13 | 0.68 / 6.83 | 1.93 / 8.38 | 3 (2, 2) | 31 % (88 %, 85 %) | 88 % | 5.5 / 8.8 / 12.1 | | | | | |
| 7 (reached 10/19) | robot_gunner | 19 | 0.67 / 0.9 | 0.9 / 3.75 | 7 (6, 5) | 52 % (99 %, 99 %) | 49 % | 4.3 / 6.9 / 13 | | | | | |
| 7 (reached 10/19) | rocket_trooper | 15 | 0.82 / 1.92 | 2.8 / 3.72 | 7 (7, 7) | 40 % (71 %, 64 %) | 59 % | 8.5 / 11.9 / 19.3 | | | | | |
| 7 (reached 10/19) | sentry_turret | 11 | 3.57 / 4.5 | 4.58 / 15.7 | 1 (1, 1) | 6 % (40 %, 18 %) | 64 % | 0.9 / 1.8 / 8.4 | | | | | |
| 7 (reached 10/19) | swat | 21 | 0.68 / 1.85 | 2.23 / 3.67 | 7 (6, 6) | 46 % (93 %, 92 %) | 98 % | 6 / 11.8 / 18 | | | | | |
| **7** (reached 10/19) | **all ranged** | 98 | 0.78 / 3.97 | 2.05 / 6 | 30 (27, 25) | 34 % (79 %, 74 %) | 76 % | 1.1 / 6.7 / 12.6 | 0.99 (6) | 5.2 | 83 % | 28.9 | 1 |
| **1-4, 6-7** | **all ranged** | 1035 | 0.7 / 2.33 | 1.7 / 4.33 | 180 (164, 159) | 29 % (84 %, 82 %) | 85 % | 5.1 / 8.7 / 12.4 | 1.64 (11) | 6.3 | 82 % | 26.9 | 3 |

Melee (reported apart):

| wave | archetype | n | never swung | swings | clear-line s |
| --- | --- | --- | --- | --- | --- |
| 3 | riot_cop | 53 | 13 | 189 | 508.8 |
| 4 | riot_cop | 44 | 16 | 48 | 172 |
| 6 | riot_cop | 18 | 12 | 15 | 69.7 |
| 6 | robot_thug | 15 | 2 | 24 | 110.4 |
| 7 | riot_cop | 14 | 7 | 10 | 57.4 |
| 7 | robot_thug | 13 | 3 | 15 | 68.2 |

Waves reached: 1: 19/19, 2: 19/19, 3: 19/19, 4: 17/19, 5: 17/19, 6: 10/19, 7: 10/19. Rivet shots probe = run result on 111/111 wave rows.


# Foes waiting (n31)

Measured at 26e1d1aa89e16dd4fafe087d941703cbf137550c, gauntlet --controls=wheel --pick=greedy --waves=7.

react = seconds from a first clear line to Rivet (inside the weapon range, or at any distance) to the first round; idle share = enemy-seconds with a clear line inside the weapon range and not engaged / those enemy-seconds, where engaged = a round within the last burst + cooldown + 0.1 s of the weapon it fires, a wind-up, a burst or the FoeGait settle window; strict = the old rule (no round, wind-up or burst this tick), over every clear-line second and inside the range; pressing share = wave seconds with >= 3 ranged alive where engaged + advancing (TRAVEL or legacy, > 0.5 m/s toward Rivet, or walking to a spot inside attack_m with a clear line) >= max(3, ceil(ranged alive / 3)); token share = enemy-seconds holding a squad shooting token / enemy-seconds alive. Wave 5 (the stomp) is measured in waiting.json but left out of this table and the totals.

## average (20 seeds: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20)

| wave | archetype | n | react in range p50 / p90 s | react any dist p50 / p90 s | never fired (clear line, in range) | idle share (strict: any, in range) | token share | shot dist p10 / p50 / p90 m | firing / s mean (max) | ranged alive | pressing share | dmg taken mean | deaths |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | patrol_cop | 260 | 0.65 / 1.73 | 1.77 / 4.7 | 50 (48, 46) | 40 % (92 %, 90 %) | 68 % | 5.5 / 8.4 / 11.7 | | | | | |
| **1** | **all ranged** | 260 | 0.65 / 1.73 | 1.77 / 4.7 | 50 (48, 46) | 40 % (92 %, 90 %) | 68 % | 5.5 / 8.4 / 11.7 | 1.37 (7) | 7.2 | 72 % | 11 | 0 |
| 2 | patrol_cop | 280 | 0.63 / 1.9 | 1.65 / 4.28 | 63 (62, 59) | 43 % (92 %, 91 %) | 69 % | 5.9 / 8.9 / 12 | | | | | |
| **2** | **all ranged** | 280 | 0.63 / 1.9 | 1.65 / 4.28 | 63 (62, 59) | 43 % (92 %, 91 %) | 69 % | 5.9 / 8.9 / 12 | 1.38 (8) | 7.8 | 75 % | 10.7 | 0 |
| 3 | contractor | 42 | 0.58 / 3.07 | 1.77 / 6.2 | 5 (5, 5) | 36 % (92 %, 90 %) | 82 % | 5.3 / 8.7 / 11.8 | | | | | |
| 3 | patrol_cop | 46 | 0.6 / 2.28 | 1.7 / 4.83 | 5 (3, 3) | 43 % (91 %, 90 %) | 71 % | 5.5 / 8.4 / 11.6 | | | | | |
| 3 | rocket_trooper | 38 | 1.25 / 3.5 | 1.68 / 4.53 | 9 (9, 9) | 45 % (71 %, 70 %) | 55 % | 7.7 / 10.7 / 17.1 | | | | | |
| 3 | swat | 49 | 0.73 / 2.77 | 1.32 / 5.47 | 12 (10, 10) | 35 % (92 %, 91 %) | 86 % | 5.5 / 10.2 / 15.2 | | | | | |
| **3** | **all ranged** | 175 | 0.8 / 3.13 | 1.63 / 5.43 | 31 (27, 27) | 40 % (87 %, 86 %) | 74 % | 5.5 / 9.1 / 13.4 | 1.19 (8) | 5.4 | 79 % | 24.5 | 0 |
| 4 | contractor | 45 | 0.72 / 3.7 | 1.45 / 3.87 | 9 (8, 8) | 40 % (92 %, 91 %) | 79 % | 5.1 / 9.2 / 12.8 | | | | | |
| 4 | patrol_cop | 50 | 0.65 / 5.52 | 1.8 / 5.75 | 11 (8, 6) | 42 % (90 %, 88 %) | 77 % | 5.3 / 8.8 / 11.5 | | | | | |
| 4 | rocket_trooper | 47 | 1.52 / 9.45 | 1.78 / 9.45 | 16 (12, 12) | 54 % (75 %, 73 %) | 47 % | 8 / 10.6 / 14.6 | | | | | |
| 4 | swat | 53 | 0.67 / 1.57 | 1.27 / 2.98 | 10 (9, 9) | 28 % (90 %, 89 %) | 90 % | 6.3 / 10.5 / 15.6 | | | | | |
| **4** | **all ranged** | 195 | 0.78 / 3.97 | 1.5 / 4.58 | 46 (37, 35) | 41 % (87 %, 85 %) | 73 % | 6 / 9.5 / 14.1 | 1.15 (8) | 6.3 | 80 % | 19.3 | 0 |
| 6 (reached 9/20) | contractor | 15 | 0.63 / 2.2 | 1.52 / 3.37 | 8 (5, 4) | 37 % (92 %, 91 %) | 83 % | 6 / 8.9 / 11 | | | | | |
| 6 (reached 9/20) | patrol_cop | 19 | 0.52 / 1.78 | 1.7 / 2.48 | 6 (5, 5) | 39 % (89 %, 87 %) | 83 % | 5.4 / 8.1 / 11.4 | | | | | |
| 6 (reached 9/20) | robot_gunner | 13 | 0.5 / 3.2 | 1.12 / 5.27 | 1 (1, 1) | 37 % (99 %, 99 %) | 68 % | 6.5 / 10.7 / 15.4 | | | | | |
| 6 (reached 9/20) | rocket_trooper | 11 | 0.97 / 4.9 | 1.67 / 5.55 | 5 (4, 4) | 48 % (72 %, 70 %) | 51 % | 9.1 / 10.9 / 15.9 | | | | | |
| 6 (reached 9/20) | sentry_turret | 14 | 4.03 / 4.55 | 5.22 / 10.9 | 3 (3, 3) | 10 % (29 %, 21 %) | 60 % | 1 / 5 / 13.8 | | | | | |
| 6 (reached 9/20) | swat | 11 | 0.58 / 1.15 | 0.65 / 2.03 | 5 (5, 4) | 30 % (89 %, 89 %) | 82 % | 7.4 / 10.3 / 15 | | | | | |
| **6** (reached 9/20) | **all ranged** | 83 | 0.68 / 4.08 | 1.77 / 5.55 | 28 (23, 21) | 31 % (73 %, 70 %) | 71 % | 1.1 / 7.7 / 13.8 | 1.05 (8) | 4.8 | 81 % | 48.5 | 2 |
| 7 (reached 7/20) | contractor | 13 | 0.63 / 2.17 | 1.43 / 4.03 | 1 (1, 1) | 46 % (92 %, 90 %) | 85 % | 5.4 / 9.6 / 13.4 | | | | | |
| 7 (reached 7/20) | patrol_cop | 12 | 0.53 / 2.3 | 1.95 / 8.78 | 3 (2, 1) | 22 % (88 %, 83 %) | 87 % | 5.2 / 10 / 12.9 | | | | | |
| 7 (reached 7/20) | robot_gunner | 14 | 0.67 / 1.95 | 1.25 / 2.02 | 1 (1, 1) | 36 % (99 %, 99 %) | 51 % | 4.3 / 8.9 / 14 | | | | | |
| 7 (reached 7/20) | rocket_trooper | 9 | 2.47 / 13.88 | 4.25 / 15.07 | 4 (4, 4) | 39 % (61 %, 54 %) | 42 % | 8 / 13 / 16.7 | | | | | |
| 7 (reached 7/20) | sentry_turret | 6 | 3.65 / 3.73 | 5.05 / 15.38 | 1 (1, 1) | 8 % (47 %, 21 %) | 54 % | 1.1 / 3.4 / 11.4 | | | | | |
| 7 (reached 7/20) | swat | 15 | 0.55 / 3.7 | 1.27 / 6.2 | 1 (1, 1) | 38 % (92 %, 91 %) | 86 % | 4.9 / 11.7 / 16.5 | | | | | |
| **7** (reached 7/20) | **all ranged** | 69 | 0.65 / 3.73 | 1.58 / 8.78 | 11 (10, 9) | 32 % (80 %, 76 %) | 66 % | 1.1 / 9.4 / 14 | 0.88 (5) | 5.5 | 77 % | 28.6 | 0 |
| **1-4, 6-7** | **all ranged** | 1062 | 0.68 / 2.47 | 1.67 / 4.9 | 229 (207, 197) | 40 % (88 %, 86 %) | 70 % | 4.9 / 8.9 / 12.9 | 1.21 (8) | 6.4 | 77 % | 20.3 | 2 |

Melee (reported apart):

| wave | archetype | n | never swung | swings | clear-line s |
| --- | --- | --- | --- | --- | --- |
| 3 | riot_cop | 57 | 14 | 82 | 294.6 |
| 4 | riot_cop | 53 | 30 | 33 | 147.2 |
| 6 | riot_cop | 9 | 4 | 17 | 52.7 |
| 6 | robot_thug | 14 | 1 | 22 | 78.3 |
| 7 | riot_cop | 10 | 4 | 9 | 30.9 |
| 7 | robot_thug | 10 | 3 | 13 | 57.1 |

Waves reached: 1: 20/20, 2: 20/20, 3: 20/20, 4: 20/20, 5: 20/20, 6: 9/20, 7: 7/20. Rivet shots probe = run result on 116/116 wave rows.


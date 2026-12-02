# Foes waiting (n31)

Measured at live tree, gauntlet --controls=wheel --pick=greedy --waves=4.

react = seconds from a first clear line to Rivet (inside the weapon range, or at any distance) to the first round; idle share = enemy-seconds with a clear line inside the weapon range and not engaged / those enemy-seconds, where engaged = a round within the last burst + cooldown + 0.1 s of the weapon it fires, a wind-up, a burst or the FoeGait settle window; strict = the old rule (no round, wind-up or burst this tick), over every clear-line second and inside the range; pressing share = wave seconds with >= 3 ranged alive where engaged + advancing (TRAVEL or legacy, > 0.5 m/s toward Rivet, or walking to a spot inside attack_m with a clear line) >= max(3, ceil(ranged alive / 3)); token share = enemy-seconds holding a squad shooting token / enemy-seconds alive. Wave 5 (the stomp) is measured in waiting.json but left out of this table and the totals.

## average (20 seeds: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20)

| wave | archetype | n | react in range p50 / p90 s | react any dist p50 / p90 s | never fired (clear line, in range) | idle share (strict: any, in range) | token share | shot dist p10 / p50 / p90 m | firing / s mean (max) | ranged alive | pressing share | dmg taken mean | deaths |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | patrol_cop | 260 | 0.28 / 1.37 | 1.42 / 4.1 | 10 (7, 6) | 10 % (82 %, 79 %) | 87 % | 3.4 / 8.3 / 12.2 | | | | | |
| **1** | **all ranged** | 260 | 0.28 / 1.37 | 1.42 / 4.1 | 10 (7, 6) | 10 % (82 %, 79 %) | 87 % | 3.4 / 8.3 / 12.2 | 2.75 (10) | 7.5 | 94 % | 21.2 | 0 |
| 2 | patrol_cop | 280 | 0.28 / 0.55 | 1.28 / 3.02 | 19 (14, 13) | 11 % (82 %, 79 %) | 86 % | 3.3 / 8.5 / 12.4 | | | | | |
| **2** | **all ranged** | 280 | 0.28 / 0.55 | 1.28 / 3.02 | 19 (14, 13) | 11 % (82 %, 79 %) | 86 % | 3.3 / 8.5 / 12.4 | 2.79 (11) | 7.6 | 95 % | 20.3 | 0 |
| 3 | contractor | 42 | 0.27 / 0.38 | 1.17 / 3.55 | 1 (1, 0) | 8 % (84 %, 82 %) | 98 % | 4.1 / 7.9 / 13 | | | | | |
| 3 | patrol_cop | 46 | 0.3 / 1.47 | 1.6 / 3.65 | 2 (0, 0) | 13 % (81 %, 78 %) | 90 % | 3.1 / 7.1 / 11.8 | | | | | |
| 3 | rocket_trooper | 38 | 0.83 / 2.42 | 1.47 / 3.47 | 8 (8, 8) | 36 % (65 %, 63 %) | 64 % | 8.4 / 11.4 / 17.6 | | | | | |
| 3 | swat | 49 | 0.27 / 2.72 | 0.88 / 3.12 | 5 (5, 5) | 15 % (84 %, 83 %) | 98 % | 3.6 / 8.7 / 18.9 | | | | | |
| **3** | **all ranged** | 175 | 0.3 / 2.1 | 1.3 / 3.65 | 16 (14, 13) | 18 % (78 %, 76 %) | 88 % | 3.5 / 8.2 / 14.9 | 2.05 (8) | 5.4 | 89 % | 29.2 | 1 |
| 4 (reached 19/20) | contractor | 43 | 0.27 / 0.33 | 0.93 / 2.43 | 3 (2, 1) | 9 % (85 %, 83 %) | 98 % | 4.3 / 8.2 / 13.6 | | | | | |
| 4 (reached 19/20) | patrol_cop | 46 | 0.28 / 1.82 | 1.45 / 2.42 | 3 (2, 0) | 14 % (82 %, 80 %) | 95 % | 3.6 / 8.2 / 12 | | | | | |
| 4 (reached 19/20) | rocket_trooper | 44 | 1.32 / 12.73 | 1.9 / 12.73 | 9 (9, 9) | 37 % (63 %, 62 %) | 54 % | 7.9 / 10.7 / 15.1 | | | | | |
| 4 (reached 19/20) | swat | 53 | 0.32 / 2.05 | 0.83 / 4.05 | 6 (5, 5) | 17 % (87 %, 86 %) | 98 % | 4.7 / 9.2 / 17.7 | | | | | |
| **4** (reached 19/20) | **all ranged** | 186 | 0.32 / 2.2 | 1.32 / 3.95 | 21 (18, 15) | 21 % (78 %, 77 %) | 84 % | 4.4 / 8.8 / 14.5 | 2.14 (8) | 6.6 | 92 % | 37.5 | 3 |
| 6 | not reached (0/20 seeds) | | | | | | | | | | | | |
| 7 | not reached (0/20 seeds) | | | | | | | | | | | | |
| **1-4, 6-7** | **all ranged** | 901 | 0.28 / 1.55 | 1.33 / 3.68 | 66 (53, 47) | 15 % (80 %, 78 %) | 86 % | 3.7 / 8.5 / 13.1 | 2.43 (11) | 6.8 | 93 % | 26.9 | 4 |

Melee (reported apart):

| wave | archetype | n | never swung | swings | clear-line s |
| --- | --- | --- | --- | --- | --- |
| 3 | riot_cop | 57 | 13 | 84 | 365.2 |
| 4 | riot_cop | 49 | 9 | 138 | 412.6 |

Waves reached: 1: 20/20, 2: 20/20, 3: 20/20, 4: 19/20, 5: 0/20, 6: 0/20, 7: 0/20. Rivet shots probe = run result on 79/79 wave rows.


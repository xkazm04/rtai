# Foes waiting (n31)

Measured at 1e1d30af817ae2916dd8c24731462a92908274b8, gauntlet --controls=wheel --pick=greedy --waves=4.

react = seconds from a first clear line to Rivet (inside the weapon range, or at any distance) to the first round; idle share = enemy-seconds with a clear line inside the weapon range and not engaged / those enemy-seconds, where engaged = a round within the last burst + cooldown + 0.1 s of the weapon it fires, a wind-up, a burst or the FoeGait settle window; strict = the old rule (no round, wind-up or burst this tick), over every clear-line second and inside the range; pressing share = wave seconds with >= 3 ranged alive where engaged + advancing (TRAVEL or legacy, > 0.5 m/s toward Rivet, or walking to a spot inside attack_m with a clear line) >= max(3, ceil(ranged alive / 3)); token share = enemy-seconds holding a squad shooting token / enemy-seconds alive. Wave 5 (the stomp) is measured in waiting.json but left out of this table and the totals.

## average (20 seeds: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20)

| wave | archetype | n | react in range p50 / p90 s | react any dist p50 / p90 s | never fired (clear line, in range) | idle share (strict: any, in range) | token share | shot dist p10 / p50 / p90 m | firing / s mean (max) | ranged alive | pressing share | dmg taken mean | deaths |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | patrol_cop | 260 | 0.63 / 1.73 | 1.77 / 4.23 | 39 (38, 37) | 33 % (89 %, 87 %) | 80 % | 5.3 / 8.6 / 11.6 | | | | | |
| **1** | **all ranged** | 260 | 0.63 / 1.73 | 1.77 / 4.23 | 39 (38, 37) | 33 % (89 %, 87 %) | 80 % | 5.3 / 8.6 / 11.6 | 1.7 (9) | 7 | 79 % | 11.6 | 0 |
| 2 | patrol_cop | 280 | 0.62 / 1.67 | 1.67 / 3.83 | 45 (40, 39) | 32 % (88 %, 86 %) | 82 % | 5.9 / 8.8 / 11.7 | | | | | |
| **2** | **all ranged** | 280 | 0.62 / 1.67 | 1.67 / 3.83 | 45 (40, 39) | 32 % (88 %, 86 %) | 82 % | 5.9 / 8.8 / 11.7 | 1.79 (10) | 7.3 | 81 % | 11.5 | 0 |
| 3 | contractor | 42 | 0.5 / 1.82 | 2.07 / 4.45 | 3 (2, 2) | 28 % (90 %, 89 %) | 95 % | 4.9 / 8.6 / 12.8 | | | | | |
| 3 | patrol_cop | 46 | 0.62 / 4.08 | 1.65 / 5.93 | 5 (4, 4) | 33 % (88 %, 87 %) | 86 % | 5.7 / 8.8 / 11.7 | | | | | |
| 3 | rocket_trooper | 38 | 1.15 / 3.47 | 1.63 / 4.53 | 8 (8, 8) | 35 % (65 %, 64 %) | 59 % | 8.5 / 11.9 / 16.4 | | | | | |
| 3 | swat | 49 | 0.5 / 3.92 | 1.23 / 4.75 | 8 (7, 7) | 42 % (91 %, 91 %) | 97 % | 4.6 / 7.6 / 16.8 | | | | | |
| **3** | **all ranged** | 175 | 0.7 / 3.53 | 1.6 / 5.22 | 24 (21, 21) | 35 % (84 %, 83 %) | 85 % | 5 / 8.9 / 14.7 | 1.18 (8) | 5.3 | 83 % | 28.3 | 1 |
| 4 (reached 19/20) | contractor | 43 | 0.63 / 2.93 | 1.8 / 4.33 | 3 (3, 3) | 31 % (91 %, 90 %) | 94 % | 5.6 / 9.5 / 13.1 | | | | | |
| 4 (reached 19/20) | patrol_cop | 46 | 0.77 / 4.3 | 2.2 / 5.97 | 8 (7, 7) | 36 % (89 %, 87 %) | 86 % | 5.4 / 8.6 / 11.8 | | | | | |
| 4 (reached 19/20) | rocket_trooper | 44 | 1.42 / 4.8 | 2.17 / 4.8 | 11 (9, 9) | 40 % (68 %, 67 %) | 51 % | 8.4 / 11.7 / 16.9 | | | | | |
| 4 (reached 19/20) | swat | 53 | 0.53 / 3.7 | 1.25 / 3.78 | 13 (12, 12) | 36 % (91 %, 90 %) | 97 % | 5.2 / 10.5 / 16.6 | | | | | |
| **4** (reached 19/20) | **all ranged** | 186 | 0.78 / 3.9 | 1.8 / 4.98 | 35 (31, 31) | 36 % (85 %, 84 %) | 83 % | 5.5 / 9.7 / 14.9 | 1.51 (9) | 6.2 | 85 % | 28.6 | 2 |
| 6 | not reached (0/20 seeds) | | | | | | | | | | | | |
| 7 | not reached (0/20 seeds) | | | | | | | | | | | | |
| **1-4, 6-7** | **all ranged** | 901 | 0.65 / 2.58 | 1.7 / 4.58 | 143 (130, 128) | 34 % (87 %, 85 %) | 82 % | 5.4 / 8.9 / 13 | 1.51 (10) | 6.4 | 82 % | 19.9 | 3 |

Melee (reported apart):

| wave | archetype | n | never swung | swings | clear-line s |
| --- | --- | --- | --- | --- | --- |
| 3 | riot_cop | 57 | 8 | 130 | 453.9 |
| 4 | riot_cop | 49 | 13 | 101 | 363.3 |

Waves reached: 1: 20/20, 2: 20/20, 3: 20/20, 4: 19/20, 5: 0/20, 6: 0/20, 7: 0/20. Rivet shots probe = run result on 79/79 wave rows.


# Default foe signatures in the gauntlet

**MISS.** The 19 completed runs account for 1450.61 HP of damage in waves 1–4. Dividing that sum by all 20 seeds gives a lower bound of **72.53 HP**, already above the **71.18 HP** rail (71.2 rounded). The rail is 115% of the original 20-seed base mean of 61.89 HP (SD 22.94).

Seed 14 froze on wave 3 at tick 6463 on both attempts. The last damage or enemy entry was at tick 2863. The runner wrote a partial kind tally through tick 6464 and suppressed the result file. This leaves the exact 20-seed mean, SD and paired change unmeasured. With `--foe-sig=none` the same seed produced the byte-identical base result (SHA-256 `4f82dfbdbc145cf95acf9bb4b754b9da1e1a27e6249d79b3ef3c3d86a6cf0a7e`). [First attempt](on/runs/average-14.attempt-1.txt) · [Repeat](on/runs/average-14.attempt-2.txt) · [Off result](../base/runs/average-14.result.json)

The average bot played seeds 1–20 at commit `a8114c6f7` with greedy picks, wheel controls, a ten-wave limit and the shipped roster. Seeds 1–3 also recorded tracks. Each paired observation sums Rivet’s damage taken through wave 4 or death. Seed 17 ended with a rocket death in wave 3, so its recorded total includes waves 1–3. All standard deviations below use the sample denominator (n − 1). [Base runs](../base/runs/) · [Flipped runs](on/runs/)

On seed 3 the robot gunner spent 14.51% of its living ticks in its tell, up from 0.37% on the same base seed. The live gauntlet roster test also checks each selected kind, the 0.9 shooter share, sticky cover and the explicit off arm. [Seed 3](on/runs/average-3.json)

| Waves 1–4 damage, 19 matched seeds (HP) | Mean | SD |
| --- | ---: | ---: |
| Base | 60.12 | 22.11 |
| Flip | 76.35 | 35.48 |
| Paired change (flip − base) | +16.23 | 37.25 |

| Seed | Base HP | Flip HP | Change HP |
| ---: | ---: | ---: | ---: |
| 1 | 72.20 | 30.45 | -41.74 |
| 2 | 29.39 | 34.24 | +4.85 |
| 3 | 26.40 | 28.63 | +2.23 |
| 4 | 63.40 | 72.58 | +9.18 |
| 5 | 100.95 | 92.76 | -8.19 |
| 6 | 69.17 | 65.20 | -3.97 |
| 7 | 62.40 | 64.30 | +1.90 |
| 8 | 76.93 | 62.95 | -13.98 |
| 9 | 83.67 | 72.48 | -11.19 |
| 10 | 32.40 | 124.65 | +92.25 |
| 11 | 49.20 | 174.50 | +125.30 |
| 12 | 52.52 | 66.35 | +13.83 |
| 13 | 58.47 | 79.37 | +20.90 |
| 14 | 95.68 | Froze in wave 3 | — |
| 15 | 49.20 | 82.97 | +33.77 |
| 16 | 30.00 | 52.88 | +22.88 |
| 17 | 88.46 | 101.20 | +12.74 |
| 18 | 65.85 | 74.25 | +8.40 |
| 19 | 89.20 | 119.31 | +30.11 |
| 20 | 42.38 | 51.52 | +9.15 |

## Per-kind behaviour

Each cell reads base (20 complete runs) → flip (19 complete runs plus seed 14 through its freeze). The flip pool includes all observed living ticks, including the stalled interval in wave 3. Flee through hold show the percentage of living ticks ± between-seed SD in percentage points. Side is the percentage of ticks spent moving sideways. [Base table](../base/kinds.md) · [Flipped measurements](on/kinds.json)

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 745 → 710 | 6402 → 6187 | 12 ±2 → 12 ±2 | 0 ±0 → 0 ±0 | 8 ±2 → 8 ±2 | 2 ±2 → 1 ±2 | 0 ±0 → 0 ±0 | 46 ±5 → 47 ±4 | 29 ±4 → 30 ±4 | 3 ±1 → 3 ±1 | 8 → 9 | 4.3/8.8/19.3 → 4.3/8.8/19.3 | 2.25 (621 of 745) → 2.25 (596 of 710) | 0.38 → 0.37 | 6.16 → 5.93 | 7.7 → 7.7 | claw 396, pistol 197, ghost 73, rifle 18, deploy_dent 17, deploy_ohm 17, machine_pistol 7, plasma_rifle 5, gatling 3, rocket_launcher 2, burn 1 → claw 399, pistol 195, ghost 60, deploy_dent 17, rifle 10, machine_pistol 9, deploy_ohm 6, ohm_bolt 3, gloria 1, rocket_launcher 1 | 1.4 → 1.4 |
| swat | 169 → 152 | 1407 → 1342 | 1 ±2 → 2 ±2 | 0 ±0 → 0 ±0 | 6 ±2 → 7 ±2 | 2 ±4 → 2 ±4 | 0 ±1 → 11 ±8 | 48 ±12 → 30 ±13 | 36 ±10 → 23 ±12 | 6 ±5 → 26 ±10 | 10 → 7 | 4.8/10.8/20.3 → 4.3/9.8/19.8 | 1.78 (129 of 169) → 1.55 (116 of 152) | 0.62 → 0.63 | 10.09 → 9.21 | 7.5 → 7.2 | claw 50, ghost 41, rifle 25, pistol 22, deploy_ohm 7, machine_pistol 6, deploy_dent 5, gatling 4, plasma_rifle 3, rocket_launcher 2, flamethrower 1, burn 1 → claw 54, ghost 36, rifle 18, pistol 18, deploy_ohm 8, deploy_dent 5, machine_pistol 4, rocket_launcher 3, gatling 1 | 6.1 → 4.0 |
| rocket_trooper | 161 → 135 | 1381 → 1387 | 0 ±0 → 0 ±0 | 23 ±5 → 26 ±6 | 0 ±0 → 0 ±0 | 0 ±0 → 0 ±0 | 0 ±0 → 0 ±0 | 25 ±11 → 23 ±10 | 29 ±8 → 28 ±9 | 22 ±5 → 22 ±9 | 12 → 12 | 5.8/10.8/19.8 → 5.8/11.3/18.8 | 2.05 (114 of 161) → 2.22 (94 of 135) | 0.19 → 0.20 | 33.01 → 36.33 | 8.3 → 7.9 | claw 63, ghost 36, pistol 21, rifle 7, machine_pistol 6, gatling 6, deploy_ohm 5, deploy_dent 3, rocket_launcher 3, gloria 2, plasma_rifle 1, ohm_bolt 1, flamethrower 1, burn 1 → claw 60, ghost 23, pistol 20, machine_pistol 8, deploy_ohm 6, rocket_launcher 5, deploy_dent 3, gloria 3, rifle 3 | 6.1 → 4.5 |
| contractor | 159 → 147 | 1379 → 1195 | 4 ±3 → 3 ±4 | 0 ±0 → 0 ±0 | 6 ±2 → 6 ±2 | 3 ±6 → 2 ±3 | 0 ±0 → 13 ±8 | 51 ±8 → 39 ±11 | 31 ±8 → 20 ±7 | 4 ±3 → 17 ±8 | 12 → 13 | 4.3/9.3/19.8 → 3.8/9.3/20.8 | 2.30 (128 of 159) → 2.35 (114 of 147) | 0.62 → 0.58 | 11.41 → 10.37 | 7.8 → 7.5 | claw 48, ghost 47, rifle 23, pistol 10, deploy_ohm 9, deploy_dent 6, machine_pistol 5, burn 2, rocket_launcher 2 → ghost 47, claw 47, rifle 13, pistol 10, deploy_ohm 9, machine_pistol 6, deploy_dent 4, rocket_launcher 3, gloria 2, gatling 1, ohm_bolt 1 | 6.1 → 4.6 |
| riot_cop | 192 → 155 | 1197 → 1444 | 0 ±0 → 0 ±1 | 10 ±5 → 8 ±5 | 0 ±0 → 0 ±0 | 0 ±0 → 0 ±0 | 0 ±0 → 0 ±0 | 82 ±9 → 59 ±17 | 6 ±4 → 16 ±7 | 2 ±1 → 17 ±18 | 5 → 8 | 1.3/6.8/21.3 → 1.8/4.8/19.3 | 5.15 (102 of 192) → 5.78 (82 of 155) | 0.17 → 0.13 | 8.70 → 6.46 | 5.2 → 6.1 | claw 78, ghost 43, pistol 20, rifle 13, deploy_dent 10, machine_pistol 7, deploy_ohm 5, burn 5, gatling 3, flamethrower 2, rocket_launcher 2, gloria 1 → claw 57, ghost 37, pistol 21, machine_pistol 8, deploy_dent 8, rifle 7, deploy_ohm 7, ohm_bolt 2, rocket_launcher 1 | 1.6 → 1.7 |
| sentry_turret | 48 → 45 | 722 → 663 | 0 ±0 → 0 ±0 | 33 ±14 → 38 ±17 | 9 ±6 → 12 ±9 | 0 ±0 → 0 ±0 | 0 ±0 → 0 ±0 | 0 ±0 → 0 ±0 | 0 ±0 → 1 ±0 | 57 ±20 → 49 ±27 | 0 → 0 | 1.3/15.3/24.3 → 1.3/12.3/23.8 | 6.05 (35 of 48) → 5.43 (32 of 45) | 1.08 → 1.54 | 48.27 → 68.28 | 16.1 → 14.2 | claw 23, gatling 4, machine_pistol 2, burn 2, ghost 2, pistol 2, deploy_kerf 2, plasma_rifle 1, deploy_ohm 1 → claw 23, machine_pistol 6, pistol 3, deploy_kerf 2, deploy_dent 1, gloria 1, gatling 1, ghost 1, deploy_ohm 1 | 1.1 → 1.1 |
| robot_gunner | 52 → 36 | 587 → 383 | 0 ±0 → 0 ±0 | 0 ±0 → 17 ±5 | 0 ±0 → 7 ±3 | 0 ±0 → 0 ±0 | 0 ±0 → 0 ±0 | 57 ±14 → 31 ±13 | 32 ±10 → 14 ±6 | 10 ±8 → 31 ±5 | 9 → 10 | 5.3/10.8/21.3 → 4.8/12.8/20.8 | 3.32 (43 of 52) → 4.37 (27 of 36) | 0.21 → 0.65 | 11.33 → 7.26 | 9.3 → 11.0 | ghost 12, claw 8, pistol 7, gatling 4, deploy_ohm 3, gloria 3, plasma_rifle 2, machine_pistol 2, deploy_kerf 2, rocket_launcher 2, rifle 1 → claw 10, ghost 7, pistol 6, machine_pistol 4, gloria 3, deploy_kerf 2, deploy_ohm 2, deploy_dent 1 | 6.7 → 5.3 |
| robot_thug | 55 → 44 | 534 → 413 | 0 ±0 → 0 ±0 | 12 ±5 → 14 ±7 | 0 ±0 → 0 ±0 | 0 ±0 → 0 ±0 | 0 ±0 → 0 ±0 | 76 ±10 → 74 ±9 | 9 ±5 → 8 ±3 | 3 ±3 → 4 ±4 | 5 → 9 | 1.8/6.3/21.8 → 1.8/5.8/21.3 | 6.52 (37 of 55) → 5.72 (32 of 44) | 0.12 → 0.16 | 11.98 → 8.52 | 9.7 → 9.0 | claw 15, ghost 14, pistol 9, gatling 4, machine_pistol 3, deploy_ohm 2, burn 2, gloria 2, plasma_rifle 1 → claw 15, pistol 10, ghost 6, machine_pistol 3, deploy_dent 2, deploy_ohm 2, gloria 2, rocket_launcher 2, rifle 1, ohm_bolt 1 | 1.8 → 1.6 |
| war_machine | 25 → 22 | 492 → 404 | 0 ±0 → 0 ±0 | 36 ±1 → 37 ±1 | 1 ±0 → 1 ±0 | 0 ±0 → 0 ±0 | 0 ±0 → 0 ±0 | 12 ±5 → 10 ±4 | 7 ±4 → 8 ±5 | 44 ±5 → 44 ±6 | 0 → 0 | 0.8/4.3/13.3 → 0.8/3.8/14.8 | 3.75 (25 of 25) → 3.73 (22 of 22) | 0.40 → 0.41 | 205.04 → 241.74 | 18.8 → 19.8 | claw 9, ghost 2, gatling 2, plasma_rifle 1 → claw 8, plasma_rifle 1, gatling 1, ghost 1 | 1.0 → 1.2 |
| shield_robot | 16 → 7 | 305 → 141 | 0 ±0 → 0 ±0 | 8 ±8 → 11 ±7 | 2 ±3 → 3 ±3 | 0 ±0 → 0 ±0 | 0 ±0 → 0 ±0 | 60 ±6 → 67 ±13 | 13 ±12 → 4 ±3 | 17 ±9 → 15 ±11 | 4 → 2 | 1.3/6.8/18.3 → 1.8/6.8/18.8 | 10.22 (9 of 16) → 12.87 (5 of 7) | 0.09 → 0.13 | 50.91 → 70.31 | 18.5 → 22.6 | burn 4, gatling 3, flamethrower 1, ghost 1, claw 1, rocket_launcher 1 → plasma_rifle 3, claw 1, rocket_launcher 1 | 6.0 → 6.4 |

### Largest changes in behaviour share

- robot_gunner close moved from 57.05% to 30.97% (-26.08 percentage points).
- riot_cop close moved from 81.75% to 58.85% (-22.90 percentage points).
- robot_gunner hold moved from 10.21% to 30.77% (+20.56 percentage points).

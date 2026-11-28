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

## Round 2

Three riot cops kept routing to formation slots blocked by the wave 3 planter while Rivet was out of sight. The old blocked-slot branch in `FoeSigWall.velocity` kept the slot as the route destination on every attempt. At tick 6463 all three were in ENGAGE without sight or a token, with Rivet at (113.34, 5.42) on the other side of the planter. Across the last 3,462 ticks, none released a strike or moved more than 0.15 m along either axis. [Seed 14 trace and geometry](seed14-stall.txt) · [Blocked-slot branch](../../../../../project/features/combat/squad/foe_sig_wall.gd#L75)

Each of the five signatures cleared wave 3 alone on seed 14. The final observer ticks were 3,444 for riot cop, 3,127 for contractor and 3,295 each for thug, SWAT and gunner. Enabling only riot cop and contractor reproduced the full default's freeze at tick 6463 and its entire partial kind tally.

Fix `2169754dc` routes a cop toward Rivet when both the slot and sight are blocked. The GUT regression uses the planter, kerb, three cops and a stationary Rivet. The old code left Rivet at 100 HP after 600 ticks. The fix landed a baton hit within that window, and all seven riot-wall tests passed. Seed 14 then cleared wave 3 in 9.05 s and ended at tick 8008 with a sentry-turret death in wave 7. Seed 1 with `--foe-sig=none` matched the archived ten-wave-limit result byte for byte (SHA-256 `79edd0b51efe5bfad0fd96bcc01a55ebdbe195910a6fb59385a43c4c8c86d91d`). [Regression test](../../../../../project/tests/unit/test_foe_sig_wall.gd#L98) · [Seed 14 result](on2/runs/average-14.result.json) · [Seed 1 base result](../base/runs/average-1.result.json)

### Which kinds dealt the extra damage?

The original per-kind table pools whole runs. To isolate waves 1–4, the same observer replayed base (`--foe-sig=none`) and the original five signatures with a four-wave cap. Every recorded wave matched its archived ten-wave-limit counterpart on the 19 paired seeds. The b23 seed 14 replay matched its archived frozen tally and is excluded on both sides. The HP below are sums of each run's `damage_to_rivet`, equivalent to unrounded damage/min × living minutes. [Per-seed HP and living ticks](round2-attribution.csv) · [Original flip runs](on/runs/) · [Base runs](../base/runs/)

| Kind | Base HP | b23 HP | Change across 19 seeds | Change per seed |
| --- | ---: | ---: | ---: | ---: |
| Rocket trooper | 254.32 | 535.38 | +281.06 | +14.79 |
| Riot cop | 117.60 | 139.20 | +21.60 | +1.14 |
| Patrol cop | 512.36 | 532.40 | +20.04 | +1.05 |
| SWAT | 128.36 | 126.02 | −2.34 | −0.12 |
| Contractor | 130.76 | 117.62 | −13.14 | −0.69 |

Rocket troopers accounted for the largest increase. Their signature was already off. Riot cop had the largest increase among the five enabled signatures. Robot thugs and gunners did not spawn in these waves. The observer recorded zero unattributed HP. On base seed 6 its whole-run HP-drop tally is 1.20 HP higher than the gauntlet's sum of wave damage. The rail below uses the gauntlet's `waves[].damage_taken` throughout.

### Twenty-seed rail after the fix

**Both arms missed 71.2 HP.** All 40 runs produced a result on the first attempt. Each row sums Rivet's damage from wave 1 through wave 4 or death, with greedy picks, wheel controls and a ten-wave limit. Differences use the same seed in both arms. SD is the sample standard deviation across seeds. [Fixed default runs](on2/runs/) · [Runs with the riot-cop signature disabled](minus_riot_cop/runs/) · [Base rail](../base/rail.md)

| Arm, seeds 1–20 | Mean HP | SD | Mean paired change vs base | Paired SD |
| --- | ---: | ---: | ---: | ---: |
| Base | 61.89 | 22.94 | — | — |
| Fixed default | 75.50 | 32.63 | +13.61 | 36.79 |
| Fixed default minus riot cop | 75.49 | 35.18 | +13.60 | 29.06 |

Disabling the riot-cop signature changed the mean by −0.007 HP versus the fixed default (paired SD 37.65). Seed 11 took 100.28 HP less with the signature disabled, while seed 19 took 100.84 HP more. The default retains all five signatures.

| Seed | Base HP | Fixed HP | Fixed − base | Minus riot HP | Minus riot − base |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 72.20 | 31.30 | -40.90 | 33.70 | -38.50 |
| 2 | 29.39 | 48.64 | 19.25 | 29.39 | 0.00 |
| 3 | 26.40 | 44.59 | 18.19 | 32.40 | 6.00 |
| 4 | 63.40 | 72.58 | 9.18 | 70.80 | 7.40 |
| 5 | 100.95 | 119.62 | 18.68 | 157.20 | 56.25 |
| 6 | 69.17 | 102.97 | 33.79 | 86.46 | 17.29 |
| 7 | 62.40 | 77.50 | 15.10 | 70.30 | 7.90 |
| 8 | 76.93 | 62.95 | -13.98 | 57.15 | -19.78 |
| 9 | 83.67 | 78.20 | -5.48 | 108.38 | 24.71 |
| 10 | 32.40 | 100.58 | 68.18 | 97.66 | 65.26 |
| 11 | 49.20 | 174.50 | 125.30 | 74.22 | 25.02 |
| 12 | 52.52 | 66.35 | 13.83 | 48.92 | -3.60 |
| 13 | 58.47 | 61.81 | 3.34 | 47.09 | -11.38 |
| 14 | 95.68 | 69.22 | -26.46 | 78.90 | -16.77 |
| 15 | 49.20 | 70.40 | 21.20 | 105.60 | 56.40 |
| 16 | 30.00 | 52.88 | 22.88 | 71.13 | 41.13 |
| 17 | 88.46 | 101.20 | 12.74 | 101.20 | 12.74 |
| 18 | 65.85 | 81.79 | 15.94 | 45.60 | -20.25 |
| 19 | 89.20 | 41.36 | -47.84 | 142.20 | 53.00 |
| 20 | 42.38 | 51.52 | 9.15 | 51.52 | 9.15 |

## Round 3 (rockets)

**The altered fights leave rocket packs alive longer, giving them more volleys at a moving Rivet.** Across 20 seeds the fixed default added 280.73 living trooper-seconds and 54 launches. At the base firing rate, that extra living time accounts for 48.8 of the 54 launches. Hits increased by 23, including 17 against a Rivet who was moving at release. Rocket damage rose from 305.95 to 516.75 HP (+10.54 HP per seed, paired SD 27.74). Round 2’s 254.32 and 535.38 HP compared the earlier flip on 19 seeds, excluding seed 14.

| Waves 1–4, seeds 1–20 | Base | Fixed default |
| --- | ---: | ---: |
| Rockets released | 129 | 183 |
| Damaging hits / releases | 41/129 (31.78%) | 64/183 (34.97%) |
| Still releases / all releases | 8/129 (6.20%) | 18/183 (9.84%) |
| Hits at a still / moving Rivet | 4 / 37 | 10 / 54 |
| Mean Rivet speed at release (m/s) | 4.64 | 3.55 |
| Mean trooper distance at release (m) | 12.43 | 12.07 |
| Troopers observed / deaths | 85 / 85 | 83 / 81 |
| Mean observed life / median completed life (s) | 8.73 / 8.42 | 12.33 / 9.78 |
| Mean troopers alive at release / highest simultaneous count | 2.52 / 6 | 3.05 / 6 |
| Releases per living trooper-second | 0.174 | 0.179 |
| Rocket HP per damaging hit | 7.46 | 8.07 |
| Potentially ready without a token, end-of-tick samples | 650/44,540 (1.46%) | 625/61,384 (1.02%) |
| Ranged holders at release, summed by kind | Rocket 263, patrol 258, SWAT 249, contractor 184 | Rocket 441, patrol 385, SWAT 252, contractor 173 |

Seed 11 supplied 37 of the 54 extra launches and 94.10 of the 210.80 extra rocket HP. Wave 4 contained six troopers in both arms. Base Rivet cleared it in 12.03 s with three rolls and took 2.40 HP from all enemies. Fixed-default Rivet took 51.38 s, rolled 32 times and lost 84.97 HP. The troopers fired 2 and 36 rockets in that wave respectively. Across the seed, six troopers died to the claw in each arm. [Base seed 11](../base/runs/average-11.result.json) · [Fixed seed 11](on2/runs/average-11.result.json) · [Release records](round3/releases.csv)

### Which signature changes rocket damage?

| Signature selection | Rocket HP, 10 seeds | HP/seed | Paired Δ HP/seed | Paired SD |
| --- | ---: | ---: | ---: | ---: | ---: |
| none | 147.83 | 14.78 | +0.00 | 0.00 |
| swat | 199.86 | 19.99 | +5.20 | 16.05 |
| contractor | 198.60 | 19.86 | +5.08 | 17.48 |
| riot_cop | 195.14 | 19.51 | +4.73 | 13.88 |
| robot_gunner | 147.83 | 14.78 | +0.00 | 0.00 |
| robot_thug | 147.83 | 14.78 | +0.00 | 0.00 |
| default | 210.93 | 21.09 | +6.31 | 20.18 |

All three kinds present in these waves raised mean rocket HP in isolation. Their lifts were within 0.48 HP per seed of one another, much smaller than the paired SDs. Neither robot type spawned, and each of its ten result files matched base byte for byte. The five individual effects do not add up to the combined result. SWAT had the largest measured lift, so the rail removes SWAT alone. [Rocket HP by seed and selection](round3/single-kind-rocket-hp.csv)

Seed 5 shows how this carries into a later wave. With only SWAT enabled, the two SWAT members held at track tick 2730 while their base counterparts closed. Rivet’s recorded path first differed at tick 2946. Both SWAT members had died by tick 3580. Wave 4 opened with five rocket troopers and zero SWAT in both arms, yet launches rose from 12 to 21 and hits from 4 to 6. Nine of the seed’s ten extra launches happened after the pair had gone. The SWAT signature holds a suppressor and moves its partner, and its token handoff transfers an existing token between those two members. Rivet’s bot chooses targets by threat and distance, then chases, strafes or evades according to their positions and tells. [Base track](../base/runs/average-5.tracks.json) · [SWAT-only track](../sig_pair/on3/runs/average-5.tracks.json) · [Pair movement](../../../../../project/features/combat/squad/foe_sig_pair.gd#L32) · [Token handoff](../../../../../project/features/combat/squad/foe_sig_pair.gd#L142) · [Target choice and movement](../../../../../project/features/gauntlet/bot/bot_brain.gd#L130) · [Evasion](../../../../../project/features/gauntlet/bot/bot_defence.gd#L129)

The contractor provides a matched release. On seed 9, troopers 31 and 33 fired at tick 3016 with identical distances, Rivet speed and token holders in base and contractor-only. The contractor held its firing position and shifted after its burst. Rivet’s tracks separated by tick 3036. Those two shots hit in base and missed with the shift, then six later wave-3 shots hit with the shift. Rocket HP across the seed rose from 21.27 to 61.23. The riot wall likewise changes its members’ destinations. The rocket path checks its own signature, locks a point from Rivet’s motion and applies blast falloff at impact. These observations support leaving the gameplay code and balance values as shipped. [Base track](../base/runs/average-9.tracks.json) · [Contractor-only track](../sig_shift/on/runs/average-9.tracks.json) · [Contractor shift](../../../../../project/features/combat/squad/foe_sig_shift.gd#L29) · [Riot slots](../../../../../project/features/combat/squad/foe_sig_wall.gd#L70) · [Rocket signature check](../../../../../project/features/combat/squad/foe_rocket.gd#L47) · [Rocket aim](../../../../../project/features/combat/squad/foe_rocket.gd#L123) · [Blast falloff](../../../../../project/features/combat/rivet_blast.gd#L32)

### Paired rocket measurements

Each cell reads base → fixed default. Still means speed below 0.5 m/s on the release tick, using the same velocity as the still-target experiment. Speed and distance are means across releases. Observed life divides all living trooper-ticks by 60 and by the observed trooper count. Two troopers were still alive when Rivet died on fixed-default seed 17. Peak counts include living troopers that never fired. [Seed totals and completed lifetimes](round3/seeds.csv) · [Individual releases, fighter IDs and token holders](round3/releases.csv)

| Seed | Hits/releases | Hit % | Still % | Speed (m/s) | Observed life (s) | Release distance (m) | Peak alive |
| ---: | --- | --- | --- | --- | --- | --- | --- |
| 1 | 5/12 → 4/5 | 41.7 → 80.0 | 0.0 → 0.0 | 4.9 → 5.9 | 7.0 → 4.8 | 11.3 → 11.7 | 4 → 4 |
| 2 | 1/4 → 1/1 | 25.0 → 100.0 | 0.0 → 0.0 | 6.0 → 6.7 | 5.1 → 5.6 | 10.4 → 12.9 | 2 → 2 |
| 3 | 0/3 → 1/4 | 0.0 → 25.0 | 33.3 → 0.0 | 1.6 → 4.7 | 6.0 → 6.7 | 13.8 → 10.6 | 5 → 5 |
| 4 | 2/6 → 4/5 | 33.3 → 80.0 | 33.3 → 40.0 | 5.4 → 4.5 | 10.7 → 9.4 | 10.3 → 11.0 | 2 → 2 |
| 5 | 5/14 → 8/27 | 35.7 → 29.6 | 14.3 → 7.4 | 6.0 → 2.9 | 14.6 → 25.9 | 13.0 → 12.4 | 5 → 5 |
| 6 | 3/7 → 4/5 | 42.9 → 80.0 | 0.0 → 0.0 | 4.7 → 4.1 | 12.2 → 9.2 | 11.1 → 10.6 | 1 → 1 |
| 7 | 1/4 → 1/4 | 25.0 → 25.0 | 0.0 → 0.0 | 3.7 → 4.0 | 7.3 → 5.8 | 12.4 → 12.0 | 1 → 1 |
| 8 | 3/5 → 3/11 | 60.0 → 27.3 | 40.0 → 18.2 | 2.6 → 3.8 | 4.5 → 8.1 | 12.5 → 11.8 | 2 → 2 |
| 9 | 5/11 → 4/10 | 45.5 → 40.0 | 0.0 → 0.0 | 6.2 → 5.0 | 11.0 → 11.4 | 10.9 → 11.4 | 4 → 4 |
| 10 | 0/4 → 1/2 | 0.0 → 50.0 | 0.0 → 0.0 | 4.3 → 4.2 | 9.6 → 11.4 | 14.2 → 13.2 | 2 → 2 |
| 11 | 0/3 → 10/40 | 0.0 → 25.0 | 0.0 → 5.0 | 4.0 → 3.2 | 7.8 → 32.2 | 17.0 → 12.7 | 6 → 6 |
| 12 | 1/2 → 2/2 | 50.0 → 100.0 | 0.0 → 0.0 | 8.7 → 6.5 | 3.8 → 6.2 | 11.7 → 10.7 | 2 → 2 |
| 13 | 1/6 → 3/7 | 16.7 → 42.9 | 0.0 → 57.1 | 3.4 → 2.1 | 7.3 → 7.9 | 16.4 → 11.8 | 2 → 2 |
| 14 | 5/11 → 4/6 | 45.5 → 66.7 | 9.1 → 16.7 | 4.0 → 5.8 | 9.3 → 5.9 | 13.1 → 13.1 | 2 → 2 |
| 15 | 0/1 → 1/3 | 0.0 → 33.3 | 0.0 → 66.7 | 2.0 → 0.4 | 3.2 → 10.2 | 18.4 → 13.1 | 3 → 3 |
| 16 | 0/10 → 3/16 | 0.0 → 18.8 | 0.0 → 0.0 | 2.5 → 3.1 | 9.8 → 13.9 | 12.6 → 12.9 | 6 → 6 |
| 17 | 3/9 → 5/12 | 33.3 → 41.7 | 0.0 → 8.3 | 4.2 → 4.0 | 14.2 → 14.9 | 13.4 → 12.1 | 2 → 2 |
| 18 | 1/3 → 2/3 | 33.3 → 66.7 | 0.0 → 33.3 | 2.2 → 2.6 | 8.6 → 9.5 | 12.2 → 11.5 | 1 → 1 |
| 19 | 2/7 → 2/11 | 28.6 → 18.2 | 0.0 → 0.0 | 5.2 → 3.4 | 11.7 → 9.4 | 10.3 → 9.9 | 3 → 3 |
| 20 | 3/7 → 1/9 | 42.9 → 11.1 | 0.0 → 11.1 | 6.7 → 2.2 | 6.5 → 9.0 | 11.9 → 11.8 | 3 → 3 |

The average bot used greedy picks and wheel controls on a four-wave copy of revision `b703a077b`. Every recorded wave in all 40 paired runs matched its archived ten-wave-limit counterpart. Each launch recorded the shooter before any later fighter stepped. The holder list includes the firing trooper, which surrenders its token immediately before launch. The ready-without-token proxy counts living, unstunned troopers with sight, range, zero cooldown, an available flight slot, and no outstanding tell or relocation. [Observer and replay command](round3/measure.mjs) · [Sampling code](round3/rocket_trace.gd.inc)

Each damaging blast was matched to its launched projectile and checked against the gauntlet’s hit counter. Two base rounds and one default round had no recorded burst by run end and count as launches with zero hits. Default seed 3 had four observed launches and three in the older end-of-tick tally. Trooper 44 launched and died at tick 2776. Its tracked replay reproduced the same result byte for byte. HP uses the Round 2 per-kind tally, which splits simultaneous tick damage across recorded causes. Unattributed HP was zero in both 20-seed arms. The riot-only run had 2.40 unattributed HP on seed 5, excluded from its rocket total. [Launch and death sampling](../../../../../project/dev/foes_n33/kind_tally.gd#L82) · [HP attribution](../../../../../project/dev/foes_n33/kind_damage.gd)

### Twenty-seed rail with SWAT disabled

**PASS at 71.02 HP.** The fixed default took 75.50 HP. Keeping the other four signatures reduced the mean by 4.48 HP (paired SD 24.21). The margin to 115% of the unrounded base mean was 0.15 HP. These are all-source wave totals from the ordinary results, summed through wave 4 or death. The average bot used greedy picks, wheel controls and a ten-wave limit. All 20 runs completed on their first attempt. [Leave-one-out results](round3/minus_swat/runs/) · [Per-seed rails](round3/rail.csv)

| Arm, seeds 1–20 | Mean HP | SD | Paired Δ vs base | Paired SD | Rail |
| --- | ---: | ---: | ---: | ---: | --- |
| base | 61.89 | 22.94 | +0.00 | 0.00 | PASS |
| default | 75.50 | 32.63 | +13.61 | 36.79 | MISS |
| minus riot cop | 75.49 | 35.18 | +13.60 | 29.06 | MISS |
| minus swat | 71.02 | 30.13 | +9.13 | 34.64 | PASS |

With SWAT disabled, 57 of 192 rockets hit (29.69%) for 395.02 HP, or 6.93 HP per hit. The full default landed 64 of 183 (34.97%) for 516.75 HP, or 8.07 HP per hit. Removing SWAT therefore accounts for 121.73 HP of the combined 210.80 HP increase on these seeds, even as the launch count rises by nine. This comparison establishes a SWAT contribution in the combined fight. The isolated lifts overlap, so adding them would overstate what removing individual signatures can recover. [Early rockets from the same rail runs](round3/rail-rockets.csv)

| Seed | Base HP | Fixed HP | Fixed Δ vs base | Minus SWAT HP | Minus SWAT Δ vs base |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 72.20 | 31.30 | -40.90 | 53.83 | -18.36 |
| 2 | 29.39 | 48.64 | +19.25 | 45.04 | +15.65 |
| 3 | 26.40 | 44.59 | +18.19 | 72.95 | +46.55 |
| 4 | 63.40 | 72.58 | +9.18 | 110.87 | +47.48 |
| 5 | 100.95 | 119.62 | +18.68 | 132.29 | +31.34 |
| 6 | 69.17 | 102.97 | +33.79 | 56.09 | -13.09 |
| 7 | 62.40 | 77.50 | +15.10 | 90.68 | +28.28 |
| 8 | 76.93 | 62.95 | -13.98 | 56.77 | -20.16 |
| 9 | 83.67 | 78.20 | -5.48 | 88.15 | +4.47 |
| 10 | 32.40 | 100.58 | +68.18 | 41.36 | +8.96 |
| 11 | 49.20 | 174.50 | +125.30 | 151.48 | +102.28 |
| 12 | 52.52 | 66.35 | +13.83 | 60.35 | +7.83 |
| 13 | 58.47 | 61.81 | +3.34 | 49.20 | -9.27 |
| 14 | 95.68 | 69.22 | -26.46 | 45.95 | -49.72 |
| 15 | 49.20 | 70.40 | +21.20 | 63.20 | +14.00 |
| 16 | 30.00 | 52.88 | +22.88 | 54.08 | +24.08 |
| 17 | 88.46 | 101.20 | +12.74 | 71.66 | -16.81 |
| 18 | 65.85 | 81.79 | +15.94 | 69.11 | +3.26 |
| 19 | 89.20 | 41.36 | -47.84 | 41.36 | -47.84 |
| 20 | 42.38 | 51.52 | +9.15 | 66.05 | +23.68 |

For a player, the longer fights leave time for a surviving pack to kneel and fire again while Rivet is still trying to reach it with the claw.

Mutation score is N/A. The investigation changed evidence instrumentation only. There was no gameplay fix or new GUT regression to mutate.

## Owner take

Seed 3, wave 7, average bot, wheel, `--pick-view`, 32 px/m, 30 s. Spawn: robot_thug 3, riot_cop 1, swat 3, robot_gunner 1, contractor 3 (all five flipped kinds; same counts at base). Both arms live (run hp end base 97, flipped 99). Wave 7 starts at tick 6947 (left, e4927ff3c) and 6361 (right, a449da904). Files in gtai-masters/n33/foes: `flip_play_wave7_{left,right,side}.mp4`, each 1920x1080, 60 fps, 30.000 s. Run from a clean worktree at a449da904 (the live tree's play_take.gd needed DodgePilot, absent from the left rev).

Contact sheet `play_take_frames.jpg`: 6 side-by-side frames at t=0,5,10,15,20,25 s (left base, right flipped).

Seen: both halves show the same mixed squad (blue SWAT/riot figures, tan contractors) fighting around Rivet in the road, the base half with the tonnage ghost (cyan) at t=0 and an upgrade picker ("Wave 7 cleared") at t=15 while the right half is still fighting, i.e. the flipped wave runs longer; the right half has more bodies/blood spread along the road by t=10-15 and the ghost reappears at t=20.

NOT seen: at 6 stills 5 s apart and this scale I could not identify any single signature (thug charge line, riot shield line, SWAT side runner, gunner aim line, contractor crossing) with a time. Needs the video watched or a 64 px/m still. Step 4 (64 px/m still, frames.json row first) was not done.

## Rail with rocket damage k

Weapon scope. `EnemyRoster.shipped` reads `enemies.json` and binds the rocket row to the trooper. `FoeRocketFlight.launch` uses `FoeAttacks.equip_round` for shot damage, the standalone `EnemyPit` reads the archetype weapon's damage for its shots, and `RivetBlast.burst` reads the row's splash damage through `EnemyRounds` and applies distance falloff.

Spawn scope. The gauntlet draws the tier-2 trooper from wave 3, and explicit developer encounters can request it. Quest 1's collect-call stage spawns ordinary guards and scripted bosses. The prologue groups in `prologue_stage.json` and the city arena's inherited squad mixes in `arena.json` contain no rocket troopers. The native city sim has no reference to the trooper or this table.

The average bot played seeds 1-20 with greedy picks, wheel controls and the shipped signatures. Each observation sums damage taken in waves 1-4 or through death. Paired differences subtract the same seed's unrounded Round 3 base, and both SD columns use the sample denominator. The two limits are a mean of at most 71.18 HP and a rocket hit share from 31.97% to 37.97%. [Round 3 per-seed base](round3/rail.csv)

| k (direct / splash) | Mean HP | SD | Paired change vs base | Paired SD | Launches | Hits | Rocket HP | Hit share | Verdict |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| 1.00 (32 / 20), Round 3 default | 75.50 | 32.63 | +13.61 | 36.79 | 183 | 64 | 516.75 | 34.97% | MISS on HP |
| 0.75 (24 / 15) | 72.62 | 31.91 | +10.72 | 37.57 | 211 | 81 | 460.94 | 38.39% | MISS on both |
| 0.65 (21 / 13) | 65.85 | 21.83 | +3.96 | 27.92 | 161 | 62 | 328.31 | 38.51% | MISS on hit share |

At `89c482dcb`, k=0.75 missed the damage limit by 1.44 HP and the upper hit-share limit by 0.42 percentage points. All 20 ordinary runs completed on their first attempt. The launch observer reproduced every result and kind tally byte for byte. Its per-seed hit counts matched the gauntlet's wave counters. The trooper's share of HP comes from the per-kind tally, with 0.00 HP unattributed across these seeds. [Per-seed pairs and rocket counts](rail_rocket_k0.75/rail.csv) / [Run results and launch traces](rail_rocket_k0.75/runs/)

Each rail uses a commit snapshot exported with a private Git index under this lane's `build/`. The ordinary pass runs `tools/gauntlet/kinds.mjs --seeds=20 --waves=4` in the snapshot. A second pass installs the Round 3 launch observer in that copy, so a trooper that dies during its firing tick still counts. [Round 3 observer](round3/rocket_trace.gd.inc) / [Snapshot and observer method](round3/measure.mjs)

**Final verdict at `e8498b132`: MISS on hit share.** Mean damage cleared the 71.18 HP limit by 5.33 HP. The 62 hits in 161 launches put hit share 3.54 percentage points above the full default's 34.97%, exceeding the allowed shift by 0.54 points. All 20 seeds completed on their first attempt. The observer reproduced every ordinary result and kind tally byte for byte, and each seed's hits matched the gauntlet's counter. Unattributed damage was 0.00 HP. [Per-seed pairs and rocket counts](rail_rocket_k0.65/rail.csv) / [Run results and launch traces](rail_rocket_k0.65/runs/)

Rivet gets the same warning and the trooper has the same firing cooldown, but a rocket that lands now costs about a third less health on these seeds (5.30 HP per hit against 8.07 in Round 3).

The only forced test update was `test_pressure_takes.gd`: the seed-1 steady circle survives the 10 s mark with 4.31 HP and falls at tick 686. Both final changed suites passed after the audio-driving test retried. The full suites passed with 4,772 tests at k=0.75 and 4,776 at k=0.65, with two skips each. No replay or tape digest needed re-pinning. The single native parity run at k=0.75 matched the previous digest `94b2865f7f17d778` bit for bit over 1,200 steps (40 checks, 3,502 floats) and caught the planted mutation at step 629.

Quest 1 replayed identically at k=0.65 with its existing hash `1111b382a4df6c875c9e75718faa4c281cbd340b947ab5905982691691f8bbb2` (19,109 ticks, 49 kills, 64 shots). The city replay and 60 s replay scenarios also passed.

## Six signatures

The average bot played seeds 1-20 with greedy picks, wheel controls and a ten-wave limit at switch commit `7b9285e7f`. All 20 runs finished on the first attempt. The bot died in 17 runs and cleared wave 10 in three. Three waves triggered the timer that starts an overlapping wave. Every run reached a terminal state before the simulation tick limit. [Per-seed results](on6/runs/)

| Measure | Result | Sample |
| --- | ---: | --- |
| Median wave reached | 8 | 20 seeds, range 5-10 |
| Waves 1-4, mean total HP lost per seed | 65.85 | All 20 seeds |
| Waves 9-14, mean HP lost per reached wave, weighted equally by seed | 60.69 | 7 seeds, 12 wave records across waves 9 and 10 |

All 20 seeds reproduced their five-signature wave 1-4 records exactly. The ten-wave limit leaves waves 11-14 unobserved. The kinds runner used a private-index export under this lane's `build/`. Its project files, tools and version manifest matched the switch commit after the run. [Five-signature rail](rail_rocket_k0.65/runs/) / [Six-signature run summary](on6/kinds.md)

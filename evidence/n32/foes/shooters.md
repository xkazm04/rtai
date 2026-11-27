# Shooters share flip (b10): no flip yet

20-seed sweep, average bot, waves 1-7; rail = damage w1-4 mean <= 81.4 (main 70.8 + 15 %).

| share | idle | firing/s | damage w1-4 mean (sd) | deaths | rail |
| --- | --- | --- | --- | --- | --- |
| 0.75 sticky (default) | 39.6 % | 1.21 | 65.5 (24.3) | 13/20 | ok |
| 0.9 | 32.2 % | 1.53 | 84.6 (38.3) | 15/20 | breaks |
| 1.0 | 28.6 % | 1.64 | 96.7 (45.2) | 10/19 | breaks |
| 0.9 + `--foe-gun-damage=1.2:1.2` | not measured | | | | |

no flip yet: 0.9 + 1.2 not measured by 05:17 (lock held by mutate). Data unchanged: `squad.max_shooters_share` 0.75, pistol/rifle 1.5. Sources: `evidence/n32/foes/sticky-b5-avg/pool.md`, `build/n32/b4-0p9-average/pool.md`, `build/n32/b4-1p0-average/pool.md`.

# Why ranged foes wait in waves 1–4

## Committed b46 runs

Each arm pairs seeds 1–20 on wheel controls and greedy picks. The base is `e4927ff3c` and the six-signature default is `fcc29e720`. The b46 runs continued for up to seven waves. Only waves 1–4 enter the tables below.

| Arm | Bot | Ranged foes | Fired | Idle / clear in range | Mean HP lost | Spawn to first shot p50 (s) | Rounds / living foe-s |
|---|---|---|---|---|---|---|---|
| base | average | 910 | 753 | 33.66% | 61.89 | 2.20 | 0.4045 |
| base | novice | 900 | 751 | 35.08% | 89.09 | 2.08 | 0.4126 |
| head | average | 910 | 758 | 34.51% | 65.85 | 2.23 | 0.3987 |
| head | novice | 910 | 744 | 38.66% | 71.12 | 2.07 | 0.3832 |

Idle uses the engaged window in `waiting_engaged.gd`. The denominator includes each clear tick inside the archetype’s attack range. The two-decimal seconds in each wave/kind row recover integer ticks by rounding seconds × 60. The sidecars supply spawn-to-first-shot samples. Each wave’s sample count equals enrolled ranged foes minus those that never fired. HP sums damage per seed, including lethal waves. Rounds per living foe-second counts every released round.

| Bot | Kind | Base foes | Final foes | Base idle (s) | Final idle (s) | Idle / kind’s clear time, final | Share of all idle, final |
|---|---|---|---|---|---|---|---|
| average | patrol_cop | 636 | 636 | 1065.9 | 1107.2 | 33.3% | 63.3% |
| average | rocket_trooper | 85 | 85 | 214.8 | 261.4 | 40.3% | 14.9% |
| average | swat | 102 | 102 | 148.0 | 226.7 | 39.5% | 13.0% |
| average | contractor | 87 | 87 | 151.1 | 155.0 | 29.5% | 8.9% |
| novice | patrol_cop | 634 | 636 | 1002.2 | 1038.7 | 35.0% | 57.6% |
| novice | rocket_trooper | 84 | 85 | 257.6 | 435.6 | 57.8% | 24.2% |
| novice | swat | 98 | 102 | 141.7 | 204.8 | 40.1% | 11.4% |
| novice | contractor | 84 | 87 | 157.5 | 124.1 | 29.0% | 6.9% |

### What b46 recorded about travel

Each column gives ticks and the percentage of all clear, in-range ranged ticks in that arm. This includes engaged ticks. The archive records one cause per wave tick per ranged foe and pools across kinds. The per-kind sidecars pool movement across all waves and sight conditions. Neither retains the joint kind × cause × idle observation.

| Recorded cause | Base average | Final average | Base novice | Final novice |
|---|---|---|---|---|
| urgent_panic | 30,125 (10.7%) | 31,587 (10.4%) | 29,980 (11.2%) | 31,069 (11.1%) |
| urgent_near | 23,140 (8.2%) | 28,064 (9.2%) | 24,245 (9.1%) | 29,134 (10.4%) |
| far_unseen | 427 (0.2%) | 404 (0.1%) | 393 (0.1%) | 352 (0.1%) |
| escort | 0 (0.0%) | 0 (0.0%) | 0 (0.0%) | 0 (0.0%) |
| cover | 1,721 (0.6%) | 1,715 (0.6%) | 1,509 (0.6%) | 1,385 (0.5%) |
| cover_short | 1,197 (0.4%) | 1,281 (0.4%) | 2,079 (0.8%) | 2,203 (0.8%) |
| flank | 78 (0.0%) | 1,584 (0.5%) | 213 (0.1%) | 1,364 (0.5%) |
| route | 4,318 (1.5%) | 3,351 (1.1%) | 3,842 (1.4%) | 2,833 (1.0%) |
| hold | 7,517 (2.7%) | 11,465 (3.8%) | 5,898 (2.2%) | 8,526 (3.0%) |
| fight | 212,979 (75.6%) | 224,767 (73.9%) | 198,402 (74.4%) | 202,930 (72.5%) |
| unmarked | 79 (0.0%) | 78 (0.0%) | 79 (0.0%) | 77 (0.0%) |

The largest final travel count for both profiles is a morale retreat. Close-range retreats come second. The stock pooler omits short flank and route walks from its TRAVEL total. This table folds those raw counters into flank and route, keeps the two cover distances separate, and shows clear ticks without a travel mark as unmarked. These account for at most 0.03% of the denominator in any arm. The archive alone cannot establish which condition accounts for the most idle ticks.

Source files are the [base runs](../final/base/runs/), [final runs](../final/head/runs/), [b46 observer](../final/waiting_b46.gd.txt) and [paired waiting report](../final/waiting.md).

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

## Idle ticks at the pinned revision

Average bot, seeds 1–20, four-wave cap, revision `62c5a6e9afc858a5196afe23b8a6320cc343504e`. The classifier recorded **105,017 idle ticks** out of **304,296** clear, in-range ticks. Each column below gives the share of that kind’s idle ticks. The pooled column weights every foe-tick equally.

| Cause | patrol_cop | rocket_trooper | swat | contractor | All ranged |
|---|---|---|---|---|---|
| Enrolled foes | 636 | 85 | 102 | 87 | 910 |
| Idle ticks | 66,432 | 15,681 | 13,602 | 9,302 | 105,017 |
| Morale retreat | 31.26% | 0.00% | 4.04% | 9.04% | 21.10% |
| Danger-radius retreat | 18.07% | 0.00% | 28.05% | 29.69% | 17.69% |
| Opening cooldown | 19.68% | 0.99% | 11.25% | 14.07% | 15.30% |
| Extended cooldown | 17.51% | 0.00% | 17.86% | 20.24% | 15.18% |
| Rocket minimum range | 0.00% | 80.19% | 0.00% | 0.00% | 11.97% |
| SWAT pair mover | 0.00% | 0.00% | 31.64% | 0.00% | 4.10% |
| Minimum gait hold | 3.97% | 0.00% | 2.46% | 8.63% | 3.59% |
| Ordinary flank / route | 3.56% | 0.00% | 1.81% | 0.00% | 2.49% |
| Cover / escort walk | 2.50% | 0.00% | 0.00% | 0.00% | 1.58% |
| Return after peek | 1.91% | 0.00% | 0.00% | 4.06% | 1.57% |
| In-flight rocket cap | 0.00% | 10.15% | 0.00% | 0.00% | 1.52% |
| Contractor shift | 0.00% | 0.00% | 0.00% | 12.06% | 1.07% |
| Stun, knockdown or external control | 0.45% | 0.80% | 2.21% | 1.38% | 0.82% |
| Sight changed within tick | 0.53% | 1.29% | 0.43% | 0.39% | 0.62% |
| Shooter share cap | 0.12% | 3.07% | 0.00% | 0.12% | 0.54% |
| Rocket relocation | 0.00% | 2.33% | 0.00% | 0.00% | 0.35% |
| Range changed within tick | 0.22% | 0.00% | 0.12% | 0.16% | 0.17% |
| Unresolved | 0.13% | 0.24% | 0.10% | 0.04% | 0.14% |
| Ineligible for a token | 0.00% | 0.90% | 0.00% | 0.00% | 0.13% |
| No pre-step sample / mind | 0.08% | 0.04% | 0.05% | 0.11% | 0.07% |
| Reaction / aim | 0.00% | 0.00% | 0.00% | 0.00% | 0.00% |

Wall-slot and shield-screen movement contributed zero ranged idle ticks. Both belong to melee kinds. The reaction / aim bucket covers residual alerts or active aim counters outside the engaged mask. The opening cooldown measures the remaining spawn timer before the first shot. Extended cooldown measures a positive recovery counter after the weapon’s full burst, cooldown and six-tick allowance have elapsed.

A tick with several blockers appears once. The observer first checks control and sight, then a signature leg or retreat, then other travel and hold conditions, and finally trigger eligibility and recovery. The share-cap bucket requires a previously eligible shooter without a token after its other gates clear. Post-peek exclusion and unavailable token candidates have their own rows. The observer reads pre-step timers and positions, uses the squad’s sampled target, and counts only when the stock tally increments its unengaged counter.

All 20 seeds ended. The complete opening-wave waiting rows matched b46 on 20/20 seeds. Every seed × wave × ranged kind reconciled to the stock idle tick count. [Per-seed counts and revision](cause-average.json)

**The largest single cause is the three-second morale retreat.** It accounts for 22,157 idle ticks (21.10%). Patrol cops contribute 20,767 of those ticks. At revision `62c5a6e9a`, `project/features/combat/squad/squad_mind.gd:68` starts the panic timer when losses exceed the kind's morale threshold, and line 76 returns the retreat walk while the timer runs. Panic selects TRAVEL, whose fire gate at `project/features/combat/squad/foe_gait.gd:42` requires FIGHT. The ordinary trigger checks that gate at `project/features/combat/squad/arena_squad.gd:180`.

On these fixed trajectories, removing every morale-retreat idle tick would leave 27.23% idle. Reaching 26% with this lever also requires a change in later firing opportunities or in total clear time.

Reproduce with `node tools/gauntlet/waiting.mjs --idle --rev=62c5a6e9afc858a5196afe23b8a6320cc343504e --profiles=average --seeds=20 --waves=4 --out=build/b51-replay`.

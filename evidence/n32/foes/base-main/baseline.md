# Foes baseline on main (n32 b1)

Rev `71ef7a745` (main, cop fire setting B default). Command (APPDATA=gtai-n32/appdata/foes, run from the n23-prologue worktree, started 00:15, ended 00:31 local, 2026-11-27):

`node tools/gauntlet/waiting.mjs --rev=71ef7a745 --profiles=novice,average --seeds=20 --seed0=1 --waves=7 --tag=b1 --out=evidence/n32/foes/base-main`

Tables: `node tools/gauntlet/waiting_cause_pool.mjs evidence/n32/foes/base-main`. Damage w1-4 = per seed, the sum of damage taken in waves 1-4, mean over the 20 seeds; sd per seed; interval = mean +- t(0.975, 19) * sd / sqrt(20). Idle, react, firing/s and never-fired are the pooled waves 1-4 + 6-7 totals of `waiting.json` (wave 5 stomp left out). Deaths = runs with a death wave.

Minutes waited: no `mem-budget` wait and no lane-lock wait in the main run (the 40 runs took 16 min wall, the first about 2.5 min of import). Seed 7 novice returned exit 1 ("fail", result file missing, SCRIPT ERROR 0), 39 of 40 runs exit 0. Its run json is complete (death wave 7) and kept. Re-runs of that seed were attempted (once with the live-tree probe, which no longer compiles at the rev: SCRIPT ERROR at waiting_probe.gd:7 because another builder is editing the live probe; once with GTAI_PROBE_REV=71ef7a745, which waited more than 9 min on the lane lock held by b2); the second re-run is in build/n32/rerun-n7b and was not folded in unless noted below.

| metric | average | novice |
| --- | --- | --- |
| damage w1-4 (mean per seed) | 70.8 | 70 |
| per-seed damage w1-4 sd | 39.6 | 31 |
| 95 % interval of the mean (t) | 52.2..89.3 | 55.5..84.5 |
| deaths (runs) | 13 (20) | 18 (20) |
| waves 6 / 7 reached | 9 / 8 | 2 / 2 |
| idle share | 43.1 % | 45 % |
| react in range p50 / p90 s | 0.68 / 2.8 | 0.65 / 1.68 |
| firing / s | 1.04 | 1.02 |
| never fired / ranged foes | 275 / 1068 | 245 / 927 |

Per wave (all ranged archetypes):

| profile | wave | reached | idle share | react p50 / p90 s | firing / s | dmg taken mean | deaths |
| --- | --- | --- | --- | --- | --- | --- | --- |
| average | 6 | 9/20 | 38.8 % | 0.85 / 4.07 | 0.79 | 31.1 | 1 |
| average | 7 | 8/20 | 28.9 % | 0.8 / 3.88 | 0.85 | 38.2 | 1 |
| novice | 6 | 2/20 | 26.1 % | 0.8 / 4.02 | 0.85 | 17.2 | 0 |
| novice | 7 | 2/20 | 17.1 % | 0.8 / 1.98 | 0.82 | 46.4 | 1 |

TRAVEL by cause, ranged foes with a clear line inside attack_m, waves 1-4, pooled over seeds (ticks, share of TRAVEL):

| cause | average | novice |
| --- | --- | --- |
| urgent_panic | 27245 (27.8 %) | 28721 (30.3 %) |
| urgent_near | 24148 (24.6 %) | 26293 (27.8 %) |
| far_unseen | 388 (0.4 %) | 437 (0.5 %) |
| escort | 0 (0 %) | 0 (0 %) |
| cover | 29150 (29.7 %) | 25719 (27.1 %) |
| cover_short | 7832 (8 %) | 6635 (7 %) |
| flank | 831 (0.8 %) | 617 (0.7 %) |
| route | 3538 (3.6 %) | 2557 (2.7 %) |
| hold | 4893 (5 %) | 3757 (4 %) |
| **TRAVEL total** | 98025 (37.3 % of clear-line in-range ticks) | 94736 (42 % of clear-line in-range ticks) |
| FIGHT | 164619 | 130652 |
| **cover-walk share of TRAVEL** = (cover + cover_short) / TRAVEL | 37.7 % | 34.2 % |
| long-walk share = cover / (cover + cover_short) | 78.8 % | 79.5 % |


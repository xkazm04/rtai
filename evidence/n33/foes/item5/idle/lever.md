# Trial of a shorter ranged morale retreat

The trial scales the retreat after a morale break to 30 ticks (0.50 s), down from 180 ticks (3.00 s). The field is `squad.ranged_panic_scale` in `enemies.json`. Its shipped value is **1**. The idle probe applies `--foe-ranged-panic=0.166667` for the trial. The scale applies only to ranged squad members. Melee keeps the squad panic duration.

The default was measured at `62c5a6e9afc858a5196afe23b8a6320cc343504e` and the trial at `4aa0291557dba77f684f721b64a84aed0527cfee`. Each profile pairs seeds 1–20 across four waves, wheel controls and greedy picks. Rates pool rounds over living ranged foe-seconds. HP lost sums the four waves per seed. An ending includes clearing the fourth wave or a player death. The runner and result checks reject tick caps and timed-out waves.

| Bot | Arm | Idle / clear in range | Mean HP lost | Ended | Deaths | Rounds / living foe-s |
|---|---|---:|---:|---:|---:|---:|
| average | Default | 34.51% | 65.85 | 20/20 | 0 | 0.3987 |
| average | Trial | 29.31% | 69.64 | 20/20 | 1 | 0.4355 |
| average | Required | ≤ 26% | ≤ 71.18 | 20/20 | — | > 0.3987 |
| novice | Default | 38.66% | 71.12 | 20/20 | 2 | 0.3832 |
| novice | Trial | 29.87% | 81.37 | 20/20 | 0 | 0.4427 |
| novice | Required | ≤ 30% | ≤ 89.10 | 20/20 | — | > 0.3832 |

Average idle -5.20 percentage points, HP +3.78, rounds per living foe-second +0.0368. Novice idle -8.79 percentage points, HP +10.25, rounds per living foe-second +0.0595.

Average morale-retreat idle fell from 22,157 to 2,591 foe-ticks (-88.3%). The trial had 86,335 idle ticks out of 294,528 clear, in-range ticks.

Novice morale-retreat idle fell from 23,416 to 3,269 foe-ticks (-86.0%). The trial had 78,962 idle ticks out of 264,364 clear, in-range ticks.

The novice trial met all four bars. The average trial missed its idle target by 3.31 percentage points and met the HP, completion and firing-rate bars.

**Player feel.** After the player breaks a squad’s morale, its surviving ranged foes start regrouping after half a second, leaving less time to advance before fire resumes.

[Per-seed pairs and cause counts](trial-pairs.json)

## Verification

With the new test overlaid on the pre-change code, the ranged guard had 179 ticks left after its first retreat step. The trial expected 29. With the change, 32 selected GUT tests passed, including the 3-second shipped and missing-field behavior, the melee duration, gait replay, squad burst, gunner plant, claw and rocket tests.

Reproduce the trial with `node tools/gauntlet/waiting.mjs --idle --rev=4aa0291557dba77f684f721b64a84aed0527cfee --profiles=average,novice --seeds=20 --waves=4 --game-flag=--foe-ranged-panic=0.166667 --out=build/b51-trial-repeat`.

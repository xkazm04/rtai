# Final gauntlet difficulty and waiting

## Waves 1–4 by player profile

| Profile (paired seeds) | HP lost, base mean ± SD | HP lost, final mean ± SD | Final − base, mean ± paired SD | Idle share, base → final | Shooters firing/s, base → final | Spawn to first shot p50, base → final | Deaths before wave 5, base → final |
|---|---:|---:|---:|---:|---:|---:|---:|
| novice (20) | 89.1 ± 29.6 | 71.1 ± 30.6 | -18.0 ± 36.2 | 35.1% → 38.7% | 1.52 → 1.41 | 2.08 → 2.07 s | 2/20 → 2/20 |
| average (20) | 61.9 ± 22.9 | 65.9 ± 21.8 | 4.0 ± 27.9 | 33.7% → 34.5% | 1.55 → 1.52 | 2.20 → 2.23 s | 0/20 → 0/20 |

**Novice.** A novice gets more breathing room between attacks and takes 18 fewer HP of damage across the first four waves, even though the first shot still arrives about two seconds after spawn.

**Average.** An average player sees much the same opening cadence and takes 4 more HP of damage on average, a small difference beside the 27.9 HP spread in paired outcomes.

The gauntlet used the wheel controls, greedy picks, the default enemy settings and a seven-wave cap. Each comparison pairs the same bot profile and seed. HP is damage taken across waves 1–4, including a lethal wave. An unreached wave contributes zero. SD is the sample standard deviation across seeds, and paired SD measures the variation in final minus base for the same seed. Deaths count only waves 1–4.

Idle share pools the time ranged foes had a clear shot in weapon range and were unengaged, divided by all their clear, in-range time. The waiting probe counts burst, cooldown, wind-up and settling as engagement. Firing/s is the mean number of distinct ranged foes that fired in each one-second wave bin. Spawn-to-shot p50 is the nearest-rank median among ranged foes that actually fired, timed at 60 ticks/s from first enrolment to their first shot. All three columns use waves 1–4.

<details><summary>HP damage by wave, mean ± sample SD per seed</summary>

| Profile | Wave | Base HP | Final HP | Paired difference |
|---|---:|---:|---:|---:|
| novice | 1 | 12.4 ± 6.6 | 12.4 ± 6.6 | 0.0 ± 0.0 |
| novice | 2 | 9.5 ± 3.7 | 9.5 ± 3.7 | 0.0 ± 0.0 |
| novice | 3 | 33.0 ± 29.3 | 19.0 ± 13.2 | -14.1 ± 28.6 |
| novice | 4 | 34.1 ± 27.7 | 30.3 ± 19.9 | -3.9 ± 33.2 |
| average | 1 | 11.6 ± 5.7 | 11.6 ± 5.7 | 0.0 ± 0.0 |
| average | 2 | 11.5 ± 6.4 | 11.5 ± 6.4 | 0.0 ± 0.0 |
| average | 3 | 19.9 ± 13.4 | 20.7 ± 18.0 | 0.8 ± 18.4 |
| average | 4 | 18.9 ± 13.7 | 22.1 ± 17.3 | 3.2 ± 19.3 |

</details>

### Run provenance

- Base was `e4927ff3cdab12744925e073416e83847d61bc0f` (project tree `43686abb6d4bf8bec8fc8f0ea8bfcc645803b69c`). Final was `fcc29e7208871bd47f3cfee480cd2cf26dd0b326` (tree `19b99aa3e14724eaf9edc8677d084baeff5dca6b`). Each arm used seeds 1–20 for novice and 1–20 for average. The runner used `--rev` on both arms. To stay inside this worktree, a build-only adapter exported each SHA through a private Git index and verified its tracked project, tools and version pin against the SHA before launch. The secondary observer ran in an added copy of the waiting scene inside each export.

- The base novice waiting and result JSON came from `build/n33/nov_wait_e49/runs/`. Its aggregate is byte-identical to the committed `../novice_e49/waiting.json` (SHA-256 `34700f6d1e63393eec8d4ed9eeed103d466f7e392b944e2a050140d4ae4dad80`). That archive records the full base SHA, 20 successful novice seeds, wheel controls, greedy pick and seven waves. The original command is in `../novice_bearing.md`. All 40 waiting/result files also matched the fresh observer replays byte for byte. The replays supply the missing spawn clock and per-kind data.

- Final novice, final average and base average waiting data are fresh. Each seed has a waiting report, a gauntlet result and a `.kinds.json` sidecar. In both arms, every early-wave first-shot sample count equals ranged enrolments minus never-fired foes. `paired.json` retains the early-wave denominators, contributing shooter counts, death seeds and individual HP pairs.

- The capture used the stock waiting runner with `--profiles=novice,average --seeds=20 --waves=7`, wheel/greedy defaults and no gameplay override. The added observer source is in `waiting_b46.gd.txt`. It uses the five kind-tally scripts from `2d8f974d0` at base, whose Git blobs match final. Set the copied waiting scene’s script to this observer to repeat the combined capture. The per-revision summaries are `base/waiting.json` and `head/waiting.json`. The stock `--compare` output is in `compare.md` and labels its broader waiting and death windows.

- The project tree at `7b9285e7f` is `92eac236dd4e8dc4cc4a02640d9abdeac3139313`. It differs from final in enemy data and SWAT pair scripts, so the archived `item1/flip/on6` telemetry did not enter the comparison.

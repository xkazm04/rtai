- [2026-11-27] DECISION foes n33 swat pair: keep the pair opt-in. Flank rose from 0.49% to 17.03% (goal ≥20%), and close + back fell from 82.80% to 55.35% (goal ≤50%). Hold + fire + cover reached 26.10%, releases reached 0.617/s, damage rose 4.1%, and median life fell 5.2%. Waves 1–4 damage rose 1.25 HP per seed (sample SD 12.26), inside the +15% guard rail.

# SWAT pair, ten paired seeds

The average bot played seeds 1–10 with greedy picks, wheel controls and a ten-wave cap. The comparison uses 82 SWAT members and 768.1 living seconds for none, and 86 members and 848.9 living seconds for pair. The percentages pool raw class counts across living ticks, including solo members and fallback ticks. All ten pair runs exited successfully. [None aggregate](../sig_charge/none/kinds.md) · [Pair aggregate](on/kinds.md) · [Per-seed runs](on/runs/)

| SWAT measure | None | Pair | Acceptance | Result |
| --- | ---: | ---: | --- | --- |
| Flank | 0.49% | 17.03% | ≥20% | MISS |
| Hold + fire + cover | 15.78% | 26.10% | ≥25% | PASS |
| Close + back | 82.80% | 55.35% | ≤50% | MISS |
| Releases per living second | 0.674 | 0.617 | ≥0.40 | PASS |
| Damage per living minute | 10.652 | 11.084 | 7.989–13.315 | PASS |
| Median life, s | 9.25 | 8.77 | 6.475–12.025 | PASS |
| Mean bot damage taken in waves 1–4, HP | 61.69 | 62.94 | ≤70.94 | PASS |

## Damage taken by the bot

Each row sums `waves[0..3].damage_taken` in the two result files for that seed. Differences use the unrounded sums. The mean difference was +1.25 HP (+2.02% of the none mean), with a paired sample SD of 12.26 HP.

| Seed | None, HP | Pair, HP | Pair − none, HP |
| ---: | ---: | ---: | ---: |
| 1 | 72.20 | 64.20 | −8.00 |
| 2 | 29.39 | 41.91 | +12.52 |
| 3 | 26.40 | 26.87 | +0.47 |
| 4 | 63.40 | 85.26 | +21.87 |
| 5 | 100.95 | 83.56 | −17.39 |
| 6 | 69.17 | 57.66 | −11.51 |
| 7 | 62.40 | 67.20 | +4.80 |
| 8 | 76.93 | 72.11 | −4.83 |
| 9 | 83.67 | 84.52 | +0.84 |
| 10 | 32.40 | 46.10 | +13.70 |

## Reproduction and checks

Code commit `89cbb58f9`. The ten none-arm result files match the original base files byte for byte. A fresh ten-wave run with explicit `--foe-sig=none` also matched base seed 1, all 10,193 bytes, SHA-256 `79edd0b51efe5bfad0fd96bcc01a55ebdbe195910a6fb59385a43c4c8c86d91d`. [Fresh seed 1 result](parity/average-1.result.json) · [Base seed 1](../base/runs/average-1.result.json)

```text
node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_pair/on --seeds=10 --waves=10 --game-flag=--foe-sig=swat
```

Godot checked all six changed scripts. Full lint passed all 19 checks. The changed suite passed 4,703 tests with zero failures and two skips. The audio-driving radio test passed on its isolated rerun and was marked flaky.

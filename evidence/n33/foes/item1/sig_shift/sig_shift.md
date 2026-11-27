# Contractor firing-angle shift

**Five of six bars passed.** Strafe + flank missed by 0.73 percentage points, so the paired take did not qualify.

The average bot played seeds 1–10 with a ten-wave limit, greedy picks and wheel controls. The none arm included 92 contractors over 798.4 living seconds. The shift arm included 98 over 827.0 seconds. [None runs](../sig_charge/none/runs/) · [Shift runs](on/runs/)

| Measure | None | Shift | Bar | Result |
| --- | ---: | ---: | ---: | --- |
| Strafe + flank | 11.86% | 29.27% | ≥30.00% | MISS |
| Close + back | 83.37% | 51.17% | ≤55.00% | PASS |
| Releases per living second | 0.600 | 0.665 | ≥0.62 | PASS |
| Contractor damage per living minute | 11.13 | 10.90 | 8.35–13.91 | PASS |
| Median contractor lifetime | 7.07 s | 7.57 s | 4.95–9.19 s | PASS |
| Mean bot damage in waves 1–4 | 61.69 HP | 66.31 HP | ≤71.20 HP | PASS |

The requested strafe + flank sum adds the probe’s sideways movement column (11.86% none, 13.04% shift) to its flank class (0.00% none, 16.23% shift). A sideways flank tick contributes to both. The release-rate bar uses the brief’s fixed 0.62/s. Damage and lifetime bands use the paired none arm.

Across ten seed pairs, the shift arm changed waves 1–4 bot damage by +4.62 HP on average (sample SD 19.95 HP). The rail applies to the shift-arm mean.

| Seed | None HP | Shift HP | Shift minus none HP |
| ---: | ---: | ---: | ---: |
| 1 | 72.20 | 58.03 | -14.17 |
| 2 | 29.39 | 28.19 | -1.20 |
| 3 | 26.40 | 43.86 | +17.46 |
| 4 | 63.40 | 96.88 | +33.49 |
| 5 | 100.95 | 123.52 | +22.57 |
| 6 | 69.17 | 58.37 | -10.80 |
| 7 | 62.40 | 56.74 | -5.65 |
| 8 | 76.93 | 52.80 | -24.13 |
| 9 | 83.67 | 114.03 | +30.36 |
| 10 | 32.40 | 30.68 | -1.72 |

On seed 3, the contractor fires three rounds from one side of the street, holds fire as it crosses 6.4 m, then fires again from the far side. Contractor 71's track records three release samples through tick 5958, flank movement through tick 6186 and the next release by tick 6198. Positions are sampled every six ticks. [Seed 3 track](on/runs/average-3.tracks.json)

Code revision `a3c455fc2`. The production rifle spends a round in `project/features/combat/squad/foe_own_gun.gd:31`, and the squad records the release in `project/features/combat/squad/arena_squad.gd:193`. The signature checks that release and the remaining and paused rounds before choosing a new firing spot.

## Verification

The six contractor tests passed headlessly, and all 19 pre-commit checks passed. Mutation sampled 15 of 41 eligible faults in lines 1–83 of the new signature. The contractor suite killed 12 and three survived, for **12/(12+3) = 80%**, with zero timeouts or invalid mutants. The survivors changed the initial values of `_driving` and `ShiftGait.shifting`, and changed the arrival comparison from `>` to `>=` at exactly 0.5 m. [Mutation results](mutate.json)

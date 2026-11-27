# Robot gunner plant and cannon burst

Average bot, greedy picks, wheel controls, 10 waves. The probe lacked a mix option. Seeds 1–6 ran with `none`, 1–6 with `robot_gunner`.

| Per living gunner | None | Plant | Bar |
| --- | ---: | ---: | --- |
| Tell | 0.3% | 17.1% | ≥15% |
| Hold + tell + fire | 17.6% | 44.2% | ≥40% |
| Close + back | 82.4% | 55.8% | ≤50% |
| Releases/s | 0.205 | 0.596 | ≥0.12 |
| Damage/min | 5.23 | 3.57 | 3.92–6.54 |

Exposure was 20 gunners over 238.6 alive-seconds off and 18 over 239.8 on. Damage/min changed by -31.7%.
The 1.30× burst with lead measured 6.72 damage/min. We set the multiplier to 1.05, giving five 1.68 HP rounds per 8 HP base cannon round. The gunner sidesteps at 2.8 m/s during cooldown.
Seed 3 with the signature off matched the archived ten-wave result byte for byte (9,461 bytes, SHA-256 `3bf011944cb3a4d5fefacb12b6d724fa856a2897151fdde7979f0ae16d652d65`).

## Round 2

- [2026-11-27] DECISION robot gunner: hold the last visible firing line briefly when sight breaks. Blind movement accounted for 83.2% of close/back ticks on seed 3.

The pre-change probe replayed average seed 3, the round-one seed with the most living gunner ticks (8,598 across nine gunners). Its result matched the archived run byte for byte. The observer used the existing close/back classifier, the agent's sight flag and its distance at the start of the step. Visible recovery steps stay in lane even beyond attack range.

| Cause of close/back | Ticks | Share of 4,725 |
| --- | ---: | ---: |
| Blind | 3,929 | 83.2% |
| Visible beyond 18 m | 187 | 4.0% |
| Visible inside 3 m | 34 | 0.7% |
| In lane and moving during recovery | 575 | 12.2% |

The counts sum to 3,832 close and 893 back ticks. All 575 moving in-lane ticks had recovery motion above the classifier's 0.25 m/s threshold.

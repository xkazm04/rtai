- [2026-11-27] DECISION foes n33 item 1: defer the patrol peek balance verdict until the live squad can pass its Fighter to the signature. The ten-seed baseline is 1.26% cover, 75.31% close + back, 0.381 releases/s and 61.69 HP taken in waves 1–4.

Average bot, greedy picks, wheel controls, seeds 1–10, ten-wave limit. Baseline source: `../sig_charge/none/kinds.json` and its matching `runs/*.result.json`.

| Patrol metric | None | Peek | Acceptance |
| --- | ---: | ---: | --- |
| Cover, % of living ticks | 1.26 | pending | ≥35 |
| Close + back, % of living ticks | 75.31 | pending | ≤45 |
| Releases per living second | 0.381 | pending | ≥0.25 |
| Mean waves 1–4 damage taken, HP | 61.69 | pending | ≤70.94; flag below 46.27 |

Waves 1–4 damage sums in seed order, rounded to 0.1 HP: 72.2, 29.4, 26.4, 63.4, 100.9, 69.2, 62.4, 76.9, 83.7, 32.4. Peek pairs await production wiring.
Seed 1 explicit none matched the ten-wave base result byte for byte; `parity/average-1.result.json` SHA-256 `79edd0b51efe5bfad0fd96bcc01a55ebdbe195910a6fb59385a43c4c8c86d91d`.
At `2d1fa455b` the five one-box and fallback tests pass with the Fighter supplied by the fixture. The live factory call in `squad_mind.gd` supplies only the archetype.
Mutation score: 8/(8+7) = 53.3%, zero invalid or timed out. All 19 lint checks passed. The changed suite reported 4,696 passed, 1 failed (the existing token-less thug velocity assertion), 2 skipped and 1 flaky audio test.

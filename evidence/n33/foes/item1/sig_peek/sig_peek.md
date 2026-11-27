- [2026-11-27] DECISION foes n33 item 1: defer the patrol peek balance verdict until the live squad can pass its Fighter to the signature. The ten-seed baseline is 1.26% cover, 75.31% close + back, 0.381 releases/s and 61.69 HP taken in waves 1–4.

Average bot, greedy picks, wheel controls, seeds 1–10, ten-wave limit. Baseline source: `../sig_charge/none/kinds.json` and its matching `runs/*.result.json`.

| Patrol metric | None | Peek (on) | Acceptance | Verdict |
| --- | ---: | ---: | --- | --- |
| Cover, % of living ticks | 1.26 | 3 | ≥35 | MISS |
| Close + back, % of living ticks | 75.31 | 76 (45 + 31) | ≤45 | MISS |
| Releases per living second | 0.381 | 0.31 | ≥0.25 | PASS |
| Mean waves 1–4 damage taken, HP | 61.69 | 72.08 | ≤70.94; flag below 46.27 | MISS (1.1 HP over; +16.8 %) |

On arm: `on/` (`kinds.mjs --seeds=10 --waves=10 --game-flag=--foe-sig=patrol_cop`, `squad_mind.gd` passing the Fighter, commit `b8274d3bd`). 342 patrol cops, 3026 alive s. Cover is the `cover` class (motion COVER within 0.75 m of its spot), so a peek that spends its time hiding counts there; the peek reached only 3 %.

Waves 1–4 damage sums in seed order, rounded to 0.1 HP: 72.2, 29.4, 26.4, 63.4, 100.9, 69.2, 62.4, 76.9, 83.7, 32.4. 
Paired waves 1-4 damage, none -> peek (HP, diff): s1 72.2 -> 43.6 (-28.6); s2 29.4 -> 46.9 (+17.5); s3 26.4 -> 49.1 (+22.7); s4 63.4 -> 63.9 (+0.5); s5 100.9 -> 132.3 (+31.3); s6 69.2 -> 28.8 (-40.4); s7 62.4 -> 100.3 (+37.9); s8 76.9 -> 78.8 (+1.9); s9 83.7 -> 142.4 (+58.7); s10 32.4 -> 34.7 (+2.3). Mean diff +10.4 HP, sd 29.9 across seeds (paired, n=10): not distinguishable from noise, direction is more damage. Damage did not fall by more than 25 %.
Parity after wiring: `--foe-sig=none` seed 1 `average-1.result.json` byte-identical (cmp) to `base/runs/average-1.result.json`.
Seed 1 explicit none matched the ten-wave base result byte for byte; `parity/average-1.result.json` SHA-256 `79edd0b51efe5bfad0fd96bcc01a55ebdbe195910a6fb59385a43c4c8c86d91d`.
At `2d1fa455b` the five one-box and fallback tests pass with the Fighter supplied by the fixture. The live factory call now supplies the Fighter (`b8274d3bd`).
Mutation score: 8/(8+7) = 53.3%, zero invalid or timed out. All 19 lint checks passed. The changed suite reported 4,696 passed, 1 failed (the existing token-less thug velocity assertion), 2 skipped and 1 flaky audio test.

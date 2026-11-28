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

Average bot, greedy picks, wheel controls, seeds 1–10, ten-wave limit. The none arm is the archived ten-seed pool in `../sig_charge/none`. The final signature arm is in `on2`. Each share pools living gunner ticks. Each lifetime median uses the same nearest-rank calculation as the gauntlet aggregate.

The gunner holds its last visible firing line for one tell (54 ticks, 0.90 s). It cancels the burst and side step on sight loss, tracks the last visible position, then resumes squad movement if the line stays blocked. The final burst scale is 1.45.

| Per living gunner | None | Round 2 | Bar | Verdict |
| --- | ---: | ---: | --- | --- |
| Tell | 0.39% | 16.21% | ≥15% | PASS |
| Hold + tell + fire | 14.05% | 52.03% | ≥45% | PASS |
| Close + back | 85.95% | 47.97% | ≤50% | PASS |
| Releases/s | 0.233 | 0.573 | ≥0.12 | PASS |
| Damage/min, stated band | 8.72 | 4.68 | 3.92–6.54 | PASS |
| Damage/min, ten-seed baseline | 8.72 | 4.68 | 6.5411–10.9018 (±25%) | MISS |
| Lifetime p50 | 9.32 s | 11.65 s | 6.52–12.12 s (±30%) | PASS |

Exposure was 28 gunners across 322.5 alive-seconds with none and 28 across 345.4 with the signature. The six-seed reference was 5.23 damage/min. The ten-seed baseline is 8.7214, so its lower limit exceeds the stated 6.54 cap. Both checks use unrounded measurements.

Damage taken by the bot includes all attributed damage to Rivet and unattributed damage. Paired differences (signature minus none, seeds 1–10) were +18.26, 0, -57.44, 0, -87.84, 0, +41.25, 0, +128.81, 0 HP. Mean +4.30 HP, sample SD 57.21 HP (10 pairs).

In earlier ten-seed trials with the same hold, 1.18× yielded 3.58 damage/min, 48.46% close/back and 11.68 s lifetime p50, 1.72× yielded 10.50 damage/min, 46.74% close/back and 11.68 s lifetime p50, 1.35× yielded 3.98 damage/min, 47.85% close/back and 12.30 s lifetime p50.

The plant handler runs only when the gunner signature is selected. With `--foe-sig=none`, seed 1 reproduced the archived 10,193-byte base result (SHA-256 `79edd0b51efe5bfad0fd96bcc01a55ebdbe195910a6fb59385a43c4c8c86d91d`).

### Paired take

The take uses the stated 3.92 to 6.54 damage band and 50% close/back ceiling. Seed 3, wave 6 had four gunners among twelve enemies, the highest share in a wave reached by both arms. The right capture starts on gunner 63's tell at tick 5,345. Its five releases occur at ticks 5,399, 5,407, 5,415, 5,423 and 5,431. The left starts at tick 5,998 so it can show a gunner at both ends of the 20 seconds. No left-hand gunner lasted 20 seconds in that wave.

The right gunner stays beside the shelter and fires a five-round burst while the left gunner walks across the shelter front. Encoded frames 0, 54, 70, 86 and 1,199 were inspected. The right camera follows gunner 63 throughout. The left opens on 67, follows 57, loses its target between waves, then ends on 73. The left had no followed gunner in seconds 8 through 18.

The three `sig_plant_gunner2` MP4s and their single index entry are in the n33 foes masters. Each file passed ffprobe at 1920 by 1080, 60 fps, 1,200 frames and 20.000 s. The take runner used both flags in this worktree, with a build-only adapter for the scouted start ticks and local summary path. It produced JPEG frames and removed them after encoding.

### Mutation and acceptance checks

The mutation runner sampled the same 15 of 77 eligible faults before and after the test change. The initial score at `1a830ab6b` was 11/(11+3), or 78.6%, with one invalid mutant. An exclusive attack-range comparison survived. Commit `49918ee21` added an assertion that a visible gunner exactly 18 m away begins its tell. That mutant then failed the test.

The final run at `eb87df907` scored **12/14 killed** (12/(12+2), 85.7%). It recorded 1 invalid and 0 timed out. See `mutate.json` for each individual fault and verdict. The command used `--scratch` to keep mutation inside this worktree.

```sh
node tools/mutate/mutate.mjs --file=project/features/combat/squad/foe_sig_plant.gd --max=15 --lines=10,14-40,52-82,114 --tests=test_foe_sig_plant --scratch --json
```

Godot parsed the plant and its unit test. Full lint passed all 19 checks. The final changed suite reported 4,735 passed, zero failed and two skipped. The unrelated audio-driving radio test passed on its isolated rerun and was reported flaky.

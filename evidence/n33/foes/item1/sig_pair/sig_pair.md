- [2026-11-27] DECISION foes n33 SWAT pair, round 2. Keep the pair opt-in. Three of five bars passed. Seeds 1–4 recorded 849 → 890 pair moments (1.05×). Across ten seeds, flank reached 17.38% and close + back reached 44.57%. SWAT damage changed +5.54% against none. Early bot damage averaged 64.98 HP.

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

Mutation testing sampled 15 of 86 faults in `foe_sig_pair.gd` against `test_foe_sig_pair,test_foe_sig`, using an isolated `--scratch` snapshot under this worktree. The initial score was 7/(7+8), or 46.7%. Test commit `5d659b1d1` caught three former survivors: skipping the solo mover’s replan after a death, scheduling the next handoff in the past, and dropping the pair’s only firing token. Both signature test files passed all 12 tests after the additions. The identical mutation sample then scored **10/(10+5), or 66.7%**, with zero invalid mutants and zero timeouts. Five faults survived, involving the strafe flag, pair index and flank-side selection. [Initial sample](mutation.json) · [Final sample](mutation_pins.json)

## Seed 7, wave 3 take

Both arms spawned five SWAT at tick 2254. Each camera follows SWAT from tick 2194, one second before the wave. Three matched frame pairs show the position changes against the same parked cars and curb.

| Time | Left, none | Right, pair |
| ---: | --- | --- |
| 2.0 s | Three helmeted riflemen form a short diagonal in the lower lane. | One rifleman is already nearer the lower curb, while another stands at the parked car. |
| 4.5 s | Three riflemen bunch in the lower lane. Another now stands in the street below the parking row. | A rifleman still holds the parked-car end. Two others have reached the lower curb. |
| 7.0 s | Two riflemen have converged by the same fallen body. | The riflemen occupy the curb, middle of the street and parking row, with visible fire through the middle. |

The frames show the difference in spacing. The arena tests verify which member can release a round and when roles swap. Scene flag commit `2720c897d` admits both named arms. The capture used the repo's play-take scout, windowed capture and encoder with a shared HEAD snapshot under `build/`. ffprobe verified the left, right and side-by-side files at 1920×1080, 60 fps, 20.00 s and 1,200 frames each. Masters stem `gtai-masters/n33/foes/sig_pair_swat`. [Take metadata](take.json)

## Round 2 — covering fire and the street crossing

The holder keeps the firing token while its partner runs. The mover reads the actual shot if its holder has already stepped. When the holder steps later, the mover anticipates the release from the rifle windup and burst gap. A clear passing point lets the mover round Rivet on the way to a goal across his x-coordinate. A member with sight can take over if the holder loses the lane. The n31 travel cap for SWAT is **3.4 m/s**, the same numerical speed the earlier pair requested. The fighting walk is **1.53 m/s**. The visible speed change occurs on the opening stride. [Gait cap](../../../../../project/features/combat/squad/foe_gait.gd#L45) · [SWAT row](../../../../../project/data/tables/enemies.json#L94)

| Measure | Reference | Round 2 | Acceptance | Result |
| --- | ---: | ---: | --- | --- |
| Pair moments, seeds 1–4 | 849 (old pair) | 890 (1.05×) | ≥1,698 | **MISS** |
| Flank, living SWAT ticks | 17.03% (old pair) | 17.38% | ≥20% | **MISS** |
| Close + back, living SWAT ticks | 55.35% (old pair) | 44.57% | ≤55% | **PASS** |
| SWAT damage per living minute | 10.652 (none) | 11.242 (+5.54%) | 7.989–13.315 | **PASS** |
| Mean bot damage, waves 1–4 | 61.69 HP (none) | 64.98 HP | ≤70.94 HP | **PASS** |

### Pair moments and actual crossings

Each living, reciprocal SWAT pair counts at most once per simulation tick. At least one member must have released a real shot during that tick or the preceding 29 ticks. Its partner must have moved more than 2.5/60 metres since the previous tick. This includes the pair’s ordinary fallback movement. Sampling ran after every simulation step at 60 Hz. The four baseline gameplay results matched the previously committed [round-one results](on/runs/) byte for byte. The four observed round-two results also matched the corresponding uninstrumented results byte for byte. [Counter](measure_moments.mjs) · [Baseline runs](base2/runs/) · [Round-two counts and launch records](moments2/runs/)

| Seed | Old pair moments | Round 2 | Difference |
| ---: | ---: | ---: | ---: |
| 1 | 148 | 260 | +112 |
| 2 | 109 | 194 | +85 |
| 3 | 149 | 245 | +96 |
| 4 | 443 | 191 | -252 |

Across those four seeds, 24/26 recorded launches coincided with the holder’s actual shot tick. Both misses involved a higher-ID holder who stepped after the mover, at tick 2853 on seed 1 and tick 3636 on seed 4. The smallest measured holder–Rivet–goal angle at launch was 93.85°. On 5 distinct legs, the live mover and holder occupied opposite sides of Rivet’s x-coordinate with an angle of at least 60° at Rivet.

### Early-wave damage

The ten paired differences averaged **+3.29 HP** with a **sample SD of 20.74 HP**. The rail tests the round-two mean. [None aggregate and raw runs](../sig_charge/none/kinds.md) · [Round-two aggregate](on2/kinds.md) · [Round-two raw runs](on2/runs/)

| Seed | None, HP | Round 2, HP | Paired difference, HP |
| ---: | ---: | ---: | ---: |
| 1 | 72.20 | 41.85 | -30.34 |
| 2 | 29.39 | 49.78 | +20.38 |
| 3 | 26.40 | 28.80 | +2.40 |
| 4 | 63.40 | 107.42 | +44.02 |
| 5 | 100.95 | 85.34 | -15.61 |
| 6 | 69.17 | 85.48 | +16.31 |
| 7 | 62.40 | 64.78 | +2.38 |
| 8 | 76.93 | 64.59 | -12.35 |
| 9 | 83.67 | 89.40 | +5.73 |
| 10 | 32.40 | 32.40 | +0.00 |

### Reproduction

Gameplay and tests landed in `62ff58c3c` and `cec0cc571`. The observer checks out each named revision under `build/`, then adds read-only counters to that snapshot. The ordinary ten-seed arm uses the shipped kinds runner. The extra tracks identify candidates for the visual review.

```text
node evidence/n33/foes/item1/sig_pair/measure_moments.mjs --rev=bf08b196f1df3db0262bf1daba58e98b2ed410aa --seeds=4 --waves=10 --game-flag=--foe-sig=swat --out=evidence/n33/foes/item1/sig_pair/base2
node evidence/n33/foes/item1/sig_pair/measure_moments.mjs --rev=cec0cc57102842da30705220a37b85d2a5b60126 --seeds=4 --waves=10 --game-flag=--foe-sig=swat --out=evidence/n33/foes/item1/sig_pair/moments2
node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_pair/on2 --seeds=10 --waves=10 --game-flag=--foe-sig=swat --tracks-seeds=3,4,7,8,9,10
```

### Round 2 take and verification

Zero of the 66 waves reached by both arms spawned at least three SWAT and at most three other enemies. Seed 7, wave 3 was the closest composition, tied with seed 8, wave 4 at five SWAT and seven others. Seed 7 repeats the director's original scene. Both arms spawned at tick 2254, one second into the recording.

At 2.12 s on the right, a helmeted rifleman runs out from the parked cars while another fires down the lane stripe. The left-side riflemen stay bunched. The movement is easier to see than in the first take. A full crossing around Rivet is hard to pick out in these four frames. The comparison uses the decoded side-by-side frames at 1.85, 2.12, 4.43 and 5.02 s. [Four matched frames](take2_frames.jpg) · [Take settings and stream metadata](take2.json)

The index in the masters folder now points to `sig_pair_swat2_side.mp4`. The stock play-take scout, capture and encoder used a shared revision snapshot under this worktree's `build/`. The index update followed frame review. ffprobe verified all three masters at 1920×1080, 60 fps, 20.000 s and 1,200 frames each.

The final focused GUT run passed all 31 tests across the pair, signature, gait and own-gun suites. Both gameplay commit hooks passed all 18 applicable lint checks.

# Shield robot screen — MISS

Shield robots screened a ranged ally on 67.18% of their living ticks, above the 40% target, but their damage per minute fell 50.92%, beyond the allowed 25% drop.

| Measure | Signature off | Shield screen | Result |
|---|---:|---:|---|
| Shield robots observed | 48 | 40 | PASS ≥40 per arm |
| Living shield ticks with a ranged ally behind the slab | 20,099 / 51,638 (38.92%) | 32,132 / 47,830 (67.18%) | PASS ≥40% on |
| Median lifetime of a ranged ally screened at least once | 9.07 s | 13.38 s | Descriptive |
| Shield damage to Rivet per living shield minute | 77.34 | 37.96 | MISS (allowed 58.00–96.67) |
| Seed 1, waves 1–4, total damage taken | 72.20 | 72.20 | PASS, all four wave records identical |

## Runs and counting

The original 20-seed, ten-wave baseline saw 16 shields. The take runner plays forward to the selected wave and the kinds runner sets a wave cap. Both measured arms started at wave 1 with the average bot, greedy picks, wheel controls and a cap of 30 waves. We replayed the eight historical seeds that reached tier four (1, 9, 13, 18, 3, 12, 20, 5), then consecutive new seeds 21–59, ending after the first completed pair with at least 40 shields per arm. The off arm reached wave 17 and the screen arm reached wave 14.

The observer sampled after every 60 Hz tick. A living carrier counted once if any living ranged squadmate was within 3 m behind its facing, the carrier lay within 30° of the ally-to-Rivet direction, and its projection lay strictly between them. All living carrier ticks entered the denominator, including lone carriers, tells and lunges. Lifetime is the nearest-rank median from spawn to an observed death among allies screened at least once. There were 111 completed lives of 133 such allies off and 96 of 111 on. Damage uses the gauntlet kind tally's attributed HP loss divided by living carrier minutes.

The walk hook is `project/features/combat/squad/foe_shield.gd:51`. The target comes from `project/features/combat/squad/foe_sig_screen.gd:8`. The shield row sets tier 4, which unlocks at wave 9. The two seed-1 result files have the same SHA-256 for compact JSON of their first four wave records, `99c460a073d366f36f606c97fe18a7f7ce5c3cc97ff572deee6fb745fe4b68ec`. The off arm also reproduced the archived seed-1 full result byte for byte.

Run `node evidence/n33/foes/item1/sig_screen/measure.mjs` with the lane's APPDATA and Godot binary. Per-seed counts, completed lifetimes in ticks and pooled totals are in `measurements.json`. The measured gameplay commit is `9c092f2e6`.

## Paired take

Seed 9, wave 9 spawned at tick 10,537 on both sides. At 32 px/m the cameras followed the shields from tick 10,540 for 20 seconds. The right camera stayed on carrier 105, which screened a ranged ally on 1,063 of its 1,210 living ticks in the headless run. The left camera followed 105 and then 96.

The four inspected frames in `take_frames.jpg` are 0, 300, 600 and 1,199, in reading order. Both sides open on the same formation. At frames 300 and 600, the right carrier has moved beside the gunner at the upper kerb, while the left carrier advances into the road. The final frame shows the left carrier close to Rivet and the right carrier's orange slab through a translucent Tonnage effect.

The masters are `sig_screen_shield_left.mp4`, `sig_screen_shield_right.mp4` and `sig_screen_shield_side.mp4` in the n33 foes masters directory, with one side-by-side entry in `frames.json`. The first right-hand capture used the recorder's temporary-checkout fallback after HEAD moved between arms. The final comparison uses the verified left-hand film from this worktree and a fresh right-hand capture from the same worktree with revision fallback disabled. Both open three ticks after the wave starts. All three masters passed ffprobe at 1920×1080, 60 fps, 1,200 frames and 20.000 s. The recorder removed its raw JPEG sequences after encoding and produced no AVIs.

## Checks

The new screen tests and existing shield suite passed all 15 tests. The code commit passed all 19 pre-commit checks. Mutation sampled 8 of 17 eligible faults on lines 8–26 of `foe_sig_screen.gd`. The focused screen test killed 8/(8+0), with zero invalid mutants and zero timeouts. The per-mutant verdicts are in `mutate.json`. The runner used `--scratch --max=8 --lines=8-26 --tests=test_foe_sig_screen` and seeded the scratch project's import cache from this worktree before its headless import.

## Round 2

### Difficulty

**PASS.** The average bot took 6.79 fewer HP of damage per late wave with the shield screen enabled (−8.06%). The allowed increase was 12.64 HP (+15% of the off mean). The median wave reached was **5 in both arms** across all 47 seed pairs.

| Waves 9–14, HP per wave | Seed pairs | Off mean ± SD | On mean ± SD | Paired change ± SD | Change |
|---|---:|---:|---:|---:|---:|
| All waves each arm reached | 17 | 84.25 ± 32.43 | 77.46 ± 20.41 | −6.79 ± 34.89 | −8.06% |
| Only wave numbers both arms reached | 17 | 81.62 ± 35.24 | 66.32 ± 31.02 | −15.30 ± 55.99 | −18.75% |

For each seed and arm, we averaged Rivet’s recorded `damage_taken` across waves 9–14 that the bot entered, including the wave of death. Each seed then received equal weight. Both arms reached wave 9 on the same 17 seeds. The other 30 contribute to the progression median. SD is the sample standard deviation across seeds, and paired change is on minus off. The second row uses the 27 matched seed-and-wave observations to check how survival affects the comparison. Every seed’s inputs are in [round2_damage.csv](round2_damage.csv). Empty cells mean the bot died before that wave.

| Wave | Seeds reaching it, off / on | Matched seeds | Off mean HP ± SD | On mean HP ± SD | Paired change HP ± SD |
|---:|---:|---:|---:|---:|---:|
| 9 | 17 / 17 | 17 | 76.83 ± 41.83 | 51.83 ± 36.21 | −25.00 ± 52.04 |
| 10 | 9 / 14 | 8 | 65.46 ± 37.95 | 88.22 ± 36.49 | +22.75 ± 66.42 |
| 11 | 5 / 3 | 1 | 16.76 | 33.60 | +16.84 |
| 12 | 3 / 2 | 1 | 110.00 | 97.51 | −12.49 |
| 13 | 2 / 1 | 0 | — | — | — |
| 14 | 1 / 1 | 0 | — | — | — |

These are the 94 completed Round 1 runs at `9c092f2e6`, with the signature list set to `none` or `shield_robot`. Each seed, arm and terminal wave was checked against the archived observer record. The screen made wave 9 easier for the average bot on this sample. Wave 10 cost more among its eight matched survivors, and waves 11–14 had too few matched survivors for a difficulty verdict of their own.

### The 64 px/m take

**Keep the take.** A player can see the striped slab turn toward Rivet while a white-helmeted contractor aims from behind it, clearest when the two riflemen spread apart along the kerb.

Seed 3, wave 9, average bot, greedy picks and wheel controls. Both arms used the five shipped signatures (`robot_thug+riot_cop+swat+robot_gunner+contractor`). The right arm added `shield_robot`. Both spawned wave 9 at tick 8,657. The recorder sought to `--take-tick=9500`, then captured tick 9,501 as frame 0. The right camera followed shield 100. By frame 533, the left arm had cleared the wave and opened its upgrade picker.

From tick **9,512 through 10,252** (frames **11–751**, 12.35 s), shield 100 stayed between contractor 104 and Rivet on all 741 simulation ticks. The observer used the Round 1 facing, projection and 30° checks on the same squadmate throughout. The contractor stayed 1.21–2.38 m behind the shield and fired six rounds. The count of living foes within 12 m was 3–4 around the shield and 3 around Rivet. Rivet stayed in base form throughout the window, with no active ghost deployment.

| Right frame | Time | What is visible in the encoded master |
|---:|---:|---|
| 270 | 4.50 s | Rivet is left of the kiosk. The slab is edge-on at the kerb with a white helmet just behind the carrier’s right shoulder. |
| 400 | 6.67 s | Rivet has moved down into the road. The broad, striped face of the slab turns toward him and the rifle points left from behind it. |
| 533 | 8.88 s | Two white helmets are distinguishable. A yellow muzzle flash appears beside the slab as the nearer rifleman fires. |
| 720 | 12.00 s | The riflemen have separated. One is on the pavement and one is in the road. Both are to the right of the shield, with Rivet to its left. |

The contact sheet uses the central 960 × 520 pixels from each right-hand frame at native scale. The three `sig_screen_shield2` masters (left, right and side-by-side) each passed ffprobe as H.264, 1920 × 1080, 60 fps, 1,200 frames, 20.000 s. The n33 foes master index contains one side-by-side entry. This was the first capture. [Four frames](take2_frames.jpg) · [Observer window, camera IDs and ffprobe results](take2.json)

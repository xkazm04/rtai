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

# Night 42 · Read the street

**Promoted to the default profile on 16 December 2026.** The owner approved all four changes after the integration pass. The measurements below compare candidate 624cebd0e with Night 41 at 61cede7fce97f483ead1512ae92fd6416ff25112. The timing regressions in crowded and reduced-effects views and the human recognition waivers remain open.

## Watch and play

Start at **build/n42-review/index.html** in the primary checkout. Keep build/n42-masters next to it. Nothing needs a web server. The first 37.3 seconds are a 60 fps reel with early matched comparisons and staged sections marked on screen. Full street and Before use complete rain 11 runs from the beginning with a responsive average pilot. Both start at 32 px/m. Pauses for impact belong to the game. The two runs can diverge after decisions change. The full candidate film was recorded again on a7c83bf51. Its 4,175 encoded frames were byte-identical to the earlier candidate take. The 4,174 trace frames matched across 51,782 actor samples. All 38 eligible handoffs in the repeat retained the previous drawing. This repeats a known case and adds no events to the coverage totals.

Choose Play in the review to generate a launch command. From the repository root, play the promoted build using

```powershell
node tools/dev/run.mjs gauntlet --windowed --timeout=1800 -- --seed=11 --waves=3 --sky-n39=rain
```

Add `--bot=average` to watch. Use `--view=tilt` for 55°, `--view=tilt70` for 70° and `--view=top` for overhead. Use `--new-foes=off` for the established cast alone. Use `--n42=off` for the previous profile with the object lifetime fixes, or the reference commit for an exact historical comparison. Each lane can also be disabled individually with `--contact-n42=off`, `--mind-n42=off`, `--acting-n42=off` or `--finales-n42=off`. New tapes record the umbrella and the decision lane. Pre-promotion tapes with a flags header keep their recorded decisions.

## What to look for

1. **Who will act?** Look at contractor 28's turn in the rain 11 footage, then the contractor's helmet behind the van on the play-1 approach. The open-hand reach of the robot thug starts 24 ticks later, at the cue. At frame 436 the hand still travels about 60 px relative to the boot in one tick. Use the anonymous moving dots, flat silhouettes and regular films before viewing annotations. Independent human results are pending. The target is 20 judgments per featured kind and at least 80% correct for each. Agent viewing and measured masks cannot close it.
2. **Why change direction?** The blue cap by the ambulance calls the second survivor back. A contractor releases an obstructed route. The shield carrier opens a path for a partner. The new decisions can bring pressure sooner and hide the crossing behind a third body. Compare the first 600 shared steps in the pressure table. With the revision the player lost 2.92 more HP on average in the original cases and 0.45 more in the first unseen pass. The revised 42011 pilot dies in wave five, a wave earlier. No changes to damage, health or cooldown tables.
3. **Which family ended the action?** Use Test recognition on the reaction sheet. Then compare body and effects on the same clock. Watch the entry at the van in seed 42103 and the arm retraction on N42-093. At 55° the shield release on N42-311 is still abrupt. Street evidence and staged combinations are counted separately.

| Work | Evidence | Remaining issue |
| --- | --- | --- |
| [Footwork](n42-motion/REPORT.md) | 252 inverted samples fell to zero in three streets. All 12 mobile kinds halved their worst staged turn. On six reserved runs the highest per-kind median was 1.23 px and p95 was 1.68 px across 1,358 straight supports. | Seed 6 lobber 49 still moves 18.20 px at the boot on tick 4561. The staged lobber peak is 23.27 px. |
| [Decisions](n42-mind/REPORT.md) | Rapid changes fell from 62/848 to 22/856 in the original 30. One avoidable hold became zero. No stranded approaches, duplicate live claims, wave leaks or new timeouts in the final pilot sets. | On the 24 revisited seeds the lobber by the wall on 42022 pushes for 199 out of 238 ticks. It resumes attacking. Replaying old buttons after divergence can time out. |
| [Living poses](n42-acting/REPORT.md) | 351 staged transfers, including 234 exact tilted card transforms. The movement, silhouette and full-colour panel has 24 clips. | 81 multipart starts retain the pieces with up to 9.84 px of first-frame travel. At 640 × 360 the 55° warning loses colour contrast. The anonymous panel needs people. |
| [Final reactions](n42-finales/REPORT.md) | 28 mobile motion tracks plus seven mounted ones. All 546 paired cases passed with one drawing at entry and a bounded lifetime. All 235 eligible events in the selected street films kept the preceding drawing. | Seven of 20 proposed IDs lack a direct event in these street windows. Crowds still obscure some poses. Mixer admissions differ even when event requests match. |

The non-boss scope covers nine established kinds and four newer ones. The separate nine-wave film includes boss waves as controls. The 7,177 sampled living ordinary figures in boss waves kept their original cards. In the 24 revisited runs, all 24 show paired pouncers in wave two, a winch in three and a lobber in four. Nineteen runs show a snapper with a pair in six, eleven alongside a sentry. The warden remains in the quest. The register keeps every waiver.

## Decision evidence

| 24 seeds | Rapid changes within 30 ticks | Avoidable / all long holds | Clears | Deaths | Combat freezes |
| --- | ---: | ---: | ---: | ---: | ---: |
| Promoted rules | 114 / 1,412 | 7 / 36 | 9 | 14 | 1 |
| First unseen pass | 29 / 1,004 | 3 / 39 | 11 | 13 | 0 |
| Revision on known cases | 30 / 1,012 | 1 / 31 | 12 | 12 | 0 |

The 30 remaining long holds on the revision were 24 stationary sentries, one braced patrol officer and five quiet stops. Counting visible reversals instead of decisions changes the conclusion with distance. At 15 cm of actual motion each way, counts go from 34 to 12 to 14. At 50 cm, the count rises from one to four to five. See the [decision report](n42-mind/REPORT.md) for what changed in each trajectory.

All four production changes were combined in rehearsal 719ab4cbd. Five fresh runs and two independent process replays per run matched the decision-only branch byte for byte for both replay and actor trace. The five originals cover 25,771 ticks, 18,654 packed inputs, 428 checkpoints and 414 events. These include the previous wall approach, rain 11 with and without the newer cast, ordinary 42011 and Dent 42022. The only N42 simulation flag in those tapes is `--mind-n42=on`. The later merge changed panel tooling, reports and the debt records. The project tree at d4998cba3 was identical to that rehearsal. After optimizing the pilot, a second set of five fresh recordings and ten replays on a7c83bf51 again matched every original digest and actor trace from the decisions branch. The observer ran in temporary copies of the final tree. See **shared/replays2.csv** for the hashes.

## Director’s checks

The four owners worked in separate trees from 14:35 to 19:35 Prague time on 16 December. After rehearsal the integration tree took 368c7c047, 258f6536e, dfbc0c81c and e2e78d6e3. The combined cast tools grew by 661 lines. The integration debt fold records this. All 237 report citations resolved.

The following checks passed on 472558a85. The camera test correction at a7c83bf51 changes one test file only.

- The register lists 16 kinds, 17 waivers and zero issues. The reaction registration check passed. The native binaries matched their sources.
- All 71 scenarios passed. Native and GDScript matched through 1,200 steps, 40 checks and 3,502 floats. The deliberate parity fault was caught at step 629. Release compilation loaded all 1,700 scripts.
- Both smoke passes succeeded, 45 headless processes and 45 windowed. The existing headless sampler error at `project/features/combat/kills/kill_char_fx.gd` line 189 appeared in 18 runs across both settings. No new shader errors, timeouts or crashes.
- Two camera tests initially dropped the only strong reference to their arena. The fixtures now retain each arena for the test and explicitly check that a camera can outlive it. Afterward all 23 uncached lint checks passed over 3,883 scripts. Full GUT passed 8,066 with zero failures and three skips. Two tilt strips and a local prologue source were absent. GUT also marked a run-grid test with no assertions as risky. The runner reports 77 scripts on its existing leak allowlist.

### Automated player

The first set of 36 runs on d4998cba3 exposed a burst at input ticks 4911–4921, in the expert pilot's Ohm search. A separately timed copy of that search took 70.63 ms at the median of those eleven samples. Reading the profile once brought it to 15.99 ms. The integrated version prepares nearby candidates once and stops scoring a spot when its best possible result cannot beat the leading clear spot. Across those samples the median fell to 1.29 ms and the maximum to 2.19 ms. These are instrumented costs inside the pilot, separate from the windowed measurements.

The grid, tie order and random draws are unchanged. The full nine waves with experiments off and on and the forced crowd with experiments on matched the original search over 36,075 packed samples. The result files, live counts and sampled actor states also matched exactly. See **shared/pilots.csv**. A separate unit test compares pruned scores with exhaustive scoring on 3,072 sampled positions and settings.

### Matched windowed runs

The original comparison and retest each used 18 pairs at 1280 × 720, with the original build followed by the candidate, three times per condition. A fixed 60 Hz simulation ran with vsync disabled. The first 120 frames are warmup. Each pair uses the same seed, pilot and camera. The pilot reacts to the new decisions, so the two fights can diverge. Every run covers at least 90 simulated seconds. The table shows medians of the three run percentiles in ms, total frames above 25 ms, the longest unbroken series of those frames and the worst frame in each group. Arrows run from main to a7c83bf51. The interactive chart also gives the paired differences and the full frame traces.

| Encounter | p95 | p99 | Frames >25 ms | Longest series | Peak ms @ tick, main | Peak ms @ tick, candidate |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Day 70° | 10.495 → 11.593 | 13.506 → 15.401 | 52 → 7 | 6 → 1 | 57.844 @ 3994 | 37.244 @ 3328 |
| Rain combo | 9.947 → 8.919 | 11.764 → 10.804 | 11 → 3 | 1 → 1 | 43.55 @ 3239 | 40.462 @ 2369 |
| Rain 55° reduced | 8.641 → 11.291 | 11.315 → 14.274 | 39 → 6 | 6 → 1 | 52.835 @ 3996 | 32.852 @ 3327 |
| Flat overhead | 7.182 → 7.785 | 8.505 → 9.078 | 13 → 9 | 1 → 1 | 45.354 @ 3087 | 43.905 @ 3314 |
| Forced crowd 55° | 16.095 → 17.366 | 18.653 → 19.593 | 19 → 41 | 3 → 4 | 444.897 @ 2720 | 46.929 @ 852 |
| Nine waves | 16.916 → 15.084 | 20.48 → 18.493 | 166 → 18 | 10 → 2 | 58.113 @ 3994 | 69.658 @ 461 |

**Crowding remains a performance regression.** On the first pass the longest late run grew from 15 to 36 frames. The retest still has four consecutive late frames against three. Candidate repeat one has stretches of four, three and four, peaking at ticks 1850, 5592 and 5898. There were 39 living foes at 1850 in an ordinary wave. The latter two windows have 40 living foes in a mixed boss block. The ordinary changes are disabled there, but trajectories have already diverged. The largest isolated main outlier was 444.90 ms at tick 2720, including 432.75 ms in the loop. It remains in the sample. Do not attribute all of the elapsed-time change to the new art. The six diagnostic runs showed material run-to-run variation.

**Reduced effects need another pass.** All three low repeats exceeded the investigation threshold. A separate run on this branch with experiments off, decisions only and all four put the p95 draw count at 408, 640 and 640. Over ticks 3000–5849 the active count averaged 2.63 with the original rules and 3.70 with the revision. The decision change alone is enough to change what the camera needs to draw. The daylight view also crossed a threshold on the first pair. In the full progression, all three pairs improved at both percentiles. The final 36 runs matched the first 36 for fight outcomes and PlayWatch logs. See **shared/stress2** for this retest and **shared/stress** for the initial comparison.

**Waiting in the street.** In the crowded case an officer at tick 4281 held for 344 ticks. A second trace of actor 20 showed 98 ticks of cooldown and 246 with no clear lane under the squad rules. The next cue came at 4626. This is a long visible wait even though the actor still had a turn. In the complete progression, gunner 100 spent 193 of its 213 flagged ticks in recovery beginning at 14424. Other candidate alerts were stationary sentries or transfers with an empty street. A sentry cannot fail a walking test, but its intent while waiting still needs to read. See **shared/checked/waits.csv** and **shared/workload/onstack.gates.csv**.

### Restarts and engine messages

Each build opened the same rainy street 48 times in one process, played 550 frames per pass and sampled after closing. The original grew from 5,895 to 27,611 retained objects, 462 more on each restart. The candidate went from 5,642 to 5,644. Once both debug histories filled, passes 37–48 held at 5,644 objects, 2,133 resources, 12 nodes and zero orphans. Static memory ranged from 329,457,585 to 329,457,601 bytes and the GPU allocation held at 1,177,702,400 bytes. See **shared/life-final/closures.csv**.

Process exit is a separate issue. Some runs still print ObjectDB warnings, including 274 instances after the final nine-wave run. The old resource and allocator errors did not recur on the candidate. A verbose 550-frame rehearsal had 196 zero-reference objects on exit with experiments on. Keep exit warnings open even with stable scene restarts.

### Local evidence

These paths are relative to the main checkout. They are generated or local evidence outside Git.

- **build/n42-review** contains the screening room, street.mp4, chapters.json, events.html, events.csv, control-events.csv, reactions/index.html, reactions/coverage.csv, initial.html and performance.html.
- **build/n42-masters/shared** contains replays2.csv, replays2 and replays2-classic, earn/requests.csv, the per-process gate logs, and the timing scripts and CSV files for runs, pairs, outliers, waits and engine messages.
- **build/n42-masters/mind/proof** contains the larger replay ledger, input histories, case definitions, candidate revisions, and the local reproduction guide. **build/n42-masters/acting/review-moving/review.html** is the blind panel. **build/n42-masters/motion/watch.html** has frame-accurate foot comparisons. **build/n42-masters/finales/frozen** holds both exposures and the measurements.

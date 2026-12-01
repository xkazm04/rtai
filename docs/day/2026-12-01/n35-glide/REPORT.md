# GLIDE — three-quarter cop walks

Patrol, riot and SWAT now alternate a planted boot as they close on Rivet. At 32 px/m all 24 diagonal walk captures pass the 2 px sole and 12 px body limits. The largest stance displacement was 0.00096 px. The largest body jump was 6.28 px on the near rigs and 11.36 px across all hosts.

## W1 · Walk drawings

Redrew both diagonal columns of the three planted eight-drawing walk sheets at both camera pitches. Each stance carries weight on one shoe across four consecutive drawings before the shoes exchange roles. The riot cop carries the pale blue slab and baton. SWAT keeps the NVG helmet and long rifle. All six sheets use the shipped 240 × 256 cells. Across 96 redrawn cells the alpha silhouette matches the height of the corresponding side-walk row exactly, lands on feet line 224 and contains zero strong green or magenta key pixels. All pixels in the other three columns matched the base sheets. The six existing import settings still apply.

Used 12 of 24 Codex generation slots, six reference-plate edits followed by six stride cleanups. The first generation repeated the touchdown. The second used independently posed boots. At a few crossings the far toe needed pixels from another drawing of the same shoe before it could be tracked. The six final SHA-256 values match the December provenance ledger. The masters folder contains both sets of reference plates, jobs, generated images and fitting scripts.

## W2 · Foot registration

The selectors in [cast_step_soles.py](../../../../tools/art/cast_step_soles.py) follow the exposed lower outline of the chosen shoe, including where the other boot crosses it. Regenerated the patrol, riot and SWAT anchor arrays from shipped alpha. Only the two redrawn walk columns and their mirrors use the new placement. The drawing interval is capped at 0.1765 m to fit the diagonal stride. A stance keeps its foothold as the rig turns. When travel opposes the drawn stride, that shoe plays its four poses in reverse. The torso rolls toward the actor within 22% lean and 12% stretch.

The flag `--cop-step=off` restores the previous placement on the new art. The before arm of the movie uses the original art **and** placement at `637e8a6c5`. The branch decision is “n35 cop diagonal walk” in [decisions.md](../../../decisions.md).

W1 is commit `4d7a3dcd1`, W2 is `29c6e368a`, and the comparison and reversal tests are in `08399204f`.

At 32 px/m the table reports the worst complete stance and largest jump between consecutive rendered body positions, before → after. Walk speeds are 3.2 m/s for patrol, 2.8 for riot and 3.4 for SWAT, from the normal gameplay-speed selection in the cast capture.

| Kind | Pitch | Down-right sole (px) | Down-right body (px) | Up-right sole (px) | Up-right body (px) |
| --- | ---: | ---: | ---: | ---: | ---: |
| Patrol | 70 | 4.00 → 0.00083 | 4.77 → 5.15 | 4.10 → 0.00081 | 4.57 → 6.28 |
| Patrol | 55 | 17.46 → 0.00080 | 7.38 → 4.90 | 16.90 → 0.00076 | 6.77 → 4.13 |
| Riot | 70 | 16.59 → 0.00095 | 7.60 → 2.47 | 26.14 → 0.00081 | 9.10 → 4.43 |
| Riot | 55 | 16.49 → 0.00081 | 7.28 → 4.27 | 20.87 → 0.00091 | 8.04 → 3.53 |
| SWAT | 70 | 26.25 → 0.00077 | 9.17 → 3.56 | 30.55 → 0.00080 | 9.31 → 3.95 |
| SWAT | 55 | 25.75 → 0.00070 | 8.32 → 2.33 | 28.18 → 0.00082 | 8.12 → 4.61 |

The J4 down-right complaint also reproduces frame by frame. Median sole motion at 70° went from 1.45 to 0.00025 px/frame for riot, 1.76 to 0.00022 for SWAT and 0.41 to 0.00027 for patrol. The test projects the painted sole through the displayed sprite transform and measures the diameter of every complete contact. The stock capture covers down-right and profile. A scratch copy also films up-right using the same actor hosts, sampling and thresholds. Mirrored contacts and aimed reversals have separate GUT coverage.

## W3 · Matched takes

In this report, `M/` means `C:/Users/kazda/kiro/gtai-masters/n35/glide`.

- `M/gauntlet_diagonal_32ppm.mp4` pairs equal native-size crops in a 1920 × 1080, 60 fps frame. Gauntlet, seed 3, expert bot, wheel controls, combo picker. Ticks 2200–3514 cover 25.25 s of waves 2 and 3, including picker holds. The comparison checked all 3,960 recorded frames for identical ticks, Rivet screen positions, diagonal subjects, facings and projected rig positions.
- `M/diagonal_stances_64ppm.png` shows all 96 drawings from the game renderer at native scale. The camera stays fixed across each set of four drawings. The copper dash locates the support boot. `M/frames.json` indexes both takes.

In the pursuit the patrol boots spread, cross and exchange weight. The riot shield hides part of the far leg, but the near boot is visible as the slab passes over it. The rifle and NVG helmet make SWAT easy to follow through a turn. In the 64 px/m strip the leading shoe reaches beyond the centre of the soft shadow at full extension. Its sole stays at the same ground point through the next drawings. The live cut has only two up-right riot actor-frames. The fixed-camera strip and measured take cover both of that facing's complete stances.

The full seed-3 take yielded 203 complete four-drawing contacts. Removing camera translation and projecting the visible shoe into world coordinates gave a worst displacement of 0.00171 screen px. That includes 63 backwards patrol contacts. Across 8,059 live diagonal actor-frames the drawing's vertical scale stayed between 88% and 112% of upright.

## Verification and handoff

The stock cast-feet run improved from 21 to 49 passing rows out of 76. All 28 down-right walk rows passed, including patrol city walk at 1.4 m/s and arrival walk at 3.8 m/s. All 27 remaining failures were already present on the base, on profile or run rows. On those 28 rows, the largest sole travel was 0.00131 px and the largest body jump was 11.60 px. The three edited kinds had no `feet_scale` waiver to retire.

Two problems showed up after the first successful straight-walk measurement. The SWAT side stride stretched the diagonal drawing through a turn, compressing one live frame to 75% of normal height. The revised cadence and total stretch bound brought that turn back to 88%. Aiming at Rivet while travelling away also needs the same stance played backwards. The direction is chosen at touchdown and held until lift.



The full GUT selection (`node tools/tests/run_unit.mjs --changed=637e8a6c5`) finished with 5,120 passed, zero failed and two skipped. The radio-station test in the driving audio suite passed on its isolated rerun and was flagged flaky. An earlier run exposed a real regression where a perpendicular strafe could reverse the drawing order. The corrected selector reverses when the backwards component of normalized travel exceeds 0.25, and tests cover both sides of that boundary.

Full lint passed all 20 checks. All 68 scenarios passed. Native and GDScript city simulation matched bit for bit over 1,200 steps, including 40 snapshots and 3,502 floats. The parity control caught its planted fault at step 629. No digest moved.

Mutation ran after the code commit, in this worktree's scratch directory. Scores are killed / (killed + survived).

| Target | First sample | Focused rerun after strengthening the tests |
| --- | ---: | ---: |
| CopDiagonalStep | 16/17, three invalid | 3/3 on the retreat threshold |
| StreetPatrolPose registration and glide selection | 18/20 | 5/6 on the comparison-mode contact centre |

All three original survivors were caught on the focused reruns. One additional mutation survived in the older placement code. It subtracts the two vertical shoe offsets instead of adding them. Both offsets are zero for the full-glide diagonal comparison. No mutation timed out.

The full measurements are in `M/measurements/before.json` and `M/measurements/after.json`. The capture tracks, native cells, verification logs and mutation reports are in `M/measurements/captures.zip`. Renderer captures logged resource-cleanup messages on shutdown in both arms. Every delivered track completed and the raw movie AVIs were removed after encoding.

**NEED director.** At `project/dev/cast/cast_feet.gd:176`, use the displayed column to report the nominal drawing interval. The stock tool currently reports the side-walk interval for riot and SWAT diagonals. The archived two-direction capture records 0.1765 m. Both tools measure sole travel, body jump and observed cadence directly from rendered frames.

**Calls for the owner.** None.

Elapsed time was approximately 111 minutes, including generation, rendering and verification.

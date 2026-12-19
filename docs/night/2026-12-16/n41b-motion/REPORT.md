# Rivet’s planted sprint and Kronk’s recovery

This extends the first pass at 9fc5c6a58 with `--n41=on`. The independent switches remain `--rivet-n41=off` and `--kronk-n41=off`. This branch edits presentation and its tests. It preserves movement, attack and gameplay logic. All routes used scripted inputs or arena bots. The visual changes use the existing artwork. Neither switch changes attack timing.

## Watch these moments

Frames are zero-based in the encoded 60 fps pairs. Source frames refer to the uncut game takes. The game tick is the outer tick recorded by the probe. Hit stop can repeat a tick. Left is the first pass, right the revision. The normal camera uses 32 px/m. The lower panels in the two outdoor Rivet clips enlarge the same frame 2.5×.

| Clip | Pair frame | Source frame | Tick | What to watch |
|---|---:|---:|---:|---|
| Rivet · start | 68 (1.13 s) | 76 | 79 | The leading toe holds its gap from the dark seam from f66 to f70. Follow the trailing heel under the knee and the stop at f111. |
| Rivet · tight | 56 | 81 | 84 | The guard is present on the first blocking tick. The roll starts at f91, tick 119. |
| Rivet · pit | 196 | 257 | 254 | The live opponent closes. Rivet rolls past the fallen foe and blocks again at f218, tick 276. |
| Kronk · stamp | 123 (2.05 s) | 415 | 359 | Keep an eye on the crane pivot over the collar, then on the two rear stripes through f136–153. The two-foot stamp at f40 is unchanged in time. |
| Kronk · turn | 68 | 915 | 876 | The pads stay wide through a tight pivot. Check the raised boot at f82, source f929, tick 890. |
| Kronk · break | 95 | 773 | 665 | The 64 px/m shot shows one pad on edge as he rises from an interrupted jab. |

## Rivet

In the sprint clip, the gap from the **visible toe outline to the vertical street seam** closes from 20.4 to 9.6 play pixels in the first pass at f66–70. The revised gap stays between 11.2 and 11.6 px. This is measured in the magnified panes, divided by 2.5. The 0.4 px range is one sample in the enlargement. The corresponding source frames are 74–78, game ticks 77–81.

`project/features/characters/rivet_plant.gd` measures the right and left profiles and the two diagonals facing the camera. Each support lasts three painted cells when running and four when walking. Its target follows the signed sole mark on each print. `project/features/characters/rivet_sole_sheet.gd` lets the hip, knee and ankle take different amounts of travel. The heel starts long, then tucks in toward the hip. The collar and helmet keep the normal pose. The other directions, weapon strips, airborne drawing, guard, roll and reduced motion bypass this placement. In 310 rear diagonal samples from both sides, the drawing and placement matched the original within 0.000001.

The standard ruler measures the **mean horizontal travel during a held drawing**. The first-pass cap left the 3.2 m/s run moving almost the width of a boot.

| Camera | Walk at 1.8 m/s | Run at 3.2 m/s |
|---|---:|---:|
| 55°, 32 px/m | 0.70 → 0.00 | 15.38 → 0.00 |
| 70°, 32 px/m | 0.43 → 0.00 | 15.38 → 0.00 |
| 55°, 64 px/m | 1.24 → 0.00 | 30.42 → 0.00 |
| 70°, 64 px/m | 1.37 → 0.18 | 30.33 → 0.00 |

A zero means no travel detected by this ruler during a held print. The ruler still catches small losses in end-to-end drift. At 64 px/m the walk went from 1.01 to 1.50 px at 55° and from 0.685 to 0.86 px at 70°. The 70° run at that scale drifted 0.41 → 0.75 px. At 32 px/m the two runs each went from about 0.32 to 0.38 px. The live test measures the sole over **every frame of a complete support**. Its travel is the greatest separation of any two positions. Drift is the distance from the first drawing’s mean to the last drawing’s mean. In the live test, jump is the largest consecutive displacement. Rendered boot and helmet outlines are separate from animation targets.

### Actual movement at 32 px/m

We replayed the same pad inputs with a plain background behind the live player to separate the sole from the pavement, the glow and other characters. Measurements include both mirrored directions. Cameras follow the character. The probe removes their motion before measuring the foot.

| Motion | Pitch | Complete supports | Travel, px | Drift, px | Jump, px |
|---|---:|---:|---:|---:|---:|
| Profile sprint and stop | 55° | 8 | 13.96 → 0.75 | 2.07 → 0.43 | 13.84 → 0.56 |
| Profile sprint and stop | 70° | 8 | 14.20 → 1.56 | 3.20 → 0.83 | 12.10 → 1.37 |
| Diagonal walk | 55° | 7 | 14.11 → 1.30 | 13.78 → 0.73 | 10.48 → 0.98 |
| Diagonal walk | 70° | 9 | 18.37 → 1.64 | 15.44 → 0.66 | 12.13 → 1.07 |

On the two 67-tick figure eights, 173 consecutive pairs in one print averaged 1.30 → 0.26 px of travel. At the 20 cell changes inside a support it fell from 9.79 to 2.45 px. The 95th percentile fell from 21.91 to 16.12 px. At the two biggest changes, the new drawing retains part of the previous contact. The larger one still moves 24.23 px at 55°, source f258, tick 261. In the handoff-limits film, f53 shows this contact and f153 shows the 70° contact at source f289, tick 292. The lower panes isolate the same actor. In a separate stress test with 11, 13 and 17 ticks between changes, 21 handoffs averaged 0.69 px with a 2.24 px maximum.

The boot can still move a long way when the facing itself changes. In the figure eights that step went from 13.11 to 13.97 px across 24 changes, and its maximum fell from 56.0 to 45.71 px. Holding the last row longer would delay the visible turn. The 11 / 13 / 17 test includes a 54.01 px exchange between different rows. Head and chest motion in the figure eights did improve. Vertical motion of the helmet top and lateral movement of the middle of the body went from 0.98 / 1.00 to 0.56 / 0.63 px at 55° and 1.20 / 0.99 to 0.71 / 0.57 px at 70°. Each pitch has 90 pairs from runs of five frames or longer in one direction.

### Controlled straight runs

The separate test scene ran 16 cards at 1.8, 3.2, 6.75 and 9.3 m/s, on two pitches and at two scales. The table averages the six running lanes per view, two sides at each of the three run speeds. The handoff column averages the consecutive displacements between drawings within a support. Head step uses the top 18% of the mask at every drawing change, including the airborne drawing. Chest swing measures the movement of the middle band during a hold.

| Camera | Direction | Supports | Travel | Drift | Handoff | Head step | Chest swing |
|---|---|---:|---:|---:|---:|---:|---:|
| 55°, 32 px/m | Profile | 46 | 17.93 → 0.40 | 1.00 → 0.22 | 12.16 → 0.29 | 2.12 → 1.05 | 5.18 → 1.26 |
| 55°, 32 px/m | Diagonal | 72 | 27.89 → 0.86 | 26.25 → 0.45 | 14.82 → 0.56 | 3.62 → 1.06 | 2.78 → 1.55 |
| 55°, 64 px/m | Profile | 46 | 35.50 → 1.12 | 2.04 → 1.03 | 23.50 → 0.60 | 4.08 → 1.58 | 9.95 → 1.83 |
| 55°, 64 px/m | Diagonal | 72 | 55.23 → 1.47 | 51.99 → 0.73 | 29.47 → 0.92 | 7.16 → 1.74 | 5.21 → 2.61 |
| 70°, 32 px/m | Profile | 43 | 16.25 → 0.56 | 0.83 → 0.41 | 12.63 → 0.35 | 2.15 → 0.97 | 6.13 → 1.22 |
| 70°, 32 px/m | Diagonal | 93 | 23.75 → 0.60 | 22.72 → 0.33 | 12.13 → 0.38 | 3.68 → 1.25 | 2.69 → 0.94 |
| 70°, 64 px/m | Profile | 43 | 31.83 → 0.83 | 1.25 → 0.72 | 25.26 → 0.46 | 4.41 → 1.70 | 11.63 → 1.82 |
| 70°, 64 px/m | Diagonal | 93 | 47.09 → 0.94 | 45.46 → 0.28 | 24.14 → 0.50 | 7.37 → 2.36 | 5.36 → 1.53 |

The first wider cap lifted the entire figure and made the shoulders chatter. Letting both legs move together pinched the low glove. Re-anchoring a long walk halfway through the step lowered the worst travel but put a 6.4 px jump in one frame. I repeated both straight-line tests after revising the tight turns. All 1,840 PNGs matched the previous candidate byte for byte.

The chosen rail placement kept the last cell of the difficult diagonal walk at 4.03 px of travel with a 2.5 px maximum handoff jump. The deeper heel tuck caught the mirror-side glove. The retained tuck makes the knee gather before the broad stride changes to a square heel. A cut in the paint is still visible at start f71.

The first-pass and revised pad, start, crossing and seed 11 pit captures agreed on the shared gameplay fields in all 3,384 recorded rows at 55° and 70°. The first frame of the guard pose coincided with all 14 guard activations. Six rolls started on matching ticks. Maximum guard/roll transform difference was below 0.00004. All 56 selected PNGs from the regular, off and reduced runs matched their first-pass hashes. The 70° reduced-motion movie also matched the original byte for byte.

## Kronk

`project/features/bosses/kronk/kronk_transfer.gd` starts with both world contacts from the outgoing pose. The first four ticks keep its drawing and unload one leg. The bearing pad begins to move after tick six and settles later. The walk clock and footfall positions continue throughout. An attack, hop or hit takes priority immediately. `project/features/bosses/kronk/kronk_pads.gd` chooses a walk drawing from the actual pad positions. `project/features/bosses/kronk/kronk_ankles.gd` flexes each shin separately. `project/features/bosses/kronk/kronk_sockets.gd` seats the crane and claw on the drawing that is actually visible as the torso rises. The magnet follows the same game path and lock timing.

Five tuning routes supplied 6,668 tick records. Seven further style/seed pairs supplied 11,052. The latter were held out for the first check, then used to find and repair corner cases. The styles were press 41, human hug 73, human kite 97, turtle 141, duel 211, orbit 241 and parry 389. The game fields, attack state, both health values, physics positions, camera, stance, gait phase, ordinary footfalls and magnet state agree for every paired record. All 33 double stamps in the second set have matching timing and positions.

For each release the probe follows both pad marks for up to 24 samples or until the next pose or hop. It pairs each step by nearest total foot travel, then records the maximum of the smaller and larger displacement. Values below average these maxima in equivalent pixels at 32 px/m before camera pitch. They use the actual triangles for the new flexing mesh and the gait and drawing geometry for the rigid sheets. They are separate from the visible silhouette test.

| Release | Count | Smaller step, first → revised | Larger step, first → revised |
|---|---:|---:|---:|
| All | 161 | 30.27 → 10.73 | 61.65 → 20.24 |
| With a turn | 90 | 43.00 → 11.60 | 72.82 → 20.36 |
| Rear | 80 | 34.36 → 10.32 | 60.72 → 19.42 |
| Slam | 43 | 32.55 → 12.15 | 67.90 → 21.14 |
| Hit reaction | 10 | 29.68 → 15.39 | 50.33 → 26.80 |

These subsets overlap. On individual releases the smaller step got worse by more than 0.1 px in 21 cases and the larger step in nine. Neither measure got worse on the 90 turning releases.

Two intermediate takes showed a wide stance collapsing into crossed shins. It looked especially wrong after an interrupted attack. The release now waits to see the facing at the change of drawing. In profile and the rear quarter it can start on the open half of the same stride. In the three-way recovery films in the evidence folder, compare turtle 141 at f77, source f695, tick 660, and parry 389 at f75, source f829, tick 818. At release tick 646 the smaller and larger jumps recovered from 20.2 / 61.8 to 7.3 / 45.4 px. At tick 807 they fell from 30.5 / 32.2 to 9.3 / 16.2. The smaller foot still moves further than the original 7.6 px there. A glancing hit after the hitch now keeps the loaded pads in place while the body moves up to 0.25 m. A real step, a turn, a pose change or the strike takes over.

The transfer competes with the drawing’s turn. Keeping just the hips continuous still sent the raised foot through the other one. Matching a single static ankle offset to every walk cell twisted the rear pad into a triangle. Using separate rail weights and relaxing the heel during push-off retained a rounded foot. The claw can still hide a pad at stamp f136–153. Compare both stripes when they separate at f154. In the 12 principal probes all 4,874 mesh draws kept positive triangle winding. About 0.13% of the measured paint was stretched or compressed by more than twofold. The worst patch was in seed 23, source f423, tick 406. The lifted shin briefly compresses between the striped pad and the magnet.

For an independent check, we filmed the moving body in isolation with the 32 px/m camera. Across 13 release windows the mean peak movement of the two outer edges went from 23.7 / 31.1 to 6.7 / 14.3 px, measuring the steadier side and the larger change. The crown went from 23.3 to 13.3 px. For each adjacent frame pair we matched all points on the lower outlines to the nearest point in the other frame in both directions. The peak 95th-percentile distance in each release averaged 39.55 px in the first pass and 15.98 px in the revision. This avoids assigning a whole boot to the wrong side as it crosses the centre. One outer edge still moves 25.1 px at stamp f55, source f347, tick 300. The original maximum in that window was 16.0 px. At the two stamps, source f332 and f1079, ticks 288 and 932, the overlap of the two complete silhouettes was 99.77% and 99.80% by intersection over union.

Of 1,089 checked frames the projected crane pivot lay more than four pixels from the dark hull in 474. The claw did so in 367. Both counts are zero in the revision. At the lead frame the crane was 65.1 px away and is now 0.3 px. Merely touching the hull still left a poor connection on the windup in seed 23. See the extra wind comparison at f82, source f612, tick 595. Its left panel is the intermediate candidate. The revision allows the pivot to follow the locked drawing more closely. In a direct comparison with the previous candidate, the largest distance from the painted centre dropped from 63.15 to 16.93 px across 2,482 samples in 47 locked windups. The game positions of the magnet are identical.

There is a cost to following the printed torso. Across 680 changes of pose or fight state, the 95th percentile of the crane pin’s one-frame movement relative to Kronk’s position rose from 33.58 to 93.54 px at the 32 px/m scale. This is easiest to see at stamp f121, source f413, tick 357, when the raised body snaps into the braced drawing. The pivot now drops with the collar. Holding it in place there left it floating. Between these cuts, across 16,694 frames without changes to the facing column, pose or state, that 95th percentile fell from 8.06 to 6.82 px.

The movie itself is a second check. I searched eight pixels in each direction for the closest match to the striped rim. All 270 visible slam samples at 32 px/m and all 147 clear of the HUD in the 64 px/m duel matched at zero offset. On the separate seed 73 turn, the claw crosses the stripe at pair f77–78, source f924–925, ticks 885–886. The centre patch then favours an offset. Both outer patches still match at zero offset. All 48 active frames in that fight agree.

In the seed 1 duel the first jab activates on source f210, tick 187. The slam goes active on f413, tick 357 and releases on f425, tick 369. The next jab activates on f712, tick 617. The break starts on f717, tick 619, and the last jab enters recovery on f1015, tick 877. These are unchanged. The seed 1 reduced-motion capture and the independent capture with both motion switches off each matched their respective first-pass movie byte for byte.

## Checks, reproducibility and remaining limits

On the same machine as other active workers I alternated the first pass A and revised B, with one windowed renderer and no video writer in this lane. ABBA covered the 70° pad and seed 1 duel. BAAB covered the 55° pad and seed 73 fight. The following times pool two runs per build after game tick 60. The table counts rendered frames in one run, including repeated ticks in hit stop.

| Case | Frames | Median ms | 95th percentile ms | Frames above 25 ms in both runs |
|---|---:|---:|---:|---:|
| Rivet 70° | 362 | 9.23 → 10.33 | 11.23 → 11.76 | 0 → 0 |
| Rivet 55° | 362 | 9.24 → 9.59 | 10.93 → 12.49 | 0 → 0 |
| Kronk seed 1 | 1,144 | 11.14 → 11.42 | 15.44 → 14.82 | 1 → 0 |
| Kronk seed 73 | 1,038 | 10.57 → 11.73 | 13.46 → 15.26 | 0 → 0 |

All four medians were slower here. The first-pass 70° medians alone ranged from 7.90 to 10.24 ms. Comparing matching frames, the median change in process time during transfers in the two Kronk fights was +0.17 and +0.58 ms. Outside the release it was +0.20 and +0.68 ms, excluding hit stop. The shared run cannot isolate the cost of the new drawing. Rivet’s draw count matched on every frame. Kronk used one fewer call on 35 frames in seed 1 and 25 in seed 73.

I made a second pair of runs with temporary timers inside the drawing code. Each timed run matched its untimed tick and draw-call sequence. Over 362 pad frames, Rivet’s placement script and added draw callback together took 24 → 18 microseconds at the median and 41 → 101 at the 95th percentile. The callback alone ran on 182 frames. Over 1,144 duel frames, Kronk’s process, body drawing and overhead drawing together took 1.089 → 1.165 ms at the median and 1.418 → 1.500 ms at the 95th percentile. The timers include any interruption during a call and omit GPU work. Ordinary Sprite2D rendering falls outside the Rivet measurements.

The forced import and 42 focused GUT suites passed all 282 tests. Both final code commits passed all 22 pre-commit lint checks and the debt ratchet. The GUT process still logged 4,028 ObjectDB instances and 26 resources at shutdown. The first-pass and revised seed 1 boss captures both ended with the same Godot shutdown warnings including one CanvasItem RID, 1,389 ObjectDB instances, 260 resources and a paged allocator message. Their take commands exited zero with zero script errors. These are existing teardown issues. The timing runs exclude encoding. No manual playtest was performed.

The six review clips, separate takes, raw JSON and numerical checks are under build/n41b-masters in the main checkout. The archive retains the trials as well. A probe of all 176 movies reports H.264 at 60 fps. Each direction has frames.json, media checks and an evidence folder. The evidence folders hold the debug-only scene subclasses, analysis scripts and the extra cuts on the weak frames. The pair encoder uses native crops for the top view. All 1,135 frame pairs passed a comparison against the same source frame in both halves. The lowest peak signal-to-noise ratio in the native picture area was 36.56 dB in the green channel. The detailed commands and probe settings are in each evidence folder.

Run these from a prepared checkout with the usual native build and imports. Replace ABS_DIR with an absolute output directory and use tilt for the 55° camera. The uninstrumented scenes cover the course, the measurement ruler and the intervening fight.

```
node tools/film/take.mjs project/dev/rivet_motion/plant_course.tscn --unit=tick --from=3 --frames=420 --out=ABS_DIR/course.mp4 -- --rigs --clean --start=pad --view=tilt70 --ppm=32 --n41=on
node tools/dev/run.mjs project/dev/rivet_motion/walk_slide.tscn --windowed --timeout=150 --fixed-fps=60 -- --view=tilt70 --ppm=64 --out=ABS_DIR/ruler --n41=on
python -I tools/film/foot_slide.py ABS_DIR/ruler --out=ABS_DIR/measure.json
node tools/bosses/take.mjs --boss=kronk --bot=humanduel --seed=1 --ticks=1250 --ppm=32 --view=combo --res=1280x720 --movie --out=ABS_DIR/kronk -- --n41=on
node tools/tests/run_unit.mjs --select=test_rivet_plant,test_rivet_plant_turn,test_rivet_input_interrupts,test_rivet_beat_guard,test_kronk_transfer,test_kronk_plant,test_kronk_leg_pose,test_kronk_gait,test_kronk_sway
```

## Commits

- Rivet’s planted sprint, diagonal walk, moving contact, heel fold and tight turns are in f7217a75d, 1aab0a4a2, bb035cc51, 4da281cdf and 4a3cd3557.
- Kronk’s stance transfer, raised pad and locked shoulder are in 9b98dfb93, 5d4bb68ee and 131cf300d.

# Night 42 · Keep the last living frame

> This report describes the pre-promotion tests. [Night 42 now ships by default](../N42_INTEGRATION.md). Use `--n42=off` to compare with the earlier profile.

**Final reactions · D · experimental.** Compare `--finales-n42=on` with the promoted default. This is a presentation switch. The source of a hit, the event clock, the actor state, the reward and the drop stay with the existing game. Keep recognition open for human review.

## Start with the street

Watch the patrol at the van in the rain. In the first unseen run the vehicle completely hid the officer on the first frame after contact. The life counter was correct and the drawing still existed. The car sorter had stopped seeing the officer's feet.

The first fix kept the near figure visible but put a second, more distant one on the roof. The revised sort keeps the near drawing in front and puts the far drawing back behind the vehicle. Here the last planted step was already over the side of the van. There were only 4.8 px of road to the kerb, too little space for any prone drawing. The pose now slides along the van to the bumper over 20 ticks. The visual correction is bounded at 64 px in this exceptional case and 42 px otherwise. No change to the fighter or vehicle. See `project/features/combat/kills/finale_landing.gd` and `project/tests/unit/test_finale_landing.gd`.

Reproduce on the combined preview with seed 42103, average, rain, six waves, legacy controls, chainsaw loadout. Watch patrol 2 at arena tick 1680. In the masters, held/repeat.mp4 f613 is the original failure. Compare edgeA/repeat.mp4, edgeB/repeat.mp4 and edgeD/repeat.mp4 at f142. The final film is recheck/repeat.mp4 at f613. Keep the centre of the frame on the back of the van. The score floats above the original event, independent of where the pose finishes.

### Unseen sample

Eight runs selected before tuning, seeds 42101–42108. Use the actual events, including equipment changes, in the recorded windows. The first three use legacy controls for the selected melee actions. The standard wheel uses the claw for quick melee even if another tool is available.

- Combined preview fa78b35f0 recorded 176 lethal events. All 161 applicable events used the preceding sheet, cell and mirror, had one visible actor drawing and showed no live return. The largest displacement after camera compensation was 0.468 px. The 48 melee events already showed one elapsed arena tick on the first drawn frame. The other 113 showed zero. One landing failed the cover check, described above.
- The other 15 used existing routes. Ten were stomp waves, three were Kerf deployments and two had the rifle source. No substitute victim or forced family.
- With only D advanced to 5938e6d9e on combined preview a98fd7229, all 161 retained the handoff and single owner. No cover overlap remained in the trace. All eight result files, 26,494 gameplay frame records (including pre-roll) and 321,972 actor observations matched. The living card and pose data matched separately. See recheck/pilot-compare.csv. The repeat uses the same scenes and counts only as a regression check.

These eight windows include eight kinds, 11 event IDs and all seven motion families. The separate seed 2, 6 and 11 studies extend the real-event check across all 13 kinds. A stage pass does not establish that the bot or a player can cause every combination in a run.

The street viewer also includes three targeted loadout pilots and one complete nine-wave run.

| Preview | Windows | Eligible | Other routes | Largest compensated displacement |
| --- | ---: | ---: | ---: | ---: |
| a98fd7229 | Eight repeated windows | 161 | 15 | 0.468 px |
| a98fd7229 | Seeds 12, 15, 18 | 21 | 0 | 0.266 px |
| da056a2c6 | Seed 2, expert, rain, all nine waves | 53 | 51 | 0.469 px |

All 235 eligible events carried over the prior pose with one drawing. The full run includes three sentries and a shield carrier. It replaces the earlier excerpt from the same seed in the viewer. Keep other routes in control-events.csv. They include deaths during a boss wave and those from allied powers.

All 12 weapon bonuses listed for this mode occur as event IDs, along with claw and burn. In these selected windows 13 of the 20 proposed actions appear as literal event IDs. The other observed ID is flamethrower. Do not infer direct contact from an attributed burn. There is no direct event here for assault_rifle, mini_nuke, electro_gun, claw_shock, molotov, ray_gun or homing_shard. The stage and the street are separate evidence.

## What changed

`project/features/combat/kills/street_finales.gd` listens for attribution, then accepts only ordinary guard deaths credited to the player in a regular gauntlet wave. The full announced roster determines the boundary, including delayed boss members. The last visible drawing can be a card, a rig's head card or a brace on a vehicle. Capture it with the current transform, mirror, crop and residual recoil. Keep the existing signature holder or machine effect in charge of lifetime. A new motion track takes over its drawing. The signal still travels through the original kill and machine pipelines. No extra damage, sound trigger, random draw or cleanup clock.

`project/features/combat/kills/finale_motion.gd` samples the existing facing and velocity at the event. A running stride can carry through the fall. A planted stance can rock, lock or pivot in place. The seven action families have two mobile starts for each body type. A sentry has seven separately named mounted tracks with eight timing paths and stays on its base. An interrupted or committed action can share the planted ending while keeping its own starting drawing. The moving, committed and interrupted starts are not three independent endings.

| Family | What to watch with external effects hidden |
| --- | --- |
| Impact | A dip on a planted frame, a skip when running, extra breaks in repeated hits |
| Heavy | A rock or an arc with a second landing beat on the heavier chassis |
| Claw | A short pull, then a turn through the planted or travelling side |
| Blade | The timing of the release after a cut, a pause or a shudder |
| Electric | A rigid stop, a motor step or a collapse from the locked pose |
| Fire | Two alternating weight shifts, then the last supporting step gives way |
| Energy | A held outline, a delayed fall or a short oscillation |

The existing human signature grids continue to their own last drawing. A two-frame lead into a generic fall sometimes put a discarded hat back on the head. The older tables remain authoritative for route selection and timing. Drawing measurements live in a separate generated table. Verify it with `python tools/art/finale_registration.py --check`. The presentation keeps the established policy for reduced motion, reduced human effects, disabled machine deaths and flat view. Standalone scenes read the same melee eligibility rules lazily to avoid a script initialization cycle.

## Comparisons and rejections

- **Timing alone** left 10 of 70 sampled human figures missing on entry. Carrying the drawing removed all ten and reduced the 95th percentile jump on entry from 27.59 to 5.44 px. But the held drawing made subsequent transitions worse. Registering the illustrations to their measured centres reduced steps over 12 px from 148 to 27 on people and 123 to 3 on machines in the matching early 182-event pilot. These are measurements of the largest ink component from frames 35–97. Detached equipment can change which component wins.
- **Carry shader state too.** Identical geometry and texture were insufficient on an interrupted snapper. Preserving the individual plate recoil on entry and releasing it over six ticks removed the visible reset. Two later passes on 221 matched cases reduced large steps from 60 to 32. SWAT case N42-245 fell from 32.94 to 8.64 px.
- **Size as well as position.** On 18 paired gunner cases the square root of the painted area ratio on the first change of sheet had a median of 0.59. Reading the padded cell's standing height brought it to 0.95. The thug moved from 0.68 to 0.89 and the contractor from 0.77 to 0.92. A universal correction enlarged the door carrier at 55°. Keep that sheet at its low-angle size.
- **Loose equipment.** A shield travelling sideways in one drawing looked like a pop. At 70° each final cell has a clear gap between the two pieces. The panel now slides out separately over six ticks. Across nine matched cases the median maximum shift of the trimmed ink centre fell from 30.36 to 10.81 px. The largest-component measure rose from 5.91 to 29.04 px as the two parts separated. Inspect N42-308 f54–61 in both views. The 55° artwork joins the two pieces in four facings, so it retains the original painted separation. The trimmed measure still reaches 22.67 px on that angle in the pilot.
- **Damage numbers.** A first pass lifted the text clear but lost eight nearby numbers. The selected pass checks neighbouring positions. In 38 matched street events the bright-pixel count in a 50 × 60 box over the final pose went from 9,490 to 34 with all 38 nearby numbers still present. Legibility still needs review.

## Controls and limits

Earlier rain 11 comparisons recorded identical game traces and results across 3,748 frame records and 46,205 actor observations with D alone. The newer kinds disabled gave 3,403 frames and 41,955 observations. The flat-view film pair was byte-identical. With the new decisions active, the comparison with the other three changes enabled matched 4,174 records and 51,782 gameplay observations. The three staged squad situations matched 699 trace frames each. In a separate nine-wave film, the same late sentry window matched 516 frames and 5,676 gameplay observations after the mount changes.

On D commit 5938e6d9e, 193 focused tests passed with three existing leak allowances. The 156 matched staged checks cover 52 cases per setting on both sides of the comparison. The four complete reduced-motion film pairs were byte-identical. Reduced human effects kept the earlier handling in all 20 human cases. With machine deaths disabled all 32 robot cases kept their earlier path. The other body type remained eligible where applicable. The original reduced-motion path still reported 20 human holders at the last sampled frame on both arms. The byte comparison establishes preservation of that path only. These are control cases outside the normal-effects grid. The quest warden remains outside the random roster. Existing warden and prologue tests ran in the focused set.

With every production change combined on 719ab4cbd, the officer at the van and the full seed 11 street were checked again. All 50 eligible events retained the previous drawing with one owner, maximum displacement 0.469 px. The vehicle window matched its earlier 3,174 gameplay records and 38,410 observations. The street still matched 4,174 gameplay records and 51,782 observations against the earlier decisions-only film. These repeated windows do not increase the street counts.

### Economy and sound

A separate observer on b24d3a5ba read the live gauntlet with the purse enabled, first with the decisions only, then all four switches. Three waves each in rain with the average pilot. Seed 11 used the standard controls. Seed 42103 used the legacy controls and chainsaw loadout. Across 4,175 and 5,988 frame records, death and hit reports, the list of drop positions, currency and results matched within each pair. The two runs each earned 42, then spent 0 and 40 respectively. The largest concurrent drop counts were 31 and 32.

All four recordings had 38 distinct victims, 38 death signals, 38 landed kills and 38 requests for the kill sound. The mixer admitted 37 versus 36 in the first pair and 31 versus 31 in the second. Its voice and cooldown rules apply in both. The layered accent is requested only after admission. The optional servo cue also differs. The aggregate hit cue counts including wounds matched at 23 and 65. See shared/earn/requests.csv. These are service counters. Sound quality and audibility need listening.

### Paired stage

All 546 unique rows passed on 5938e6d9e at 32 px/m. The established group contributes 378 cases and the four provisional opponents 168. At both 55° and 70° each kind has three starts for each family. Every kind exercises all 20 proposed IDs across its 42 cases. This produces 19 observed event IDs because both fire cases report burn.

| Body | Cases | Distinct motion tracks | Distinct resolved reaction names |
| --- | ---: | ---: | ---: |
| Human | 210 | 14 | 51 |
| Mobile machine | 294 | 14 | 19 |
| Mounted sentry | 42 | 7 | 9 |

The 28 mobile and seven mounted tracks describe motion. Several share a final drawing. The count excludes differences in colour and particles. The 404 direct events, 16 spelling aliases, 39 remembered fires, 39 ground patches, 12 direct shutdowns and 36 primed shutdowns each reached their recorded handler. No generic exit. All shutdowns are labelled separately. The original owner was a signature in 258 cases and the machine effect in 288.

Each case had one final event and one drawing on entry at frame 36, arena tick 37. The same owner remained until retirement. The first patrol in each of 42 crowded batches reached the shorter 72-tick budget, last submitted frame 107 and release tick 109. The other 504 used 432 ticks, last submitted frame 467 and release tick 469. Both exposures matched on pose, position and timing through the 490-frame window. The audit found no return of a living card, duplicated drawing or clipped landing. Submission can include a last tiny shrinking mark. Each of the 84 masters and 42 paired films has 490 frames at 60 fps.

On the neutral background, compare the ink centre at frames 35 and 36 and the worst one-frame step from 35 through 97. Use the trimmed projection of the whole drawing to keep a detached panel from becoming the main figure. The entry median and p95 were 0.06 and 1.69 px on the 210 human starts, 0.58 and 3.59 px on the 336 machine starts. The corresponding p95 of the worst step per case was 12.04 and 11.59 px. All starts had a drawing. The pressure eviction shrinks the first patrol. Its last few pixels fell below the 30-pixel threshold 72 times, all at frames 94–97, before the holder left.

- Watch N42-239 f38. The interrupted SWAT pose changes by 15.82 px on the first new sheet. On N42-093 f38, the outstretched arm of the committed thug retracts quickly, 18.79 px. On N42-311 f58 the joined shield separates at 55°, 22.67 px. With the largest component only, a change in which piece wins produces 31.37 px on N42-328 f75 at 70°. These changes remain visible risks after entry.
- For review sampling, compare all 21 pairs of action families at each of the 78 matched starts. The measure is the mean fraction of the foreground union that differs on each frame from 37 to 81. At 70° start with the committed contractor N42-064 and N42-082 (36.61%), then the interrupted winch N42-450 and N42-462 (31.04%). At 55° try the committed sentry N42-363 and N42-339 (29.09%). These are the closest pairs by this measure. Compression, position, markings and secondary contacts affect the mask even before the event. The metric does not measure recognition. See frozen/isolated/metrics/silhouettes.csv.

The register's human waivers remain open. No human panel judged the final reactions. A recorded owner can still be obscured by the player, a second actor, a vehicle or a deployment effect. The plate release and lettering pilots are visual checks. The silent captures cannot establish audibility.

## Reproduce the paired review

The game uses the regular cast and damage boundary on a marked stage with a fixed camera. Each batch puts 13 actors through one start at one pitch and injects the final event at frame 36. A sentry scans in place for the moving column. An interrupted start has an earlier nonlethal contact at frame 31. The matte hides external accents and contact shadows. Ink already in the original illustration remains present.

```powershell
node tools/film/finale_cases.mjs --out=build/falls/isolated --frames=490 --body-only -- --sky-n39=day --finales-n42=on
node tools/film/finale_cases.mjs --out=build/falls/composite --frames=490 -- --sky-n39=day --finales-n42=on
node tools/film/finale_review.mjs build/falls/isolated build/falls/composite build/falls/review
```

Open the resulting index offline. The audit compares both exposures at each frame and records the actual source, shutdown, animation, owner, first and last submitted drawing and cleanup tick. Burn with a remembered source and an unattributed patch are distinct in the record. A patch is assigned the game's molotov default. The quest spelling of the rifle ID is preserved. An electrical contact that requires priming records that step separately. A verified row establishes the staged route and its lifetime. Use the question mode to judge family recognition without the caption.

The local masters are under build/n42-masters/finales in the primary checkout. Keep held and recheck separate. The pilot notes are studies.md and checkpoint3.md. The paired stage lives under frozen and its browsable index and coverage CSV are under build/n42-review/reactions. These films are local outputs.

# The loading bay, second pass

16 December 2026 · n41b-street · base 9fc5c6a58 · automated play and staged takes

**Keep the cab, the two releases and the staggered presses.** The clearest change is the wave-two ambulance. Two officers previously vanished behind the vehicle they were guarding. Now the roof swings out from under their hands and they separate. Both begin moving on the same game step as before.

**Wave-three stall.** After a car left, the last officer could walk into a block that was still closed to Rivet. The isolated squad correction ends a 3,600-tick standoff. [The replay table](#a-held-wave-after-dent-takes-a-car) identifies every changed route and the failures when replaying old commands on the new game.

`M/` means `C:/Users/kazda/kiro/gtai/build/n41b-masters/`. Frame zero is the first displayed image of each 60 fps file. The clips play at normal speed.

The lead pair in each directory uses `--n41=on` on both sides. FIRST PASS is the completed Night 41 integration, REVISED is this branch's final visual build, 19a7cdae1. The wave-eight press was recorded earlier with the same final art. The separate boundary check below came afterward. The cab and patrol pairs show game scale above matching 2× crops. The presses are stacked at the same scale. Each directory includes unannotated 1280×720 sources, camera and seed arguments, QA fixtures, hashes in `evidence.json` and its three review choices in `frames.json`.

| Start here | Focus | What to watch |
| --- | --- | --- |
| `M/dent/cab.mp4` | 84 · 1.400 s | Follow both hands at the taxi. After it leaves, follow the loose cap and four streaks under the street lamp. |
| `M/squad/release.mp4` | 130 · 2.167 s | Both officers lose the ambulance. One looks up and folds his hand in, the other reaches into the space it left. |
| `M/printworks/paper.mp4` | 87 · 1.450 s | A page jams at the left delivery roller, catches the sill and curls. The other press is on its return stroke. |

The controls beginning with `--tree=build/first-pass` use a private copy of the clean integration and the same QA scripts. The wrapper's `modified` field describes the calling worktree. Early controls whose filenames end in 0 predate the wrapper and have the original take logs. The turntable, switchback, patrol matrix and adjacent press isolations are staged. The wave one, two and eight streets use the ordinary game loop. The custom pilots change inputs only. There was no human playtest.

## Dent

The upright steering card now sits over the windscreen of the selected model, with the left and right grips drawn on an articulated strip. Looking over the driver's shoulder uses the same torso with two live forearms. Looking straight down uses the complete overhead rig. The single preview follows the actual target, settles faster on a late press, and fades as the full apparition arrives. Sidelights follow the springing car. The launch leaves four scuffed tyre paths and a rolling cap with three successively shorter bounces.

- In the first turntable the ambulance's wheel was on the cargo box, about 42 screen pixels behind its seat. Repositioning the overhead drawing still looked like an emblem. The first upright sleeves pinched when steering. I limited the wrist pull, aligned the resting pair with the viewing angle and checked the deformed grip vertices against the projected rim. See `M/dent/raw/turn0.mp4`, `M/dent/raw/turnWinner.mp4` and `M/dent/proof/grip-S.json`.
- At 55° / 70° the 95th percentile seated gap on seven compass headings went from 4.44 / 4.54 to 0.84 / 1.20 px at 32 px/m. This compares two **second-pass** drivers, O and S. The first-pass rig has no comparable card. Include ±20° between headings and the worst seated gap is 1.26 px. None of the 1,260 hand samples showed a folded triangle. The gap can still reach 7.30 px during entry. The overhead arm targets stay within 0.01 px of opposite rim points in the regression check. Narrowing their outer glow made the elbows clearer on a pale roof. A stronger dark wash doubled edge flicker and was dropped.
- On the turntable's two held profiles, 95th percentile change in brightness within the shared cyan silhouette fell from 28 to 10. The share of cyan pixels changing sides of the mask fell from 7.61% to 2.64%. The measure includes intended idle motion and video compression. It covers seven vehicles at frames 11–22 and 103–121.
- In wave one of seed 24 the target became a van two ticks before commitment. The visor jumped 16.5 px between frames 83 and 84 in the earlier trial. Keeping the reach on the press cut that to 1.5 px in the final cab. This is the change in median yellow-pixel height within the helmet patch.
- In the staged two-sedan switch all 15 target reports match. Following six changes or returns, the first-pass driver needed another 3–4 displayed frames to exceed 200 cyan pixels in the relevant cab box. The revised one clears 526 or more on the first frame. Neither appears on the other roof. Ohm clears both roofs at tick 156, displayed frames 143–208. Its own targeting arc briefly overlaps at 159. See `M/dent/proof/choice-trace.json`. The mixed-cab take commits at 156 and lands at 171. The vertical pickup and corner cancellations leave no launched-car marks.
- The first tread attempt looked like little ladders. The retained version draws irregular tracks in one indexed mesh, then reuses the settled curves.
- In the seed 20 pair, 175 projected anchors agree. Against the identical scene with the bay effect muted, ages 32–71 show a median 127 bright pixels around the cap and 771 changed curb pixels outside it, up from 98 and 377.5. The tests use luma differences over +40 inside 11 px of the calculated centre and over ±24 outside 14 px in a 215×125 patch. Compression and the cap shadow contribute. Each arm has a separate muted control and its own cap trajectory. Both return to a median zero at ages 140–159. See `M/dent/raw/mark20CounterCtl.contrast.json` and `M/dent/raw/mark20CounterWinner.contrast.json`.

The wheel and reaching motion remain small at portable scale. A blast can hide the thrown car and the far streak briefly loses contrast under the lamp. The reduced-motion view keeps a seated driver and still tracks, without idle steering, spring motion or cap travel. With `--dent-n41=off` the inherited low cover outline can remain visible after a throw.

## Squad

In daylight the original officers are there, crouched behind the ambulance. Their hit-reaction card was compressed to 83% height and used a 70° pose even at 55°. At frame 108 only the edge of a cap clears the vehicle. In fixed boxes around the two holds at frames 104–119, median visible navy pixels rise from 66 to 224.5 and 81 to 260.5. This colour proxy includes compression. The increase persists at all three tested channel thresholds in `M/squad/proof/daylight-poses.json`.

The new rig plants both hands, bends hips and knees, turns to the actual partner and catches the weight with a free arm. On a blocked exit the hand folds to the chest. On a wreck it shields the face.

**Route for `M/squad/earlier9Winner.mp4`**. Start seed 9 in daylight, average pilot with Dent available. At 900 stop using deploy. At 1522 walk north for 27 steps, aiming along (0.66, −0.83), then deploy at 1549. The original average pilot reached the paired posts with 358 ticks of cooldown remaining. Driving directly towards the pair cannot clear the high wall.

Both claims end at 1550, frame 120 after twelve held frames in the recording. The two officers are at the same end. Number 15 has a legal exit. Number 24 has none and resumes ordinary orders immediately. At one and ten ticks after release both have moved 0.0078 m and 0.2528 m respectively. The near hand follows the turning roof for at most 40 cm and releases by age five. The windscreen briefly obscures the upper officer around frames 123–126. Watch the two hands at 130 and the ordinary shot by 134. An earlier trial drew a hand over the glass. Another briefly hid a bent elbow behind the officer's own shirt.

**Four staged controls** in `M/squad/branches.mp4` share a camera and opening position. Intact keeps the brace. Taken gives two exits. Blocked leaves one legal exit. Wreck changes the state while both patrols survive. This fourth pose is staged deliberately.

In six gameplay checks with optional `--car-combat=on` and a test loadout, five holders were braced the tick before impact and one was already moving. All six were down at impact. Claims cleared by the following step. Compare `M/squad/raw/cross20CtlR.mp4` and `M/squad/raw/cross20Winner.mp4` with `M/squad/proof/cross3.wreck.json`. The paired incident in `M/squad/raw/wrecks.mp4` aligns the two first visible wreck frames at 63. Upper views show the live outcome. Lower views show the survivor poses. All 124 holder samples and five car readings in this gameplay pair agree.

No added stun, aim delay, speed, reach or cooldown. Live volleys, damage, panic and warnings take priority. There is no late lunge when a shot interrupted the release. On seed 13 the previous lunge interrupted the return to normal orders. On seed 22 other actors can obscure nearly the entire response. The extra pose is for patrol cards. Reduced motion omits the catch.

The post placement correction is isolated in 7a20507b6 under the existing `--squad-n41` replay flag. North–south boxes now place the posts along their actual long axis. In the vertical pickup fixture one holder used to be over a metre from the bonnet. Both now brace and both find legal exits. All 81 horizontal coordinate cases preserved the three candidates in order. The stock gauntlet rows park horizontally. Opposite launch settings for replay retain the recorded flag in both directions.

## Input and street checks

Before the separate boundary test, 9fc5c6a58 and the visual revision compared positions, facing, health, attacks, destinations, car state and claims through the same 32-bit trace function. The packed runs also saved every input change as a decimal 64-bit value and compared the full series of step hashes. These checks sample game state and can miss unrecorded differences. The stock recheck and paired pilot revisit earlier seeds, so the rows overlap.

| Route | Matched steps | Input changes | Claim ticks | Paired ticks | Releases |
| --- | ---: | ---: | ---: | ---: | ---: |
| Average pilots, seeds 1–12, three waves | 45,704 | digest only | 4,253 | 73 | 1 |
| Packed stock recheck, seed 3 | 3,136 | 2,161 | 237 | 0 | 1 |
| Packed StreetHand, seeds 13–24 | 18,291 | 8,823 | 3,948 | 0 | 8 |
| Packed wave two, seed 9 | 2,316 | 1,636 | 663 | 28 | 2 |
| Packed optional car damage, seed 20 | 1,268 | 352 | 216 | 0 | 0 |

No mismatches, claims stale for two or more ticks, duplicate posts or conflicting exit destinations were recorded in these rows. On seed 3 the only ordinary release was already occupied by an attack at tick 2677. On the twelve fresh StreetHand seeds four releases were blocked and four had valid exits. Four officers were occupied on release. The revised pose yields to another 171 active attack ticks in that survey, including gaps between rounds. Gameplay choices matched in this pass.

`M/squad/proof/axis-summary.json` records the vertical fix during the pending commit and verifies the relevant source against 7a20507b6. The four packed datasets and their inputs are in the corresponding proof folders. Replacing the pilot with an idle source underneath InputTape replayed all 1,251 step hashes on seed 20 and all 2,316 on seed 9. Both matched in the first pass, the revision and the revision with reduced motion and Dent and Printworks disabled. The overhead view also matched on seed 20.

### Misses worth retaining

- The wave-one pilot waited for a holder on seeds 15 and 18 and got none in time. On 14 and 16 a rightward deploy could not see past a kiosk. An alternate input aiming along (1, −0.60) clears it at the same positions and press ticks, 676 and 661. Compare `M/dent/raw/watch14S6.mp4` with `M/dent/raw/adjust14S6.mp4`.
- **Inherited freeze in the visual control.** The unsuccessful straight-ahead variant of the seed 9 pilot later stopped making combat progress on wave three. Last hit or entry was tick 6140. The watch tripped at 9740 in both builds, with the same digest 1404977314 over 9,741 sampled steps. `M/squad/proof/walk9-freeze.json` and `M/squad/proof/survey-walk9inspect/` preserve this failure. The next test isolates this failure from the successful northward approach.

### A held wave after Dent takes a car

The last surviving officer could enter the next block alone. The rebuild after a throw or seizure replaces the local route map with the whole street window. Rivet still stops at the wave boundary. In `M/squad/proof/walk9-stall/comparison.json` and its two traces, he spent the last 3,600 ticks between 125.17 and 125.40 m. Officer 37 was between 136.29 and 139.06 m. There were no active car claims.

For this seed 9 rain route the pilot saves deploy from tick 900. On finding a pair he walks east for 32 steps, aiming along (0.6, −0.8), and holds that aim for 24 steps after pressing. A later throw at 2928 opens the route map to 154 m while wave three still holds at 125.4 m. Restoring the smaller map at rebuild cleared the wave in 4,124 steps but changed the fighter trace at 3046. That was too early, so I dropped it. See `M/squad/proof/hold-check/trial-compare.json`.

The retained change leaves that 154 m planning map intact and applies the existing wave limit to physical motion of living squad members. It runs only with the existing `--squad-n41` and `--squad-n40` paths active. Clearing the wave still releases both sides. The boundary test covers an actual cover removal, the next held block after a full-form seizure, ordinary in-bounds motion, bodies, station foes, release and both explicit exclusions in `project/tests/unit/test_squad_car_gate.gd`.

The first 3,143 fighter samples match through tick 3142. At 3143 the first pass moves officer 37 from 125.39959 to 125.44687 m. The guarded run leaves him at 125.40000 m on tick 3143. The first changed input comes at 3152. The fresh sample is in `M/squad/proof/hold-witness/walk.json`. With the same pilot logic, the run now clears alive in 3,939 steps, digest 69810254. The 2,745 recorded changes replay to the same digest, step hashes and boundary events.

**Cross-version differences.** Each row first differs at the first prohibited crossing, both with the fresh pilot and on replay of the old inputs. The first mismatching trace tick is zero based. The next column gives the first different pilot input tick. The last column counts elapsed steps when replaying the old commands after the encounters diverge.

| Route | Wave | Member | Cap, m | First difference | New input | Steps before → after | Old tape on new game |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| Eastward 9 | 3 | 37 | 125.4 | 3143 | 3152 | 9741 → 3939 | death in wave 3 after 7847 |
| Average 1 | 3 | 37 | 119.4 | 3681 | 3690 | 5330 → 4092 | death in wave 3 after 5978* |
| Average 3 | 3 | 33 | 123.4 | 2824 | 2879 | 3136 → 3149 | freeze after 7063* |
| Average 10 | 1 | 2 | 67.4 | 800 | 804 | 3448 → 3174 | cleared after 3448 |
| Average 11 | 3 | 33 | 111.4 | 2424 | 2448 | 7016 → 2909 | freeze after 9880* |
| StreetHand 20 | 1 | 1 | 59.4 | 959 | 1129 | 1251 → 1340 | death in wave 1 after 4353* |
| StreetHand 21 | 1 | 13 | 55.4 | 450 | 544 | 3011 → 956 | freeze after 4756* |
| StreetHand 22 | 1 | 10 | 57.4 | 585 | 616 | 2320 → 1052 | death in wave 1 after 5410* |
| Stock recheck 3 | 3 | 33 | 123.4 | 2824 | 2879 | 3136 → 3149 | freeze after 7063* |

An asterisk means the old recording had already ended. An idle input source then supplied no further commands. The ordinary and stock recheck rows for seed 3 cover the same fight. All revised runs in this table cleared alive with the original pilot logic.

Across 30 comparisons, 21 retained all inputs, trace samples and outcomes. This includes `--squad-n41=off` (3,714 steps) and `--squad-n40=off` (3,327 steps). The original and revised traces agree on 66,798 steps counting the unchanged prefixes. The 30 fresh same-build tapes replay all 72,868 revised step hashes from 46,937 input changes. See `M/squad/proof/hold-routes/proof.json` and the individual log, input and boundary files alongside it. The QA trace samples the fields listed above. Across all 10,274 claim ticks in the revised set, no duplicate posts, two-step stale claims or conflicting exits were observed.

**Full engine replay on seed 9.** State hashes agree at sampled ticks 2927, 2928 and 3142. The first changed sample is tick 3143. Event index 59 moves from 3150 to 3155, an attack warning after the crossing. The first different 60-tick checkpoint is 3180. The new recording and its loaded replay are byte-identical across 65 checkpoints, 75 event entries and the final state hash `71d4093f7a4802d3acd08047fcb83d78f5742b619ab0902c2a5c9ce46e09cfe2`. See `M/squad/proof/hold-witness/comparison.json` and `M/squad/proof/hold-witness/walk.replay.json`.

The seed 20 cab film ends at tick 910, before that route’s first crossing at 959. The wave-two release and car-damage checks remained identical. The separate film checks in `M/squad/proof/hold-film/` also match every actor and input sample through tick 801 of the seed 11 street, 515 in seed 11 daylight and 15689 in seed 4 wave eight. These are the last ticks of the corresponding films.

## Printworks

The print floor now has a meshed 12-to-6 drive, a pierced counterweight, illuminated delivery rollers and a moving shadow. A loose page buckles, tips, picks up ink and curls back against the sill. Alternate addresses reverse the machinery. Two hooded lights follow the actual evening grade. Wet glints break at the gutter, with a shorter shift at the edge as the plate closes. The artwork lives on the original retained quad, below the actors. Reduced motion holds the mechanisms still and disables the loose page. Day skips the work lights. Dry pavement skips the glint calculation.

**The late-wave failure matters.** Earlier 120- and 130-tick cycles appeared independent in the short pair. At frame 278 of `M/printworks/raw/wave8P14.mp4`, both presses dropped a page together. The final drive instead varies its speed through a three-stroke run of 360 ticks. Each shaft returns to its loaded phase at release. Page age itself stays linear.

Every neighbouring pair has 170–190 ticks between sheets for 166 ticks of visible travel. Across six neighbour combinations × 360 ticks, zero simultaneous slips. The eased shafts stay at least 102.19° apart. The platens come within 6 cm for only 13–14 ticks per loop. See `M/printworks/proof/cadence.json` and `project/tests/unit/test_printworks_timing.gd`.

- In the actual expert seed 4 run with greedy choices and `--rivet-floor=1`, adjacent bays start at x=188 and 216 m. The paired wave-eight files match all 46 sampled rows of location, wave, tick, weather, health and kill count, including 19 within the film. Watch the red warning below the right press at frame 178 of `M/printworks/wave8P18.mp4`. The lead pair stages two adjacent bays for a longer view of the entire motion.
- Across the first 180 frames of the isolated pair, neighbouring window brightness correlation falls from +0.992 to −0.753. Following the rotating inspection sector for all 400 frames, absolute contrast exceeds 20 in 383 and 374 frames on the predicted left and right drives versus 188 and 149 on the opposite clocks. The measure samples that marking alone.
- At half size, the original falling corner merged with the sill. In frames 161–183, the minimum number of pixels more than 35 luma levels brighter than the same bay without a loose page rises from 17 to 89 on the left. On the right, 178 frames later, it goes from 20 to 87. The page disappears after it settles. A reflected second sheet increased flicker, so the final gutter keeps the moving reflection of the press alone. Across two gaps at rows 375–384, the correlation between the closing plate and the reflected brightness changes from −0.655 to −0.950.
- In seed 11, paired press-on and press-off 160-frame checks show at most 0.028% in rain and 0.058% in daylight of pixels changing more than 24 luma levels on average in any sampled band from row 280 down. Encoding contributes to that measure. The 55° camera can crop the tops of the presses, and gameplay can shift the entire machine offscreen.

## Cost and checks

In the matched rain run of seed 20, median extra draws across the whole street were +26 at ticks 762–774, +15 at 788–825 and 0 at 900–909. The unbatched patrol trial added about 142 during the first interval. Each arm and leg now shares a stroke mesh at its actor depth. See `M/squad/proof/mark20CounterWinner-vs-mark20CounterCtl.draws.json`.

Keeping a still cab mesh across identical poses reduced the median cost of a 70° headless driver update from 35.71 to 1.62 μs. Updating every other frame went from 35.52 to 18.96 μs. Continuously steering stayed within a microsecond, 35.37 to 36.11 μs. Six groups of 480 calls per mode on a shared machine, with the same 1,260 grip measurements.

The paired rain samples in `M/printworks/proof/street-perf/` cover frames at ticks 300–740 of seed 11, 479 samples per run at 1280×720. I ran three configurations in both orders. Median draw calls were 978 with Printworks off, 980 on the first pass and 980 on the revision in both orders. At matched frames the press adds 2–3 draws over off. The complete revised street adds 0–6 draws over the first pass, median 0. Median texture memory rose by 0.063 MB. All six ended with zero orphans and the same ten post-warmup upload events.

The 99th percentile wall times on this shared machine were 21.79, 18.52 and 22.25 ms, then 21.65, 21.04 and 18.97 ms in reverse order. The timing samples do not establish a speed change.

Shutdown warnings remain. The baseline and revised game both report retained resources and allocator errors in capture logs. A matched 100-frame no-ghost verbose check found one extra pending driver strip during development. Collecting unused requests and removing the work lamp's self-reference reduced the first-pass 793 leaked ObjectDB instances and 193 retained resources to 783 and 189 in that check. See `M/printworks/proof/early-first-pass.log` and `M/printworks/proof/early-relay.log`. This does not resolve the shared exit leaks.

The 66 focused GUT files passed 383 tests with no skips. Three scripts have existing leak allowances. All six scenarios passed. The hook ran all 22 checks. The debt check flagged the street file at 204 lines. Consolidating four comment lines brought it back to 200. All other source bytes match the tested script, as recorded in `M/squad/proof/hold-witness/executable.json`. Debt then passed without a new allowance. All 383 tests passed again at a2b07bef0. A fresh project copy at that commit produced the same byte-identical engine replay. See `M/squad/proof/hold-witness/shipped/`.

I then reconstructed the measurements in a fresh directory using only the archived movies, take logs and helpers. All 31 regenerated outputs matched their archived SHA-256 values, including the driver masks, release comparisons, gutter time series and wave-eight clock check. See `M/dent/proof/rebuilt-metrics.json`. The full focused selection is in `M/squad/proof/helpers/checklist.txt`. The director owns integration gates.

## Reproduction

From an initialized worktree, use the existing `--n41=on` and compare against 9fc5c6a58 with that same switch. The three individual controls are `--dent-n41=off`, `--squad-n41=off` and `--printworks-n41=off`. Run the test and debt checks in the clean tree. Both film commands use tracked scenes. The local seed 9 verifier makes an isolated project copy in build, records the corrected route, loads the saved ReplayLog and compares every checkpoint, event and the final hash.

```powershell
node tools/tests/run_scenarios.mjs --only=arena_squad,car_combat,ghost_attacks,moves_street,quest1_dent,quest1_dent_lock
node tools/debt/debt.mjs --check
node C:/Users/kazda/kiro/gtai/build/n41b-masters/squad/proof/helpers/check-walk9.mjs
node tools/film/take.mjs res://dev/n41_street/night_street.tscn --unit=tick --from=500 --frames=316 --out=build/street-check.mp4 -- --n41=on --sky-n39=rain --bot=average --waves=1 --seed=11 --start-loadout=ghost_dent --pick-filter=ghost
node tools/film/take.mjs res://dev/n41_squad/car_break.tscn --unit=tick --from=55 --frames=125 --out=build/wreck-check.mp4 -- --n41=on --sky-n39=rain --case=wreck
```

For the additional probes, use a separate initialized scratch worktree for each revision. Copy the fixtures in `M/squad/proof/dev_qa/` into `project/dev/n41_street/` alongside its existing files and helpers from `M/squad/proof/helpers/` into the worktree's build folder. The frozen control helper expects a clean sibling n41-int at the comparison revision. The original film arguments are alongside each master.

Use 19a7cdae1 for the visual comparison. Supply `M/squad/proof/survey-duofinal/` as the survey-duofinal subdirectory in build.

```powershell
node build/control.mjs
node build/taped.mjs hand chancefinal 13 24 1 average both --start-loadout=ghost_dent --pick-filter=ghost
node build/tapesum.mjs chancefinal
node build/checkpoint.mjs chancefinal 20 first revised quiet top
node build/checkpoint.mjs duofinal 9 first revised quiet
node build/grip.mjs check
node build/reperf.mjs
node build/comparedraw.mjs
```

To check the film measurements independently, run `build/recompute.ps1` from a worktree under the night-wt folder after copying those helpers. It reads the published masters and creates a new ignored directory. Python with NumPy and OpenCV, plus ffprobe, are needed.

For the boundary check, use the revision containing the held-wave change. Copy the following folders into build keeping their original names. From the squad proof folder use hold-check, survey-axis, survey-crossfinal and survey-duofinal. From the Dent proof folder use survey-stockfinal and survey-chancefinal. Start with an empty hold-routes output directory.

```powershell
node build/control.mjs
$env:VERIFY_OLD = '1'
node build/routeproof.mjs walk.9 stock.3 'chance.20,21,22' off.9 off40.9 duo.9 cross.20 axis chance
node build/route-summary.mjs
```

## Changes in this branch

| Area | Commits in order |
| --- | --- |
| Driver, launch, handoff and tracks | ff771bccf, f28adc19b, d6a80e90c, 3246291f1, 19a7cdae1 |
| Patrol, interrupts and release | 5da324cc6, f492c87ea, 32b24087a, 7a20507b6, 1ae067e77, 0ae1eb3c2, 32414d173, 8534cb822, f19e05d4c, 02cb9923a |
| Press and light | f147a28e2, 42c5dc00c, 8d89442b6, e95c597d1, 3ac175be3, 7c1efdbe7 |
| Held wave after car removal | a2b07bef0 |
| Shared decode cleanup | 1fb9747a9 |

The trial log and rejected approaches are in `M/dent/proof/helpers/STREET.md`. The three review lists are `M/dent/frames.json`, `M/squad/frames.json` and `M/printworks/frames.json`.

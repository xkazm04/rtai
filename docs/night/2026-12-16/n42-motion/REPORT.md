# Night 42 · Footwork in traffic

> This report describes the pre-promotion tests. [Night 42 now ships by default](../N42_INTEGRATION.md). Use `--n42=off` to compare with the earlier profile.

The contractor now stays upright through the turn that put his head below his feet. Across three ordinary street runs, 252 inverted on-screen samples fell to zero. At both staged pitches, each of the 12 moving kinds cleared the travel targets and at least halved its biggest turn jump. The largest remaining jump is still conspicuous on the lobber.

Keep `--contact-n42=on` as a review switch. It defaults off. Main was 61cede7fce97f483ead1512ae92fd6416ff25112, and the final A build was 6054def73. The only shared runtime change from B is the regular-wave test d94ace60e. A reads actual travel after collisions. It does not change order selection, motor speed, facing, health, cooldowns or the simulation tick.

At touchdown, `project/features/characters/foe_landing.gd` considers the grounded drawings the character can reach. It prefers a boot near the previous landing and allows a shorter step during a turn. `project/features/characters/foe_support.gd` advances the drawing with distance travelled. The shoulders follow the character while the boot holds in world space, then the heel lifts a little before the next landing. A change to a distant card carries the old contact forward. A new occupant of a pooled rig starts fresh.

## Watch these moments

Open **build/n42-masters/motion/watch.html** in the main workspace. The 30-second reel has six unscaled 1280 × 720 shots at 60 Hz. All 1,800 decoded frames match the original films. Pause and choose “Show matching frame” to toggle the comparison. The reel shows the intermediate decisions. The tables and the final reruns use 6054def73. The simulator drove every street shot. The course is staged.

| Event | Where to look | What survived |
|---|---|---|
| Contractor 28 | Seed 11 rain, tick 2866 onwards, film frames 147–179, near (932, 532) | The boot moved up to 41.10 → 1.96 px per frame. Peak upper motion fell from 88.87 to 4.98 px. Inversions fell from 29 of 33 samples to none. |
| Lobber 49 | Seed 6, tick 4561, rim film frame 81, near (518, 445) | The loaded drawing changes as the rim swings across the leg. The boot still moves 18.20 px from a prior 45.59, and the torso moves 12.72 px. |
| Patrol 59 | Seed 6, tick 9192, mixed film frame 264 | Across a near-to-far handover the boot moved 44.99 → 2.17 px. The actor travelled 2.17 px. Upper motion relative to the motor fell from 41.59 to below 0.01 px. |
| Thug 97 | Seed 2, tick 14383, shield film frame 357 | The actor itself moved 50.17 px from a player collision. The boot moved 42.36 px and relative upper motion was 0.29 px. The contact calculation must allow real displacement. |
| Riot officer 37 | Seed 1637, tick 3220, separate recovery film frame 70 | Main moved 10.98 px. The first candidate regressed to 18.67 px. Releasing the shield brace around the loaded shoe cut this to 1.23 px. A fallen figure hides the feet, so this is a geometric check. |
| Pouncer 27 | Seed 815, tick 1479, frame 205 | The actor reversed after six ticks of sudden movement. The previous trial shifted a held boot 4.35 px. Retaining it on the same drawing cut that frame below 0.01 px and the whole support from 5.81 to 1.46 px. |

Frame numbers in these windows start at zero. Hit stop can repeat an arena tick. The full trace retains the outer tick, actor ID and observer frame. The *review* directory holds the paired native crops, timestamps and links to the source videos. In the first two reel pairs the lower rows come from d379f51a8 and c157c459d respectively. The final reruns reproduce both reported changes.

## How contact was measured

`tools/art/contact_pixels.py` reads the shipped alpha through the actual final card transforms. It uses the Rivet bottom-band ruler with separate boot windows where a cuff, claw, second foot or hanging rim would win. It subtracts camera translation and retains the actual 55° or 70° projection at 32 px/m. The marker overlays under *review/anchors* show especially misleading cells. The solver and the audit share a convention about which foot is carrying weight. A second check tracks a 7 × 7 patch in the rendered films. Across 19,387 held pairs, every kind and pitch agreed within 1 px on at least 98.8% of its pairs. That check does not validate hidden toes or a change of drawing.

`tools/art/contact_measure.py` requires the beginning and end of the support and all grounded phases, with a consecutive observed sample on either side. Travel sums the entire path, including any return. The jump column uses the largest adjacent-frame movement within such a support. A turn is a change of direction column or mirror, including a change of loaded leg. The turn test keeps hidden and airborne transitions. Upper motion is the displacement of the upper silhouette after subtracting actor displacement. A stationary sentry uses its front lip. The two walking rows of each newer kind count as separate held intervals only when visible on consecutive frames. Their exact leg assignments are provisional.

## Staged course

The real motor and cards run 2,256 frames per pitch in `project/dev/contact_course/contact_course.tscn`. Both films include eight headings, starts, stops, diagonal reversals, a wall slide, a blocked doorway, a parked car and camera movement. Cuts reposition the actors and are excluded from adjacent comparisons. Measurements retain 596 complete straight supports before and 882 after. The number changes with cadence. Per-kind medians ranged from below 0.01 to 0.07 px. Arrows show main → final. The median travel and largest within-step jump are final values. Distances are in pixels, and frame IDs point into *course/finalist55* or *course/finalist70*.

Checking the pitches separately gives the same verdict. The highest travel p95 was 1.40 px at 55° and 1.60 px at 70°. At both pitches the lobber came closest to missing the turn target, retaining 48.5% of its peak. See *analysis/by-pitch.csv* for the separate counts.

### Established kinds

| Kind | Supports | Median | Travel p95 | Largest step jump | Largest turn | Upper p95 | Worst turn frame |
|---|---:|---:|---:|---:|---:|---:|---|
| Patrol officer | 56 | <0.01 | 16.78 → 0.12 | 1.38 | 65.01 → 4.33 | 2.32 → 0.96 | 70° f1816 |
| Contractor | 51 | 0.01 | 56.55 → 1.28 | 0.86 | 25.87 → 7.82 | 1.94 → 0.37 | 70° f1415 |
| Robot thug | 47 | <0.01 | 68.97 → 1.20 | 0.75 | 43.25 → 7.84 | 3.34 → 0.67 | 70° f1828 |
| Robot gunner | 43 | <0.01 | 43.72 → 0.86 | 0.80 | 25.06 → 8.30 | 3.27 → 1.27 | 55° f1818 |
| Riot cop | 58 | <0.01 | 20.85 → 1.60 | 1.57 | 21.51 → 6.89 | 2.92 → 1.06 | 55° f1834 |
| SWAT | 58 | 0.01 | 30.89 → 1.60 | 0.84 | 46.80 → 8.32 | 1.23 → 0.85 | 70° f1815 |
| Rocket trooper | 69 | 0.07 | 36.25 → 1.40 | 0.85 | 22.34 → 4.54 | 2.28 → 0.39 | 70° f1824 |
| Shield robot | 124 | <0.01 | 8.24 → <0.01 | <0.01 | 23.87 → 4.11 | 4.28 → 1.90 | 70° f1438 |
| Sentry turret | fixed | — | — | — | <0.01 → <0.01 | <0.01 → <0.01 | 55° f806 |

### Newer kinds

| Kind | Supports | Median | Travel p95 | Largest step jump | Largest turn | Upper p95 | Worst turn frame |
|---|---:|---:|---:|---:|---:|---:|---|
| Pouncer | 108 | <0.01 | 17.07 → <0.01 | <0.01 | 30.08 → 6.40 | 1.74 → 1.23 | 70° f2159 |
| Winch | 92 | <0.01 | 17.08 → <0.01 | 0.58 | 41.88 → 9.92 | 1.97 → 0.83 | 70° f1795 |
| Lobber | 84 | <0.01 | 17.21 → 0.20 | 0.63 | 47.97 → 23.27 | 2.50 → 1.25 | 70° f1101 |
| Snapper | 92 | <0.01 | 17.08 → <0.01 | <0.01 | 30.44 → 12.55 | 1.14 → 0.96 | 70° f1322 |

No spawn rate, deployment rule or waiver changed. A complete interval on a newer kind confirms a held image and its ground mark. It cannot certify anatomical alternation. The contractor's occluded diagonal cells and the lobber's hidden rear contact do not count as complete stances.

A separate check followed the upper mark relative to the motor across a whole step. On each established walker the p95 range improved using either main's 596 intervals or the final 882. The four newer kinds are sensitive to that choice. Main translated each held drawing rigidly. On those original intervals the upper range rose from almost zero to 9.44 px for the lobber, 8.92 for the pouncer, 1.92 for the snapper and 1.81 for the winch. Across the final intervals all four improved. For the 70° lobber at frames 867–887, the upper mark lagged by 7.07 px along the step and moved 6.26 px sideways relative to its start, then caught up. This rocking remains a visible risk despite lower frame-to-frame jitter. The two *body-origin-window* and *body-same-window* tables in *analysis* show both comparisons.

There were 179 loaded points inside a staged obstacle out of 18,252 grounded samples before. The correction produced zero out of 18,304 in normal motion and zero out of 18,304 in reduced motion. This checks boot points against the actual course rectangles. An arm, trailing leg or accessory could still cross the boundary. The sentry drifted below 0.001 px as the camera moved. In play its largest base change of 3.20 px matched the forced movement of sentry 57 at tick 9404 of seed 2.

For the thug, gunner, shield, winch, lobber and snapper, all 24 reversal samples loaded the upper body before the first opposite displacement. Compared with reduced motion, the upper mark settled 0.73–1.19 px before reversal. After it, 22 samples reached 1.55–1.85 px. The first lobber reversal was weaker at each pitch, reaching only 0.69 and 0.79 px. The offset recovered by the end of the 54-tick follow-up. The effect is small. The gunner at 55° picked a different stepping phase in 468 of the full-course samples under reduced motion, starting at frame 474 after a 0.68 px difference in the stopped boot. Both reversal windows retained the same drawings, timing, position and heading.

## Ordinary and reserved play

Seed 11 used the average bot for three waves in rain. Seeds 6 and 2 used the expert bot for nine waves in rain. Seed 6 mixed the fixed sentry and moving fighters. Seed 2 had thirteen actors simultaneously at tick 14220. The reserved seeds were 314, 815, 925, 1126, 1252 and 1637, fixed before the first change. They include daylight, rain, a reduced-motion pair and both tilted views. After the frozen pass they became regression cases.

| Scope | Straight supports before → after | Highest final median / p95 | Largest turn before → after |
|---|---:|---:|---:|
| Three ordinary traces | 1,733 → 1,980 | 1.20 / 3.43 | 56.48 → 18.20 |
| Their filmed windows | 199 → 243 | 1.09 / 3.72 | 56.48 → 8.32 |
| Six reserved traces | 1,262 → 1,358 | 1.23 / 1.68 | 73.18 → 16.47 |
| Their filmed windows | 115 → 127 | 1.24 / 2.14 | 35.92 → 14.53 |

These are separate per-kind maxima. Complete street supports require visible travel within 22.5° of the net heading. The rolling traces include the lead-in to the recorded films. The ordinary traces supplied all 12 moving kinds. The reserved set supplied seven and no complete lobber stance. The ordinary film windows have only eight complete straight shield-robot supports and no complete trooper support. Each measured turn peak above 8 px fell by at least half in its own group.

Individual supports can still miss. Thug 60 in seed 2 travelled 10.17 px over a 20-frame support starting at tick 9497. The first 4.91 px jump coincided with damage at tick 9502. The mark returned to within 0.01 px of its starting point. Counting only the endpoints would miss this failure. Other actors and effects obscure this boot at impact, so only the geometry supports that measurement. The largest reserved turn is patrol 9 at tick 957 in seed 815. In the shorter reserved films, SWAT 28 in seed 1252 still moves 14.53 px at tick 3350. At this exact frame main moved 15.64 px. The **group peak** before was 29.21 px at another frame. In seed 925 the pouncer turn was below 0.01 px at tick 2323 but the next leg exchange moved 15.94 px three ticks later. A switch of legs can still show even when the planted section is quiet.

A SHA-256 comparison of the ordered frame records preserves camera, actor identity, pose intent, route state, position, velocity, facing, health and observed events. It removes only the rendered card, mirror, offset and apron fields. A separate pass checks presence, direction cell, flip, cue, hit, loss, release, active nonwalking cells and departures. These are observer digests. Native parity and simulator replay gates belong to the director.

| Paired observations | Three ordinary | Six reserved |
|---|---:|---:|
| Frames / actor samples | 28,590 / 303,312 | 15,977 / 188,104 |
| Releases / hurt / losses / new tells | 728 / 462 / 193 / 51 | 520 / 158 / 128 / 19 |
| Nonwalking pose samples | 27,771 | 3,426 |
| Inverted on-screen cards before → after | 252 → 0 of 123,650 | 97 → 0 of 82,033 |

No simulation sample, event edge, active nonwalking cell, displayed heading or card presence changed. Camera visibility is geometric. Another actor may hide a card even while its root or sole is inside the viewport. Human readability remains unmeasured.

The three ordinary pairs include 7,177 living ordinary-kind samples in boss blocks. No card changed there. The gate excludes entire boss encounters and their adds, including the war machine and Mulroney. The appliance warden stays in its quest. The original and switched quest yard films matched byte for byte. Four existing warden diagonal misses remain outside this work. Top view also matched byte for byte. The handheld check used a 1280 × 800 window. New foes disabled on seed 11 matched all 22,555 observed actor records between the two switch states.

The seed 1 contractor was genuinely blocked. From tick 3679 through 3995 actor 49 held a mean intent of 4.13 m/s, but travelled only 0.088 m at the car corner. The original card stayed in its run strip on all 327 stationary samples. The correction showed zero stationary run samples. It preserved the physical wait. B handles the route.

## Decisions over the five hours

| Prague time | Evidence and choice |
|---|---|
| 14:34–15:14 | Froze the main traces, chosen seeds and painted-foot audit. Corrected the observer to use the physical 720p viewport and final post-draw transforms. The 318-line dev course is retained through the February 2027 gait review, recorded in the debt ledger. |
| 15:14–16:19 | Compared full pin with bounded heel release over the same headings. Full pin won on shoe travel, with the largest per-kind p95 about 0.01 px. Releasing late in the step cut average per-kind upper p95 from 1.05 to 0.98 px while retaining a travel p95 at or below 1.73. The contractor's upper p95 improved from 0.57 to 0.42. Kept the release. |
| 16:19–17:24 | Transferred support through distant cards, course changes and reaction recovery. Kept the displayed warning stance in the solve. Corrected the lobber measurement where the hanging rim hid the boot and ran all comparisons again. Use the *review_control*, *review_fixed* and *review_cushion* tables in the archive. |
| 17:24–18:09 | Agent C chose the trial in six of nine randomized blind pairs, tied three and chose the control in none. The sample flagged the 70° claw as a false floor. A larger correction produced an 8.40 px shoulder jerk against an 8 px test, so it was reduced. A identified 10 of C’s 12 role clips and confused two motion-only examples. No human review or waiver closure. |
| 18:09–19:04 | Froze c157c459d before opening the six reserved runs. Repeated them at 475e08a6b, d379f51a8 and 6054def73. Avoided fitting landings to airborne backsteps. Corrected shield recovery and the patrol's unbraced turn. A radius-only strafe trial made upper p95 worse. Combining a small reach increase with bounded lean brought extra course travel p95 to 2.35 for SWAT, 2.46 for the thug and 1.20 for the gunner. The trooper's reset turn went from 22.34 to 10.52 without the stronger pilot's broad pose changes. A quarter-metre pouncer pivot still missed the filmed p95 target. Keeping one support over a same-drawing reversal succeeded. |
| 19:04–19:34 | Held production at 6054def73, repeated controls, checked the exact 55° movie and telemetry hashes, examined failures and verified local playback and links. |

In an earlier combined crowd comparison the gunner improved from 4.76 to 2.62 px p95 travel but upper jitter rose from 1.93 to 2.08 px. That comparison used c157c459d versus 475e08a6b on the same B, C and D preview, with all four switches on. Across the final ordinary A-only traces the winch's upper p95 increased about 0.14 px from the previous trial, still far below main. The later B changes can produce different encounters. C independently tracked the bottom 5% of the pouncer drawing with A, C and D on. Across the same 270 frames in seed 815, camera and gameplay digests matched. At tick 1479, travel was 4.35 → below 0.01 px with no measurable change to upper displacement at two decimals. The combined verification belongs to the director.

## Checks and reproduction

The final scoped run passed all 150 GUT tests in 24 suites with 15,938 assertions. An exit warning reported 103 ObjectDB instances and 22 resources still in use. The unchanged `project/tests/unit/test_fight_shove.gd` alone reproduced those exact counts, both here and in a separate snapshot of 61cede7fc. All nine tests in that script passed. Running the other 23 suites alone passed 141 tests with 15,886 assertions and a clean exit. All nine A-modified suites passed 61 tests with no exit warnings.

Seven regression tests in `project/tests/unit/test_foe_reach.gd` exercised the last four corrections. A negative control replaced only the four contact modules in a private copy. At c157c459d all seven tests failed. At 475e08a6b three failed, at d379f51a8 two and at fad145de6 one. At 6054def73 all seven passed. The *checks/regression* logs preserve those intentional failures.

All 11 Python audit tests, the generated sole check and the enemy register passed. The register still has 16 kinds and 17 waivers. The final product commit passed 22 scoped hook checks. An additional capture of the 55° course at the committed revision exactly matched both the JSONL and movie hashes.

Use the repository launcher at 6054def73. On Windows PowerShell, from a worktree with its own local build folder, run the following for the staged film. Repeat with `--view=tilt70` and with the contact switch omitted. The initial course contains the same scripted contacts as the final one. The street observer is the director’s shared scene.

```powershell
$env:GTAI_CONTACT_LOG = Join-Path (Get-Location) 'build/steps.jsonl'
node tools/film/take.mjs project/dev/contact_course/contact_course.tscn --out=build/steps.mp4 --frames=2256 -- --view=tilt --contact-n42=on
python tools/art/contact_measure.py build/steps.jsonl --out build/steps
python tools/art/contact_register.py --check
python tools/art/test_contact_measure.py
node tools/enemy/register.mjs --check
```

The local masters contain *analysis/summary.csv*, the per-frame and support tables, *analysis/final-moments.csv*, paired trace digests, the anchor audit, 52 staged peak records, the ordinary and reserved frame maps, full takes, rejected patches and replayable analysis helpers. Filmed windows and rolling traces are kept separate. The director owns the integrated build, final gates and uncontended performance timings.

# Survival wave arena

Survival starts Rivet in the middle of a 44 × 44 m enclosed yard. The first enemy enters on tick zero. Each wave rotates a 21 m ring from its own seeded start angle, distributes the roster evenly, and releases one enemy every five ticks. Four cover boxes break lines of fire. The player can hold ground, circle a box or move to any wall. The camera follows Rivet.

## Run it

```powershell
node tools/dev/run.mjs survival --windowed --pick-view --seed=1 --waves=10
node tools/gauntlet/batch.mjs --entry=survival --profile=average --pick=greedy --seeds=10 --waves=10
```

The survival entry accepts the street’s human and bot controls, pick policy, bot salt, pick filter, pick presentation, seed, wave limit, timeout override and result path. Batch output defaults to `build/survival/batch`. Survival results carry `gtai.gauntlet-run/1` and `"mode": "survival"`. The batch CLI selects the yard with `--entry=survival`. The engine uses the existing flags, and a plain gauntlet batch runs the street.

## What changed

- **V1.** `project/features/gauntlet/gauntlet_live_wave.gd` accepts a member-position callable and tick spacing. The default retains street-anchor reuse, seeded offset and final wall ejection. `project/features/gauntlet/gauntlet_waves.gd` accepts a wave driver, with the original street driver as its default.
- **V2.** `project/features/survival/` contains the yard, ring and wave rules. `project/data/tables/survival.json` and its schema describe geometry, cover, cadence, deadlines and the composer table. The static route grid and the visible floor share the same props. The gauntlet composer, squad, bonuses, live-wave counters, picker, HUD and cards are reused. Deadlines are 90 s through wave 5 and 45 s from wave 6. A timeout stacks a roster. Clearing the entire field opens the owed picks. Rivet can move in any direction between the yard walls.
- **V3.** `project/features/gauntlet/bot/bot_view_arena.gd` reads the whole wave roster and wheel. In the yard the bot holds position when idle. `tools/gauntlet/commands.mjs` routes `--entry=survival` through the batch and replay commands, with validation in `tools/gauntlet/contract.mjs`.
- **V4.** `project/dev/survival/` contains the play entry and centre-start capture scene. Tests cover seeded rotation, 45° spread, radius and clamping, walking inward from all four quadrants, wall collisions, stagger, rosters, timeout overlap, manual picks and late deadlines. The street test checks its default provider against the existing anchors.

## Ten paired seeds

Both arms used seeds 1–10, average bot, greedy picks, wheel controls and a ten-wave limit. The street baseline was recorded at `ddb2e38d5`. All ten instrumented street replays produced byte-identical result files. Seed 1’s SHA-256 was `27719d0f13abc2ade0ef5713a9215c3e13843e7575eece896d5b2153e1931801`. Every batch result validated and the two batch manifests ran through `tools/gauntlet/compare.mjs`.

| Seed | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | Median |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Street wave reached | 5 | 10 | 10 | 6 | 6 | 7 | 4 | 10 | 8 | 4 | 6.5 |
| Survival wave reached | 6 | 5 | 6 | 5 | 4 | 5 | 4 | 5 | 5 | 4 | 5 |

Mean HP lost includes each started wave, through death when applicable. Mean seconds includes only clears. A dash means no observation. Neither arm timed out a wave.

| Wave | Street started | HP lost | Cleared | Clear s | Survival started | HP lost | Cleared | Clear s |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 10 | 17.4 | 10 | 16.3 | 10 | 20.8 | 10 | 28.7 |
| 2 | 10 | 14.4 | 10 | 15.1 | 10 | 23.2 | 10 | 30.4 |
| 3 | 10 | 15.7 | 10 | 14.0 | 10 | 22.5 | 10 | 24.9 |
| 4 | 10 | 41.8 | 8 | 14.1 | 10 | 20.4 | 7 | 25.0 |
| 5 | 8 | 61.2 | 7 | 26.2 | 7 | 24.1 | 2 | 20.7 |
| 6 | 7 | 49.1 | 5 | 19.3 | 2 | 13.2 | 0 | — |
| 7 | 5 | 35.3 | 4 | 15.5 | 0 | — | 0 | — |
| 8 | 4 | 52.9 | 3 | 23.1 | 0 | — | 0 | — |
| 9 | 3 | 24.1 | 3 | 28.5 | 0 | — | 0 | — |
| 10 | 3 | 101.8 | 1 | 26.8 | 0 | — | 0 | — |

Across waves 1–3, which every seed cleared, mean HP lost rose from **15.8 to 22.1 per wave** and mean clear time rose from **15.2 to 28.0 s**. A rear contact was a nonzero `CombatArena.struck` direction on Rivet pointing into the same half-plane as his facing at impact. This counts directional contacts, including reported blasts. It cannot classify attacks that omit that signal. Rear share rose from **128/823 (15.6%)** on the street to **157/675 (23.3%)** in the yard.

The comparison measures the whole mode, including the loss of travel time to repair between waves. Among bots reaching wave 5, median starting HP was **100.0 on the street and 20.0 in survival**. Lower mean HP loss on the fatal late waves therefore needs to be read together with HP on arrival and the clear counts. The same composer budgets remain in force in both modes. Raw per-seed wave damage, HP samples, clear times, roster counts, result hashes and directional counts are in the masters folder’s `balance.json`.

## Play evidence

[Survival film](<C:/Users/kazda/kiro/gtai-masters/n35/survival/survival-waves-3-and-6-32.mp4>) · [Street film](<C:/Users/kazda/kiro/gtai-masters/n35/survival/street-waves-3-and-6-32.mp4>) · [64 px/m still](<C:/Users/kazda/kiro/gtai-masters/n35/survival/survival-wave-3-64.png>) · [Pick screen](<C:/Users/kazda/kiro/gtai-masters/n35/survival/survival-pick-32.png>) · [Raw balance measurements](<C:/Users/kazda/kiro/gtai-masters/n35/survival/balance.json>)

Each film is 1,860 frames at 1920 × 1080, 60 fps and 32 px/m. Wave 3 uses seed 1. Wave 6 starts at 15.5 s with seed 3. Both entries use the real test player with wheel controls and greedy picks. The capture scene steps through earlier waves, then places Rivet in the middle for the survival opening. He retains his earned equipment and current HP. The measured batches ran continuously with no repositioning. At this resolution the camera spans 60 m horizontally, so the 21 m ring is visible at the sides.

On the street, several warning lines point toward Rivet from the same crossing. In yard wave 3, a launcher fires across his path while other enemies close from above and below. Moving along the wall leaves him open to the next angle. In wave 6 he turns and changes direction amid shots crossing the centre. This is a visual review of actual bot play. The human pick check separately drove the opening fight through scripted input, waited for the death hold, activated the Tonnage card's button and verified the next wave started.

The masters directory includes the ordered `frames.json` manifest. The raw AVI files were removed after encoding. Both street and survival Movie Maker runs reported Godot resources still in use during shutdown. All four segments reached their requested frame counts and had zero script errors.

## Tooling checks and limitations

- The batch CLI tests passed 8/8. The wider gauntlet Node suite passed 129/130. Its cannon-tuning test also failed on an isolated copy of the starting revision with the same values. **NEED director** at `tools/gauntlet/tune.test.mjs:699`: give the cap test an explicit current cannon damage whose allowed range overlaps the synthetic baseline, or revise its expected result for the shipped current value. It presently expects 16 from current damage 32 with a baseline of 8. The tuning helper keeps the current value when the bounds do not intersect.
- The batch snapshot hashes the shared combat tables. The archived measurements also record the survival layout hash. **NEED director** at `tools/gauntlet/table_snapshot.mjs:13`: include `survival.json` in the automatic table hashes for survival runs and use the selected composer’s repair tuning in that snapshot. The current combat and gauntlet tables both specify 10 HP/s. HP and clear times came from the live simulations. The survival batch’s dirty marker was the pending decision line, with gameplay committed at `a9a2bc23a`.
- At 1920-wide and 32 px/m, hiding the whole 21 m ring horizontally would require a narrower view or a larger yard. The shipped geometry follows the requested yard size. Both modes use the existing artwork and wave budgets. The original street replay hashes still match.

## Verification

- Lint passed all 19 checks. All eight survival GUT tests passed, including a real three-second fight with a stationary Rivet and foes advancing from all four quadrants. The default street provider passed its anchor test. The final no-argument GUT run completed in 341 s with 5,046 passed, zero failed and two skipped.
- All 68 scenarios passed in 540 s. Native and GDScript CitySim matched at all 40 snapshot checks over 1,200 steps. Their final hash was `94b2865f7f17d778`. The control mutation first diverged at step 629.
- The changed-file GUT run fell back to the full fast tier because the change includes a data schema. It recorded 5,027 passed and two skipped after the driving-radio test passed its isolated retry.

## Planted faults

Each file used the committed source, the survival GUT suite and a cap of 20 sampled variants. Scores below count killed / (killed + survived).

- **Ring placement.** The first pass caught 5/6. Narrowing the first angle to start at one radian survived. A new test samples 128 seeded rosters and checks that every octant can open a wave. An isolated rerun caught the remaining variant (1/1), giving **6/6 distinct faults caught**.
- **Wave flow.** The first pass caught 15/19 scored variants. A twentieth variant failed to compile. Two survivors removed the steps that preserve attribution for rounds still in flight and release the retired squad. The new wave-transition test caught both on rerun (2/2), giving **17/19 distinct scored faults caught**. The other survivors changed how unrelated corpses are filtered and the special case for a one-second timeout override.
- **Yard construction.** The suite caught **8/19** scored variants. One further variant failed to compile. Survivors included input routing, wall length away from the principal axes, repair setup and the kill feed. Some changes are equivalent at the authored 1 m wall thickness. The full bot batches and human pick run exercised both input paths separately.
- The yard check first exposed an untyped assertion in the extended test. After that was corrected, the stock runner stopped on its eighth variant when Godot exited before writing JUnit. The original source passed again in a fresh private snapshot. The remaining 13 variants then ran through the repository's same GUT oracle and deterministic sample, including the interrupted variant. All 20 yard variants have verdicts.

## Handoff

No gameplay decision is pending for the owner. The two director follow-ups above cover the existing tuning test and automatic batch provenance. For future quest balancing, the wave-5 starting HP difference is the main variable to isolate in a follow-up comparison. This lane took about 110 minutes, including captures and test runs.

## Call 2

The branch fast-forwarded to the integrated revision `4fa148103` before measurement. On that revision the original survival yard reached wave 5 at median 20.0 HP across its seven entrants. The street reached that wave at median 100.0 HP across eight entrants.

**Threat bearings (S1).** Survival projects each living squad member through the floor's actual camera transform. An approaching foe, or one aiming at Rivet, draws a small ink-outlined vermilion chevron where its bearing intersects the screen border. The chevron fades over the first 28 screen pixels as the foe enters view. The war machine uses two heavier strokes. The read uses the existing squad minds and screen-space HUD. `--edge-marks=off` restores the previous survival view. The street retains its existing HUD.

**Yard art (S2).** The four 22 m floor repeats use the city's existing painted loading-bay tile, with worn concrete seams beneath the crates and dumpsters. Jointed concrete caps follow all four existing collision walls. A view-only switch, `--yard-floor=dock`, restores the old floor and wall treatment.

**Batch tools (S4).** `tools/gauntlet/table_snapshot.mjs` now records the layout and selected composer table hashes and applies that composer's repair rate over the combat default, including an explicit zero. A fixture with distinct combat, street and yard values checks the three runners. The cannon cap fixture uses current damage 14 and baseline 8. It now genuinely crosses the cap at 16. The tuning helper was unchanged. The integrated revision also has a separate stale pistol-rate fixture. **NEED director** at `tools/gauntlet/tune.test.mjs:210` to give the pistol proposal fixture its original 4 Hz input or update its 3.2 Hz expectation for the current 2.5 Hz pistol. Its actual proposal is 2.0 Hz. Both original failures were reproduced in an isolated copy of the merged revision.

**Enemy register (S5).** The director can append the following spawner row. The roster evaluator reads the rules table's tier unlocks and exclusions directly. The survival layout's selected table is `gauntlet`.

```json
{"doc":"Survival uses GauntletComposer tiers, exclusions and boss cadence and places the resulting roster around the yard.","id":"survival","rule":"roster","table":"gauntlet"}
```

**Play evidence.** The 18-second 1080p60 films use survival wave 1, seed 1, the average bot, wheel controls and greedy picks. At 1.0 s three single chevrons along the top give a bearing before their owners enter view. At 6.5 s they spread across the upper border as the bot fights near the south wall. Comparing the old-floor films at 10 samples/s found additional vermilion pixels on the outer 32 px in 78 of 180 frames. The count covers sampled frames with at least one connected change of nine pixels. In the 64 px/m still, a painted loading-bay corner meets the slab joints above the south wall and the west wall is visible at left. The wall provides a reference point even as the camera follows the player.

[Finished yard, 32 px/m](<C:/Users/kazda/kiro/gtai-masters/n35/survival/call2-yard-wave-1-32.mp4>) · [Old floor and HUD](<C:/Users/kazda/kiro/gtai-masters/n35/survival/call2-before-wave-1-32.mp4>) · [Only markers enabled](<C:/Users/kazda/kiro/gtai-masters/n35/survival/call2-marks-only-wave-1-32.mp4>) · [Yard still, 64 px/m](<C:/Users/kazda/kiro/gtai-masters/n35/survival/call2-yard-wave-1-64.png>)

**Breather trial (S3).** The target was wave-5 median starting HP within 10 HP of the integrated street, with the yard retaining a higher rear-contact share. A field clear opens the shared pick cards. After the last pick the next ring waits at least 1.5 s. A wounded Rivet can use up to 9 s of sim time, with the composer's existing 10 HP/s repair and 3 s since-hit delay. The HUD reads “Repair break.” Once the minimum has elapsed, full health releases the ring early. Card thinking time remains paused, so lingering in the menu grants no extra HP. Live-wave timeouts still stack immediately. The first ring starts on tick zero. Both durations live in `project/data/tables/survival.json`; `--breather=off` selects the original immediate restart.

### Paired results

Each arm used wheel controls, the average bot, greedy picks and a limit of ten waves. Rear contacts count the rear half-plane at impact, pooled over all directional contacts. The street observer reproduced each uninstrumented result byte for byte. The wave table reports entrants, median starting HP and mean damage taken, including terminal waves. HP can exceed 100 after a max-health pick. Later rows describe only the seeds that reached them.

| Wave | Street entrants | Start HP | Damage | Original yard entrants | Start HP | Damage | Final yard entrants | Start HP | Damage |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 10 | 100.0 | 17.4 | 10 | 100.0 | 20.8 | 10 | 100.0 | 20.8 |
| 2 | 10 | 99.8 | 14.4 | 10 | 85.1 | 23.2 | 10 | 100.0 | 23.0 |
| 3 | 10 | 100.0 | 15.9 | 10 | 64.8 | 22.6 | 10 | 105.0 | 20.5 |
| 4 | 10 | 100.0 | 39.4 | 10 | 33.5 | 20.2 | 10 | 105.0 | 41.1 |
| 5 | 8 | 100.0 | 63.8 | 7 | 20.0 | 25.6 | 7 | 110.0 | 88.3 |
| 6 | 6 | 99.2 | 55.9 | 1 | 17.0 | 17.0 | 3 | 110.0 | 68.6 |
| 7 | 4 | 98.4 | 41.4 | 0 | - | - | 2 | 110.0 | 37.4 |
| 8 | 3 | 110.0 | 65.7 | 0 | - | - | 2 | 110.0 | 53.4 |
| 9 | 2 | 100.5 | 34.3 | 0 | - | - | 2 | 106.8 | 70.9 |
| 10 | 2 | 103.0 | 97.7 | 0 | - | - | 1 | 137.5 | 55.2 |

| Wave reached | Seed 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | Median |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Street | 5 | 10 | 5 | 6 | 6 | 7 | 4 | 10 | 8 | 4 | 6 |
| Original yard | 6 | 5 | 5 | 5 | 4 | 5 | 4 | 5 | 5 | 4 | 5 |
| Final yard | 5 | 5 | 9 | 5 | 4 | 5 | 4 | 10 | 6 | 4 | 5 |

The breather brings the wave-5 median from 20.0 to 110.0 HP across seven yard entrants, within 10 HP of the street median of 100.0 across eight. Across waves 1 through 3, with all ten seeds present, the final yard dealt 21.4 damage per wave against 15.9 on the street. Rear contacts were 225/857 (26.3%) in the final yard, 150/670 (22.4%) in the original yard and 127/796 (16.0%) on the street. The median wave reached stayed at five in the yard. Seed 8 reached wave 10 and seed 1 died one wave earlier. The shared budget and combat damage values stayed fixed throughout the trial.

All 30 result hashes were checked against their raw run files. The archive includes start HP, damage, seconds and timeout status per seed and wave, table hashes and contact counts. The three stored batch manifests also passed the comparison tool. [Paired balance data](<C:/Users/kazda/kiro/gtai-masters/n35/survival/call2-balance.json>)

A windowed human-pick check activated the first live card button, Ghost Tonnage, then captured the HUD 30 ticks later. HP rose from 96.23 to 100.00 and wave 2 began on tick 91 after the choice. The short label makes it clear why the field is quiet. In the wave-5 capture the war machine is 91 pixels below the frame at tick 5660. Its double chevron at the bottom reads distinctly even over a concrete seam. [Repair break after a pick](<C:/Users/kazda/kiro/gtai-masters/n35/survival/call2-repair-break-32.png>) and [war machine bearing](<C:/Users/kazda/kiro/gtai-masters/n35/survival/call2-boss-marker-32.png>).

### Verification

The original yard ran at the clean integration SHA. The street manifest records the same SHA with visual and tooling edits present. The final yard manifest records `c34762cb9` plus the breather changes subsequently committed in `0e5f33671`. A seed-1 replay from that commit matched the final yard result byte for byte with defaults and the original yard when launched with `--breather=off --edge-marks=off`. The two replay hashes are in the balance archive.

All 16 focused Godot tests passed. The full lint hook passed all 20 checks over 2,612 GDScript files. Both requested Node regression tests passed individually. Across the complete gauntlet Node suite, 130 of 131 passed, with the integrated pistol fixture accounting for the failure. All three films verified as 1,080 frames at 1920 x 1080 and 60 fps. The screenshot runs completed with no script errors, and Godot reported outstanding rendering resources at shutdown.

The breather mutation sweep covered all 20 generated changes in the new clear-field logic and caught 18/20. Both survivors stored one idle tick where the implementation stores zero, on completion or early release. The edge-marker sample initially caught 5/19 scored changes, with one additional invalid variant. After adding a test that records actual draw calls and a shifted-viewport fade assertion, all eight mutations on the three retested lines were caught. Four were previous survivors. Across the original scored sample, the tests caught 9/19 distinct changes. Most remaining variants affect stroke geometry, width, colour-layer presence or antialiasing. The native footage and boss still were inspected separately.

The changed-file run against the integration revision selected the fast suite because LaunchArgs is an autoload. It passed 5,055 tests, with two skips and one radio-action test that passed on isolated retry. The final no-argument GUT run passed 5,071, with zero failures and two skips. All 68 scenarios passed, including Quest 1 and the 60-second replay. Native parity matched the GDScript reference over 1,200 steps with the original final hash `94b2865f7f17d778`. The parity harness caught its planted fault at step 629. No golden or replay digest was re-pinned.

The defaults and measurement are recorded in `docs/decisions.md`. The director handoff consists of the survival spawner row and the separate pistol fixture above. Call 2 took approximately 83 minutes, from 01:34 to 02:58 local time.

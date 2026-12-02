# Machine walks and warden facings

The shield carrier and stack walker now transfer weight on the pavement. Both pass the 2 px sole and 12 px body limits at both pitches. The equipped warden passed all 32 facing checks with his existing art.

Branch `n36-feet` began at `28ab137b1` (`int-n36`). `M/` means `C:/Users/kazda/kiro/gtai-masters/n36/feet/`. The first entry in `M/frames.json` is the matched survival film.

## F1 · Base measurement

Fixed-camera renders at 60 Hz and 32 px/m used the roster walks, 1.6 m/s for the shield robot and 1.8 m/s for the war machine. Neither has a run. The figures below are the greatest sole displacement within a complete support stance and the greatest body displacement between consecutive drawings or held frames, both in screen pixels. Limits are 2 and 12 respectively.

| Kind | Pitch | Profile sole / body | Down-right sole / body |
| --- | ---: | ---: | ---: |
| Shield robot | 70° | 4.06 / 6.05 | occluded / 11.79 |
| Shield robot | 55° | 5.24 / 7.13 | occluded / 7.16 |
| War machine | 70° | 18.15 / 15.45 | 27.94 / 14.06 |
| War machine | 55° | 20.60 / 14.58 | 24.23 / 11.09 |

Captured the unmodified base with `node tools/art/cast_feet.mjs build/n36-feet/before 32 shield_robot,war_machine`. The base table uses the existing eight-drawing pad reader for the war machine. The stock base analyzer selected its legacy four-drawing reader for this eight-row sheet. The original shield slab hides the diagonal support boot, so those two sole entries have no defensible number. The roster supplies both walking speeds. [Eight-row reader](../../../../tools/art/cast_war_feet.py) · [Speed source](../../../../project/data/tables/enemies.json) · `M/measurements/before.json`

The base anchor files also listed older sheet hashes for all four active pitch sheets. Regenerating the anchor tables picked up the n35 shapes in the untouched shield columns as well as the new drawings.

## F2 · Planted walks

The shield retains the n35 slab. Both 4 × 5 walk sheets keep their original grid and four facing columns pixel for pixel. Redrew the down-right column at each pitch so each support boot has a visible lower edge, then registered both the profile and diagonal against their printed ink. The shield now pivots around that boot at its final display scale. Applying the scale after the pivot made the body jump at the exchange.

The war machine keeps the two stacks and projecting cannon. Fitted the two pitch-native chassis and piston sets to the n35 sheet and posed all 80 cells. Each pad carries the chassis for four drawings. The profile footprints yield 0.2107 m per drawing. The stock analyzer now reads the actual pad edge on this eight-row strip. An art-only pass met the straight-line bars but slid 35.28 px in the survival approach when the cannon tracked across the direction of travel. During locomotion the stack walker now draws the ground-travel octant and plants the pad in world space. Windup, fire and recovery use the weapon bearing. Easing the free piston through the p70 rear-quarter pass also removed a 12.99 px body jump in that take.

Final fixed-camera results below are 32 px/m screen pixels. Every row includes complete contacts for both feet. The separate 64 px/m capture passed all eight rows when normalized to the same units.

| Kind | Pitch | Profile sole / body | Down-right sole / body |
| --- | ---: | ---: | ---: |
| Shield robot | 70° | 0.00047 / 7.00 | 0.00067 / 3.71 |
| Shield robot | 55° | 0.00047 / 6.59 | 0.00057 / 3.39 |
| War machine | 70° | 0.00006 / 7.64 | 0.00026 / 8.84 |
| War machine | 55° | 0.00005 / 11.29 | 0.00018 / 9.15 |

The stance strips hold the camera fixed within each contact. The copper dash marks the touchdown. See `M/shield_robot_stances_64ppm.png`, `M/war_machine_stances_64ppm.png`, `M/measurements/after.json` and `M/measurements/after64.json`.

The standing height check uses the same spawned IDs, equipped down-right idle pose and camera. Each entry is the inclusive pixel height of the body and its gear. The shield uses its 2.0 m design height and 1.03 art factor. The war machine uses 2.6 m and 0.84. Rivet measured 77 / 75 px and the reference patrol 46 / 47 px at 32 px/m, in 70° / 55° order.

| Kind | Pitch | 32 px/m before → after | 64 px/m before → after |
| --- | ---: | ---: | ---: |
| Shield robot | 70° | 57 → 54 | 114 → 111 |
| Shield robot | 55° | 48 → 47 | 98 → 93 |
| War machine | 70° | 83 → 85 | 165 → 171 |
| War machine | 55° | 89 → 89 | 177 → 178 |

Four of twelve generation slots were used. All four final sheet digests match the December ledger. The shipped sheets have zero strong green or magenta pixels at alpha ≥128. The four source masters, generation prompts, references and fitting scripts are in `M/art/`. See `M/measurements/art-check.json`, `M/measurements/scale.json` and `M/machines_beside_patrol_64ppm.png`.

## F3 · Appliance warden

PASS. For each of the eight ordinals, a settled prologue patrol warden held the catch pole at the requested facing. A scratch scene derived from the game's cast lineup compared the displayed texture, column and flip on the actual head card with `RigHeadCard.frame_of`. All 32 combinations passed at 55° and 70°, at 32 and 64 px/m. The side views show the pole running continuously from the gloves to the loop. The mirrored profiles retain that grip and the loop clears the ground. The lowered loop in the frontal view stays attached. Both pitches keep the cap and waist chain. No warden art edit was needed. Review `M/warden_octants_64ppm.png` and `M/warden_octants_32ppm.png`.

## F4 · Survival

Wave five, wheel controls, combo view, 32 px/m, 1920 × 1080 at 60 fps with audio. An expert bot earned the loadout through wave four on seed 6. At the start of wave five Rivet held still and held fire for six seconds, then resumed expert inputs. The earlier seed-1 take kept interrupting the walk with hit reactions. Of twelve scouted seeds, seed 6 offered a four-second uninterrupted stretch of movement. Both final films cover ticks 7579–8658 and all 1,080 fighter positions, facings, camera transforms and tick numbers agree. Their combat result JSONs are identical.

During the opening, the old machine swings its cannon around while its pads skid past the pavement joints. In the new take a pad stays beside a joint while the chassis crosses it, then the opposite piston extends. The second approach shows the same weight transfer from behind. Across 393 visible moving frames the boss covered 11.16 m. The base reached 51.47 px of pad travel across a complete visible same-facing stance. The final take held every one of its 11 such stances below 0.001 px, with a maximum same-facing moving body jump of 10.15 px. Attacks, rest and changes of octant are excluded from those live contact measurements.

The paired film shows identical native crops with the original on the left. The two individual takes retain the whole playfield. Start at about 3.4 s for the approach and 14 s for the rear-quarter walk. See `M/survival_wave5_compare.mp4`, `M/survival_contact_32ppm.png`, `M/survival_wave5_base_s6.mp4`, `M/survival_wave5_pinned_s6.mp4` and `M/measurements/survival-matched.json`.

## Register handoff

| Kind | Waiver ready to retire | Dated PASS |
| --- | --- | --- |
| appliance_warden | facings | `docs/art/cast-audit.md:1181` |
| shield_robot | feet_scale | `docs/art/cast-audit.md:1182` |
| war_machine | feet_scale | `docs/art/cast-audit.md:1183` |

**NEED director.** At integration, sync these three hand-attested stages using the audit lines above. Both stages are listed as manual in `tools/enemy/stages.mjs`. No owner call is pending.

## Verification

The two dated decisions are “n36 shield walk registration” and “n36 war walk registration” in `docs/decisions.md`. Both use the existing `--cop-step=off` comparison switch. It restores the prior placement using the newly fitted sheets. The movie’s original arm uses both the old placement and original art at the integration base. No gameplay digest changed.

The base measurements and warden check landed in `aa03bae48`. War art and pad registration landed in `3bae79889` and `401c8b9e9`, shield registration in `dbb63f4db`, live war contact in `72368e3ec`, and the feet attestations in `7311b7cf2`.

- `node tools/art/cast_feet.mjs build/n36-feet/verified 32 shield_robot,war_machine` passed all eight measurements. The independent 64 px/m render reproduced the results.
- `node tools/tests/run_unit.mjs --changed=28ab137b1` passed 246 tests with zero failures or skips after the mid-stance turn and pitch test landed in `2ef578568`. The initial four focused walk and host suites passed all 23 tests.
- `node tools/lint/lint.mjs` passed all 20 checks over 2,665 GDScript files, including the tool tests and enemy-register checks.
- All 68 distinct headless scenarios passed. The first process exited during `prologue_pilot` after recording 35 passes and no failed assertions. The pilot then passed alone. The remaining 32 passed in four batches of eight through the same scenario runner. No digest needed a new pin.
- The first mutation sample for `project/features/characters/war_walk_contact.gd` caught 19/20 faults with zero invalid cases and zero timeouts. The survivor allowed either a mid-stance turn or a pitch change to keep using the old landing point unless both happened together. Added a test for each change occurring independently.
- The focused mutation rerun reached the shared brief’s 20-minute queue limit and stopped before launching. The new GUT test passed on the shipped code. A separate calculation using the committed p70 pad coordinates puts the survivor at (25.025, 0) on the turn where the test expects (5, 6), a 20.90 px discrepancy. The measured mutation score remains 19/20.
- FFprobe verified 1,080 video frames and an 18-second soundtrack in each 1080p60 film. Both capture arms emitted Godot resource-cleanup messages on shutdown. Each delivered the complete track with zero script errors. The encoded takes replaced the raw AVIs.
- Repeating the fixed-camera captures with `--cop-step=off` produced 3.80–5.03 px of shield sole travel. The new war drawings alone held the scripted straight walks to 0.24–0.60 px. The real crossing in F4 shows why the walker also needs the live anchor.

The raw fixed-camera tracks, scale shots, prologue exposures, survival capture scripts and test logs are in `M/measurements/captures.zip`.

Elapsed time was approximately 104 minutes, including generation, rendering and the final queue wait.

# n35 REACT2 | Human hit reactions

Five human kinds, 14 gauntlet weapons, 70 cells. The control is the merged SWAT/riot revision `c92d76218`. The intervention uses `--human-flinch=on`. The score is a visual judgement of hit, reaction and death separately on a 0–3 scale. A weak cell has hit or reaction below 2. Each cell counts once.

## R0 | Rifle bursts in the merged kit

Refitted the two 5-facing, 4-beat fatal rifle grids first. SWAT carries the black NVG helmet and long rifle. Riot carries the pale blue rectangular shield through the fall. Each redraw used its original packed poses and the merged kit references. All 20 cells on each grid passed the lower-body fit with a maximum registration adjustment of 4 source pixels. The minimum lower-body overlap was 0.857 for SWAT and 0.875 for riot. The native rifle death strips below show the kits on the actors the game actually draws.

- `project/features/characters/art/view/p70/swat_rifle_burst.png`
- `project/features/characters/art/view/p70/cop_riot_rifle_burst.png`
- `evidence/n35/react2/swat_assault-rifle_death_64.png` and `evidence/n35/react2/riot_cop_assault-rifle_death_64.png`

## R1 | Control

At 64 px/m the base had **52/70** weak upper strips. Each weapon/kind and its individual cause is in `evidence/n35/react2/before_gaps.json`. Its three scores are in `evidence/n35/react2/scores_before.json`. The matrix used seed 1 and the unchanged first-contact and kill offsets from the n34 scorer. It includes the lab assault rifle. The upper strip shows a first-contact execution in 18 cells, leaving 52 true surviving contacts. Ten of those 18 executions already had a weak upper reaction. All 70 lower strips scored at least 2 through +90.

The repeated failures looked different in play. The ordinary bullet spray began around the boots. The riot shield sparked and slid in its carrying pose. The two specialist shooters kept pointing their weapons through the hit or snapped straight back to their firing pose. With a rocket the initial flash covered every target. With the saw the contact stars sat between the saw and the victim.

| Base weapon | Weak human rows | What the upper strip shows |
|---|---|---|
| Pistol, machine pistol, Gatling, Gloria, assault rifle | All five on each weapon (25) | On patrol and SWAT the first fleck starts by the boots. Riot keeps the slab in its carrying pose. The two specialists keep aiming. |
| Chainsaw | All five | The teeth and two stars sit ahead of the body. Riot only tilts, and both specialists keep their guns up. |
| Plasma rifle | All five | The ring forms below the torso. Riot sparks and lowers the slab. The other four barely break stance. |
| Rocket launcher | All five | The expanding blast hides the whole victim at contact. By +2 the throw is visible. |
| Hand cannon | Rocket trooper | The tracer lands at the boots while he still has the tube level. |
| Claw | Riot | Rivet overlaps the slab and hides the contact glint. |
| Katana | Patrol, SWAT, contractor, rocket trooper | The first contact executes. The freshly split halves remain upright through the first samples. |
| Plasma sword | All five | The first contact executes. The bright cut shows immediately, but the halves stay upright. |
| Electro baton | Rocket trooper | The first contact executes. The arc covers a trooper still shouldering the tube through +24. |

## R2 | What landed

- Contractor and rocket trooper now share a wound clock across the full rig and the distant card. A light hit breaks aim for 15 ticks, a heavy hit for 23. Six ticks of drawn recovery follow. A new hit restarts the hold and a death releases it. The contractor drops the rifle and arches back. The rocket trooper crouches and throws the tube off the firing line. See `project/features/combat/react/human_card_flinch.gd`, `project/features/combat/squad/foe_cast_view.gd`, `project/features/characters/cast_card_pose.gd` and `project/features/characters/cast_far_card.gd`.
- Riot draws a five-facing planted shield block on the near rig and wave card. The face is turned into the shot, the head is behind it and the stance widens. The faint fracture on the shield and the entry on cloth travel with the displayed body. The sparks and blood then travel independently. Plasma on the front plate holds the brace. Fire retains its panic drawing. See `project/features/characters/art/view/p70/cop_riot_block_hit.png`, `project/features/characters/street_walker_hit.gd`, `project/features/combat/react/riot_card_shield.gd`, `project/features/combat/react/human_card_impact.gd` and `project/features/combat/react/shield_sparks.gd`.
- MeleeContact emits the actual weapon ID with the typed block. ReactLink uses that ID to weigh the full-rig block. The fallback card receives the same block event and draws the brace. The generic wounded block marker still reaches existing counters and contact probes once. Removed the held-weapon guess from `project/features/combat/react/shield_block.gd`. The source and consumer are `project/features/player/melee_contact.gd` and `project/features/combat/react/react_link.gd`.
- Five generated plates used out of 16. The two rifle bursts, three living strips, prompt references and image hashes are recorded in `steam/ai-provenance/2026-12.jsonl`. Both tilted views reuse the p70 living-hit art. All 55 source cells have foreground, all five source hashes match provenance, and no opaque pixel is strongly key-green or magenta in `evidence/n35/react2/art_checks.json`.


## R3 | Scores and play

**Weak human cells fell from 52/70 to 10/70. The full-matrix target was at most five.** On the 52 contacts a human actually survives, the weak count fell from **42 to zero**. All 70 fatal strips score at least 2 in both arms. The flag stays off by default under the common rollout rule. R0 and the weapon ID on melee blocks are independent of that flag.

| Human | Weak upper strips before → after | Weak surviving contacts before → after | Fatal strips scoring 2+ after |
|---|---:|---:|---:|
| Patrol | 10 → 2 | 8 → 0 of 10 | 14/14 |
| Riot | 10 → 1 | 9 → 0 of 12 | 14/14 |
| SWAT | 10 → 2 | 8 → 0 of 10 | 14/14 |
| Contractor | 10 → 2 | 8 → 0 of 10 | 14/14 |
| Rocket trooper | 12 → 3 | 9 → 0 of 10 | 14/14 |

The ten remaining upper strips are katana against the four unshielded humans, plasma sword against all five, and electro baton against the rocket trooper. Each kills on its first contact. The cut or arc is visible, but the victim holds its upright pose too long to score the opening reaction 2. Later frames show the fall and earned the separate death score. The after scores and individual causes are in `evidence/n35/react2/scores_after.json` and `evidence/n35/react2/after_gaps.json`.

A rocket originally obscured its victim for the first two ticks. The candidate draws the surviving human's current cell through that flash, then the ordinary knockdown takes over at +2. The hand-cannon contact stays on the painted figure during the buckle and releases on landing. See `evidence/n35/react2/swat_rocket_launcher_hit_64.png` and `evidence/n35/react2/rocket_trooper_hand_cannon_hit_64.png`.

### Gauntlet take

Masters are in **C:/Users/kazda/kiro/gtai-masters/n35/react2/**. Open **after_32.mp4** first, then **before_32.mp4**. Each is 18 seconds at 1920 × 1080, 60 fps, native 32 px/m. Both use the wheel bot with the Gatling at seed 9, starting wave 3 at tick 2690. Sixteen surviving Gatling contacts on these two kinds match by frame, tick, actor and position. Fighter 36, the contractor, is hit at frame 172 on the crosswalk. Riot cops take sustained fire around frames 130–160 and 211–250. The full native 64 px/m matrices are in the before and after folders under masters. Their scored sheets, both films and selected native crops are indexed in frames.json.

The masters source/gauntlet folder contains the staged take scene, wave-3 entry script and capture driver. To reproduce the paired take, place its play.mjs in build/react2, set REACT2_BASE_REVISION to the pinned matrix revision directory in this slot and run the driver once with before and once with after. The driver removes its raw AVI after encoding.

At 32 px/m the contractor visibly drops his rifle on contact. Under continuous fire the next beat arrives quickly, so the full recovery is easier to see on the isolated 64 px/m strip. The riot formation changes shape under fire. A front shield turns edge-on and the officer ducks behind it. In the tightest group the white spark trails still hide some of that movement. At speed it is easier to distinguish a shooter losing aim, a shield holding, and a heavy hit putting somebody on the ground.

### Register handoff

The director can retire the **react_matrix** waiver on patrol_cop, riot_cop, swat, contractor and rocket_trooper. Each now has hit, reaction and death scores for all 14 weapons. Use `evidence/n35/react2/scores_after.json` for the opt-in candidate and `evidence/n35/react2/scores_before.json` for the base. Retain all five **hit_react** waivers. Each row still has at least one first-contact execution below 2. Register and waiver edits belong to the director.

### NEED director

- `project/data/tables/signature_kills.json:570`, `project/data/tables/signature_kills.json:714` and `project/features/combat/kills/kill_split_halves.gd:30` control the blade pause and separation. Bring the first visible separation earlier on the nine failed blade contacts, then re-score both strips.
- `project/features/combat/kills/kill_shock_fx.gd:74` holds the electric kill upright. Give the rocket trooper an unmistakable break from its shouldered launcher during the opening lock and re-score the baton.
- `project/dev/fight_n33/matrix/react_matrix.gd:4` also changed on n35-deaths. Keep both lanes' flags when merging the matrix allowlist.

There are no calls for the owner. The next rollout check is the same five-by-fourteen matrix after those ten execution openings change.


## Reproduction and verification

Run the following from the slot. The first command pins the merged base. The second runs the opt-in candidate on the checked-out branch. Each captures 70 upper and lower strips at native scale.

```powershell
$kinds = 'patrol_cop,riot_cop,swat,contractor,rocket_trooper'
node tools/fight_n33/react_matrix.mjs --label=before --ppm=64 --rev=c92d76218 "--kinds=$kinds" --out=build/react2/matrix/before
node tools/fight_n33/react_matrix.mjs --label=after --ppm=64 "--kinds=$kinds" --game-flags=--human-flinch=on --out=build/react2/matrix/after
```

The focused GUT run passed 37/37. Full lint passed all 20 checks across 2,606 scripts. All 68 scenarios passed. Native and GDScript matched bit for bit over 1,200 steps, 40 snapshots and 3,502 floats. The parity harness caught its planted fault at step 629. Quest 1 and the native parity digest required no re-pin.


The committed flinch clock was mutation-tested with `tools/mutate/mutate.mjs`, `--scratch`, `--max=20` and the impact and cast-pose tests. It killed **19/(19+0)** valid mutations. One mutation did not compile and none timed out. The detailed run is in `evidence/n35/react2/mutation_flinch.json`.

The changed suite ran against `c92d76218`. LaunchArgs is an autoload, so the mapper selected the broad suite. **5,047 passed, 0 failed, 2 skipped.** The driving-radio station test failed in the suite and passed in isolation, recorded as FLAKY. An earlier run exposed two test fixture parse errors. The final run includes both corrected fixtures.

The final candidate replayed all 70 matrix cells in 236 seconds. Its 140 upper and lower strips matched the inspected candidate strips byte for byte. Against the merged control, 66 fatal strips were identical. The two refitted rifle bursts and the two specialists' saw kills had visible pixel changes. All four keep death scores of at least 2.

The 15 recorded simulation fields matched in both arms of every cell, including HP, contact and death ticks, knockback, stagger ticks, block status, death style and settle time. The comparison and per-kind counts are in `evidence/n35/react2/audit.json`. The final capture hashes and list of changed fatal strips are summarized in `evidence/n35/react2/capture_check.json`. See `evidence/n35/react2/take.json` for the two film streams and the 16 matched play contacts.

The headless impact tests caught **4/(4+16)** mutations, with zero invalid cases and zero timeouts. I replayed each of the 16 survivors on an isolated copy of the real matrix at 64 px/m. Comparing native pixels caught **13/(13+3)**. Five unmodified repeat pairs had zero differing pixels. Together the two checks caught 17 of the original 20 faults. The three remaining changes affected a visibility guard, vertical mirroring and the order used to probe for an opaque pixel in a fall. The selected rendered examples stayed identical on those three. Individual mutations and per-sample pixel counts are in `evidence/n35/react2/mutation_impact.json` and `evidence/n35/react2/render_mutations.json`.

Elapsed builder time was about 95 minutes, including the sequential mutation runs and final captures. The existing n35-react2 branch already pointed at the requested base when this lane started.

## Call 2

Human flinches and shield blocks now ship on. Use `--human-flinch=off` to reproduce the before behavior. The five human rows pass the director's surviving-hit gate. The default and the treatment of immediate executions are recorded in `docs/decisions.md`.

### Scale and foot placement

Call 1 fitted the contractor to an old hit drawing, capped the trooper by the raised launcher's tip, and undersized the shield brace. I re-cut the three original plates for both camera pitches against each character's equipped, planted eight-row idle. Each facing now has its own helmet-to-boot fit and sole line. The taller cells leave room above the trooper's helmet for the launcher. The contractor's hard hat and shoulders also needed more width to match him at rest. The off-pool riot card now uses the same registered idle as the full rig and the four original stride keys when moving.

| Reaction | Call 1 height as share of equipped idle, both pitches | Fitted height | Worst fitted sole-line difference at 64 px/m |
|---|---:|---:|---:|
| Contractor flinch | 87–90% | 100% | < 0.1 px |
| Rocket trooper flinch | 66–80% | 100% | < 0.1 px |
| Riot shield block | 82–90% | 100% | 0.2 px |

The percentages are rounded sheet measurements with the game's camera projection and a nominal actor build. The fit uses the visible helmet landmark and a loaded boot, excluding the raised barrel and the shield corner. The measurements use the shipped alpha, sole-band and projection utilities in `tools/art/cast_metrics.py`, `tools/art/cast_feet.py` and `tools/art/cast_soles.py`. The fitted heights agree within one projected pixel across 30 pairs. The independent Godot cap compares the actual imported artwork, card scale and offset at all five facings and both pitches, allowing 5.5% for height and 3 px at 64 px/m for the sole. It caught an early fit against the trooper's four-row sheet when the game was using his planted eight.

- The full five-facing, walk-and-hit comparisons are `evidence/n35/react2/call2_scale_64_p70.png` and `evidence/n35/react2/call2_scale_64_p55.png`. Per-pair measurements are in `evidence/n35/react2/call2_scale.json`. The engine regression is `project/tests/unit/test_human_flinch_size.gd`.
- The original review shot and the new game capture are stacked at native resolution in `evidence/n35/react2/call2_contractor_gatling_64.png`. From contact through +12 his helmet stays up and his boots stay down. At +24 he shoulders the gun again without growing.

### Matrix and register handoff

The shipping commit is `c2ab95f86`, following the fast-forward to `75110dd64`. Reproduction from that commit:

```powershell
node tools/fight_n33/react_matrix.mjs --label=call2 --ppm=64 --kinds=patrol_cop,riot_cop,swat,contractor,rocket_trooper --out=build/react2/matrix/call2
```

| Human row | Surviving contacts | Hit or reaction below 2 | Fatal strips scoring at least 2 |
|---|---:|---:|---:|
| Patrol | 10 | 0 | 14/14 |
| Riot | 12 | 0 | 14/14 |
| SWAT | 10 | 0 | 14/14 |
| Contractor | 10 | 0 | 14/14 |
| Rocket trooper | 10 | 0 | 14/14 |
| **Total** | **52** | **0** | **70/70** |

The 70-cell capture took 263 seconds. The 15 gameplay fields matched Call 1 for every first-contact and fatal strip. I compared the raw strips to the previously scored captures and reviewed every changed strip. The scoring stands, including the two new-looking saw deaths where the specialists flinch before separation. Eighteen opening contacts killed immediately. Ten of those upper strips scored below 2, all melee executions. The director excludes them from the living-reaction gate and retains all 70 lower strips in the fatal gate.

Retire **hit_react** and **react_matrix** waivers for patrol_cop, riot_cop, swat, contractor and rocket_trooper. Use the default scores in `evidence/n35/react2/scores_call2.json` and the contact classifications in `evidence/n35/react2/call2_matrix.json`. The director owns register synchronization.

### Gauntlet and verification

The fresh 32 px/m take is **C:/Users/kazda/kiro/gtai-masters/n35/react2/call2_32.mp4**. The first entry in the masters' frames.json opens it. The five scored, native-resolution matrix sheets and all 70 cell stills are in the adjacent **call2/** directory. The film is H.264, 1920 × 1080, 60 fps, 1,080 frames and 18 seconds. The wheel bot carried the Gatling at seed 9, starting wave 3 at tick 2690. Its 16 surviving contacts on these two kinds match the existing before movie by frame, tick, victim and screen position. The encoded stream and actual contact log are in `evidence/n35/react2/call2_take.json`.

At frame 172 the contractor folds away from the bullet on the crosswalk. His hard hat stays easy to follow through the flash and his feet hold the stripe. At frame 211 the middle riot cop draws the blue slab in front of his body. The sparks spread along the line of shields as the burst continues. Repeated fire and overlapping cops make individual sparks harder to place in the crowded frames. The native crops follow the camera across both contacts in `evidence/n35/react2/call2_contacts_32.png`.

The changed suite ran against the merged base with 799 passed, zero failed and zero skipped. Full lint passed all 20 checks across 2,615 scripts. No additional generation or launch flags were needed.

All 68 scenarios passed, including Quest 1. Native parity matched the GDScript reference over 1,200 steps, 40 snapshots and 3,502 floats. The parity harness caught its planted fault at step 629. The scenario and parity digests needed no re-pin.

The size regression killed **4/(4+2)** targeted faults on strip recognition and scaling. It caught the incorrect sheet predicates and multiplication in place of division. Two one-texel changes, 320 to 321 and 192 to 193, stayed inside the visual tolerance. There were zero invalid cases and zero timeouts. A separate live-card regression switches from 70° to 55° during the same shield block and checks the actual sheet shown before recovery.

The default-switch and pitch-selection tests killed **3/(3+0)** targeted faults on the committed code, with zero invalid cases and zero timeouts. The final archive check matched every matrix file to its local capture, verified each positive-HP survivor score and located every indexed frame. Elapsed builder time was about 39 minutes. The register sync is ready for the director. There are no calls for the owner.

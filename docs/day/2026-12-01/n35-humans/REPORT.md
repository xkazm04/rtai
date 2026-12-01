# Five human ranged fatalities

The seed-1 rifle burst now pushes each of the five card humans 0.597 m along the shot. One boot holds through three impact ticks, the other leg catches the step, then the body drops. In a street fight this gives the last round a visible direction, even when another patrol crosses the body. The machine pistol still turns its victim through several hits. The hand cannon carries a body 5.823 m in the same fixture.

## Delivery

| Item | Shipped change | Measured change |
| --- | --- | --- |
| H1 | Appended the rifle burst row to the signature table. Each victim has four drawings per facing at each pitch. The blowback view follows the authored ticks and faces the shooter. | Rifle signatures 0/5 → 5/5. Ground travel 0 → 0.597 m. Last drawing at +19, simulated piece at rest at +28. |
| H2 | Contractor and rocket trooper each have a head snap, walking stitch, Gatling buckle and hand cannon launch. The replacement drawings carry their own equipment. Independent p55 and p70 sheets retain the hard hat, vest, launcher and harness. | Victim-specific weapon strips 0/8 → 8/8 at each pitch. The rocket trooper pistol rating rose 1 → 2. |
| H3 | Scored 25 matched human deaths. The five weapons share the same matrix victim placement and full-gore settings. | 21/25 → 25/25 scored at least 2. Mean death score 2.04 → 2.20. |

The default is on. The development switch `--human-ranged=off` restores the previous rifle fall and the four inherited weapon styles on these humans. The game still selects the standard fall for reduced gore and for rifle victims outside the five registered archetypes. All 30 pre-existing signature rows retain their order. Only four existing rows gain human variants. The two dated decisions in [decisions.md](../../../decisions.md) record the impact timing and the default flip. The rifle decision is implemented in [signature_kills.json](../../../../project/data/tables/signature_kills.json), [signature_kill_table.gd](../../../../project/features/combat/kills/signature_kill_table.gd) and [kill_blowback.gd](../../../../project/features/combat/kills/kill_blowback.gd).

## Death scores

Each entry is before → after on the existing 0–3 scale. I used the n34 death grades as the baseline, captured the five weapons against the five humans on this lane's base, then graded the paired lethal strips. These are visual judgements. Row selection, travel, rest tick and tick-by-tick weapon kills were recorded separately.

| Weapon | Patrol | Riot | SWAT | Contractor | Rocket trooper |
| --- | --- | --- | --- | --- | --- |
| Assault rifle | 1 → 2 | 1 → 2 | 1 → 2 | 2 → 2 | 2 → 2 |
| Pistol | 2 → 2 | 2 → 2 | 2 → 2 | 2 → 2 | 1 → 2 |
| Machine pistol | 3 → 3 | 3 → 3 | 3 → 3 | 2 → 2 | 2 → 2 |
| Gatling | 2 → 2 | 3 → 3 | 3 → 3 | 2 → 2 | 2 → 2 |
| Hand cannon | 2 → 2 | 2 → 2 | 2 → 2 | 2 → 2 | 2 → 2 |

The four requested H2 guns have uneven exposure. Twelve unrestricted average-bot runs with wheel controls, seeds 1–12 and a six-wave cap, recorded 18 hand cannon kills of the two targets (5 contractor, 13 trooper), seven machine pistol kills (3, 4), one pistol kill (1, 0), and zero Gatling kills. The Gatling therefore also has a deliberately equipped test. Gloria killed 29 of these two enemies, outside the four named H2 guns.

## Cast review

The 26 PNGs are pixel edits of the shipped equipped walk, hit and fall cells for their own pitch, with wound pixels from the existing combat art. New image generation jobs used 0 of 14. The append-only ledger also retains ten superseded rifle prototype hashes. The rifle's first drawing comes from the same armed walk frame as the standing character. Profile and down-right soles register exactly on the cell baseline at both pitches for all five humans. That drawing and its simulation position hold for all three impact ticks. Toe-off starts the moving portion. At nominal build scale, 32 px/m, the straight and diagonal first drawings span 43–50 px at p70 and 48–63 px at p55, including equipment. Actual actor scale and the view's height projection apply in play.

The audit inspected all 520 packed figures (five native facings, mirrored to eight in game). Every opaque contour has at least three source pixels of cell clearance. All 26 files have zero strong green or magenta pixels at alpha ≥128 and exact path/SHA-256 ledger matches in `steam/ai-provenance/2026-12.jsonl`. At three front-torso scanlines the patrol has 2, 3, 2 dark edge pixels at p70 and 2, 2, 1 at p55. Its masked blue hue moves from 219.53 degrees to 219.64 degrees at p70 and 224.94 degrees to 225.25 degrees at p55. The existing ink holds around the contractor's vest and against the rocket trooper's dark trousers. The trooper's tube lands beside him in his own ground drawing. I corrected an early body registration that followed the detached tube and discarded a redundant drawn gun from the prototype. The patrol, riot and SWAT reuse equipped source pixels from the integration base. Their existing walk, attack and fall files are untouched.

## Playback and checks


The masters directory is [n35/humans](C:/Users/kazda/kiro/gtai-masters/n35/humans/). Open [the rifle pair](C:/Users/kazda/kiro/gtai-masters/n35/humans/assault-rifle_pair.mp4) for a simultaneous view, before on the left. The two full-resolution files retain the 1920 x 1080, 60 fps, 32 px/m game camera. Seed 1, the average pilot and wheel input yielded 11 patrol rifle kills at identical simulation ticks in both arms (303 through 559). The after bodies briefly check their step and lie back along the firing lane. The original drops remain close to the impact point. At run speed the change is easiest to see on the closest patrol. Holding the frame makes the boot and chest changes easier to distinguish.

[The 64 px/m rifle contact sheet](C:/Users/kazda/kiro/gtai-masters/n35/humans/assault-rifle_64_review.jpg) shows all five before/after pairs. The unscaled seven-exposure strips are in the matrix directories. The lower row samples +0, +6, +15, +30, +50, +70 and +90. The exposure at +90 verifies the grounded pose after playback. Score 2 reflects a readable fall. The contractor and rocket trooper still share portions of their final silhouettes across guns. Their timing, torso motion and travel do more to distinguish these deaths than the last still.


Both wave-three arms pre-roll the unmodified average pilot, grant the named gun once through the real bonus path, and film 20 seconds with wheel controls. In [the hand cannon pair](C:/Users/kazda/kiro/gtai-masters/n35/humans/hand_cannon_pair.mp4), seed 9 reaches wave three at tick 2690. All 11 lethal event ticks agree across the two arms. The cannon kills four rocket troopers and one contractor, beginning at 2805. The launch still covers the width of the crossing. The airborne torso and where the launcher comes down are easier to distinguish at 64 px/m than in the crowd.

An initial Gatling street take with the average pilot's tap input produced zero Gatling shots. The final pair holds the primary trigger whenever the wheel has the Gatling selected and Rivet is in base form. Steering, aim, targets, damage and pickup handling stay with the gauntlet. Both arms use seed 9 and the same input rule. All 15 Gatling fatalities landed on identical ticks, including five rocket troopers and one contractor. The shooter can keep sweeping while the knees fold. At 32 px/m the overlapping spray can hide the first torso drawing when several troopers fall together. The launcher and vest are easiest to read once the spray clears.

[The pitch comparison](C:/Users/kazda/kiro/gtai-masters/n35/humans/rifle_pitch_comparison.jpg) shows why the two pitches use separate art. The rocket tube foreshortens differently. The contractor's white hard hat comes free in the p55 fall. All 13 changed deaths were also recorded on the native p55 camera at each zoom.

The five kill-reel runs produced 26 clips and contact sheets. The capture log records both the resolved signature and the exact texture seen on the body for all 13 weapon/victim pairs at both zooms. The directory labelled rocket uses the rocket trooper archetype. The lab labels its pooled rig as SWAT. Use the actual signature and texture in the film log to identify it.

## Capture tooling

NEED director — [tools/film/shots.mjs, line 50](../../../../tools/film/shots.mjs#L50) should admit the street rifle in the signature-gun menu. [tools/film/kill_reel_lib.mjs, line 58](../../../../tools/film/kill_reel_lib.mjs#L58) should normalize its hyphenated gameplay ID when reading signature timing. [brutality_hook.gd, line 39](../../../../project/features/combat/kills/brutality_hook.gd#L39) should arm that pickup in the lab. Scratch-only adapters supplied those three operations to the existing reel entry point. The console logs independently identify the selected row, the source texture and the death tick.

NEED director — [react_matrix.gd, line 4](../../../../project/dev/fight_n33/matrix/react_matrix.gd#L4) should accept the human ranged A/B switch if direct command-line comparisons are wanted. The lane's capture subclass forwards it to the same matrix. Both source and raw results are under the masters directory.

## Regression checks

The branch-diff GUT run against the integration base completed with 5,025 passed, zero failed and two skipped. One audio-driving radio test passed on its automatic isolated rerun. The tests in `project/tests/unit/test_human_ranged_deaths.gd` and `project/tests/unit/test_kill_blowback.gd` cover lookup and opt-out, body travel and first contact, frame boundaries, rest, facing, per-pitch texture selection, variant gear and scale.

All 19 lint checks passed over 2,601 GDScript files. A separate lint invocation caught a timing-sensitive Node test for terminating a process after 1 ms. That test passed alone and the complete lint rerun passed. The first version of the data also exposed that loose-cap and scrap overrides are absent from the variant schema. A replacement grid now owns its gear directly, which preserves the schema and prevents the pooled rig from supplying the wrong uniform pieces.

All 68 scenarios passed, including Quest 1. Native parity matched bit for bit over 1,200 steps, 40 snapshot checks and 3,502 floats. Its control caught a planted mutation at step 629. No digest was re-pinned.

There are 22 passing focused GUT cases on the final tests. The test for a timing-only override initially used untyped dictionary members. I corrected the fixture to compare a typed dictionary before running the final mutation pass. Blowback caught 20/(20+0) sampled mutations. The signature table caught 11/(11+0) across the flag, victim lookup and replacement-grid branches. Both runs completed with zero invalid cases and zero timeouts. The mutation operator produced no candidate for the one-line event forwarding change. The underlying reports are in the masters checks directory.

## Integration handoff

The rifle and additional victim variants can be merged alongside robot additions by preserving the row order. Compare only the new SWAT and riot rifle strips against the other lane's final uniforms once integrated. The lane used their integration-base look as requested. The capture adapters and source pixel-edit recipe are archived beside [the film index](C:/Users/kazda/kiro/gtai-masters/n35/humans/frames.json). No call for the owner.

Elapsed time was about 115 minutes, including serialized captures, the scenario suite and mutation runs.

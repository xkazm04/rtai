# Enemy sheets in play

Base 815fe866c, the tip of int-n35 when this lane opened. The register CLI lists 11 waived kinds, nine missing runs and three missing attacks. Riot accounts for two roles. Across both pitches that is 24 PNG slots. Two roles have a reachable state that needs new drawings.

## H1. What the player can see

“Draw” means that a deployed encounter reaches a distinct locomotion gait, or an outgoing attack that uses a whole-figure attack sheet. For the two Yes rows the base picker falls through to walk during that gait. Speeds are metres per second, from the archetype and signature entries in `project/data/tables/enemies.json`. References in the table are to the base revision. Combat references start at project/features/combat/squad/, character references at project/features/characters/.

| Kind | Missing at 70° and 55° | Draw | Route from state to drawing on the base |
|---|---|---|---|
| contractor | Run | Yes | Squad steering enters TRAVEL when closing out of range, changing cover or retreating (arena_squad.gd:166, foe_gait_drive.gd:34). FIGHT cap 1.35, travel speed 3.0. The burst-end 2.4 m/s side-step asks for FIGHT (foe_sig_shift.gd:82). The travel pose suppresses aiming at foe_cast_view.gd:96, then draws the same walk near (cast_card_pose.gd:62) and far (cast_far_card.gd:45). |
| robot_gunner | Run | Yes | Outside the firing lane the plant signature releases steering to FoeGaitDrive (foe_sig_plant.gd:40, arena_squad.gd:156,166). FIGHT cap 0.99, travel speed 2.2. The 2.8 m/s side-step in recovery is its own action. The robot's sprite gets its attack row from the shared picker (foe_gunner_card_view.gd:50) and otherwise draws the walk (cast_far_card.gd:45). |
| appliance_warden | Run | No | The prologue advances to a mark at its arrival walk speed (project/boot/prologue/prologue_patrol.gd:143). During combat the pole is melee, so foe_gait_drive.gd:20 bypasses split gait. The catch and release select attack rows (foe_warden_card_view.gd:20), then cast_card_pose.gd:62 returns to walk. The fast retreat group at prologue_patrol.gd:83 is patrol. |
| patrol_cop | Attack | No | No enabled CastCards row. FoeCastView.feed falls back to the rig (foe_cast_view.gd:54). The armed walk stays on during pistol aim and discharge (street_walker_cards.gd:69, street_cop_walk.gd:136). The shot effects are separate. Outside the rig pool project/features/arena/arena_wave_cards.gd:37 selects a stride frame. |
| riot_cop | Run and attack | No / No | The wall steers into its slot at up to 2.8 m/s (foe_sig_wall.gd:96) and melee skips FoeGait.TRAVEL. The sheet picker always returns the riot walk (cast_card_kinds.gd:131). Baton windup drives a jointed STRIKE clip (project/features/arena/arena_squad_looks.gd:36). StreetCopWalk releases the card during that clip (street_cop_walk.gd:136). The far card follows the armed stride. |
| robot_thug | Run | No | Charge closes at its ordinary 2.4 m/s, then circles with a 0.6 velocity factor (foe_sig_charge.gd:19,33). Claw is melee. Its lunge uses attack rows (foe_thug_card_view.gd:61), while movement uses cast_far_card.gd:45. |
| rocket_trooper | Run | No | The rocket branch returns before split steering (arena_squad.gd:151). Relocation steers at the archetype's 3.2 m/s and keeps facing the target (foe_rocket.gd:155). The lancer's cast card draws walk between kneeling attack cells (cast_cards.gd:78, cast_card_pose.gd:62). |
| sergeant_mulroney | Run | No | The deployed boss joins the prologue formation, which suppresses ordinary squad steering (project/boot/prologue/prologue_formation.gd:55, project/boot/prologue/prologue_squad.gd:20). The formation advances him at 3.2 m/s and holds him while exposed. Only rifle-post members bound at the higher speed (project/boot/prologue/prologue_formation.gd:109). Shot, tell and pump use foe_cast_view.gd:98. His remaining card is the registered walk (cast_cards.gd:85, cast_card_pose.gd:62). |
| shield_robot | Run | No | Dedicated shield movement bypasses split steering (arena_squad.gd:154, foe_shield.gd:47). Screen walk is 1.6 m/s. Its brief lunge is an attack (foe_shield.gd:62). The door walk and overriding attack row are selected at foe_shield_card_view.gd:52,100. |
| swat | Attack | No | The generic cop rig holds the equipped rifle card during fire (street_walker_cards.gd:69, street_cop_walk.gd:136). The walk/run selector at cast_card_kinds.gd:131 already draws the n35 rifle run above 4 m/s. Its shot and the squad aim effects do not request an attack grid. |
| war_machine | Run | No | Walker dispatch precedes FoeGaitDrive (arena_squad.gd:147). Chassis closes or backs into its firing band at 1.8 m/s (foe_walker.gd:33). FoeWarCardView.sample selects its walk, stomp or cannon action (foe_war_card_view.gd:47). A stomp landing is an attack. |

## H2. Two new run cycles, four shipped sheets

The contractor and robot gunner each have eight drawings in five directional columns at each pitch. The source plates are their equipped, shipped walks from this base. The contractor lowers the weapon against his vest, leans into the turn and lifts the trailing boot. The gunner keeps the square head, amber lens and rifle, brings the barrel across the chassis and tucks both feet in flight.

| Character | p70 cell | p55 cell | Metres per drawing | TRAVEL speed |
|---|---:|---:|---:|---:|
| Contractor | 202 × 256 | 166 × 256 | 0.3732 | 3.0 m/s |
| Robot gunner | 192 × 256 | 186 × 256 | 0.3122 | 2.2 m/s |

At native 32 px/m, median profile height includes the head, boots and weapon. Contractor walk/run measures 51/48 px at p70, 52/50 px at p55. Gunner measures 55/53 px at p70, 57/55 px at p55. The master checklist retains minimum and maximum heights and the three source-pixel outline samples. The native columns are down, down-right, right, up-right and up. Left facings mirror about the existing foot anchor. The shadow is the game renderer's separate contact shadow.

The four Codex image edits used four of the twenty allowed images. The cutter removes the key, retains the connected figure, scales each facing to its shipped counterpart, aligns touchdown at source y=224 and raises the two flight rows. The straight-facing lower legs were mirrored about the pelvis where the source repeated a leading foot. All 160 cells contain a figure. The final sheets have zero clipped silhouettes at alpha 128 and zero key-colour pixels. All four PNG SHA-256 values match their ledger entries in `steam/ai-provenance/2026-12.jsonl`. The masters retain the prompts, four input plates, raw outputs, keyed plates, cutter and checks.

`project/features/characters/cast_cards.gd:82` and `project/features/characters/cast_cards.gd:87` register the runs. `project/features/combat/squad/foe_gait_drive.gd:59` reads the existing split gait and simulation velocity. Above the existing 6 px/s moving threshold, TRAVEL chooses the run. The same pose selection feeds the contractor's rig and off-pool card, and the gunner's card. Hit, fall and attack retain priority. Regenerating both committed anchor tables reproduced them byte for byte with `tools/art/cast_foe_soles.py`. The feet runner now drives the actual gait and uses the selected sheet's distance per drawing. Its stationary settling interval zeroes the subject's velocity when it returns to the mark between headings.

The first gunner take showed 18.06 px of slide on its first support. Seeding the first landing with simulation direction before contact fixed that entry. Each number below is the maximum over straight right and down-right at 32 px/m. The acceptance limits are 2 px of planted travel and 12 px of body jump.

| Character | Pitch | Planted travel, px | Body jump, px |
|---|---:|---:|---:|
| Contractor | 70° | 0.00115 | 5.57 |
| Contractor | 55° | 0.00068 | 7.91 |
| Robot gunner | 70° | 0.00060 | 4.68 |
| Robot gunner | 55° | 0.00039 | 6.10 |

The contact capture command was `node tools/art/cast_feet.mjs build/n35/sheets/feet-confirmed 32 contractor,robot_gunner`. All eight new run cases pass. As controls, the corrected measurement also exercised the existing FIGHT walks. Six of eight walk cases exceed the 2 px contact bar. The contractor's diagonal reaches 33.77 px and the gunner's diagonal reaches 28.41 px. Those walk results need separate attention.

## H3. Register change for the director

**NEED director** at `tools/enemy/stages.mjs:34` and `docs/enemies/pipeline.md:95`. Keep walk at both pitches for mobile kinds, fall at both pitches and hit at p70. Require run at both pitches when a deployed movement controller has a distinct run gait. Current set is patrol, SWAT, contractor and robot gunner. Require an outgoing attack grid at both pitches when the equipped view selects action-specific texture rows. Record the other three attack providers as armed aim and shot effects (patrol and SWAT), and rig strike (riot). Keep their readable-anticipation requirement in the tells stage. For each required role, resolve the configured or selected resource at the relevant pitch and verify it exists. An unused file with a matching suffix cannot establish coverage.

Under that rule, the nine No rows can retire their sheets waivers. Under the existing rule contractor and robot gunner can retire theirs once both native runs are shipped and exercised. The protected register and waiver files belong to the director.

## H4. In-play proof

The masters are in C:/Users/kazda/kiro/gtai-masters/n35/sheets/. Open **survival-sheets-32.mp4** first. The left panel is int-n35 and the right is this branch. Both show the same 960-pixel-wide area of their respective native 1920 × 1080 frames. The 60 fps film runs for 30.67 seconds, first at p70 and then at p55. **lineup-64.png** places the front three-quarter, profile and rear walk and flight poses side by side at native 64 px/m. **frames.json** lists both.

Both takes use the survival arena, wheel controls, combo view, seed 1, the average bot and greedy picks. The capture opens at wave 6 before the first tick to put both kinds on the field. The encounter composer, steering, firing, view selection and renderer then run normally. Each pitch covers the same 920 frames. The paired traces match on actor ID, tick, world position, gait and speed.

| Actor | Eligible observations per pitch | Base drawn texture | Final drawn texture | Final rows seen |
|---|---:|---|---|---|
| Contractor | 923 | walk × 923 | run × 923 | 0–7 |
| Robot gunner | 1,370 | walk × 1,370 | run × 1,370 | 0–7 |

Across both pitches, 4,586 eligible actor-frames changed from walk to run. All eight rows for each kind and pitch also occur fully inside the movie panels. An independent native-resource trace for the opening 130 frames recorded each pitch-specific run path, 175 contractor and 157 gunner samples per pitch. Repeating the base and final opening at p70 for another 500 frames gave the same result on seed 7 (479 contractor runs, zero eligible gunners) and seed 19 (460 contractor and 635 gunner runs). Every observed stopped or non-TRAVEL sample kept the same texture as its paired base sample. In the film the contractor crosses front-first with the gun low and a raised heel. The gunner pitches down into a shorter push, then brings the muzzle level in its planted firing tell around 9 seconds. The contractor reaches the discharge drawing at tick 585. The gunner's attack samples in this take are all anticipation row 0. Its post-shot sidestep is covered by the state trace in the audit. The lowered weapon reads most distinctly from the side. The two profile half-strides look similar at game scale. From the rear the boot lift gives the clearer cue. The 64 px/m still also exposes the older contractor profile walk's offset from its shadow.

Each pitch includes 69 repeated-tick run observations with the same actor position and facing. On the first implementation 11 of those changed drawing (four contractor and seven gunner). The shipped card keeps the registered transform and row on all 69 at each pitch.

The master verification directory contains the paired CSVs and logs, the numerical feet report and the capture harness. The art directory contains the source material and sole overlays. The final film has 1,840 frames at 1920 × 1080, 60 fps. Raw AVI takes were removed after encoding. Both base and final capture processes exited successfully with zero script errors. The Godot capture harness logged resource cleanup messages at shutdown.

## Changed files

| Area | Files |
|---|---|
| Art | p55 and p70 contractor_planted8_run.png and robot_gunner_planted8_run.png under `project/features/characters/art/view`, each with its .import. |
| Sheet selection and foot placement | `project/features/characters/{cast_cards,cast_card_kinds,cast_card_pose,cast_far_card,street_cop_walk}.gd` and `project/features/combat/squad/{foe_cast_view,foe_gait_drive,foe_gunner_card_view}.gd`. |
| Registration and measurement | `project/features/characters/{cast_contractor_anchors,cast_gunner_anchors}.gd`, `tools/art/{cast_foe_soles,cast_foe_film_soles,cast_feet}.py` and `project/dev/cast/cast_feet.gd`. |
| Tests and records | `project/tests/unit/{test_foe_gait,test_cast_card_pose,test_cast_gunner}.gd`, the required tightening in `tools/debt/baseline.json`, December provenance, the decision and this report. |

## Verification and handoff

- `node tools/tests/run_unit.mjs --changed` selected the full suite. GUT reported 5,058 passed, zero failed and two skipped. The radio station test in test_audio_driving passed on its isolated retry. The branch-relative changed run against 815fe866c passed all 915 selected tests. The final targeted run of test_foe_gait, test_cast_card_pose and test_cast_gunner passed all 22, including the contractor changing gait on either side of the rig-pool boundary.
- The enemy tool suite passed 38 tests, and the Python cast-feet suite passed five. The PNG checks and ledger independently matched all four final files.
- The explicit enemy register check reports one issue, a stale generated page. Evaluating with the four additions removed reproduces that issue and eight pre-existing audio retirement notices. With this lane included the register additionally identifies contractor/sheets and robot_gunner/sheets as ready to pass.
- **NEED director** to apply the applicability rules above and sync `project/data/tables/enemy_register.json`, `tools/enemy/waivers.json` and `docs/enemies/register.md`. The two art retirements are ready now. The other nine depend on the rule change.
- For owner review, judge the lowered rifle and raised heel in the paired take. Separate follow-up for the old walking contacts is warranted by the six failed controls.
- The decision is recorded at `docs/decisions.md:1811`. No new launch flag or repinned digest. The feature reads the existing split-gait state. The before panels use the base revision. Simulation timing, steering and weapon logic use the same source in both takes.

The initial lint run found CRLF in the worktree copy of the clean rivet muzzle table. Refreshing it to the byte-identical indexed LF version produced no Git change. The feet harness was shortened to its 40-line function limit and the gait threshold test was placed with the gait tests to stay inside the file-size ratchet.

**NEED director** at `tools/gate/staged_tree.mjs:21`: preserve the art filenames used by the enemy-register stage in the temporary lint snapshot. The current snapshot discards every PNG and incorrectly reports missing turret sheets when a working tree has an untracked film manifest. The commit retry used a per-command Git exclude for the pre-existing root frames.json so the hook could lint the worktree with all art present.

## Mutation evidence

The repository mutator exercised the changed branches in committed snapshots under this worktree using --scratch and --max=20 per file. The gait oracle was test_foe_gait. The pose oracles were test_cast_card_pose and test_cast_gunner. Each resource-concatenation case used the gait tests. The sheet registry, pitch-specific anchor lookups and single-statement view assignments were also exercised directly by the resource trace and the unit tests.

| File | Lines | Killed | Survived | Invalid | Timeout |
|---|---|---:|---:|---:|---:|
| foe_gait_drive.gd | 59-68 | 5 | 0 | 0 | 0 |
| cast_card_pose.gd | 63-87 | 10 | 0 | 1 | 0 |
| cast_far_card.gd | 112-119 | 9 | 0 | 0 | 0 |
| street_cop_walk.gd | 174 | 1 | 0 | 0 | 0 |
| cast_cards.gd | 82,87 | 0 | 0 | 2 | 0 |

Final score across distinct mutations **25/25** killed/(killed+survived). The two heading tests rechecked the previously surviving rig-prime and same-position facing mutations. Rechecks replace the matching prior verdict once. Both sets of original JSON reports are in the masters. Invalid mutations are excluded. The initial pose tests let six mutations survive. The final regression tests check the first landing distance, the use of the registered heading and the held frame with its transform.

Full lint passed all 20 checks across 2,610 GDScript files. The final report's path citations resolve. The masters contain the four source hashes, per-actor playback evidence, eight run-contact measurements and the mutation results.

Time in lane: approximately 95 minutes.

## Call 2

Merged int-n35 at 0b541c91c. The contractor now carries his walking stature into the run at both pitches. The register passes all 12 equipped views and retires all 11 sheet waivers. Open **lineup-call2-64.png** and **survival-scale-32.mp4** in C:/Users/kazda/kiro/gtai-masters/n35/sheets/.

### Contractor and gunner

These heights are dark-outline spans in native 64 px/m renders. The paired takes use the same capture schedule, walk row 1 and airborne run row 3. Each measurement includes the boots.

| Pitch | Facing | Walk | Run before | Run after |
|---|---|---:|---:|---:|
| 70° | Front three-quarter | 101 | 88 | 96 |
| 70° | Profile | 98 | 80 | 93 |
| 70° | Rear | 105 | 79 | 100 |
| 55° | Front three-quarter | 103 | 79 | 94 |
| 55° | Profile | 100 | 84 | 96 |
| 55° | Rear | 107 | 76 | 95 |

Each of the 80 shipped contractor run drawings received a uniform scale about its sole line. The scale uses its facing's helmet width and the matching walk row's drawn height. At alpha 128 every finished run drawing is 93.4–105.3% of its walk height. The two flight rows retain their boot lift. The grid remains five by eight with 256-texel cell height. At p55 the cell widened from 166 to 184 texels for the extended boot. The p70 cell stays 202 texels wide. The original drawing supplies every pose. The two revised PNGs have new provenance hashes.

The gunner's rigid head gives an independent scale reference. Across the eight profile drawings its median ochre head-panel width is 66 walk / 68.5 run texels at p70, and 59 / 62 at p55. From the rear at p55 his deepest tuck takes the figure from 204 to 152 texels while the head panel measures 48 / 55. The short silhouette comes from the legs folding. The gunner keeps the shipped scale. The full 160 matched cell measurements are in verification/call2/cell-scale.csv.

Regenerated the contractor's sole and torso marks from the finished alpha with `tools/art/cast_foe_soles.py`. The fitted step is 0.3993 m per drawing, previously 0.3732. The 32 px/m feet capture passed all eight run checks across both kinds, pitches and directions. Worst planted travel was 0.00095 px or less. Largest body jump was 8.13 px or less. Six of eight existing walk controls still fail contact travel, the same six reported in Call 1. The verification directory includes the per-take verdicts, both contractor sole overlays and the cast-metrics ledger check.

### Profile walk shadow

The old lineup repositioned the actor between poses and took the first matching row after 16 ticks. That produced the large lateral separation. The fresh lineup advances each pose at least 85 ticks before sampling. The shadow is drawn from the rig ground point plus a small lighting offset in `project/features/characters/rig_cast_shadows.gd:69`.

At both pitches, identical straight walking inputs produced byte-identical profile portraits from main (fb142f852) and this branch. The registered shoe passes through the shadow as the rig advances. In a separate continuous turn from diagonal TRAVEL to profile FIGHT, the support boot at tick 16 was 10.1 px right of the shadow centre at p70 and 13.3 px right at p55, inside the contact ellipse. The old portrait showed the entire person to its left. Main's short capture also lacked that horizontal gap. Its fast approach used the walk strip, so its pose history differs from Call 1. The capture timing was corrected. The shipped profile walk and shadow anchor are intact. The paired main/branch PNGs and the continuous-turn traces are in verification/call2.

### Register and proof

`tools/enemy/stages.mjs` now resolves the configured and selected resources in both pitch directories. Mobile kinds need their walk. Squad membership, controller dispatch, weapon class and gait setting determine whether split TRAVEL is reachable. Patrol retreats and SWAT bounds also exercise run. Outgoing grids are checked on equipped action-row views, including the war machine's stomp. The three cop rigs use their weapon or strike animation. Their selected hit is p70 at either pitch. The stage also checks their pitch-selected fall and the four-row walks used by off-pool riot and SWAT cards.

Updated `docs/enemies/pipeline.md`, the stage instructions in `project/data/tables/enemy_register.json`, the waiver baseline and the generated register page. Sync, update, regeneration and the final check report **12 kinds, 71 waivers, 0 issues**. The baseline was 82. The eleven retired entries are sheets for appliance warden, contractor, patrol cop, riot cop, robot gunner, robot thug, rocket trooper, sergeant Mulroney, shield robot, SWAT and war machine. The turret already passed. The committed register JSON round-trips byte-for-byte as sorted two-space LF JSON.

The film compares 920 survival ticks at p70, wave 6, seed 1, 32 px/m, 1920 × 1080 at 60 fps. All 3,556 paired actor observations match on tick, ID, position, velocity magnitude, gait and equipped filename. Of 923 contractor run observations, 718 fall fully inside the common crop and cover all eight drawings. During the turn across the paving joint, the helmet holds its size as the boot lifts. The rear view has the clearest improvement. The 64 px/m still shows both pitches. The masters manifest lists both outputs, and the raw AVIs were removed after verification.

### Checks and handoff

The enemy Node suite passed 44 checks, including exact states for every kind, missing native selections, alternate near/far walks, disabled cards and changes to per-pitch data and GDScript selectors. Full lint passed all 20 checks across 2,631 GDScript files. The changed GUT run selected the full suite and reported 5,110 passed, zero failed, two skipped. The radio station test passed on its isolated retry. Godot capture completed with zero script errors and emitted resource-cleanup warnings at shutdown.

On committed implementation b9e33962d, the five sheet-specific Node tests killed 20/20 single-change faults planted in a scratch copy of the JavaScript stage. The unmodified copy passed. Faults included skipping a pitch, accepting another pitch's file, omitting the off-pool walk, treating every moving kind as a runner, using the nominal four and ignoring a disabled view. Per-fault outcomes and the runner are in verification/call2. The GDScript change contains generated registration values.

The implementation changed the two contractor run PNGs, their generated anchors, provenance, the register stage and its tests, both register documents, the register JSON and waiver baseline. The decision is in `docs/decisions.md:1826`. This pass changed no simulation code, flag or digest. The pre-commit hook ran with the existing root film manifest excluded for that command, so its lint saw the staged PNGs in the worktree. The older walk-contact failures remain separate follow-up work. Elapsed time in this call was approximately 23 minutes.

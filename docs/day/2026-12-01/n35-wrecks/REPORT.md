# RTAI n35 wrecks

The gunner now lands on its back with its legs extended. The thug sprawls with both claws out. At 32 px/m I can follow the four impact flashes into those two distinct silhouettes. The individual bullet holes are still small. The gunner darkens and contracts through the moment the street clears. The thug does the same while it remains in the fight's roster.

Branch **n35-wrecks** began at **637e8a6c5** on int-n35. The functionality and default are committed through **839c33ca5**, with test refinements at **1b854b968**. Builder time was approximately 98 minutes, including captures and verification.

## What shipped

- **K1, corpse decay.** Robot cards, uncarded rigs, every typed wreck, the war machine finishes and the electric shutdown use the human body curve. The body rests for 360 combat ticks, inks out, shrinks around its ground point and releases at age 432. The same ledger can start the oldest body's fade early under crowd pressure. An arena with a corpse hook supplies its own ledger. A street or survival yard without one maintains a view-only body ledger. A retired fighter can finish fading, a held tick repeats the same pose and a revived fixture starts at full size and colour. The signature fold also works when its kill arrives before the first live rig draw.
- **K2, the landing.** Pierce keeps its impacts at ages 0, 4, 8 and 13, hands over to the robot card's own facing at 18, and lies on its final drawn cell at 42. Blunt keeps its initial buckle, takes the strip at 24 and lands at 40. The gunner, thug, shield carrier, sentry and war machine use their registered sheets at both play pitches. The sentry stays bolted to its base. The other chassis keep the short slide from the blow. The no-card path keeps the rig pose.
- The switch is `--robot-wrecks=off|on`, default on. The two dated decisions are in [the decision log](../../../decisions.md). No art was generated. The damage-type map, human death assets, quest and sim code are untouched.

The decay clock lives in `project/features/combat/kills/robot_death_decay.gd`. `project/features/arena/arena_robot_rigs.gd` retains and releases the visible body. `project/features/combat/kills/kill_view.gd` applies the clock to the shutdown. The handover is in `project/features/combat/kills/robot_death_fall.gd` and `project/features/combat/kills/robot_deaths.gd`.

## What the camera measured

The react matrix is 14 weapons by five robot kinds, seed 1 at 64 px/m and 70 degrees. Each grade is a visual judgment of the death strip at ages 0, 6, 15, 30, 50, 70 and 90. I used the preceding deaths report's scale and checked each fresh before and after strip. Six piercing guns improved from 2 to 3 against both sentry and war machine. The other 18 pierce cells kept 3 and now land on their own drawn bodies. All 40 non-pierce strips through age 90 were pixel-identical. The later corpse fade is measured in the street take.

| Death measure | Before | After |
|---|---:|---:|
| Mean visual score | 2.67 | 2.84 |
| Score 3 | 47 | 59 |
| Score 2 | 23 | 11 |
| Score below 2 | 0 | 0 |
| Pierce cells resting on the kind's drawn fall strip | 0 / 30 | 30 / 30 |

[Every cell's before and after score](../../../../evidence/n35-wrecks/death_scores.md) · [Machine-readable grades](../../../../evidence/n35-wrecks/death_scores.json)

In the seed 1 gauntlet comparison the pistol kills the gunner at tick 132 and the rifle kills the thug at 695 in both arms. The gunner stayed at scale 1.0 until the street removed it between ages 400 and 401. The old thug stayed full-size even at age 432. After the change both were at scale 0.699414 at age 396 and 0.050849 at 431. Each was gone at 432. The dropped gun and impact marks in the film are independent of the body.

Seeds 2 and 3 repeated the same handover, scale samples and releases. Their pistol/rifle kill ticks were 137/709 and 132/694 respectively. Each before/after pair matched on every sampled simulation tick and rendered frame. [Three-seed frame and pose traces](../../../../evidence/n35-wrecks/gauntlet_ticks.json)

The comparison uses the gauntlet's wheel controls, combo camera, real full-health targets, projectiles and normal weapon grants. The two targets are staged on their marks and the street's block-clear method is called at gunner age 400 so the whole decay stays in shot. The master has 1,180 frames at 1080p60 (19.67 seconds). Both arms run through simulation tick 1168. The 64 px/m stills are unscaled crops of the matching 1080p takes.

The supplemental survival take uses the unmodified average bot, greedy picks and seed 8, starting wave six at tick 7734. Both arms recorded the same claw kill at 8793 and stomp-wave kill at 8950. The yard is moving and the last body is close to the camera edge. The opening war machine is already dead when the view attaches. Its expired body stays visible in the before arm and is absent in the after. The pinned street take is the evidence for the pistol, rifle and full fade.

## Evidence and reproduction

Masters are in C:/Users/kazda/kiro/gtai-masters/n35/wrecks/. Open **wrecks_32_before_after.mp4** first. **frames.json** lists the movies and stills. The matrix directory contains all 140 native death strips, per-arm capture metadata and the scored comparison. The matrix recorded the working after render on the same base revision as the before. The explicit on/off flags identify the arms.

Use [the gauntlet evidence scene](../../../../project/dev/deaths_n35/wrecks_take.tscn) with `--pick-view --seed=1` and an explicit wrecks flag. Set GTAI_TAKE_PPM to 32 or 64. Stage the project through [the 1080p movie helper](../../../../tools/fight_n33/stage_project.mjs), record 1,180 frames with Godot's fixed 60 fps Movie Maker and keep the full viewport for each arm. The scene logs the movie frame, simulation tick, sheet, row and wreck scale. [The matrix runner](../../../../tools/fight_n33/react_matrix.mjs) takes the five robot kinds, all 14 weapons, ppm 64 and the same game flag.

## Verification

- All 20 lint checks passed over 2,636 GDScript files. The changed-suite run passed 5,123 tests with two skips. The driving radio test passed its automatic isolated rerun and was marked flaky.
- Both 32 px/m arms and both 64 px/m arms rendered all 1,180 requested frames. The 25-second survival arms rendered 1,500 frames each. No script errors. Godot logged shutdown resource warnings in both arms, with identical counts (gauntlet 224 objects and 47 resources, survival 303 and 58). All raw AVIs were removed after encoding.
- Forced blunt at both 32 and 64 px/m additionally checked all five machines on both arms. The shock, flying plates and early buckle remain. By age 50 all five are resting on their drawn sheets. The sentry shell opens on its stationary apron.
- All 68 scenarios passed, including quest 1 and city replay. Native parity matched the GDScript reference bit for bit over 1,200 steps (40 snapshots, 3,502 floats). The parity harness caught its planted fault at step 629. No digest moved or was repinned.
- All 28 focused tests passed after adding checks for crowded first ticks, late fall sheets, pitch changes and reused fighter IDs. The final unfiltered unit suite passed 5,141 tests with zero failures and two skips. The existing ghost-card tests skipped for absent Tonnage and Ohm strips under their test tilt. The driving radio test passed on this full run.

The mutation runner tested committed code in private scratch copies inside this worktree. The first run sampled up to 20 changes per file. The follow-up replayed the lines and operations containing every survivor after the test improvements. Counts below are killed / (killed + survived).

| Render logic | First sample | Follow-up |
|---|---:|---:|
| Body clock and shutdown tint | 15 / 17 | 1 / 2 |
| Drawn fall handover | 17 / 20 | 4 / 4 |
| Death registration, sweep and cleanup | 16 / 20 | 4 / 4 |

The first sample caught 48 of 57 valid mutations. The follow-up caught eight of the nine original survivors. The remaining one changes the initial tick-cache value from -1 to 0. Booking the first death invalidates that cache before it can affect a drawn body. Three additional body-clock mutations did not parse under warnings-as-errors and were excluded. No mutation timed out. [Decay results](../../../../evidence/n35-wrecks/mutation_decay.json) · [Fall results](../../../../evidence/n35-wrecks/mutation_fall.json) · [Sweep results](../../../../evidence/n35-wrecks/mutation_sweep.json)

## Limits and handoff

The contract on this base has no naturally blunt weapon. The blunt handover uses the existing forced-type probe and both its buckle and landing are covered by tests. The turret and war machine improvements are measured in the matrix. The two numbered gauntlet kills are a gunner and thug. The prior gunner silhouette, impact marks and dropped weapon can overlap at 32 px/m. The difference is clearest in the legs as the gunner reaches the ground and the claws as the thug spreads out.

The first drawn fall cell follows the native card's blow direction. On a head-on shot the gunner turns visibly at the handover. No director dependencies or owner calls. Next integration check is a look at the same five matrix rows after the shapes lane's replacement outlines land.

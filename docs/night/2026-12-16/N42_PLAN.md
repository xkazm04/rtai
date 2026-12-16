# Night 42 · Read the street

**Goal** — Recognize an ordinary opponent by the way they move, read the decision they just made and see the last action carry through into a distinct fall. Judge all three in a crowded fight at normal zoom.

## Scope

Cover 13 ordinary gauntlet enemies in two groups. The first group has nine established kinds. Start with a patrol officer, a contractor, a robot thug and a robot gunner. They span both body types and have unresolved recognition or reaction waivers in the [enemy register](../../enemies/register.md). Expand to riot police, SWAT, rocket troopers, shield robots and stationary sentries. Verify the appliance warden separately in its existing quest context where applicable. Do not add it to random waves.

Exclude all boss fights, boss adds and named boss variants. In particular, `GauntletComposer.BOSS` is the war machine even though it also has an enemy row. Exclude Mulroney. Leave boss timing, balance and art untouched.

**Also in play** are the pouncer, winch, lobber and snapper. Their register entries still say `in_pipeline`, but the promoted profile enables `NewFoes`. [NewFoeWaves](../../../project/features/gauntlet/new_foe_waves.gd) mixes them into non-boss waves. Check the pair in wave 2, winch in 3, lobber in 4 and snapper with a pair in 6. Keep these four in a separate results group until their open checks have evidence. Compare with `--new-foes=off`. Do not change their spawn rates or sign off the register based on the flag change.

## Start with a playable comparison

Freeze the exact promoted main commit. Run the same street twice with fixed seeds, 32 px/m and locked 60 Hz simulation. Keep the before run. Record camera transform, actor ID, pose, facing, intent, support foot and the tick of each reaction, loss of cover and death. Keep unmodified 1280 × 720 films. Label any reconstruction, pose sheet, enlarged crop or staged rig. Verify a natural encounter for each featured improvement. No artificial slow motion in the first shot.

Start from the existing entries and the [deployment pipeline](../../enemies/pipeline.md). Capture the contractor waiting against a wall seen in the Night 41 play pass, the occupied ambulance release, an interrupted heavy turn and a mixed wave with a stationary sentry. Before tuning, reproduce the stall and identify whether it comes from movement, path choice, an intentional wait or a visual freeze. An intentional wait needs a readable pose.

```powershell
node tools/enemy/register.mjs --check
node tools/dev/run.mjs gauntlet --windowed --timeout=300 -- --seed=11 --bot=average --waves=3 --sky-n39=rain
node tools/dev/run.mjs arena --windowed --timeout=180 -- --bot=pit --seed=9 --view=tilt --ppm=32
node tools/dev/run.mjs range --windowed --timeout=300 -- --seed=2
node tools/film/kill_reel.mjs --out=build/n42/baseline --weapons=pistol --quick --dry-run
```

The last command checks a single lab shot. Remove `--dry-run` to capture it. Use [the reel runner](../../../tools/film/kill_reel.mjs) to enumerate angles and zooms. Its victim override changes a card. Validate the real actor and damage event separately. In the live range, use the pause menu to save the log or turn the dummies.

## Four parallel assignments

Each owner gets five hours of iteration. With four concurrent seats, the director takes D and three subagents take A, B and C. Reserve a separate integration window after those five hours. The director owns shared fixtures, the integration branch, performance slots and the final gate. Assign one writer to each shared file. Work from separate worktrees and commit each passing improvement independently.

### A · Movement and contact

Own `project/features/combat/ai/enemy_motor.gd`, `enemy_rig_feed.gd` and the contact drawing helpers. Record eight headings, starts, stops, diagonal reversals, a wall slide, a blocked doorway and a turn around a parked car. Include a camera pan so a stationary actor cannot pass the test by following the screen.

- Compare a foot pinned for the whole support against a shorter hold with a released heel. Use actual painted soles, subtract camera motion and report full-support travel, frame jumps and body jitter separately. Use the same probe as the Rivet pass where possible.
- At 32 px/m target a median under 2 px on straight supports and p95 under 4 px. Halve the worst measured turn discontinuity where it exceeds 8 px. Record the worst surviving frame for every kind. Keep speed, facing limits and first response tick unchanged for presentation-only commits.
- Heavy bodies should settle visibly before reversing. Sentries must keep a fixed base while the head turns. Reject a gain bought by sliding the entire torso, delaying a reaction or stepping through solid scenery.

### B · Decisions under pressure

Own `enemy_brain.gd`, `enemy_senses.gd` and `project/features/combat/squad/`. Distinguish a patrol officer searching for a new post, a contractor changing side, a pair regrouping after a loss and a shield robot making room for a partner. Drive decisions from state the actor can observe. Keep a short record of the reason for choosing, abandoning or keeping an order.

- Compare a short commitment interval with progress-based reconsideration. Test a destroyed or taken post, a blocked exit, a lost partner, a stunned leader, a player who doubles back and two actors choosing the same destination. Preserve the active wave boundary after the map rebuilds.
- Repeat the original 30 street cases. Reserve 24 new seeds for final evaluation. Include at least 12 mixed groups. Require zero duplicate live claims, stranded posts, wave leaks or new timeouts. Halve avoidable waits over three seconds and repeated left/right decisions within 30 ticks against the measured baseline. Publish denominators and intentional waits.
- After any simulation change record fresh inputs and replay them twice. Report the first changed tick and reason against old inputs. Match input, checkpoints, events and final state within the new build. No new damage, speed, health or cooldown bonuses.

### C · Silhouette, acting and animation

Own the living character art, pose selection, hit and recovery animation. Agree on the handoff pose with D before editing. A owns foot offsets. Use the existing palette and silhouette language. Start with the waist, shoulder line and loaded leg of the patrol officer and contractor, then the distinct mass and joints of the two robots.

- Compare silhouette-only poses with timing-only changes. Test dark pavement, daylight, rain, mirrored directions, overlapping actors, loss of cover, an interrupted action and the first recovery step. Preserve the cue before the action and the ability to interrupt it. Check the transition into a lethal reaction from every sampled pose.
- Present unlabeled moving dots, flat silhouettes and ordinary clips in random order. Seek at least 80% correct identification per featured kind in a blind review of 20 independent judgments per kind. Record the confusion pairs and improve the worst. If judges are unavailable mark this pending. Automated geometry checks cannot close a human waiver.
- Check normal and reduced motion, 55° and 70° views, flat fallback, and small handheld scale. No missing hands, backward feet, blank frames or duplicate actors. Repeat the enemy register checks. Keep deployment and waiver changes separate from art commits.

### D · Distinct final reactions

Own `project/features/combat/kills/`, the presentation rows in `signature_kills.json` and `robot_deaths.json` and the matching schemas. Follow the real event through `KillEvent.of_fighter`, `DeathPipe`, `KillStyles` and `RobotDeaths`. Record the resolved route as well as the requested source. A preview forced directly onto a drawing cannot prove that the route is reachable in play.

Use the existing game IDs as inputs. Make each family readable by pose and timing even with overlays hidden. Pick variants from the existing facing and final movement. Use any required tie-breaker deterministically without spending a simulation random draw.

| Rivet action family | First human motion study | First machine motion study |
| --- | --- | --- |
| Single and repeated hits (`pistol`, `machine_pistol`, `assault_rifle`, `gloria`, `gatling`) | One sharp loss of balance versus a stagger that breaks a running stride | A single head dip versus linked servo skips |
| Heavy and blast (`hand_cannon`, `rocket_launcher`, `mini_nuke`) | A heavy backward fall versus a broad airborne arc with a grounded landing | Chassis rocks onto a corner versus suspension unload and a landing bounce |
| Claw (`claw`, with throw context where available) | Pivot over a planted foot versus a carried turn into a slide | Frame twists on its mount versus a tumbling skid |
| Blades (`katana`, `plasma_sword`, `chainsaw`) | A clean delayed fold, a luminous pause or a sustained vibration into collapse | Different joint release orders and distinct settling times |
| Electric (`electro_gun`, `electro_baton`, `claw_shock` and shutdown routes) | Brief rigid arrest followed by a slack fall | Lights cut in sequence, a last motor step, then a locked or slumped rest |
| Fire (`molotov`, `burn`) | A fading stagger with a distinct last supported silhouette | Seized joints and a cooling shell |
| Energy (`plasma_rifle`, `ray_gun`, `homing_shard`) | A suspended beat, a disappearing outline or a delayed release | A powered-down shell, ordered fade or a brief oscillation before rest |

- Build a coverage sheet for 13 kinds × seven families × three starts (moving, committed, interrupted) at both pitches, **546 cells**. Split out the 378 established and 168 newer cases. For the sentry use scanning in place, committed and interrupted. Identify unsupported combinations and the actual fallback. Expand every distinct source ID within each family at least once per applicable body type. Keep a separate stationary variant for sentries. Use existing game content only. Track secondary effects and shutdown IDs separately from the original action. Keep vehicle, ally and boss routes as regression controls outside this count.
- First deliver two readable endings per supported family on each mobile body type. Aim for 28 motion variants across the two body types, backed by normal-speed A/Bs. A color or particle swap alone does not count. Preserve the existing reduced-effects setting, cleanup budget and visual intensity limits.
- Require exactly one final event and one visual owner per victim. No reappearing live rig, lost score, doubled sound, origin jump, floor penetration, indefinite looping, leftover effects after cleanup or duplicate body under a vehicle. Include simultaneous events, a camera crossing, occlusion, scene restart and a crowded wave. Preserve the simulation tick of death, rewards, drops and despawn. Check the retained frame before, during and after the handoff.

Record one row per attempt with the build, seed, actor kind, body type, action ID, resolved reaction ID, facing, starting pose, pitch, tick, variant, effects setting, first visible frame, last visible frame, cleanup tick, status, reason and clip path. Count a cell once. Label missing support, unreachable states and generic fallbacks individually. Include the body-only crop beside the normal composite so that an overlay cannot hide a missing animation.

## Five-hour iteration schedule

| Elapsed time per owner | Work and exit evidence |
| --- | --- |
| 0–40 min | Save the baseline, a natural failure, an isolated reproduction and an acceptance measure. Select held-out seeds before changing code. |
| 40–105 min | Build and film two competing approaches on matched input. Reject one and explain the tradeoff. |
| 105–170 min | Fix the worst surviving defect. Inspect the edges of the animation at full speed and then frame by frame. Run the interrupt and accessibility cases. |
| 170–215 min | Exchange clips across A and C, B and D. Put both pairs in one street. Check decisions against the visible pose and the final living frame against the first fall. |
| 215–270 min | Use unseen seeds and the most crowded real wave. Test one further improvement against the frozen candidate. If two revisions lose, keep the winner and investigate another measured failure. |
| 270–300 min | Freeze changes, rerun controls and build the evidence package. Record every known regression, rejected idea and unresolved judgment. |

A green first test starts the next comparison. Record a useful result or rejection at each checkpoint. Reserve uncontended timing slots for the director. Do not run competing captures during those slots.

## Director’s acceptance pass

1. Rehearse all four branches. Run the enemy register, lint without the cache, full GUT, scenarios, native parity, release compilation and smoke on the integrated branch. Keep explicit comparison switches and record simulation flags in replays.
2. Run at least six 90-second windowed encounters. Include daylight and rain, upright and tilted views, reduction settings, close crowds and at least one full progression. Separate deliberate waits from stalled actors. Report the worst tick for each outlier.
3. Alternate before and after runs on the same machine and camera, three matched pairs per stress case. Investigate p95 frame time above baseline by 1 ms or p99 by 2 ms. Treat new sustained frames over 25 ms, monotonic restart growth and new shader errors as blockers. Report old errors separately.
4. Hand over a short normal-speed reel, one full fight, a browsable contact sheet of final reactions, a coverage CSV, replay digests and per-owner reports. Put the worst residual frame beside each best result. Mark scripted, staged and human evidence separately.
5. The review should answer three questions. Can you tell who is about to act without a label? Can you see why they changed their mind? Can you name the family of the final hit from the body motion alone?

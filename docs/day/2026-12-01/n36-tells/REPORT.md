# Five human attack tells

The four shooters now raise their weapons before an opening round. Patrol and SWAT also catch a small vermilion glint at the muzzle. The warden already draws back her pole. All five pass the register at both camera pitches. The input flag is `--ranged-tell=off|on`, with on as the default. The branch is `n36-tells`, based on `int-n36` at `28ab137b1`.

## What the camera measured

Each pixel count compares idle to mid-tell at 32 px/m. The register requires 300 changed pixels and a different drawn cell. Ticks are relative to each exposure run, at 60 ticks per second.

| Kind | Off at 55° | On at 55° | On at 70° | Onset / mid / strike | Warning in the studio |
|---|---:|---:|---:|---|---:|
| Patrol cop | 0 | 756 | 593 | 67 / 82 / 97 | 0.50 s |
| SWAT | 0 | 761 | 752 | 73 / 91 / 109 | 0.60 s |
| Contractor | 0 | 2,050 | 1,504 | 73 / 91 / 109 | 0.60 s |
| Sergeant Mulroney | 0 | 1,859 | 1,956 | 11 / 26 / 41 | 0.50 s |
| Appliance warden | 1,468 | 1,468 | 1,512 | 30 / 45 / 63 | 0.55 s |

**T1.** On the integration base, the free-walking patrol and SWAT changed 1,204 and 1,588 pixels by taking a step. Mulroney changed 427 pixels and retained the same drawn cell. The contractor changed zero. The warden changed 1,646 and switched to the attack sheet. Pinning the five actors to their marks between simulation steps removed the gait from the comparison. The four guns then scored zero with the feature disabled.

The still tool reads the actual burst release, Mulroney's scripted shotgun discharge and the end of the warden's melee countdown. Each of the five strikes occurred naturally in the fixture. The full sheet includes the eight existing attack rows, including the inherited forced-state rocket-trooper sample. [Tell definitions](../../../../project/dev/foes_n33/tell_stills.gd) · [Capture and timing](../../../../project/dev/foes_n33/tell_studio.gd) · [Pixel comparison](../../../../project/dev/foes_n33/tell_still_plate.gd)

**T2.** A stationary patrol or SWAT officer braces on the planted row. A moving officer keeps the walking stride. At either camera pitch the glint follows the actual gun and mirrors with the drawing. The rear patrol drawing conceals the pistol, so that facing relies on posture. The contractor draws the existing brim-hat attack sheet. Mulroney shoulders his shotgun before his order releases and again during the end of the pump. The release tick shows the recoil row. The squad and formation supply the existing firing deadlines. No sheets were drawn or generated. [Street timing](../../../../project/features/combat/squad/ranged_tell.gd) · [Muzzle placement](../../../../project/features/characters/cop_aim_glint.gd) · [Cast poses](../../../../project/features/combat/squad/foe_cast_view.gd) · [Formation timing](../../../../project/boot/prologue/prologue_command_view.gd)

## In the gauntlet

**T3.** The two 1080p60 takes follow the same average bot, wheel controls and seed 1 at 32 px/m. Both begin at tick 60 and end at tick 1,030. At normal speed the small glint singles out the officer about to shoot even when two patrols overlap. The amber bullet is already moving by the time the glint goes out. Facing away is a weaker read because the officer's own body hides the pistol. On the 64 px/m sheet the contractor's change in rifle angle, Mulroney's shoulder lift and the warden's backswing are legible without a colour cue.

The first recording exposed a gap between bracing and the actual shot. The production trigger can carry a previous burst's inter-round delay through the reload and can pause a fully chambered burst while its owner moves. Both now count toward the warning. A separate three-second glint beside a kerb came from sampling sight before steering. Rechecking the post-steering line removed that false warning.

The media directory is `C:/Users/kazda/kiro/gtai-masters/n36/tells/`. **before.mp4** and **after_windup.mp4** are the matched takes. **gauntlet_before_after_32.png** shows both at tick 731. **frames.json** indexes the five-figure stills at both pitches, the complete contact sheets and each measured opening burst.

| Gauntlet seed | Opening bursts | With advance warning | Shortest / median / longest warning |
|---|---:|---:|---|
| 1, filmed | 36 | 36 | 16 / 30 / 30 ticks |
| 2 | 39 | 39 | 13 / 30 / 30 ticks |
| 3 | 17 | 16 | 0 / 16 / 30 ticks |

The two recorded seed-1 runs have identical player positions at every captured frame. With the tell disabled, seeds 2 and 3 had zero warnings and exactly the same shooters and opening-round ticks as their enabled runs. On seed 3, a patrol officer waited behind cover with a firing slot and its two-round burst already armed. Its sight flag was still down on tick 441. On tick 442 it reacquired Rivet and the existing trigger immediately released the first round. Giving every newly available shot a guaranteed minimum would require delaying some shots in the simulation. The measured studio duration is the full warning available on an uninterrupted reload.

## Verification

- The changed-suite run against `int-n36`, including the slow tier, passed 5,263 tests with zero failures and two skips. The audio-driving radio test passed its isolated rerun and was marked flaky. Full lint passed all 20 checks over 2,671 GDScript files.
- The scenario runner completed all 68 functional checks. The city-chase navigation maximum reached 5,103 µs against the 2,000 µs budget with four other runs active. The machine did not become quiet within five minutes, so the runner left that performance budget unjudged. No gameplay digest required re-pinning.
- Both still captures exited zero and produced all exposures. Godot reported retained script and rendering resources during shutdown, 1,354 at pitch 55 and 1,378 at pitch 70. The integration-base capture also reported retained resources. The generated JSON matches the committed evidence byte for byte.

The mutation runner sampled 20 faults in each committed file using its corresponding unit test. The studio sample covers the new gun and shotgun exposure timing. The plate sample covers writing, sheet layout and pixel comparison. All four baselines passed. The first cold scratch import for the timing test lacked imported font and scene dependencies. The successful retry seeded a private scratch copy with this worktree's imported assets and then ran the normal import and tests.

| File | Killed / (killed + survived) | Invalid | Timed out |
|---|---:|---:|---:|
| RangedTell | 18 / 20 | 0 | 0 |
| CopAimGlint | 9 / 19 | 1 | 0 |
| Tell studio | 16 / 20 | 0 | 0 |
| Tell still plate | 14 / 20 | 0 | 0 |

The timing survivors affected the optional signature firing gate and an equivalent zero-wait reload boundary. The glint survivors changed its drawn outline or centre. The tests caught all sampled placement faults. Some sheet geometry, ink-box and metadata variants survived the headless checks. A separate decode verified all 234 cells across the six delivered contact sheets contain ink.
## Register handoff

**NEED director.** Point the tells stage at `evidence/n36/tells/tells.json` in `project/data/tables/enemy_register.json:787` and retire the five `tells` waivers in `tools/enemy/waivers.json` for `patrol_cop`, `swat`, `contractor`, `sergeant_mulroney` and `appliance_warden`. The evidence contains all 13 attack rows across 12 archetypes. Preserve the appended flags from the routes, soften and react lanes when merging the launch, gauntlet and survival flag lists. [Register evidence](../../../../evidence/n36/tells/tells.json)

**Call for the owner.** Should a loaded patrol officer who regains a clear shot always give the player a minimum dodge window, even if it delays that burst? The shipped default keeps the current combat timing. The visual choice is recorded in the [decision log](../../../decisions.md).

At integration, rerun the contractor still with the shapes lane's new shoulder carry. The change here selects the existing attack cells, so the new idle silhouette will determine the final pixel difference.

Lane time was approximately 124 minutes, including captures, the full suite and the serial mutation runs.

# Rivet stays visible through a shot

Branch `n35-recoil`, base `ddb2e38d5`. Render captures use the wheel controls, combo view, seed 1 and the average gauntlet bot.

## Reproduction and cause

The archived n34 pistol comparison has 11 missing frames in its 20 seconds. At zero-based movie frames 77–78, 92–94, 473–477 and 532, the recoil-off half has 1,137–1,313 bronze body pixels while the recoil-on half has 0–10 in the same box. The muzzle flash and shadow survive. In the new 1,600-frame pistol take the five missing frames are 424–425, 1344–1345 and 1386. The first pair falls on gauntlet ticks 407–408.

On those frames the guard is lowering. The gun card keeps posing with its opacity at zero so it can resume as soon as the guard lowers. Its visible child draws the twenty-cell guard strip. That child also inherited the gun card's recoil material, which clips and samples using the *gun* strip's cell coordinates. The guard drawing fell outside that rectangle. On frame 424 the card contributed zero pixels to the body box. With the fix it contributes 2,595. Frame 425 goes from zero to 2,590.

`project/features/player/player_guard_pose.gd` now checks which material is actually bound on every raised or lowering guard frame. The guard draws its own strip during the gun warp and continues to inherit a hit flash. `project/tests/unit/test_rivet_recoil_draw.gd` exercises the shot, hit flash, return to recoil and release on a single guard instance. The new test failed on the old implementation at both recoil assertions and passed all 11 assertions on the fix. The fix is confined to the guard sprite.

## Reading the frames

For each weapon the n33 take runner grants the weapon through the gauntlet pickup path. A post-draw capture follows each actual GunHand round, or a rifle ammunition decrement, from its release tick through the next six ticks. A subsequent round starts a new window. Repeated rendered frames during hitstop count. Captures contain 1,600 frames for the pistol and 950 apiece for the other arms at 32 px/m.

To replay the pistol take from either revision, run the standard capture tool.

```powershell
node tools/fight_n33/gauntlet_take.mjs --gun=pistol --seed=1 --bot=average --frames=1600 --ppm=32 --game-flags=--gun-recoil-draw=on --scratch=build/n35-recheck --out=build/n35-recheck/pistol.mp4
```

The control render suppresses the head card and its children at the renderer, leaving the flash, shadow, debris and enemies in the shot. Each count covers a 96 × 90 pixel box above the tracked boots. A pixel counts when any RGB channel differs from the control by more than 12 on an 8-bit scale. The visibility check requires at least 100 contributing pixels. It also checks the simulation tick, rig track, displayed cell, guard state and recoil offset against the two control runs. This also covers the turn back onto a movement grid and guns with no drawn kick.

## Visibility and recoil

All 2,375 shot-window frames contain Rivet after the fix. All 35 missing baseline frames had zero pixels from the card or its children. The smallest positive count in either arm was 1,004. On two other plasma-rifle frames the wrong cell rectangle stretched the helmet while some of it remained visible. Both frames draw the intact guard after the fix. The other 2,338 rendered shot crops are byte-identical across builds.

| Weapon | Rounds | Shot frames | Missing before | Missing after | Fewest body pixels after |
|---|---:|---:|---:|---:|---:|
| pistol | 38 | 266 | 5 | 0 | 2,041 |
| hand_cannon | 8 | 92 | 1 | 0 | 1,782 |
| gloria | 23 | 161 | 9 | 0 | 2,285 |
| machine_pistol | 65 | 341 | 4 | 0 | 1,825 |
| assault-rifle | 30 | 211 | 0 | 0 | 1,642 |
| gatling | 35 | 153 | 0 | 0 | 2,311 |
| plasma_rifle | 29 | 245 | 3 | 0 | 2,365 |
| ray_gun | 36 | 275 | 7 | 0 | 2,316 |
| electro_gun | 9 | 75 | 2 | 0 | 1,928 |
| homing_shard | 24 | 186 | 0 | 0 | 2,060 |
| rocket_launcher | 6 | 42 | 4 | 0 | 1,628 |
| mini_nuke | 2 | 14 | 0 | 0 | 2,220 |
| flamethrower | 51 | 191 | 0 | 0 | 1,291 |
| molotov | 9 | 67 | 0 | 0 | 1,004 |
| shotgun | 8 | 56 | 0 | 0 | 1,474 |

The first 14 rows cover every enabled weapon and the pickup rifle. The last row exercises the disabled shotgun through an explicit grant. The 373 rounds include the Molotov throw and the flamer's continuous stream. All three arms have byte-identical frame/tick/position tracks for each weapon.

At 32 px/m on tick 274, the first side-shot peak measured 7.52 px for the pistol and 12.32 px for the hand cannon in both builds. At play speed the pistol flicks up and settles while its feet stay planted. When Rivet fires during a guard release, his silhouette holds through the flash and returns directly to his running pose. In the before take the two missing frames read as a blink.

## Default and takes

The n35 fight/drawn-recoil entry in `docs/decisions.md` records the default flip. `project/features/characters/rivet_recoil_draw.gd` enables the existing effect and `project/boot/launch_args.gd` updates the existing flag's description. `--gun-recoil-draw=off` remains available. The shader and its per-gun weights are identical to the base.

`M/` means `C:/Users/kazda/kiro/gtai-masters/n35/recoil`.

- `M/pistol_32_before_after.mp4` pairs broken and fixed recoil from identical 32 px/m captures. The 20-second, 1920 x 1080, 60 fps film uses movie frames 240 through 1439. The first disappearance is at 3.07 seconds.
- `M/pistol_guard_32.png` shows the guard release at ticks 407, 408, 409 and 412.
- `M/pistol_recoil_64.png` compares the explicit off override with the default at three ticks of an unguarded shot. `M/pistol_64.png` is the full game frame at its peak.
- `M/shot_frames.csv` contains both pixel counts for every measured frame. `M/frames.json` indexes the media.

The unflagged 32 px/m pistol replay reproduced the explicit-on arm byte for byte in the position track, shot trace and all 266 post-draw PNGs. At 64 px/m the tick-274 muzzle offset measured 15.03 px with the shipped default and zero with the explicit off override. The raw AVI files were removed after the encoded film was checked.

## Verification

- GUT regression replay against the original guard: one failing test with two failed assertions. Fixed guard: one passing test, all 11 assertions passed.
- `node tools/tests/run_unit.mjs --changed` reported 5,023 passed, zero failed and two skipped. The radio-action test in test_audio_driving passed on its isolated rerun.
- `node tools/lint/lint.mjs` passed all 19 checks over 2,600 GDScript files.
- All rendered takes exited successfully. The gauntlet emitted resource-leak diagnostics at engine shutdown on both builds after writing the captures.
- Mutation runs used lane-local scratch snapshots. On the full guard file (`--max=20 --tests=test_guard_view,test_rivet_recoil_draw`) the tests killed 19/(19+1) faults, including removal of the material ownership check. The survivor removed the initial hide when constructing the child. On the default initializer (`--lines=51 --max=20 --tests=test_rivet_recoil_draw`) the tests killed 1/(1+0). Neither run had invalid mutants or timeouts.
- `node tools/tests/run_scenarios.mjs` passed all 68 scenarios, including Quest 1, city_parity_ref and replay_60s. No scenario, replay or parity digest was re-pinned.
- The final unfiltered GUT run passed 5,039 tests with zero failures and skipped two pending ghost-card tests. The radio-action test passed in this run.

## Handoff

P1 through P3 are complete. The owner condition for enabling the default passed on the unflagged take. The lane has no open director dependencies or owner calls. Elapsed time was about 74 minutes, including captures and verification.

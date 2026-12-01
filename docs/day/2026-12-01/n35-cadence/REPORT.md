# RTAI firing cadence

The pistol now has 24 ticks between eligible shots (2.5/s), and the machine pistol has six (10/s). Both ship by default in arena and gauntlet play. The assault rifle now waits after its fourth round in ordinary arena and gauntlet play. Quest 1 opts into the revised trigger and rifle with `--gun-cadence=new`. In an unmarked human Quest 1 session, holding a semi still repeats. The historical pilot needs the old behavior to finish Dock 9.

[Watch the matched 16-second take](C:/Users/kazda/kiro/gtai-masters/n35/cadence/clicks_side.mp4) - [Fourth rifle round at 64 px/m](C:/Users/kazda/kiro/gtai-masters/n35/cadence/rifle_fourth_64.png)

## C1 and C2 - player input and rifle recovery

On the base, holding the quest-style pistol trigger for two seconds fired eight rounds. In the new arm it fired once. A release followed by a press after recovery fires the next round. A press during recovery is consumed. The existing arena and gauntlet table-gun paths already select tap by player profile. The quest's table-gun grant now also accepts a marked bot, and the wheel retains the stage hand's trigger policy.

Rivet's rifle already had the right data in combat.json. The firing path read the burst gap after every round. The new path counts from the start of the magazine and uses the long recovery after rounds 4, 8, 12 and so on. Letting go interrupts fire. Releasing between rounds or stowing the rifle preserves the magazine position, and a fresh pickup starts at round one.

| Held rifle in a 60 Hz simulation | Old | New |
|---|---:|---:|
| First five shot ticks, relative to first round | 0, 6, 12, 18, 24 | 0, 6, 12, 18, 55 |
| Start-to-start period for four rounds | 24 ticks | 55 ticks |
| Sustained rounds/s before the magazine runs dry | 10.00 | 4.36 |
| First to last shot in a 30-round magazine | 174 ticks | 391 ticks |

CombatTuning rounds these authored times up to whole ticks. Three six-tick gaps plus a 37-tick recovery give 4 x 60 / 55 rounds/s. The last two rounds of the magazine form a partial burst, then Rivet hands over to Gloria.

## C3 - twenty paired average bots

The reference n34 runner is `tools/gauntlet/waiting.mjs`, which uses the gauntlet average profile, greedy picks and wheel controls. This run used its `tools/gauntlet/commands.mjs` arguments, seeds 1-20 and a ten-wave limit. A read-only observer extended the gauntlet's headless entry. It attached each lethal event to the victim's actual roster, checked killer identity, and used the combat contact signal to distinguish a shot fired by Rivet from a deflected enemy round. A deflection can kill under the weapon ID "pistol" even when Rivet fired zero shots.

Before implementing the change, seeds 1-12 ran on the base behavior. All twelve complete result objects matched the explicit old arm, including picks, wave counters and kill attribution. Seeds 13-20 extended the comparison to the reference study's sample size. Each seed started from the normal loadout. Natural picks and deaths were retained.

| Measure | Old | New |
|---|---:|---:|
| Waves 1-4, total shots in 79 matched wave instances | 270 | 270 |
| Waves 1-4, mean clear time per jointly cleared wave (76) | 14.875 s | 15.106 s |
| Sum of waves 1-4 clear times per seed clearing all four in both arms (17) | 59.31 s | 60.34 s |
| Waves 1-4, mean damage per starting seed (20) | 80.69 HP | 80.02 HP |
| Waves 1-4, light-gun kills / all kills | 46/976 (4.71%) | 44/976 (4.51%) |
| Waves 6-10, seeds reaching wave 6 | 9 | 8 |
| Waves 6-10, total shots in 21 matched wave instances | 958 | 933 |
| Waves 6-10, mean clear time per jointly cleared wave (14) | 21.09 s | 21.09 s |
| Waves 6-10, mean damage per matched wave instance | 55.99 HP | 59.28 HP |
| Waves 6-10, light-gun kills / all kills on matched wave instances | 5/218 (2.29%) | 3/214 (1.40%) |

**Balance bar passed.** Paired four-wave clear time rose 1.74%, below the 15% ceiling. Across both wave bands the light guns accounted for 51/1,194 kills (4.27%) before and 47/1,190 (3.95%) after, on the 100 wave instances both arms reached. The machine pistol accounts for the four-kill drop on those matched instances. Seed 3 died in wave 5 in the new arm after reaching wave 10 in the old arm. Seed 11 reached wave 7 instead of 10. Across all observed late waves, including unmatched survivors, the shot totals were 1,434 and 933 and the light-gun shares were 36/307 (11.73%) and 3/214 (1.40%). Survival accounts for much of that larger difference.

### Kill share by weapon or credited source

Each cell gives kills and percentage of kills. Each old/new pair uses the same seed and wave instances. "Returned" is a deflected enemy shot. The other source names come directly from combat.

| Source | 1-4 old | 1-4 new | 6-10 old | 6-10 new |
|---|---:|---:|---:|---:|
| burn | 5 (0.51%) | 5 (0.51%) | 8 (3.67%) | 8 (3.74%) |
| claw | 582 (59.63%) | 584 (59.84%) | 56 (25.69%) | 54 (25.23%) |
| deploy dent | 24 (2.46%) | 24 (2.46%) | 7 (3.21%) | 7 (3.27%) |
| deploy kerf | 0 | 0 | 1 (0.46%) | 1 (0.47%) |
| deploy ohm | 0 | 0 | 21 (9.63%) | 21 (9.81%) |
| flamethrower | 3 (0.31%) | 3 (0.31%) | 1 (0.46%) | 1 (0.47%) |
| gatling | 0 | 0 | 24 (11.01%) | 24 (11.21%) |
| machine pistol | 13 (1.33%) | 11 (1.13%) | 4 (1.83%) | 2 (0.93%) |
| ohm bolt | 0 | 0 | 3 (1.38%) | 3 (1.40%) |
| pistol | 33 (3.38%) | 33 (3.38%) | 1 (0.46%) | 1 (0.47%) |
| Returned pistol | 177 (18.14%) | 178 (18.24%) | 5 (2.29%) | 5 (2.34%) |
| Returned rifle | 48 (4.92%) | 47 (4.82%) | 8 (3.67%) | 8 (3.74%) |
| Returned turret gun | 0 | 0 | 3 (1.38%) | 3 (1.40%) |
| rocket launcher | 0 | 0 | 7 (3.21%) | 7 (3.27%) |
| stomp | 2 (0.20%) | 2 (0.20%) | 10 (4.59%) | 10 (4.67%) |
| stomp wave | 89 (9.12%) | 89 (9.12%) | 59 (27.06%) | 59 (27.57%) |

Gloria stays at 24 ticks (2.5/s), the ray gun at six (10/s), and homing shard at eight (7.5/s after tick rounding). The hand cannon stays at 50 ticks (1.2/s). The two edited rate fields are the entire weapons.json diff. Damage, magazines, heavy weapon rates and hostile rifle timing retain their authored values.

## C4 - what the take feels like

The take uses a human-profile gauntlet street, wheel controls, combo view, seed 3 and one simulation tick per rendered frame. It installs the production Quest 1 table-gun grant for the pistol, stages contractors to the east, and picks up the rifle through the ordinary interaction. It is a controlled trigger demonstration on the starting block. The balance numbers above come from separate, unmodified wave play.

The 32 px/m side-by-side is a native-scale centre crop of two 1920 x 1080 captures. Both panels show the held state and actual cumulative shot count. At tick 120 both triggers are down. The left pistol flashes for its fifth round while the right hand has settled after one. The new pistol feels deliberate on separated clicks. The short click at 235, only 15 ticks after the previous shot, gets no response. On the rifle, the first four tracers still arrive close together, then there is time to see where they landed. In the old take the stream continues and runs dry while the trigger is still down. This is a visual assessment of scripted input.

The pistol hold covers ticks 60-179. Isolated presses are at 220, 235, 250, 280, 310, 340, 370, 400 and 430. The rifle hold covers 540-929. The new rifle fires at 540, 546, 552, 558 and 595. The 64 px/m still is frame 558 from a separate native 64 px/m render. The film is 970 frames at 60 fps. The masters folder includes both full-width originals, frames.json, the observer and per-seed result files. Raw AVI files were removed after encoding.

## Quest compatibility and scope

With the full new arm the original bound-input pilot fired four shots and failed at Dock 9 on tick 15,267. With the old arm it fired 64 shots, killed 49 foes, reached the 1,500 payout on tick 19,109 and replayed to the pinned hash `1111b382a4df6c875c9e75718faa4c281cbd340b947ab5905982691691f8bbb2`. The pilot sends the same InputMap events as a person and constructs its driver after the session has opened. StageGuns cannot distinguish those inputs from a human pad. The unflagged quest trigger and rifle retain their historical behavior pending that wiring. The scripted prologue also relies on the old pistol. In an early run with the new rate it missed the seed-7 shotgun tell expected at tick 5,744. A prologue checkpoint rebuilds the chapter on a fresh world and replays its saved input. Its format has no bot or cadence field. All unmarked prologue sessions therefore keep the historical light intervals, including a cold Continue. The explicit new arm selects the new rates in the prologue. The `old` arm restores the original two table rates and quest tap behavior.

- NEED director - `project/dev/bots/collect_call_bot.gd:44` and `project/boot/collect_call/quest1_session.gd:55`: supply the historical pilot's per-session tap and rifle profile before its first shot. Keep human sessions on the revised profile.
- NEED director - `project/features/player/controls_replay.gd:7` and `project/boot/collect_call/quest1_session.gd:136`: retain that profile through recorded-input playback and checkpoint reconstruction, including older unmarked quest tapes. Verify the pinned pilot before switching the trigger and rifle defaults.
- NEED director - `project/boot/collect_call/stage_pilot.gd:207`: carry the decoded physical press through attack suppression, thrown-weapon wind-up and the bare Gloria fallback so a held button cannot re-arm a semi gun. GunHand currently infers a release from a tick with no pull.

- NEED director - `project/boot/prologue/prologue_autosave.gd:34` and `project/features/save/checkpoint.gd:21`: preserve the selected light-gun cadence with saved prologue input to distinguish historical pilot saves from new human saves.

## Files and verification

- Gameplay changes are in `project/data/tables/weapons.json`, `project/features/combat/weapons/gun_cadence.gd`, `project/features/combat/weapons/weapon_table.gd`, `project/features/combat/combat_arena.gd` and `project/boot/collect_call/stage_guns.gd`.
- Profile and flag lines are in `project/boot/launch_args.gd`, `project/core/replay/replay_log.gd`, `project/dev/gauntlet/gauntlet.gd`, `project/boot/collect_call/collect_call_stage.gd` and `project/boot/prologue/prologue_game.gd`. The flag count is recorded in `tools/debt/baseline.json`.
- GUT coverage is in `project/tests/unit/test_gun_cadence.gd`, `project/tests/unit/test_gun_hand.gd` and `project/tests/unit/test_gun_fx.gd`. The latter two tests now wait for the real pistol interval before testing a second click or impact.
- The rollout decision is in `docs/decisions.md`. No expected digest was re-pinned.

The first broad test run exposed an effect test making its second pistol click at 20 ticks and a prologue bot missing a seeded tell. Both regressions were reproduced before the fixes. The focused run then passed 31 GUT tests, and the standalone cold-Continue scenario passed. Native and GDScript city simulation matched bit for bit over 1,200 steps, including all 40 snapshot checks and 3,502 floats. The parity harness caught its seeded fault at step 629.

The standalone lint run passed 18/19 checks. Its sole failure was the checkout's existing CRLF copy of `project/data/tables/rivet_muzzle.json`. The same file in Git has canonical LF bytes. The shipping implementation commit passed all 19 checks on the staged snapshot. An earlier attempt hit the merge tool's one-millisecond timeout test, which passed on its own and in the successful hook run.

The changed-file run passed 5,030 tests, with two skipped. Its radio-action test passed on the automatic isolated rerun. The simulation flag is part of the autoload, so the change mapper included the full fast suite.

The mutation run on committed revision 676c363bd exercised all generated faults in the new cadence logic. It killed 15/(15+0), including the arithmetic fault in the magazine position calculation. The odd-capacity magazine test covers that fault even when the shipped 30-round magazine would mask it.

All 68 scenarios passed on the shipping settings. All 25 seeded prologue runs reached the end card. The default yard at seed 7 finished at the pinned tick 9,916, and its result hash matched. The unmarked Quest 1 run again paid at tick 19,109 with 64 shots, 49 kills and bit-identical replay.

The final no-argument unit and integration run passed 5,046 tests, with zero failures and two skipped. The implementation and tests are committed at afa2eff5b, f75b43172 and 676c363bd. Elapsed lane time was approximately 92 minutes, including renders and verification.

No owner call is needed on the measured rates. The next integration step is the director wiring listed above, followed by the same pilot, replay and cold-Continue checks before making the new profile the unmarked campaign default.

## Call 2 - human campaign cadence

Human Quest 1 and prologue sessions now use the revised cadence with no flag. The historical pilots select their own profile before firing. The quest pilot holds its table trigger and uses the old rifle timing. The prologue pilot retains its original pistol interval. The `--gun-cadence=old` comparison remains available to a human.

| Default Quest 1, scripted wheel input in the shipped city | Observed |
|---|---|
| Press and hold for 65 ticks while drawing the pistol | 0 shots |
| Release, then hold the drawn pistol for 120 ticks | 1 shot, on tick 0 |
| Release and click again, then keep holding through reload | 1 shot on the click, 0 more through reload |
| Pick up the rifle and hold for 62 ticks after the draw | Shots on 0, 6, 12, 18, 55 and 61 |
| Keep holding as the last rifle round returns Rivet to bare Gloria | 1 rifle round, 0 Gloria rounds until a fresh click |
| Hold a molotov for 180 ticks | 1 wind-up and 1 throw. A later quick tap also completed its wind-up. |

The counts come from the production stage's shots-fired counter. The test drives the session using packed button and aim input. The first four rifle rounds still come six ticks apart. There is a 37-tick pause before the fifth. The pistol now needs a fresh click even after the draw or reload finishes. In these two human campaign paths the physical edge applies to every semi table row, including a dev-granted electro gun. Automatic rows keep sampling the held button.

Quest recordings store the resolved cadence alongside their simulation flags. A pilot that attaches after recording starts updates the same header before its first shot. File and in-memory replay apply that profile before the first simulation tick. Both chapters store the cadence in their version 1 checkpoint and select it before replaying the input history. Unmarked campaign tapes and checkpoints use the historical profile. A malformed checkpoint cadence is rejected.

Implementation is in `project/boot/collect_call/stage_pilot.gd`, `project/boot/collect_call/collect_call_stage.gd`, `project/boot/collect_call/stage_guns.gd`, `project/boot/collect_call/quest1_session.gd`, the two campaign bot constructors, the prologue game and autosave, the replay loop and controls header, and the save checkpoint. The wheel and weapon table carry the selected intervals through inventory changes. The regression and headless count are in `project/tests/unit/test_campaign_cadence.gd` with save validation in `project/tests/unit/test_checkpoint.gd`.

The physical-trigger mutation run caught 3/(3+0) faults. The replay-header writer caught 5/(5+0), with one additional invalid mutation and zero timeouts. Its tests verify that selecting a pilot replaces the existing cadence flag, preserves other flags in sorted order, and leaves an already completed recording unchanged.

The full pre-commit lint passed all 20 checks on the complete staged tree. The ordinary partial snapshot omitted the tracked turret PNGs that the merged enemy-register lint reads. I materialized the complete index under this worktree, ran the normal commit hook there, and removed the temporary checkout. The recording follow-up passed all 19 checks applicable to that scoped commit. Implementation commits are 4a8077e1c and 2bcd17993.

The archived Call 1 Quest 1 tape had no cadence flag. The shipped replay entry, launched with the new cadence requested, reproduced all 19,109 ticks and hash `1111b382a4df6c875c9e75718faa4c281cbd340b947ab5905982691691f8bbb2`. The unmarked Dock 9 checkpoint from the same run resumed under the new launch at tick 12,932 with its original hash `06afb4c30e94a2220a736080d95542f883a265908149dca0b83ffb966a2d51a7`.

A separate default human session used the archived walking and aiming inputs with physical Gloria clicks 28 ticks apart while the original trigger was held. It reached eight actual shots on Dock 9 at tick 13,749. Its new-format tape replayed identically and its disk checkpoint resumed under an old launch with the same shot count and hash `2ede907de2a00bae5307b0936e5feb352c7e4c6142aeebd87695abcb74516584`.

The final no-argument GUT run passed 5,057 tests, with zero failures and two skipped. The historical Quest 1 pilot earned the 1,500 payout with 64 shots and 49 kills at the original tick. All 25 seeded prologue runs ended. Seed 7 finished at tick 9,916 with result hash `19b276925cd0708be9d741a3497adced1fd4e06447067467c279a4c5c9f117b6`.

The changed-file run passed 5,041 tests, with two skipped. The radio-action test passed on its automatic isolated rerun. The full suite's two skips are the existing Tonnage and Ohm tilt-art card checks.

All 68 scenarios passed again on the final implementation. Native city parity matched for 1,200 steps, 40 snapshots and 3,502 floats, and caught the planted fault at step 629. Call 2 closes all four campaign integration items. Elapsed time was approximately 62 minutes, including the archived-input checks and final verification.

# RTAI n36, lane testmenu: report (2026-12-01)

Branch `n36-testmenu`, slot `gtai-wt/n35-deaths`, 6 commits on `22ffdc242`, last `3e46c420f`. Builder: Claude sub-agent (Opus), about 230 min.
The builder could not write this file; the director saved its final message here, condensed. Images 0 of 4.
Proof `C:\Users\kazda\kiro\gtai-masters\n36\testmenu\` (`frames.json`).

**In short:** a test menu opens Survival, Waves (the gauntlet street) and a Shooting range by mouse or keys 1-3; Esc returns to the menu (3 of 3
checked). The range stands all 12 enemy kinds as dummies and reads out every hit.

## M1 test menu
`project/dev/test_menu/test_menu.tscn`: Survival, Waves, Shooting range, a seed row (-/+), Settings, Quit, Esc; background
`features/menus/art/d5/loading_rivet.png`; ink plates with cream text, the focused choice flips to cream on ink. Settings opens
`Quest1SettingsPanel` over `PlayerSettings.shared()`; the menu loads the controls and saved settings first (real keys, not action names).
`TestModeLaunch` (`dev/test_menu/test_mode_launch.gd`) carries the scene + `--pick-view --controls=wheel --seed=<n>`; `gauntlet.gd` and
`survival.gd` each change 2 lines (`TestModeLaunch.attach(self)`; `TestModeLaunch.leave(self, code)` instead of quit-on-run-end); command-line
flags win; launched any other way they quit as before. `run/main_scene.test` in `project.godot` (shipped main scene unchanged); 47 `MENU__*` /
`RANGE__*` keys in `data/loc/en.po`; `node tools/dev/run.mjs test_menu --windowed`. Round trip `dev/test_menu/test_menu_flow.gd`: all 3 modes came
back with no script errors.

## M2 shooting range
`project/dev/range/range.tscn` on the survival yard without cover: 7 human kinds 6.5 m north of Rivet's start, 5 robots 6.5 m south (one 38 m
row left far humans undrawn: rigs draw within 14 m of the camera focus). Dummies are real squad members with only their AI step suppressed
(`RangeSquad`, the matrix's trick): reactions, blocks, deaths, splits, sparks and plates as in the game (`brain_owned` was not used: the view skips
those bodies). They face Rivet; B turns the aimed dummy's back, N all of them; a dead dummy respawns after 2.5 s, corpse clears at 6 s. Every
shipped gun + four blades on the wheel (scroll / Tab), pistol in hand. Readout: a plate per dummy on its row's far side and a large last-hit plate
top-left: damage (2 decimals, `+` on a kill), damage type and side struck, the n35 effective / normal / poor read for the actual hit (plate along
the hit x resistance; blasts skip the plate), time to kill and hits of the last engagement (a 3 s pause restarts the clock). No own bars or damage
numbers (lane hudfx's show here).

## M3 proof
`range_walk_32ppm_pistol_chainsaw_plasma.mp4` (32 px/m, 1080p60, 32.7 s, seed 1, scripted `--demo`): pistol kills the patrol cop in one hit, robot
thug 0.85 pierce normal, riot cop 0.50 poor (shield); chainsaw on the robot gunner EFFECTIVE, killed in 2.02 s / 8 hits; plasma sword splits the
shield robot (EFFECTIVE, 0.60 s); the sentry reads POOR from the front for plasma (1.13 dealt: its 0.25 plate; flank it). Stills: 64 px/m plasma
split on the shield robot; three 32 px/m frames; the menu and the settings card. Feel: reaction and number on screen at once. Weakness: with Rivet
at the robot row the human row's plates scroll off the top (the last-hit plate still shows).

## Checks
New `test_test_mode_launch.gd` (7), `test_range_dummies.gd` (5), `test_range_post.gd` (3). Full unit (project.godot changed) 5245 passed, 0
failed (1 known flaky). Lint 20/20. Debt accepted three times. Mutation `dev/range/range_post.gd` 55 % -> 17/20 (3 equivalent). No scenarios (no
sim change; gauntlet / survival unchanged when not opened from the menu). No new flags (`--demo`, `--ppm` local to the range). DECISION lines M1, M2.

## What did not work
Movie Maker recorded 1280x800 whatever `--resolution` said: a temporary git-ignored `project/override.cfg` (1920x1080) for the takes, deleted after.

## NEED director
`gauntlet.gd` `_ready` (after `session = _open_street(args)`) and `survival.gd` `_ready` (after `SurvivalYard.create`): add
`PlayerSettings.shared().apply()` (sessions reinstall input actions, so rebinds saved in the menu are lost there; the range re-applies them).

## Call for the owner
Should Waves and Survival pass a bot or difficulty choice from the menu, or stay human play only?

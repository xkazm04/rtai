# Wave-end cards in real gauntlet play

On seed 1, wave 2, five Tonnage deaths landed on the clear tick. The old predictor compared their authored durations before measuring motion. It selected the four-tick crush over four three-tick wave rows, projected only the crush's pieces and returned its 36-tick floor. The crush actually settled at age 25. The last two wave victims settled at age 63.

The windowed gauntlet take used the average bot, wheel controls, pick view, tilt 70 and 32 px/m. A separate listener recorded both kill signals and sampled the live gib pool. These are the first offers on seed 1. Both runs produced the same clear ticks, record counts and selected serials. “Need at clear” is what the old selector could see before its look-ahead. “Last settle” is the greatest observed settle age among all victims killed at that clear.

| Wave | Clear tick | Records | Selected kill (tick / serial / need at clear) | Last settle | Card tick, old → live | Elapsed sim ticks, old → live | Render frames from clear, old → live |
| --- | ---: | ---: | --- | ---: | --- | --- | --- |
| 1 | 1159 | 13 | claw rake, 1159 / 12 / 19 | 42 | 1225 → 1211 | 66 → 52 | 71 → 57 |
| 2 | 1836 | 27 | Tonnage crush, 1836 / 25 / 4 | 63 | 1873 → 1909 | 37 → 73 | 36 → 72 |
| 3 | 2347 | 38 | Tonnage wave, 2347 / 35 / 3 | 64 | 2419 → 2421 | 72 → 74 | 71 → 73 |

The clear signal runs inside a simulation step. The old countdown began on the following physics callback and kept counting through hit-stop. The live hold reads the simulation clock. On wave 2, serials 22 through 26 settled at ages 63, 59, 61, 25 and 63 respectively. The world ran for ten more ticks before showing the cards.

The 40-seed probe with the average bot and three waves found **118/118 wave ends fully visible across 40/40 seeds**. Mean hold was **69.5 simulation ticks**, maximum **132**. The previous predictor measured 75.0 and 139 on the same probe. Its fixture inherits the legacy controls from `GauntletRun`. The windowed entry explicitly selects wheel controls.

With the stock wheel bot, seed 15 ended wave 2 with a claw rake. The take-only `--blade-primary` option sends the bot's close-range attack through primary when it has selected a katana or chainsaw in base form. Its movement, aim, card choice and weapon selection still come from the bot. Both blade arms use this input translation. On seed 15 the game emitted `katana_split_patrol_cop` at tick 1767, serial 26. Its halves settled at age 110 and the cards opened at age 120. The Tonnage take uses the stock bot input.

## Matched takes

The masters and their `frames.json` are in `C:/Users/kazda/kiro/gtai-masters/n33/fight/01-last-kill/`. Each film pairs two 960×1080 centre crops at native 32 px/m. Both sides run at 60 fps, share their history through wave 1 and land the same final strike at film frame 450. The left arm uses `--pick-hold=0` for wave 2. The right arm uses the live hold.

| Master | Verified format | Frames inspected | What plays before the offer |
| --- | --- | --- | --- |
| `wave_end_blade_seed15_before_after.mp4` | 1920×1080, 980 frames, 16.33 s | 450, 473, 583 | On the right, the katana flashes and the two halves separate and slide. The left offer covers the strike immediately. |
| `wave_end_tonnage_seed1_before_after.mp4` | 1920×1080, 927 frames, 15.45 s | 450, 473, 530 | The right side shows Tonnage over the cracked pavement and the scattered pieces coming to rest before the cards rise. |
| `wave_end_blade_seed15_mid_death_64ppm.png` | 1920×1080, native 64 px/m | Take frame 2036, clear +23 | The same presentation frame shows the frozen left offer at sim tick 1768 and the moving right split at tick 1785. |

The old 11-second Tonnage comparison and its manifest entry were removed. The two replacement films and the PNG were checked against their master copies with SHA-256.

## Verification

The selected GUT suite passed 10/10 with 38 assertions. All 19 lint checks passed. Mutation testing sampled 20 of 48 candidates in `last_kill_hold.gd` against `test_gauntlet_pick_hold` in an isolated scratch snapshot. It killed **18/(18 + 1) = 94.7%**, with one invalid mutant and zero timeouts. Removing the cleanup of the previous wave's kill records survived. The mutation that removed the signature-kill callback body was invalid.

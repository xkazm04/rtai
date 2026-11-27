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

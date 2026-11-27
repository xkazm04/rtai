# n32 g03: prop take, main 71ef7a745 | HEAD 7a945ac00 (gauntlet, seed 1, wheel controls, 32 px/m)

`node tools/ground/prop_take.mjs --rev=<rev> --arena=gauntlet --out=build/n32/g03/prop_{main,head}`, report by `tools/ground/prop_take_report.mjs`.
Both revs ran with the rev's own `tools/ground/props` audit for the drawn edges (header of each take). Rivet radius 0.6 m. stop_m = Rivet's ground point to the drawn art base edge along his heading. Bar: stop_m within 0.6 +- 0.15 m (gap <= 0.15 m).

| probe | main stop_m (gap) | HEAD stop_m (gap) | bar on HEAD |
|---|---|---|---|
| kiosk_plaza#2 from W | 1.475 (0.875) | 0.64 (0.04) | pass |
| kiosk_plaza#2 from E | 2.054 (1.454) | 0.64 (0.04) | pass |
| market_stalls#3 from W | 1.613 (1.013) | 0.64 (0.04) | pass |
| market_stalls#6 from E | 1.636 (1.036) | 0.64 (0.04) | pass |
| plain_block#3 cover_low from W (control, unchanged art) | 0.64 | 0.64 | pass |
| payphone / street_sign (behind the building wall, not counted) | 1.3 / 1.2 | 1.3 / 1.2 | n/a |

All four redrawn probes now sit at 0.64 m = radius + 0.04 m, the same as the untouched plain_block control. Collision is unchanged (the walked distance is 2.9 m in both takes).
(The n31 brief quoted the stall gap as 1.20 / 1.22 m; this take measures 1.61 / 1.64 m on stop_m from the stall art base, the same quantity at the box edge the report uses.)

Film: `build/n32/g03/prop_side.mp4` (main left, HEAD right), 22.6 s, 1920x1080 per take.

## What a player feels (read from the stills, `still_00` kiosk W and `still_02` stall W of both takes)
Rivet now stops against the kiosk and the stall instead of 0.9 to 1.5 m short of a drawing; but the HEAD art is plainer than main's: the kiosk is a flat grey shed (main's had a counter and stools) and the stall is a striped awning with no umbrella cart on top, so the contact is honest and the props are less readable at tilt 70.

## Play take (real mode)
Seed 10 puts kiosk_plaza (x 0-34), market_stalls (34-68) and a second kiosk on screen at once (found with a headless dump of the `gauntlet` rng stream: `build/n32/g03/seq.gd`). `play_take.mjs --seed=10 --ticks=1800` (pick-view, wheel, bot average, tilt 70, 32 px/m, 1920x1080) on main and HEAD: identical fight, Rivet runs past the stalls, stills at tick 900 confirm both props on screen. Film `build/n32/g03/play_side.mp4`, 30.0 s (main left, HEAD right); copied with the prop film and stills to `gtai-masters/n32/ground/item1/` with `frames.json`.
In play the redrawn stalls read as flat striped awnings and the kiosk as a plain grey shed: they fill their box, but main's umbrella carts and stooled kiosk were richer at this distance.
Not done: the 64 px/m stills (the lane lock was held by another builder for 15 min and the call ran out of time).

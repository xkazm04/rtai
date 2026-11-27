# n32-g08 yard prop take: main 71ef7a745 | HEAD (item 2 trims)

Rivet walks into each prop by the real move actions (`tools/ground/prop_take.mjs`, arched_line yard, 32 px/m, 1080p60). Probes added in 45eed30dd: forklift (`burnt_pickup`) from W, press (`press_carcass`) from E; the stop edge is read from the row's `solid` rects (the box on main).

| probe | main stop_m | HEAD stop_m | bar 0.6 +- 0.25 on HEAD | moved |
|---|---|---|---|---|
| conveyor_door from S | 0.6 | 0.6 | pass | 0 |
| conveyor_turn from W | 0.314 | 0.314 | FAIL (before too) | 0 |
| conveyor_return from E | 0.371 | 0.371 | pass | 0 |
| fuel_vessel from N | 0.611 | 0.611 | pass | 0 |
| burnt_pickup from W (new) | 0.6 (old box edge 41.05) | 0.6 (solid edge 41.15) | pass | Rivet 0.1 m nearer (40.45 -> 40.55) |
| press_carcass from E (new) | 0.6 (box edge 14.45) | 0.6 (solid edge 14.45) | pass | 0.0 m (same edge, the lower arm reaches the old box edge) |
| arch_feed / span_door_feed / drag_door | passed | passed | pass | 0 |
| belt_feed walk along | 0.52 blocked | 0.52 blocked | FAIL (before too) | 0 |

Controls did not move (0.00 m, limit 0.05). Bar met on both new probes (8/10 overall, same as main; the two FAILs are pre-existing and untouched).

Honest limit: the probe tool's placer (`prop_walk_place.gd`, project code, off-limits here) picks the lane through the first solid met, so a centre-line walk meets the fork tips and the press's east elbow, which already sat at the old box edge. The 1.22 m forklift cab-side and the press corner gains from g04 are real in the rects but this probe cannot reach them; a lane probe I tried was overridden by the placer and dropped.

Film: `build/n32/g08/yard_side.mp4`, 30.68 s, 1920x1080, main | HEAD, masters `item2/g08_yard_prop_walk_side.mp4`.
Stills (looked at all): `item2/g08_forklift_64_main_head.png` (Rivet stands at the fork tips on both, HEAD 0.1 m closer, shadow patch shrinks to the machine), `item2/g08_press_64_main_head.png` (Rivet against the arm elbow on both; HEAD loses the dark box-shaped patch around it), `item2/g08_forklift_32_main.png`, `item2/g08_forklift_32_head.png`.

What a player feels: Rivet stops against the forks and the press arm as before (within a tenth of a metre on the centre line); the change a player sees is the machine sitting in its own shadow instead of a square, and cover that no longer holds off a body length beside the cab.

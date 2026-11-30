# RTAI n35 claw

## K1. Shipped reach

Measured base `ddb2e38d5` after a Godot import. The 64 px/m, 70-degree blade-volume run used the bare hands weapon and all eight facings in one process. The target is 1.40 m swing reach plus 0.45 m body radius.

| Facing | 0 | 45 | 90 | 135 | 180 | 225 | 270 | 315 | Within 10% of 1.85 m |
|---|---|---|---|---|---|---|---|---|---|
| Before, m | 1.88 | 1.88 | 1.88 | 2.01 | 1.98 | 2.12 | 1.95 | 1.97 | 7/8 |

`tools/melee/layer_split.mjs` identified a cell-only maximum on wind-up tick 2 at 135 and 180 degrees and on strike tick 3 at 225 and 270 degrees. At 225 the wind-up also reaches 1.98 m. The swipe band reaches 1.87 to 1.88 m there.

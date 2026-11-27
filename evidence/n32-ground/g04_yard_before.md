# n32-g04 yard press and forklift: before (main 71ef7a745, arched_line, the default dressing)

The yard builds `prologue_stage.json` `yard.dressing` = `arched_line`; its `layout.cover` rows
`press_carcass` (toppled_arm.png, 2.5 x 3.7 m at 13.2, 7.8) and `burnt_pickup` (forklift.png with crop,
4.3 x 2.7 m at 43.2, 17.4) are the rows the game uses. `line_fire` and `raised_line` carry the same two rows
but are only reachable with the dev flag `--yard-dressing=`; they are not trimmed (test_prologue_yard_layout
pins line_fire's one-prop-per-wreck geometry).

The n31 audit (`tools/ground/props/audit.mjs`) measures the opaque bounding box, so both rows read "ok"
(mismatch 0 on every side) although the drawings fill only 54 % / 58 % of their box. Measured here with
`tools/ground/props/yard_solids.mjs` (n32-g04): walk in from each side of the solid until a line across it
is at least 40 % drawn (alpha >= 32); that depth is the empty floor the solid blocks on that side.

| row | solid (m, yard) | drawn share | W | E | N | S | verdict |
|---|---|---|---|---|---|---|---|
| burnt_pickup | 41.05,16.05 - 45.35,18.75 (one box) | 0.577 | 1.22 | 0.10 | 0.28 | 0.32 | invisible wall (W, N, S) |
| press_carcass | 11.95,5.95 - 14.45,9.65 (one box) | 0.543 | 0.28 | 0.38 | 0.08 | 0.02 | invisible wall (W, E) |

Per-side lines understate the press: it is a diagonal arm, so the box's east strip beside the upper arm and its
SW quarter beside the forearm and wrist are empty floor the line measure cannot see; the drawn share (0.543) is the honest number for it.

The yard prop take on main was not run (time; the lane Godot lock was kept for the commit gate).

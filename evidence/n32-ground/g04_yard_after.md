# n32-g04 yard press and forklift: after (arched_line rows trimmed with `solid` rects)

`press_carcass` and `burnt_pickup` in `arched_line.layout.cover` keep their art box (`at`/`size_m`, the
drawing does not move) and gain `solid`: [x, y, w, h] m from the box's NW corner. `PrologueYard._piece`
reads them into `Wreck.solids`; the arena props (Rivet, shots, police nav) and the contact bases
(`PrologueYardPaint.bases`) use the solids; a row without `solid` keeps one solid = its box (no other row moved).
Audit: `node tools/ground/props/audit.mjs --out=<dir>` (rows with `solid` go through
`tools/ground/props/yard_solids.mjs`, fill 0.4). Full rows: `g04_prop_audit_after.json`.

| solid | rect m (yard) | drawn share | W | E | N | S | verdict |
|---|---|---|---|---|---|---|---|
| burnt_pickup#0 forks | 41.15,17.55 - 42.2,18.4 | 0.606 | 0 | 0 | 0 | 0 | ok |
| burnt_pickup#1 body | 42.2,17.05 - 45.35,18.4 | 0.961 | 0 | 0 | 0 | 0 | ok |
| burnt_pickup#2 mast + cage | 42.8,16.15 - 44.9,17.05 | 0.835 | 0 | 0 | 0.08 | 0 | ok |
| press_carcass#0 gear + upper arm | 12.05,6.05 - 14.0,7.75 | 0.877 | 0 | 0 | 0 | 0 | ok |
| press_carcass#1 forearm | 13.35,7.75 - 14.45,8.85 | 0.756 | 0 | 0.08 | 0 | 0 | ok |
| press_carcass#2 wrist | 12.75,8.75 - 13.8,9.3 | 0.752 | 0 | 0.12 | 0 | 0 | ok |
| press_carcass#3 tool head | 12.2,9.3 - 13.25,9.65 | 0.657 | 0.16 | 0.04 | 0.08 | 0 | ok |

Before (one box each): forklift W 1.22 / E 0.10 / N 0.28 / S 0.32, drawn share 0.577; press W 0.28 / E 0.38 /
N 0.08 / S 0.02, drawn share 0.543. After: every side <= 0.16 m (table: second g04 commit) (bar 0.25). Whole audit: yard solid rows
over 0.25 m stay 0 under the bounding-box measure; the 3 remaining "invisible wall" rows are gauntlet rows
(crosswalk#2 0.253, loading_bay#5 0.406, market_stalls#2 0.268; not this item, unchanged).
The press still blocks along the whole drawn arm: the four rects touch or overlap (second commit closed
the 0.10 m wrist seam and aligned the fork solid's south edge with the body's, 18.35 -> 18.4). The forklift's mast/cage box blocks the drawn mast; the
forks block (Rivet does not stand on them); the NW and NE corners of the art box are open floor.

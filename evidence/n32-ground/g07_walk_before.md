# n32-g07 before: the shipped p70 patrol walk's S and N columns draw no forward step

Sheet: `project/features/characters/art/view/p70/cop_patrol_planted8_armed_walk.png` (SHA-256 `b9eef78baf8f88a7533165b42547b466a15ffc78b46f4f450253d7359f412116`, the one `StreetPatrolAnchors.WALK70` was measured from). Offline, PIL/numpy only, no Godot.
Tool: `C:\Users\kazda\kiro\gtai-art\ground-n32\walk\scripts\measure.py` (raw numbers `gtai-art/ground-n32/walk/out/before.json`).

## What a perfect plant needs (from the code)
- Cell 240 x 256, card pivot at half width and 7/8 height (foot line y = 224). Card scale: `StreetWalkerCards.place` s = HEIGHT_M 1.7 x PX_PER_M x FILL (1.12 x 256/192) / 256 per cell px, so 1 cell px = 0.009917 m = **0.3173 world px at 32 px/m**. The walker card is squashed with the ground (no `ground_k` undo on walker cards), so the same factor holds along screen y.
- `StreetCopWalk.STEP_M = StreetPatrolAnchors.WALK_M = 0.1765 m` per drawing, `half = 4` drawings per stance, stride `step x half` = 0.706 m = 22.6 px at 32 px/m. (The brief says "WALK_M per stance"; the code advances WALK_M per drawing, which is what the n31 22-33 px skate matches.)
- So in cell coordinates (cell origin rides the sim point) the support sole must move against the travel by **17.80 cell px per drawing, 71.2 cell px per stance**.
- Target sole y per row (cell px). S column (travel down, sole moves UP the cell), stance centre on the foot line 224: rows 1-4 (and 5-8 with the other boot) support **250.7, 232.9, 215.1, 197.3**, swing 179.5 (just lifted, behind), 206.2, 234.7 (passing ahead), 247.1 (reaching). N column (mirror, sole moves DOWN the cell), stance centre 210 so the trailing boot fits the 256 px cell: support **183.3, 201.1, 218.9, 236.7**, swing 254.5, 227.8, 199.3, 186.9. A constant centre offset only moves the registration (re-measured by `tools/art/cast_patrol_soles.py` when the sheet ships).

## Method
- Each boot = the lowest opaque (alpha > 128) pixel row on its side of the hip centre (the figure's mid-x at 62 % of its height, a 3 px gap either side for the pistol); x = centre of the opaque run within 2 px of that row.
- Support boot of a stance = the boot furthest along the travel in the stance's first drawing (it just landed). Side column: the support crosses the hip line inside a stance, so it uses the shipped sole windows (`tools/art/cast_patrol_soles.py` WINDOWS walk 70, column 2).
- Drawn travel per stance = (support sole at drawing 1 - at drawing 4 along the travel) x 4/3 (the 4th interval is the handover). **Slide per stance = |71.2 - drawn| cell px x 0.3173** = the skate under the glide (GLIDE_SHARE 1) or the hop at the stance change under the lock (0).
- Bar for a redraw: slide <= 4 px at 32 px/m, swing boot ahead of the support at mid-stance (positive in the last column at drawings 3-4).

## Result
| column | stance 1-4 slide | stance 5-8 slide |
|---|---|---|
| S (col 0) | 22.6 px | 19.6 px |
| side (col 2), control | 5.7 px | 0.5 px |
| N (col 4) | 22.2 px | 21.3 px |

S and N: the drawn support boot barely moves (S drawn 0.0 and 9.3 cell px per stance, N 1.3 and 4.0 against the 71.2 needed): **19.6-22.6 px** of skate per stance at 32 px/m, the n31 probe's 22-33 px. The side column, which already plants, measures **5.7 and 0.5 px**: the method reads a working plant as near 0.

## Per row

### S (col 0)

| row | left sole (x, y) | right sole (x, y) | hip x | head top |
|---|---|---|---|---|
| 0 | [103.0, 194.5] | [131.0, 225.5] | 118.5 | 55 |
| 1 | [114.5, 218.5] | [128.5, 225.5] | 118.5 | 55 |
| 2 | [109.0, 222.5] | [122.0, 218.5] | 118.5 | 56 |
| 3 | [99.5, 194.5] | [128.5, 225.5] | 117.0 | 55 |
| 4 | [107.0, 225.5] | [122.5, 199.5] | 118.5 | 55 |
| 5 | [103.0, 195.5] | [132.0, 225.5] | 118.5 | 55 |
| 6 | [107.0, 202.5] | [131.0, 214.5] | 121.0 | 60 |
| 7 | [116.5, 218.5] | [130.5, 225.5] | 119.5 | 55 |

| stance rows | support | drawn travel per drawing (cell px) | drawn per stance (x4/3) | need | slide cell px | slide px @32 px/m | swing - support along travel |
|---|---|---|---|---|---|---|---|
| 0-3 | right | [0.0, 7.0, -7.0] | 0.0 | 71.2 | 71.2 | **22.6** | [-31.0, -7.0, 4.0, -31.0] |
| 4-7 | left | [30.0, -7.0, -16.0] | 9.3 | 71.2 | 61.9 | **19.6** | [-26.0, 30.0, 12.0, 7.0] |

### side E (col 2, control)

| row | left sole (x, y) | right sole (x, y) | hip x | head top |
|---|---|---|---|---|
| 0 | [95.5, 208.5] | [136.0, 224.5] (window sole [136.0, 224.5]) | 109.5 | 57 |
| 1 | [105.5, 221.5] | [125.5, 223.5] (window sole [121.5, 223.5]) | 111.0 | 57 |
| 2 | [106.0, 221.5] | [126.0, 223.5] (window sole [121.0, 223.5]) | 113.0 | 57 |
| 3 | [96.0, 202.5] | [145.5, 223.5] (window sole [96.0, 202.5]) | 108.5 | 57 |
| 4 | [81.5, 202.5] | [145.0, 223.5] (window sole [145.0, 223.5]) | 111.0 | 57 |
| 5 | [108.5, 216.5] | [131.0, 224.5] (window sole [130.5, 224.5]) | 111.5 | 57 |
| 6 | [103.5, 220.5] | [119.5, 221.5] (window sole [113.5, 222.5]) | 112.5 | 57 |
| 7 | [90.5, 196.5] | [151.5, 223.5] (window sole [90.5, 196.5]) | 111.5 | 57 |

| stance rows | support | drawn travel per drawing (cell px) | drawn per stance (x4/3) | need | slide cell px | slide px @32 px/m | swing - support along travel |
|---|---|---|---|---|---|---|---|
| 0-3 | support_window | [14.5, 0.5, 25.0] | 53.3 | 71.2 | 17.9 | **5.7** | [-136.0, -121.5, -121.0, -96.0] |
| 4-7 | support_window | [14.5, 17.0, 23.0] | 72.7 | 71.2 | 1.5 | **0.5** | [-145.0, -130.5, -113.5, -90.5] |

### N (col 4)

| row | left sole (x, y) | right sole (x, y) | hip x | head top |
|---|---|---|---|---|
| 0 | [112.0, 225.5] | [124.0, 220.5] | 119.5 | 45 |
| 1 | [110.5, 214.5] | [129.5, 219.5] | 120.5 | 47 |
| 2 | [112.0, 217.5] | [132.0, 198.5] | 121.0 | 48 |
| 3 | [111.5, 225.5] | [124.0, 221.5] | 120.0 | 45 |
| 4 | [111.0, 225.5] | [123.5, 219.5] | 119.5 | 45 |
| 5 | [111.0, 214.5] | [129.5, 224.5] | 120.5 | 46 |
| 6 | [111.5, 224.5] | [124.0, 219.5] | 120.0 | 45 |
| 7 | [112.0, 225.5] | [124.0, 222.5] | 120.0 | 45 |

| stance rows | support | drawn travel per drawing (cell px) | drawn per stance (x4/3) | need | slide cell px | slide px @32 px/m | swing - support along travel |
|---|---|---|---|---|---|---|---|
| 0-3 | right | [-1.0, -21.0, 23.0] | 1.3 | 71.2 | 69.9 | **22.2** | [-5.0, 5.0, -19.0, -4.0] |
| 4-7 | right | [5.0, -5.0, 3.0] | 4.0 | 71.2 | 67.2 | **21.3** | [-6.0, 10.0, -5.0, -3.0] |

# n33 foes b33: patrol cop diagonal walk, lever 3 (one Codex edit per drawing, legs only): SE and NE pass the tracker and the look, MISS the measure.py bar by construction

Offline only (PIL/numpy), no Godot, nothing under `project/` written. Base = the shipped
`project/features/characters/art/view/p70/cop_patrol_planted8_armed_walk.png` (SHA-256
`c95fd0dac5ae093f68fd262b22121005e3377fc8d16dd0d3dff88fc55e0fa052`). Art folder (outside the repo, resumable):
`C:\Users\kazda\kiro\gtai-art\foes-n33\walk\lever3\` (`state.json` = per job name, file, drawing, verdict, images used;
`jobs.json`, `targets.json`, `targets_NE.json`, `scripts/`, `cells/`, `out/`, `refs/`). Images: **19 of the cap 20**.

**Candidate sheet** (columns 1 = SE and 3 = NE replaced, 0, 2, 4 byte-identical to shipped):
`C:\Users\kazda\kiro\gtai-art\foes-n33\walk\lever3\cand_b33_sheet.png`, SHA-256
`53d523e26964930bb6cca946c2c1f9f17a6929bd0984fab979761f9c2683331b`. Takes per drawing: SE `e1,e1,e1,e2,e1,e1,e1,e2`,
NE `e1,e1,e1,e1,e1,e1,e2,e1`. Not copied into `project/` (not owned in this call).

## Verdict
| column | tracker slide per stance (bar <= 4 px @32) | swing ahead of support at 4 / 8 | measure.py hip-split / blobs (bar <= 8 px) | look | verdict |
|---|---|---|---|---|---|
| SE (col 1) | **2.1, 2.5 px** | +62.6 / +60.1 | 24.5, 23.2 / 24.4, 22.9 px | same cop, clean, boots stay in the ring | **PASS on the tracker and the look; MISS on the measure.py bar** |
| NE (col 3) | **0.4, 1.8 px** | +56.9 / +56.6 | 24.2, 26.2 / 23.6, 25.7 px | same cop, clean, boots in or 2-3 px from the ring | **PASS on the tracker and the look; MISS on the measure.py bar** |

The measure.py bar cannot be met by a planted diagonal step, so it does not separate good gait from bad here. Both
finders split the boots by screen side at the hip centre x. In a planted SE/NE step the support sole moves 37.8 cell px
in x across a stance (17.8 a drawing along (1, +-1)/sqrt 2), so it crosses the hip line. Run through measure.py's own
`stances()` with screen-side assignment, the **target table itself** (a perfect plant) reads **25.1 px** (SE, both stances,
`lever3/scripts/synthetic.py`) and **26.3 px** (NE). The candidate reads 22.9-26.2, the same as a perfect plant. This
is b13's finding, now shown with numbers. The director decides whether the tracker bar replaces the measure.py bar
for diagonals. I did not tune the art to the finders.

Tracker caveat: the continuity tracker (`lever3/scripts/tracker.py`: boot blobs from `boots.py` minus the belt gear,
constant-velocity assignment, no screen side, no targets) can also make a fake plant out of a glide by switching
between two static boots. With it, the SHIPPED columns read 2.8 / 23.8 px (SE) and 1.9 / 0.0 px (NE). A guard
therefore reports max |step - 17.8| per stance: the shipped readings jump (SE 31.3 / 45.4, NE 11.4 / 16.1 cell px),
while the candidate's steps stay even (SE 7.3 / 5.2, NE 7.5 / 5.8, all <= 8). So the tracker number counts only
together with even steps and the world track read by eye. Both hold for the candidate.

## Look check (read by me: `evidence/n33/foes/item3/b33_contact.png` SE, `evidence/n33/foes/item3/b33_contact_ne.png` NE)
Each sheet shows shipped | candidate at 1x, at 32 px/m (x0.3173 nearest, 3x view + true size), and both world tracks
(drawing i shifted i x 17.8 px along the diagonal, ring = the tracker's first support sole of each stance).
- Same cop in all 16 drawings: navy cap, navy shirt, tan arms, black pistol, badge (SE), belt gear and holster (NE back).
  Navy was toned to the shipped cell with `tools/art/street_tone.py` (hue -2.7 to -11.2 deg, value x0.85-0.98). The
  upper body (rows 50-140) silhouette IoU against the shipped drawing is 0.984-0.991 (SE) and 0.976-0.987 (NE).
- No seams: the model's whole figure is kept, nothing is pasted under the shipped arms. No floating or doubled legs.
  Two legs in every drawing.
- SE world track: the planted boot stays in its ring through drawings 1-4 and 5-8. In drawing 6 it sits about 5 px left
  of the ring at 1x (across travel, not along it). The swing boot visibly passes in 3 and 7 and leads in 4 and 8.
- NE world track: stance 1-4 stays in the ring. In stance 5-8, drawings 7-8 sit 5-8 px above the ring at 1x (about
  2-2.5 px at 32 px/m).
- Weak spots: SE drawings 3 and 7 draw short, stocky legs with the boots stacked (the passing pose at this 70 deg
  camera). NE drawings 1 and 5 show a large grey sole on the trailing boot. The contact drawings stride wider than
  shipped (SE d1's figure is registered 5 px left on its upper body). A check in motion is still owed: a static sheet
  cannot show whole-figure redraw jitter from frame to frame.

## Method
1. Targets on numbers first (`lever3/scripts/plan.py`): cells 240x256, 17.80 cell px a drawing along (1, 1)/sqrt 2
   (SE) or (1, -1)/sqrt 2 (NE). The support is planted at along +26.7, +8.9, -8.9, -26.7 over a stance (it moves -17.8
   a drawing in the cell and stays put in the world). The swing goes -36, -12, +14, +34 (lifted 2, 6, 6, 2 px). The
   half gauge is 7 px across travel. Ground point under the hip: SE (128, 201), NE (102, 203), chosen so the forward
   sole lands near the shipped foot line. Stance A (1-4) = the screen-right boot supports, stance B (5-8) = the
   screen-left boot.
2. One edit job per drawing (`lever3/scripts/jobs.py`, `jobs_ne.py`). Ref 1 = the shipped cell, nearest x4, on chroma
   green 1536x1024. Ref 2 = the same with a yellow ring (screen-right leg) and a magenta ring (screen-left leg) at the
   target soles, and cyan X on the shipped soles. The prompt says to redraw only the legs and boots so the soles sit on
   the rings and to keep everything else exactly. The passing drawings (2, 3, 6, 7) went first, the contact drawings
   after. I looked at each result (`out/view_*.png`, shipped | candidate with the rings) before more jobs went out.
   Jobs went out in pairs or fours: a job took about 60 s, and strictly one at a time would not fit the window. Lesson
   from SE e1: the model draws the trailing planted boot about 10 cell px too far back at drawings 4 and 8 (b4's
   long-stride habit), so the SE retries and the NE d4/d8 jobs carry a "short step, on the ring" sentence. NE d7
   needed one retry for the same reason.
3. Assemble (`lever3/scripts/cut3.py`, `asm3.py`): key the green, keep the largest figure. Scale = the shipped
   upper-body width (cap + shoulders band, no pistol or legs; 0.250-0.254). Cap top and band centre x go on the shipped
   cell, alpha is hard-thresholded, navy is toned.
4. Measure: `walk/scripts/measure.py` (both finders, unchanged) plus `lever3/scripts/tracker.py`. Tables:
   `lever3/scripts/md_tables.py`.

## Registration (bar: head-to-sole and hip x within 1 % of shipped)
- Cap top: identical to shipped in every drawing.
- Head-to-sole, mean over 8: SE 167.5 vs 167.0 (+0.3 %), inside 1 %. NE 164.6 vs 167.25 (-1.6 %), **outside 1 %**.
  Per drawing it varies by design (SE 150-179, NE 150-175): in a planted diagonal step the lowest sole is the forward
  or the trailing boot, and that changes every drawing.
- Hip x (measure.py's 62 % row), mean: SE 125.3 vs 125.6 (-0.2 %), NE 104.0 vs 104.25 (-0.2 %), inside 1 %. Per
  drawing: SE 120.5-133.5 (d4 +6 %), NE 101.5-109.0. That row falls on the moving legs (as b13 noted), so the upper
  body was registered instead.

## Images (19 of 20)
| # | job | drawing | verdict |
|---|---|---|---|
| 1 | `cop_SE_d7_e1` | 7 | accept: both boots side by side under the hips on the two rings (passing), clean legs, same cop |
| 2 | `cop_SE_d3_e1` | 3 | accept: support boot up-left on the yellow ring, swing boot just past it down-right on the magenta ring, clean |
| 3 | `cop_SE_d2_e1` | 2 | accept: support boot slightly ahead down-right on yellow, swing boot just behind up-left on magenta, clean |
| 4 | `cop_SE_d6_e1` | 6 | accept: support boot down-right of the hip, swing boot lifted behind it beside the holster; lower sole lands ~15 px left / 13 px low of its ring (along-travel error about -1.4) |
| 5 | `cop_SE_d4_e1` | 4 | rejected (replaced by e2): swing boot reaches far forward onto the magenta ring; the planted boot trails up-left beside the holster, about 10 cell px further behind than its ring (along 196 vs 206) |
| 6 | `cop_SE_d1_e1` | 1 | accept: long stride, planted boot just landed far forward on the yellow ring, trailing boot up-left by the holster; figure 5 px left of the shipped cell (registered on the upper body) |
| 7 | `cop_SE_d5_e1` | 5 | accept: planted boot just landed far forward on the magenta ring, trailing boot up-left by the holster |
| 8 | `cop_SE_d8_e1` | 8 | rejected (replaced by e2): swing boot far forward on the yellow ring; the planted boot trails beside the holster about 10 cell px further behind than its ring (along 197 vs 206) |
| 9 | `cop_SE_d4_e2` | 4 | accept (retry): trailing planted boot a short step behind under the belt on the yellow ring (along 203.7 vs 205.9), swing boot far forward on magenta |
| 10 | `cop_SE_d8_e2` | 8 | accept (retry): trailing planted boot a short step behind on the magenta ring (along 204.7 vs 205.9), swing boot far forward on yellow |
| 11 | `cop_NE_d2_e1` | 2 | accept: boots side by side under the hips on the two rings, swing boot slightly lifted |
| 12 | `cop_NE_d3_e1` | 3 | accept: planted boot down-left on the yellow ring, swing boot lifted up-right on magenta |
| 13 | `cop_NE_d6_e1` | 6 | accept: planted boot on its magenta ring by the tracker (along -61.9 vs -62.5; my first read of the zoom was wrong), swing boot behind on yellow |
| 14 | `cop_NE_d7_e1` | 7 | rejected: planted boot 14.5 cell px too far behind (along -94.8 vs -80.3), replaced by e2 |
| 15 | `cop_NE_d1_e1` | 1 | accept: planted boot just landed up-right on the yellow ring, trailing boot down-left showing its sole on magenta |
| 16 | `cop_NE_d4_e1` | 4 | accept: planted boot behind on the yellow ring, swing boot forward up-right (about 12 px right of its magenta ring, swing only) |
| 17 | `cop_NE_d5_e1` | 5 | accept: planted boot just landed up-right near the magenta ring, trailing boot down-left showing its sole |
| 18 | `cop_NE_d8_e1` | 8 | accept: planted boot behind on the magenta ring, swing boot forward up-right on yellow |
| 19 | `cop_NE_d7_e2` | 7 | accept (retry): planted boot a short step behind exactly on the magenta ring, swing boot lifted just ahead on yellow |

## Targets and measures (cell px; along = coordinate along the travel; slide = abs(71.2 - drawn) x 0.3173)
| SE drawing | support (screen side at stance start) | screen-left boot target (x, y) | screen-right boot target (x, y) | support along | swing along (lift) |
|---|---|---|---|---|---|
| 1 | right | [97.6, 178.5] | [151.8, 214.9] | +26.7 | -36.0 (2) |
| 2 | right | [114.6, 191.5] | [139.2, 202.3] | +8.9 | -12.0 (6) |
| 3 | right | [132.9, 209.8] | [126.7, 189.8] | -8.9 | +14.0 (6) |
| 4 | right | [147.1, 228.0] | [114.1, 177.2] | -26.7 | +34.0 (2) |
| 5 | left | [141.9, 224.8] | [107.5, 168.6] | +26.7 | -36.0 (2) |
| 6 | left | [129.3, 212.2] | [124.5, 181.6] | +8.9 | -12.0 (6) |
| 7 | left | [116.8, 199.7] | [142.8, 199.9] | -8.9 | +14.0 (6) |
| 8 | left | [104.2, 187.1] | [157.0, 218.1] | -26.7 | +34.0 (2) |

| finder | drawings | steps per drawing (need 17.8) | drawn per stance (need 71.2) | slide px @32 px/m | max abs(step - 17.8) | swing - support along |
|---|---|---|---|---|---|---|
| continuity tracker | 1-4 | [20.2, 13.1, 25.1] | 77.8 | 2.1 | 7.3 | [-69.3, -25.8, 13.8, 62.6] |
| continuity tracker | 5-8 | [23.0, 19.1, 17.3] | 79.2 | 2.5 | 5.2 | [-68.6, -22.3, 22.3, 60.1] |
| measure.py hip-split | 1-4 | [19.4, -1.8, -22.3] | -6.1 | 24.5 | 40.1 JUMP | [-60.8, -23.7, -8.8, -18.7] |
| measure.py hip-split | 5-8 | [9.2, 11.3, -21.9] | -1.9 | 23.2 | 39.7 JUMP | [-30.8, -14.1, -22.3, -53.0] |
| measure.py blobs | 1-4 | [20.2, -0.7, -23.7] | -5.7 | 24.4 | 41.5 JUMP | [-69.3, -25.8, -59.8, -62.6] |
| measure.py blobs | 5-8 | [11.0, 8.8, -20.5] | -0.9 | 22.9 | 38.3 JUMP | [-68.6, -12.0, -22.3, -60.1] |

| NE drawing | support (screen side at stance start) | screen-left boot target (x, y) | screen-right boot target (x, y) | support along | swing along (lift) |
|---|---|---|---|---|---|
| 1 | right | [71.6, 221.5] | [125.8, 189.1] | +26.7 | -36.0 (2) |
| 2 | right | [88.6, 200.5] | [113.2, 201.7] | +8.9 | -12.0 (6) |
| 3 | right | [106.9, 182.2] | [100.7, 214.2] | -8.9 | +14.0 (6) |
| 4 | right | [121.1, 172.0] | [88.1, 226.8] | -26.7 | +34.0 (2) |
| 5 | left | [115.9, 179.2] | [81.5, 231.4] | +26.7 | -36.0 (2) |
| 6 | left | [103.3, 191.8] | [98.5, 210.4] | +8.9 | -12.0 (6) |
| 7 | left | [90.8, 204.3] | [116.8, 192.1] | -8.9 | +14.0 (6) |
| 8 | left | [78.2, 216.9] | [131.0, 181.9] | -26.7 | +34.0 (2) |

| finder | drawings | steps per drawing (need 17.8) | drawn per stance (need 71.2) | slide px @32 px/m | max abs(step - 17.8) | swing - support along |
|---|---|---|---|---|---|---|
| continuity tracker | 1-4 | [23.7, 20.5, 10.3] | 72.6 | 0.4 | 7.5 | [-63.3, -4.9, 31.8, 56.9] |
| continuity tracker | 5-8 | [16.6, 20.5, 12.0] | 65.5 | 1.8 | 5.8 | [-67.5, -23.0, 23.7, 56.6] |
| measure.py hip-split | 1-4 | [20.9, -12.4, -12.4] | -5.2 | 24.2 | 30.2 JUMP | [-59.4, -13.1, -34.6, -55.2] |
| measure.py hip-split | 5-8 | [14.8, -4.9, -18.4] | -11.3 | 26.2 | 36.2 JUMP | [-63.3, -27.6, -23.3, -58.3] |
| measure.py blobs | 1-4 | [23.7, -29.7, 3.5] | -3.3 | 23.6 | 47.5 JUMP | [-63.3, -4.9, -50.2, -56.9] |
| measure.py blobs | 5-8 | [16.6, -3.2, -20.9] | -9.9 | 25.7 | 38.7 JUMP | [-67.5, -23.0, -23.7, -56.6] |

## Not done / owed
- Nothing went into `project/`. Adopting the columns is a separate, owned step. It should be followed by a Godot look
  in motion at 32 px/m, because whole-figure redraws may jitter from frame to frame and a sheet cannot show that.
- Replacing measure.py's diagonal bar (with the tracker + even-step guard + world track) is the director's call.

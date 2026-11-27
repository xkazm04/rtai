# n33 foes b4: patrol cop diagonal walk columns (SE col 1, NE col 3), planted step: MISS, both stay shipped

Offline only (PIL/numpy), no Godot, nothing under `project/` written. Base = the shipped
`project/features/characters/art/view/p70/cop_patrol_planted8_armed_walk.png` (SHA-256
`c95fd0dac5ae093f68fd262b22121005e3377fc8d16dd0d3dff88fc55e0fa052`): it is n32's candidate, identical on all
five columns (so columns 0 and 4 agree). Art folder (outside the repo): `C:\Users\kazda\kiro\gtai-art\foes-n33\walk\`
(`state.json`, `jobs.json`, `scripts/`, `out/`, `cut/`). Method, targets (17.80 cell px a drawing, 71.2 a stance,
0.3173 px per cell px at 32 px/m) and both boot finders as in `evidence/n32-ground/g07_walk_after.md`; travel axis
(1, 1)/sqrt 2 for SE, (1, -1)/sqrt 2 for NE in cell px (as `measure.py`).

## Result
| column | shipped slide per stance (hip-split / blobs) | best take slide (hip-split / blobs) | swing ahead at drawings 3, 4 | verdict |
|---|---|---|---|---|
| SE (col 1) | 23.5, 24.1 / 24.5, 23.8 px | 20.9, 19.2 / 21.5, 18.9 px (`alt_e2`) | never (all negative) | **miss, stays shipped** |
| NE (col 3) | 24.2, 24.1 / 24.8, 24.4 px | 25.4, 21.5 / 18.1, 26.6 px (`alt_e2`) | never (all negative) | **miss, stays shipped** |

No candidate sheet: no column passed, so none was assembled. The "candidate" rows below are the best REJECTED
take (`cut/rejected_e2_sheet.png`, SHA-256 `5969e85bacc5c1986c658becb27921694e42158e395d702cddffafff8f5a76e0`,
columns 1 and 3 replaced, 0, 2, 4 shipped), measured only to show the miss. Contact sheet of that take
(`evidence/n33/foes/item3/b4_contact.png`): shipped | rejected take at 1x and 32 px/m plus the world track
(drawing i shifted i x 17.8 px along the diagonal, ring = the stance's first support sole): the boots leave the
ring in every stance, by eye as by number.

Registration of the rejected take is within the bars by construction (scale = shipped cap-to-lowest-sole,
hip centre x and cap top on the shipped means): head-to-sole SE 167.0 vs 167.0 (+0.0 %), NE 167.2 vs 167.2
(+0.0 %); hip x SE 125.5-126.0 vs 125.62, NE 104.0-104.5 vs 104.25. Navy toned with `tools/art/street_tone.py`.
The look is the same cop; the fault is only the gait.

## Why it failed (all five levers per column hit the same wall)
In every take, the image model keeps ONE boot forward in all drawings: the screen-right boot for SE, the
screen-right (leading, up-right) boot for NE. The other boot never passes ahead, so no 4-drawing subset can have
the swing boot ahead at mid-stance, and the forward boot travels at most about 29 cell px a stance (need 53 over
three steps). Asking for the other leg changes nothing: stance A and stance B images came out alike.
Picker (`scripts/pick.py`, every ordered 4-of-8 subset scored under both finders) found no valid stance in any take.

## Images (10 of the cap 14; 5 a column, stopped 1 short of the 6 limit: no untried lever left in the window)
| # | job | lever | verdict |
|---|---|---|---|
| 1 | `cop_walk_SE_strip16_t1` | 1: 16-pose study, pick 8 | miss: both rows one stance, far boot never forward; no valid subset |
| 2 | `cop_walk_NE_strip16_t1` | 1: 16-pose study, pick 8 | miss: same; no valid subset |
| 3 | `cop_walk_SE_stanceA_t1` | 1: one stance in 8 drawings (near boot planted) | miss: forward boot travel too short |
| 4 | `cop_walk_SE_stanceB_t1` | 1: one stance in 8 drawings (far boot planted) | miss: drew the near boot forward again (same as A) |
| 5 | `cop_walk_NE_stanceA_t1` | 1 | miss: as SE |
| 6 | `cop_walk_NE_stanceB_t1` | 1 | miss: same as A |
| 7 | `cop_walk_SE_guide_e1` | 2: guide ovals over the shipped column, edit on the shipped strip | miss: near-copy of the shipped glide |
| 8 | `cop_walk_NE_guide_e1` | 2 | miss: near-copy of the shipped glide |
| 9 | `cop_walk_SE_alt_e2` | 2b: edit on the shipped strip with screen rules (which boot is lower, per drawing) | miss: slide 20.9 / 19.2 px (hip), 21.5 / 18.9 (blobs) |
| 10 | `cop_walk_NE_alt_e2` | 2b (which boot is higher, per drawing) | miss: slide 25.4 / 21.5 px (hip), 18.1 / 26.6 (blobs) |

Next lever (not tried here): build the diagonal legs offline instead of asking for them, e.g. paste the far leg
from a take where it is forward (n32 S/N candidates alternate) or redraw only one drawing at a time with lever 3
starting from a drawing where the far boot is already level (SE e1 drawing 7, NE shipped drawing 2).

## Per stance (before = shipped, both finders)
| column | drawings | support | drawn travel per drawing (need 17.8) | drawn per stance (need 71.2) | slide px @32 px/m | swing - support along travel |
|---|---|---|---|---|---|---|
| SE shipped (hip-split) | 1-4 | right | [0.4, 22.6, -25.1] | -2.8 | 23.5 | [-11.3, -9.9, 7.8, -13.1] |
| SE shipped (hip-split) | 5-8 | right | [-3.9, 27.2, -26.9] | -4.7 | 24.1 | [-17.7, -12.4, -0.7, -12.7] |
| **SE candidate (hip-split)** | 1-4 | right | [7.8, -10.6, 6.7] | 5.2 | 20.9 | [-37.1, -30.8, -37.5, -11.0] |
| **SE candidate (hip-split)** | 5-8 | right | [-1.8, 22.6, -12.7] | 10.8 | 19.2 | [-48.4, -57.6, -12.4, -37.5] |
| SE shipped (blobs) | 1-4 | right | [1.1, 21.9, -27.6] | -6.1 | 24.5 | [-78.1, -52.7, 12.0, -64.7] |
| SE shipped (blobs) | 5-8 | right | [-4.2, 29.0, -27.6] | -3.8 | 23.8 | [-77.4, -51.3, 3.2, -48.8] |
| **SE candidate (blobs)** | 1-4 | right | [7.8, -15.2, 9.9] | 3.3 | 21.5 | [-32.9, -52.3, -37.8, -8.1] |
| **SE candidate (blobs)** | 5-8 | right | [-0.7, 28.6, -19.1] | 11.8 | 18.9 | [-49.1, -57.3, -68.9, -68.6] |
| NE shipped (hip-split) | 1-4 | right | [28.6, -5.7, -26.9] | -5.2 | 24.2 | [-56.2, -8.8, -18.7, -53.0] |
| NE shipped (hip-split) | 5-8 | right | [34.3, -15.6, -22.3] | -4.7 | 24.1 | [-50.6, -9.2, -24.4, -57.6] |
| **NE candidate (hip-split)** | 1-4 | right | [25.8, -28.6, -3.9] | -9.0 | 25.4 | [-60.5, -12.4, -54.4, -61.2] |
| **NE candidate (hip-split)** | 5-8 | right | [32.9, -15.6, -14.8] | 3.3 | 21.5 | [-56.6, -12.0, -33.9, -60.1] |
| NE shipped (blobs) | 1-4 | right | [30.8, -32.5, -3.5] | -7.1 | 24.8 | [-58.3, 14.8, -44.2, -54.1] |
| NE shipped (blobs) | 5-8 | right | [33.9, -37.8, -0.4] | -5.7 | 24.4 | [-52.3, 14.1, -46.3, -57.6] |
| **NE candidate (blobs)** | 1-4 | right | [51.3, -36.1, -4.6] | 14.1 | 18.1 | [-80.6, -6.4, -58.0, -64.0] |
| **NE candidate (blobs)** | 5-8 | right | [-1.4, -0.7, -7.4] | -12.7 | 26.6 | [-59.8, -41.4, -54.1, -74.6] |

| column | drawing | finder | candidate left sole (x, y) | candidate right sole (x, y) | hip x | cap top | bottom |
|---|---|---|---|---|---|---|---|
| SE | 1 | hip | [121.5, 191.5] | [142.0, 223.5] | 125.5 | 56 | 224 |
| SE | 2 | hip | [121.5, 189.5] | [139.0, 215.5] | 125.5 | 56 | 216 |
| SE | 3 | hip | [122.0, 194.5] | [143.0, 226.5] | 126.0 | 56 | 227 |
| SE | 4 | hip | [121.0, 223.5] | [133.5, 226.5] | 126.0 | 56 | 227 |
| SE | 5 | hip | [122.5, 185.5] | [151.0, 225.5] | 125.5 | 56 | 226 |
| SE | 6 | hip | [122.0, 175.5] | [152.5, 226.5] | 125.5 | 56 | 227 |
| SE | 7 | hip | [122.0, 207.5] | [134.5, 212.5] | 126.0 | 56 | 213 |
| SE | 8 | hip | [121.5, 190.5] | [141.5, 223.5] | 126.0 | 56 | 224 |
| SE | 1 | blobs | [121.5, 191.5] | [142.0, 217.5] | 125.5 | 56 | 224 |
| SE | 2 | blobs | [99.0, 175.5] | [138.0, 210.5] | 125.5 | 56 | 216 |
| SE | 3 | blobs | [122.0, 194.5] | [145.5, 224.5] | 126.0 | 56 | 227 |
| SE | 4 | blobs | [121.0, 223.5] | [132.5, 223.5] | 126.0 | 56 | 227 |
| SE | 5 | blobs | [122.5, 185.5] | [154.0, 223.5] | 125.5 | 56 | 226 |
| SE | 6 | blobs | [122.0, 175.5] | [153.0, 225.5] | 125.5 | 56 | 227 |
| SE | 7 | blobs | [87.0, 153.5] | [130.5, 207.5] | 126.0 | 56 | 213 |
| SE | 8 | blobs | [95.5, 172.5] | [142.5, 222.5] | 126.0 | 56 | 224 |
| NE | 1 | hip | [69.0, 225.5] | [114.5, 185.5] | 104.5 | 57 | 226 |
| NE | 2 | hip | [97.5, 222.5] | [112.0, 219.5] | 104.0 | 57 | 223 |
| NE | 3 | hip | [76.5, 220.5] | [116.5, 183.5] | 104.0 | 57 | 221 |
| NE | 4 | hip | [77.5, 225.5] | [126.0, 187.5] | 104.0 | 57 | 226 |
| NE | 5 | hip | [76.0, 219.5] | [126.0, 189.5] | 104.0 | 57 | 220 |
| NE | 6 | hip | [97.5, 224.5] | [111.5, 221.5] | 104.5 | 57 | 225 |
| NE | 7 | hip | [90.5, 226.5] | [108.5, 196.5] | 104.0 | 57 | 227 |
| NE | 8 | hip | [73.5, 225.5] | [117.5, 184.5] | 104.0 | 57 | 226 |
| NE | 1 | blobs | [69.0, 224.5] | [127.0, 168.5] | 104.5 | 57 | 226 |
| NE | 2 | blobs | [87.5, 210.5] | [104.5, 218.5] | 104.0 | 57 | 223 |
| NE | 3 | blobs | [72.5, 217.5] | [116.5, 179.5] | 104.0 | 57 | 221 |
| NE | 4 | blobs | [74.5, 221.5] | [126.0, 182.5] | 104.0 | 57 | 226 |
| NE | 5 | blobs | [72.5, 218.5] | [126.0, 187.5] | 104.0 | 57 | 220 |
| NE | 6 | blobs | [102.5, 220.5] | [114.0, 173.5] | 104.5 | 57 | 225 |
| NE | 7 | blobs | [90.5, 225.5] | [113.0, 171.5] | 104.0 | 57 | 227 |
| NE | 8 | blobs | [71.0, 224.5] | [126.5, 174.5] | 104.0 | 57 | 226 |

| column | shipped cap-to-lowest-sole (mean) | candidate | change | shipped hip x (mean) | candidate hip x range |
|---|---|---|---|---|---|
| SE | 167.0 | 167.0 | +0.0 % | 125.62 | 125.5-126.0 |
| NE | 167.2 | 167.2 | +0.0 % | 104.25 | 104.0-104.5 |

# n32-g07 after: S and N walk columns redrawn with a planted forward step (STAGED, not shipped)

Offline only (PIL/numpy), no Godot. The shipped sheet in `project/` is unchanged. Candidate:
`C:\Users\kazda\kiro\gtai-art\ground-n32\walk\cop_patrol_planted8_armed_walk_p70_candidate.png`
(SHA-256 `c95fd0dac5ae093f68fd262b22121005e3377fc8d16dd0d3dff88fc55e0fa052`; 1200 x 2048, columns 0 (S) and 4 (N) redrawn, columns 1, 2, 3 = shipped).
Contact sheet (shipped vs candidate at 1x and at 32 px/m, plus a world track where drawing i is shifted i x 17.8 px along the travel, so a planted boot stays on the line): `gtai-art/ground-n32/walk/contact_shipped_vs_candidate.png` (copy in `build/n32/g07/`).
State, jobs, per-take measurements: `gtai-art/ground-n32/walk/state.json`, `jobs.json`, `cut/*.json`. Scripts: `gtai-art/ground-n32/walk/scripts/` (`measure.py`, `boots.py`, `cut.py`, `assemble.py`, `contact.py`, `refs.py`).
Method and the 17.80 cell px per drawing / 71.2 per stance target: `evidence/n32-ground/g07_walk_before.md`.

## Result (bar: slide <= 4 px at 32 px/m per stance, swing boot ahead at mid-stance)
| column | shipped slide per stance | candidate slide per stance | swing ahead of support (drawings 3, 4 of each stance) | verdict |
|---|---|---|---|---|
| S (col 0) | 22.6 / 19.6 px | **0.2 / 0.2 px** (hip-split), 2.4 / 1.0 px (blobs) | +16 / +46, +21 / +53 cell px | pass |
| N (col 4) | 22.6 / 23.4 px | **2.3 / 1.5 px** (blobs) | +25 / +51, +29 / +54 cell px | pass |
| side (col 2), control, unchanged | 5.7 / 0.5 px | same | - | the method reads a working plant as near 0 |

- Two boot finders, both reported: hip-split (lowest opaque pixel each side of the hip centre; the before file's method) and blobs (dark low-saturation boot blobs, split by the hip centre x). The N candidate's trailing boot crosses the 3 px gap around the hip centre in drawings 1 and 5, so hip-split misreads it (15.8 / 5.2 px, a boot swap, not a slide); the blob finder tracks the right boot there (checked by eye on the cells). S passes under both.
- Per-drawing evenness: S support travel 23, 20, 10 / 26, 18, 9 cell px per drawing (the last interval slows, 7.8 cell px = 2.5 px short of 17.8); N 8, 25, 15 / 17, 19, 21. Under the foot lock the per-stance sum is what hops; under the glide every interval is a skate of |17.8 - step| x 0.317 px (worst S 2.5 px, N 3.1 px at N drawing 1 -> 2).
- Registration (bar: head-to-sole within 3 %, hip centre x as shipped). Head-to-sole = cap top to the support sole, mean over the 8 drawings, against the shipped column's cap-to-lowest-sole: S 171.3 vs 168.5 (**+1.6 %**), N 175.9 vs 178.3 (**-1.3 %**). Hip centre x (figure mid at 62 % height): S 118.5-119.0 vs 118.75, N 120.0-120.5 vs 120.1. Scale set on the shoulder width (row at 30 % height) then trimmed to the height bar: S x0.975 (shoulders -2.5 %), N x1.045 (shoulders +4.5 %: the generated back view has slightly shorter legs than the shipped back view).
- Stance centres: S support soles centred on the foot line (mean 225, drawn 254.5 -> 201.5 each stance; the contact boot reaches y 255 of the 256 px cell). N centred at 210 so the trailing toe-off boot fits (soles 177 -> 232, cap top 25). This shifts the column's registration, which `tools/art/cast_patrol_soles.py` re-measures when the sheet ships.
- Look (contact sheet, by eye): same cop (cap, navy, tan arms, pistol low in both hands for S; back, belt pouches, holster for N), same size within the bars, both boots on the floor line in the world track; S's trailing boot is hidden under the hands in the contact drawings (as the shipped S hides it). N's shoulders read a touch broader than the shipped back view. Blue toned to the shipped column's own navy with `tools/art/street_tone.py` (S hue -5.7 deg, N -4.9 deg); no new colours.

## Images
7 of 10 this call (lane 9 of 60 with the 2 used before):
1. `cop_walk_S_70` (take 1): good legs and stride, but legs 24 % too long for the shipped body and the planted boot jumped (drawings 4 = 5 = landings). Miss.
2. `cop_walk_S_70_e1` (edit on take 1, faults named: leg length, uneven plant; guide ovals drawn over take 1): **accepted** (S).
3. `cop_walk_N_70` (take 1): drawings 4 = 5 and 1 = 8 the same pose, plant barely moving. Miss.
4. `cop_walk_N_70_e1` (edit, faults named, guide over take 1): stance 1 planted; drawing 7 swapped which boot was planted (support moved back up 7 cell px).
5. `cop_walk_N_70_e2` (edit on e1, drawing 7 only, the other drawings' soles unchanged within 1 px): **accepted** (N).
6. `cop_walk_SE_70` (diagonal, tried because S and N passed at 02:00): drawings 1, 4, 5, 8 the same landing pose; slide 17.2 / 16.3 px (shipped SE 24.5 / 23.8 px, blobs). Miss.
7. `cop_walk_SE_70_e1` (edit, faults named, guide over take 1): drawings 4 and 8 still land early; slide 16.3 / 15.9 px. Miss: **SE stays shipped** in the candidate. NE (col 3) not tried (time for the commit hook).

## Not done / caveats
- Diagonals: SE missed twice (both takes draw the next landing at the 4th drawing of the stance); NE not attempted. They keep the glide.
- The p55 sheet is untouched (follow-up).
- The candidate's anchors are not regenerated: `StreetPatrolAnchors.WALK70` (`tools/art/cast_patrol_soles.py`, which also needs the S/N `WINDOWS` re-checked) must be re-run when the sheet is dropped in, and its `WALK_M` is fitted on the side column only, so it does not move.

## Per stance and per drawing
| column | drawings | support | drawn travel per drawing (need 17.8) | drawn per stance (need 71.2) | slide px @32 px/m | swing - support along travel |
|---|---|---|---|---|---|---|
| S shipped (hip-split) | 1-4 | right | [0.0, 7.0, -7.0] | 0.0 | 22.6 | [-31.0, -7.0, 4.0, -31.0] |
| S shipped (hip-split) | 5-8 | left | [30.0, -7.0, -16.0] | 9.3 | 19.6 | [-26.0, 30.0, 12.0, 7.0] |
| **S candidate (hip-split)** | 1-4 | right | [23.0, 20.0, 10.0] | 70.7 | 0.2 | [-53.0, -21.0, 16.0, 46.0] |
| **S candidate (hip-split)** | 5-8 | left | [26.0, 18.0, 9.0] | 70.7 | 0.2 | [-53.0, -17.0, 21.0, 53.0] |
| S shipped (blobs) | 1-4 | right | [1.0, 27.0, -27.0] | 1.3 | 22.2 | [-31.0, -35.0, 24.0, -31.0] |
| S shipped (blobs) | 5-8 | left | [30.0, -7.0, 7.0] | 40.0 | 9.9 | [-26.0, 31.0, 12.0, 31.0] |
| **S candidate (blobs)** | 1-4 | right | [21.0, 22.0, 16.0] | 78.7 | 2.4 | [-51.0, -27.0, 17.0, 54.0] |
| **S candidate (blobs)** | 5-8 | left | [26.0, 22.0, 3.0] | 68.0 | 1.0 | [-56.0, -21.0, 20.0, 51.0] |
| N shipped (blobs) | 1-4 | right | [22.0, -20.0, -2.0] | 0.0 | 22.6 | [-30.0, 1.0, -21.0, -31.0] |
| N shipped (blobs) | 5-8 | right | [27.0, -27.0, -2.0] | -2.7 | 23.4 | [-31.0, 9.0, -30.0, -32.0] |
| **N candidate (blobs)** | 1-4 | left | [8.0, 25.0, 15.0] | 64.0 | 2.3 | [-67.0, -38.0, 25.0, 51.0] |
| **N candidate (blobs)** | 5-8 | right | [17.0, 19.0, 21.0] | 76.0 | 1.5 | [-70.0, -27.0, 29.0, 54.0] |
| side col 2, unchanged (control) | 1-4 | support_window | [14.5, 0.5, 25.0] | 53.3 | 5.7 | [-136.0, -121.5, -121.0, -96.0] |
| side col 2, unchanged (control) | 5-8 | support_window | [14.5, 17.0, 23.0] | 72.7 | 0.5 | [-145.0, -130.5, -113.5, -90.5] |

| column | drawing | candidate left sole (x, y) | candidate right sole (x, y) | hip x | cap top |
|---|---|---|---|---|---|
| S | 1 | [102.5, 201.5] | [135.5, 254.5] | 119.0 | 53 |
| S | 2 | [102.0, 210.5] | [139.0, 231.5] | 119.0 | 53 |
| S | 3 | [102.0, 227.5] | [138.0, 211.5] | 119.0 | 53 |
| S | 4 | [105.0, 247.5] | [133.0, 201.5] | 119.0 | 53 |
| S | 5 | [106.5, 254.5] | [137.0, 201.5] | 119.0 | 53 |
| S | 6 | [103.0, 228.5] | [138.5, 211.5] | 118.5 | 53 |
| S | 7 | [100.0, 210.5] | [136.5, 231.5] | 119.0 | 53 |
| S | 8 | [100.5, 201.5] | [139.5, 254.5] | 118.5 | 53 |
| N | 1 | [109.0, 177.5] | [129.5, 244.5] | 120.0 | 25 |
| N | 2 | [109.5, 185.5] | [136.5, 223.5] | 120.5 | 25 |
| N | 3 | [107.0, 210.5] | [130.5, 185.5] | 120.0 | 25 |
| N | 4 | [108.0, 225.5] | [134.0, 174.5] | 120.0 | 25 |
| N | 5 | [108.0, 244.5] | [132.5, 174.5] | 120.0 | 25 |
| N | 6 | [107.5, 218.5] | [132.0, 191.5] | 120.5 | 25 |
| N | 7 | [108.0, 181.5] | [131.5, 210.5] | 120.5 | 25 |
| N | 8 | [109.5, 177.5] | [130.5, 231.5] | 120.5 | 25 |

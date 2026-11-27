# n32 ghost 05: Tonnage at 7 m, measured

Measure only, nothing changed. Tool: `res://dev/ghost_n31/ghost_measure.tscn` (n31 shapes.json, 15 shapes per size,
13 for 12 cops), run through `node tools/dev/run.mjs`.

## 2. Lab hits (full circle at the drop spot, victim body radius added, 27-tick charge)

Command: `ghost_measure -- --mode=lab --radius=6.5,7 --full=only --at=spot --out=build/n32/05/lab.json`
(raw rows: `evidence/n32/ghost/05-tonnage-7m-lab.json`).

| cluster | 6.5 m (n31) | 7 m | gain | all foes hit, 6.5 -> 7 (of 15/15/13 shapes) |
|---|---|---|---|---|
| 4 cops | 91.7 % (3.67) | 98.3 % (3.93) | +6.6 pts | 11 -> 14 |
| 8 cops | 86.7 % (6.93) | 89.2 % (7.13) | +2.5 pts | 3 -> 5 |
| 12 cops | 89.1 % (10.69) | 92.9 % (11.15) | +3.8 pts | 6 -> 6 |

## 3. Play (10 seeds x 4 waves, form tonnage, profile average, shipped bot fit)

Commands (each one Godot process, `node tools/dev/run.mjs ghost_measure --`):
- 7 m, HEAD as shipped (no `--radius`, the real `GhostDeployStrike`): `--mode=play --seeds=10 --waves=4 --form=tonnage` -> `05-tonnage-7m-play-7.json`
- 6.5 m: the same plus `--radius=6.5 --full=only --at=spot` (the n31 what-if full circle at the drop spot, 27-tick charge) -> `05-tonnage-7m-play-6.5.json`

Both runs end `ok exit 0; SCRIPT ERROR 0; unknown arg 0`. Caveat: 6.5 is the tool's what-if footprint, 7 is the shipped strike; the runs diverge
after the first deploy (different kills change the later waves), so a 10-seed difference of this size is inside the noise.

| measure (10 seeds, 4 waves) | 6.5 m | 7 m (HEAD) |
|---|---|---|
| deploys | 52 | 48 |
| deploys per run | 5.2 | 4.8 |
| hits per deploy median / mean | 4 / 4.83 | 4 / 5.19 |
| kills per deploy median / mean | 4 / 4.83 | 4 / 5.19 |
| zero-hit deploys | 0 | 0 |
| mean foes within reach (near) | 6.33 | 6.23 |

## 4. Bond and mastery

The measure logs every deploy's kills, wave and tick, not the bond. Bond is computed from them as
`GhostForms` banks it: `ghost_forms.json` bond.per_kill 4 per deploy kill (the play log carries no stuns; Tonnage stuns nobody),
bar `master_at_by_form.tonnage` 70 (script: `05-tonnage-7m-bond.py`). Other weapons' kills earn nothing.

| measure | 6.5 m | 7 m |
|---|---|---|
| bond per deploy | 19.3 | 20.8 |
| runs that reach 70 in 4 waves | 7 of 10 | 8 of 10 |
| median mastery wave (reached runs) | 3 | 3 |

Mastery wave (tick of the deploy that crosses 70), by seed:

| seed | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| 6.5 m | w3 (1859) | none | w2 (1227) | w2 (1345) | w3 (2316) | w3 (2512) | w3 (2095) | none | none | w4 (2948) |
| 7 m | w3 (1731) | none | w3 (1708) | w2 (1345) | w3 (2316) | w3 (2401) | w3 (1548) | none | w4 (2396) | w3 (1986) |

## 1. Drawn radius at 64 px/m (d3d12 windowed at 0,1440; `ghost_n31_beats.tscn --ppm=64`)

Drop spot (19.0, 0.0) from the probe log (press tick 90, dump at since 27, tick 117); the frame centre is the spot, which the view
puts at x 988 px (Rivet's sprite and the ghost's body agree), y 578 px. Stills `05-tonnage-7m-dump-p027-64ppm.png` (dump tick) and
`05-tonnage-7m-ring-p033-64ppm.png`; I read the frames. The view is tilted (tilt70): the horizontal axis is true scale, the vertical is
foreshortened to about 0.93 (crack front 417 px vertical against 446 horizontal), so radii are read on the horizontal.

| mark | frame | outer radius | metres | bar 7.00 +- 0.25 |
|---|---|---|---|---|
| crack front | since 27 (dump tick) | 448 px (ink fraction drops to the road level at 450 px; the left/right sectors, road pixels only) | 7.00 | pass |
| shock ring | since 33 | 443 px (thin ink ellipse, found by the radial contrast peak over the sector arcs; 340 px = 5.3 m at since 30, still growing; it holds 443 to since 44 while fading) | 6.92 | pass |

The crack front sits on the true 7 m at the dump tick; the ring, which the view grows outward after the dump, ends at the same rim.

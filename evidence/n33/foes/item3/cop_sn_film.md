# n33 foes item 3 (b20a2, PARTIAL): the patrol cop's S/N walk, re-filmed with the cop in frame

STATUS: films delivered and checked, cop in frame; the slide on the DRAWN boots (brief step 5) was NOT measured
(time ran out: the gate wait, a 6 min import of the before worktree and a 10 min commit hook ate the slot). Only the
film's dot spread was re-read, below.

## b20a (replaced)
`42e9765dc` filmed with a static camera: at 64 px/m the cop left the screen after about 5 s, and its slide table was read
from dot boxes on the last frame, not from boots. Two further defects found now: the foe was walking away from Rivet, and
past a few metres the foe lost its full rig (the cop vanished at about 8 s even on a screen that held it); and the grid
was only +-12 m tall.

## What changed
- `project/dev/cast/cast_foot_film.gd`: the camera follows the cop (`print_stage.place(foe.pos)` every tick, the cop stays
  centred at about y 500 of 1080); Rivet is moved with it (3 m behind) so the cop stays in the full-rig pool; the dots are
  stored in frame-0 screen space and the overlay moved by the canvas shift, so each box stays on the ground; grid +-24 m;
  `GTAI_CAST_CAMLOG` writes the per-frame canvas shift (px) for ground-space measurement.
- Driver `tools/art/cast_sn_film.mjs`, soles `tools/art/cast_sn_soles.py` (usage in their headers).
- Before = detached worktree at `28e13cd43` with the same `cast_foot_film.gd` copied in and NO dots (old art); after = HEAD.

## Films (`C:/Users/kazda/kiro/gtai-masters/n33/foes/`), ffprobe
- `cop_sn_walk32.mp4`: 1920x1080, 60 fps, 16.83 s
- `cop_sn_walk64.mp4`: 1920x1080, 60 fps, 16.83 s
Layout: S take then N take; each take is before (left) | after (right), each half the centre 960 px of the 1920x1080 take at
full resolution (cropped, not scaled, so boots keep their pixels), labelled `before 28e13cd43` / `after HEAD`.
Frames read (Read of the png, at 0.5 s, 8.0 s, 16.7 s of each film = S start, S end / N start, N end): in all six, the
cop's whole body is visible in both halves (centred, Rivet below or behind it); the right half shows the dot boxes laid on
the ground, passing under the cop. Raw takes and cam logs: `build/n33/sn/` (git-ignored).

## Slide per stance
Drawn boot (brief bar, <= 4 px at 32 px/m): NOT MEASURED. Dot spread, read with `build/n33/meas.py` from the last frame of
the after takes (only the 2 to 4 boxes with a clean outline; spread = box extent minus 6 px margin and 2 px line, +-2 px):

| take | boxes read | spread along travel (px) |
|---|---|---|
| S 64 | 3 | -4..0 (i.e. <= 2 within noise) |
| N 64 | 4 | -4..0 |
| S 32 | 4 | -4..0 |
| N 32 | 0 | not read (Rivet overlaps the boxes in the last frame) |
Negative values are the box outline being narrower than the margin estimate: the dots barely move, as in b20a.

## Reconciliation with n32's 5.5 / 5.3 px
Not done on measurements. What can be said: the n32 probe reads the registered sole (the numbers in the sole table, per
frame) at 32 px/m; the film's dots are those same registered soles drawn per frame, so both are registered-sole
readings and they should agree in principle; they do not (<= 2 vs 5.5), and I could not find out why in the time left.
A drawn-boot reading is the missing third number.

## What a player sees
Not newly measured; the b20a reading stands but is only 3 frames. The new films let the director judge it: the cop is
centred and the ground moves under it.

## Not done
Drawn-boot slide (step 5), the 5.5 px reconciliation, N 32 dot read.

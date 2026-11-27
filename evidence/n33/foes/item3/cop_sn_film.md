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

## b20a3 drawn boot slide
Takes (after, no dots, 480 ticks, same as b20a2; `build/n33/sn3/after_{down,up}_{32,64}.avi` + `.cam.json`; the avi are deleted after
extraction, git-ignored): S = `down`, N = `up`. Tracker `tools/art/cast_sn_bootslide.py` (usage in its header). Per frame it takes
the strong luminance edges (Sobel) of the cop's lower leg rows, drops the grid-line rows and columns, splits left/right of the cop's
centre column and records each boot's lowest edge band (the drawn boot, not the registered sole, not the shadow). Ground y = screen
y + cam shift (the cam log sign is the opposite of the brief's "minus": checked on the grid lines, which move up the screen at the
shift rate). Support boot per frame = the one with the smaller ground speed over +-3 frames; a stance = a run of >= 6 frames of the
same support boot; slide = fitted line travel start to end along the walk axis. I read the tracker marks on 3 strips of frames
(64 px/m S and N, 32 px/m N) before using the numbers: at 64 the marks sit on the boots; at 32 the boots are about 4 px wide and
often overlap, so the 32 reading is noisy (marks right on the leg pair, sometimes off by a boot).

Slide per stance, px as measured / (64 px/m readings divided by 2 to compare at 32 px/m); first 6 stances from frame 50:

| take | stances (boot, start frame, slide px) | per stance at 32 px/m | median at 32 px/m |
|---|---|---|---|
| S 64 | R51 +5.2, L68 +8.0, R78 +3.1, L94 +5.0, R104 +4.9, L121 +8.1 | 2.6, 4.0, 1.6, 2.5, 2.5, 4.0 | 2.5 |
| N 64 | L55 -1.2, R68 -7.2, L81 -0.7, R94 -6.9, L108 -1.1, R121 -7.1 | 0.6, 3.6, 0.3, 3.5, 0.6, 3.5 | 2.0 |
| S 32 | L68 +0.5, R81 +0.1, L94 +0.5, R101 +12.4, R134 +0.1, R154 +9.8 | 0.5, 0.1, 0.5, 12.4, 0.1, 9.8 | 0.5 (noisy, outliers) |
| N 32 | L81 -7.6, R92 -11.8, L106 -6.6, R120 -4.9, R145 -14.0, L160 -6.8 | 7.6, 11.8, 6.6, 4.9, 14.0, 6.8 | 7.2 (noisy) |

Verdict against <= 4 px at 32 px/m: S 64/2 PASS (max 4.0 at the bar), N 64/2 PASS (max 3.6). The 32 px/m direct readings do NOT
agree with the 64 readings (S median 0.5 vs 2.5, N 7.2 vs 2.0, with 10 to 14 px outliers): I trust the 64 reading, because the boots
there are 10+ px wide and the marks sit on them in the strips I read, while at 32 the two boots are about 4 px wide, overlap and
the tracker swaps them, so I do not claim a 32 result; the 32 table is a MISS-or-unknown, not a measurement of the sprite.
The N 64 take shows the same asymmetry every stance (left boot ~1 px, right boot ~7 px at 64), so one boot of the back view
slides about 3.5 px at 32 against the bar of 4: PASS but with little margin. Crops (4x, 64 px/m, right boot mid-stance):
`cop_sn_boot_S64_f82_R.png`, `cop_sn_boot_N64_f97_R.png`.

Reconciliation: the n32 probe (5.5 / 5.3) reads the registered sole position per animation frame at 32 px/m, a table point that
is not the drawn boot and that can move even when the pixels the player sees are planted; the film dots (<= 2) were boxes laid
at those same registered soles and read from only 2 to 4 boxes with a +-2 px outline, so both are readings of the table, not of the
art. The drawn boot is smoothed by the sprite's own outline and by the cop being re-centred each frame, which is why it differs
from either; I did not re-run the n32 probe, so this is the likely cause, not a proven one.

What a player sees: at 32 px/m a boot of the cop slides roughly 2 to 4 px per step (about a third of a boot length), which on a
walking cop seen from the front or back is below what I could pick out in the 64 px/m strips by eye; I would not expect a player
to call it skating, but the N take's right boot is the one to watch.

Not done: a trustworthy 32 px/m direct reading (needs the boot tracker to separate overlapping boots), the n32 probe re-run.

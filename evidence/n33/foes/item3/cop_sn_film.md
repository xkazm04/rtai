# n33 foes item 3 (b20a): the patrol cop's S/N walk on delivered frames

Scripted film `project/dev/cast/cast_foot_film.tscn` (commit `1622f9bee`: `GTAI_CAST_DIR=down|up`, sole dots for any column
via the soles key `<pitch>c<col>`). patrol_cop, 3.2 m/s (`enemies.json` speed_mps), 480 ticks (8.4 s on the movie), tilt 70,
1920x1080, 60 fps, d3d12, static camera, `--write-movie`. S = column 0 (walk `down`), N = column 4 (`up`).
Driver (not committed, `build/n33/film.mjs`): stages the project at 1920x1080 as `cast_foot_films.mjs` does and runs `runGodot`;
soles from `build/n33/soles.py` (`cast_patrol_soles.marks`, the support boot per stance, cols 0 and 4, p70).
Before = a detached worktree at `28e13cd43` (`4349a6b6a^`, the n31 glide), the same scene file copied in, film with NO dots
(its sheet is the old art; the dot table is for the redrawn sheet). After = HEAD of `n33-foes`.

## Films (`C:/Users/kazda/kiro/gtai-masters/n33/foes/`)
Each: before | after side by side (3840x1080, two full-size takes, not scaled), S take then N take back to back.
- `cop_sn_walk32.mp4`: 3840x1080, 60 fps, 16.83 s (ffprobe)
- `cop_sn_walk64.mp4`: 3840x1080, 60 fps, 16.83 s (ffprobe)
`frames.json` has 2 new rows. At 64 px/m the cop leaves the 1080 px screen after ~5 s of the 8.4 s (static camera, as the tool's other films).

## Slide per stance (HEAD, planted boot)
Method: the sole dots the film itself draws (support boot's measured sole, rendered card transform) per stance, boxed;
the box extent minus its 6 px margin and 2 px line = the dot spread, read from the last frame of each take by colour
labelling (`build/n33/meas.py`). Resolution is about +-2 px (line anti-aliasing). Boxes cut by the screen edge skipped.

| direction | ppm | stances read | spread along travel per stance (px) | at 32 px/m |
|---|---|---|---|---|
| S (down) | 64 | 7 | -4..+2 (0 +- 2) | <= 1 |
| N (up) | 64 | 6 | 0..+2 | <= 1 |
| S (down) | 32 | 5 | -2..+2 | <= 2 |
| N (up) | 32 | 0 read | the late frame had no clean boxes | not read |

Bar (item 3): <= 4 px per stance at 32 px/m: met (<= 2 px) for S at both zoom levels and N at 64 (6 stances each read at 64;
fewer than 6 clean boxes per take at 32). Before: NOT measured here (the before film has no dots); n32 probe for the shipped
glide: 22.1 px per stance, after redraw at share 0.25: 5.5 / 5.3 px (`evidence/n32-ground/g09_walk.md`). My delivered-frame
reading is lower than that probe (<= 2 px vs 5.5 at 32); I did not reconcile the two (the dots read the drawn support boot
per frame, the probe read the registered sole), so treat 4 px bar as passed on the film's own measure only.

## What a player sees (frames read: 3 per direction at 4.0 / 4.12 / 4.24 s, 64 px/m, before and after, `build/n33/strip_{down,up}.png`)
Walking toward the camera the redrawn cop's boot now stays on its box while the body carries over it and the next boot lands
ahead; walking away the boot stays put the same way (the planted boot is visibly behind the shadow while the body moves up),
where the n31 glide has both boots travelling with the body. No obvious bob of the head in three frames (not a bob measurement).

## Not done
Before slide numbers; N at 32 px/m dot read; a numeric body-bob measure.

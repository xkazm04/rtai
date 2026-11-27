# n32 ghost 10d report: close Kerf relock re-film (evidence only)

Verdicts: s42 partly -> yes (arrow and brackets now show old body -> new body, 1.04 m pair); s29a yes (unchanged);
s08 partly -> yes (wider crop; the 7.27 m wall-break target is framed, long line + brackets). Table in
`evidence/n32/ghost/10-jump-readable.md` ("10d" section); sheets in `evidence/n32/ghost/10d-sheets/`.

Commands (APPDATA=gtai-n32/appdata/ghost, GODOT_BIN=spike godot console 4.7.2):
- `node build/n32/s10d/film.mjs s42 42 1506 163` and `... s29a 29 874 159` (small node script, runs Godot through
  `runGodot` from `tools/lib/godot.mjs`, with the lane lock `build/n32/godot.lock` "10d <pid>", d3d12 windowed
  `--position 0,1440`, 1920x1080, `--fixed-fps 60`, `--write-movie`). `tools/dev/run.mjs` could not be used: it refuses
  `--rendering-driver/--resolution/--write-movie` as unknown flags (kerf_take declares no spec), so the engine args
  went through runGodot directly. Each run about 31 s, exit 0, no mem-budget wait.
- `node build/n32/s10d/proc.mjs` (10b's proc.mjs with the film dir changed) for the sheets; s08 re-crop with ffmpeg only
  from the existing 10b frames.
Both runs had the relocked row at the cut tick, as in 10b.

Part 3 done: `C:SERSKAZDAKIROGTAI-MASTERS
32GHOSTK2-KERF-RELOCK-CLOSE-10D-32PPM.MP4` (1920X1080, 60 FPS H264, 17.5 S; S42 THEN S29A, JUMP AT 1/12 SPEED; FFPROBE CHECKED) AND ONE ENTRY AT THE FRONT OF THAT FOLDER'S `FRAMES.JSON` (VALID JSON). THE MASTERS FOLDER IS NOT A GIT REPO, SO THAT FILE IS UNCOMMITTED BY NATURE.

COULD NOT DO: NOTHING OUTSTANDING. THE `./TOOLS/DEV/RUN.MJS` FRONT DOOR WAS NOT USABLE (SEE ABOVE). Scratch in `build/n32/s10d/` (not committed).

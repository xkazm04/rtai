# Brief b20a (foes n33, item 3): the scripted S/N patrol cop walk film (main | HEAD), 32 and 64 px/m, + slide on delivered frames

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`.
Read `AGENTS.md` first. Hard stop 40 minutes after launch: report and END; commit each part as soon as its checks
pass (pathspec commits `git commit -m ... -- <paths>`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`; the hook can take ~12 min). Before
every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of
yours at a time (Astra holds the lane's other slot); films through the shipped tools (runGodot), never raw
`$GODOT_BIN`. Fix lint and format findings in your own edit and go on.

## Why

The owner: "Cops walking toward the camera: Glide (built) until the walk is redrawn". n32 ground redrew the patrol
cop's S and N walk columns and ships them at `StreetPatrolPose` glide share 0.25 (`evidence/n32-ground/g09_walk.md`,
probe: slide per stance 22.1 -> 5.5 / 5.3 px, bar 4), but nobody has seen it at 64 px/m on delivered frames: the
scripted film `project/dev/cast/cast_foot_film.gd` only walks `right` or `downright` (its `_walk`, `GTAI_CAST_DIR`).

## Do

1. `project/dev/cast/cast_foot_film.gd`: `GTAI_CAST_DIR` also takes `down` (Vector2.DOWN) and `up` (Vector2.UP)
   (header comment too). Its sole dots `_mark` only draw for card column 2 (`col != 2`): find which columns are S
   and N for the patrol walk (`street_patrol_pose.gd`, `cast_patrol_soles.py`) and let the dots draw for the walked
   column (the sole table is per sheet; check `tools/art/cast_foe_film_soles.py` emits S/N rows; if it does not,
   film without dots and say so). `node tools/godot/check.mjs res://dev/cast/cast_foot_film.gd`, lint. Commit.
2. Find the driver that sets `GTAI_CAST_*` for this scene (`tools/film/cast_foot_films.mjs` and siblings; read
   headers). Film `patrol_cop` at its walk speed (`enemies.json` `speed_mps`: 3.2) walking `down` then `up`,
   ~8 s each, at 32 px/m and 64 px/m, tilt 70, 1920x1080, 60 fps, on HEAD and on the base `e4927ff3c` (main of the
   walk: before n32's redraw is `rev:e4927ff3c`? NO: e4927ff3c already holds n32. The before is the n31 glide: render
   it from a temp worktree at `git log --format=%h -1 4349a6b6a^` (the commit before the redraw) via
   `git worktree add` under `build/` and remove it after, or by the tool's own before mechanism if it has one). If a
   before cannot be made in 15 minutes, film HEAD only and say so. Join each pair side by side (ffmpeg hstack,
   3840x1080 or scaled to 1920 wide: say which) to `C:/Users/kazda/kiro/gtai-masters/n33/foes/cop_sn_walk{32,64}.mp4`,
   15-40 s each (ffprobe).
3. **Delivered-frame slide**: from the 64 px/m HEAD frames, measure the planted boot's slide per stance (px at 64,
   halve for 32) by the sole dots or by a crop tracker on the boot (say which); 6 stances S and 6 N. Bar (item 3):
   <= 4 px per stance at 32 px/m. Read 3 frames yourself per direction and say what a player sees: does the boot
   stay put or skate, does the body bob.
4. Write `evidence/n33/foes/item3/cop_sn_film.md` (commands, ffprobe lines, slide table S/N before|after, the
   sentence) and append 2 rows to `C:/Users/kazda/kiro/gtai-masters/n33/foes/frames.json` (keep existing rows;
   `file`, `title`, `ppm`, `before`, `note`). Commit.

## Owned files

`project/dev/cast/**` (+ `.uid`), `evidence/n33/foes/item3/**`, `build/**`, `C:/Users/kazda/kiro/gtai-masters/n33/foes/**`
(your files + rows). Read-only: everything else. Forbidden: `street_patrol_pose.gd` and the walk sheets (a change
there is the next call, b20b), sig files, `enemies.json`, `docs/decisions.md`, JOURNAL, REPORT. Another builder
commits in this tree: stage only your paths; on `index.lock exists` wait and retry, never delete it. A new dev
file that trips the debt ratchet (`dev_loc`): `node tools/debt/debt.mjs --update --accept-regression="n33 foes cop S/N film"`
and commit `tools/debt/baseline.json` with it. No stash, amend, rebase, `add -A/./-u`, reset, push.

## End

Report: commits, the films (paths, ffprobe), the slide table, the sentence, what you could not do. END.

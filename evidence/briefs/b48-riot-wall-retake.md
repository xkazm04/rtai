# Brief b48 (foes n33, item 1): re-film the riot wall take at the final default

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. **Hard stop 06:42 wall clock (check `date`): report and END; the md committed by 06:38.** Films and
evidence only, no code change.

The riot wall's owner clip (`gtai-masters/n33/foes/sig_wall_riot_side.mp4`, seed 9 wave 3, five riot cops of eleven;
`evidence/n33/foes/item1/sig_wall/sig_wall.md` "Seed 9, wave 3 take") was deleted in a frames.json prune; REPORT cites it.
Re-make it at the final default:

`node tools/gauntlet/play_takes.mjs --seed=9 --wave=3 --seconds=20 --ppm=32 --follow=riot_cop --left=rev:e4927ff3c
--right=rev:677458adb --name=sig_wall_riot --out=C:/Users/kazda/kiro/gtai-masters/n33/foes` (read the tool header first;
`rev:e4927ff3c` now works, `3f520316f`). `ffprobe` the `_side.mp4` (1920x1080, 60 fps, 20 s). Read 6 frames of the side
file (2, 5, 8, 11, 14, 17 s) into `evidence/n33/foes/item1/sig_wall/retake_frames.jpg` and say per side, per time, where
the riot cops stand (a rank across the street or a loose cluster); never describe what you did not see.
`frames.json` in that masters dir: the tool upserts a row; keep it at most 15 rows by dropping `lineup12_64.png`'s row only
if needed (do NOT delete `lineup12_64.png`). Append "## Final-default retake (b48)" to `sig_wall.md` (command, revs,
spawn ticks per side from `evidence/n31/foes/takes/sig_wall_riot.json`, ffprobe line, the frame table). Delete the raw
`.avi`s under `build/n31/takes/sig_wall_riot/`. Commit md + jpg + take json (pathspec, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`, never `--no-verify`).

Rules: pathspec commits only; new file `git add -- <path>`. No stash, amend, rebase, `add -A/./-u`, `add -N`, reset, push.
Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. One Godot of yours
at a time (Astra runs one more: it writes `evidence/n33/foes/item5/final/**` and `tools/gauntlet/kind_ratio*`; never
stage those). If `git commit` waits on `index.lock`, wait and retry. Free only PIDs you started.
Owned: `evidence/n33/foes/item1/sig_wall/**`, `evidence/n31/foes/takes/sig_wall_riot*`, masters `sig_wall_riot_*` +
`frames.json`, `build/**`. Anything else: stop and report a NEED.

Report: commit, ticks, ffprobe, the frame table, what you could not do. END.

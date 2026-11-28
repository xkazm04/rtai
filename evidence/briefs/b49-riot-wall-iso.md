# Brief b49 (foes n33, item 1): the riot wall take with only the wall signature on (re-make of the lost round-1 clip)

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. **Hard stop 06:44 wall clock (check `date`): report and END; the md committed by 06:40.** Films and
evidence only, no code change.

The riot wall's owner clip (`gtai-masters/n33/foes/sig_wall_riot_side.mp4`, seed 9 wave 3, five riot cops of eleven;
`evidence/n33/foes/item1/sig_wall/sig_wall.md` "Seed 9, wave 3 take") was deleted in a frames.json prune; REPORT cites it.
b48 re-filmed it at the final default (all six signatures, `b6da44385`, `sig_wall.md` "Final-default retake"): no rank
showed at any of six times. The deleted round-1 clip compared `--foe-sig=none` with `--foe-sig=riot_cop` (wall only) and
showed five shields in one rank at 8 s. Re-make that comparison at the current HEAD with flags:

`node tools/gauntlet/play_takes.mjs --seed=9 --wave=3 --seconds=20 --ppm=32 --follow=riot_cop
--left=flags:--foe-sig=none --right=flags:--foe-sig=riot_cop --name=sig_wall_riot_iso
--out=C:/Users/kazda/kiro/gtai-masters/n33/foes` (read the tool header: flags sides run at the HEAD sha at launch; note
it). `ffprobe` the `_side.mp4`. Read 6 frames of the side file (2, 5, 8, 11, 14, 17 s) at FULL size (crop each to the
road band, do not shrink the whole frame) into `evidence/n33/foes/item1/sig_wall/iso_frames.jpg`; per side, per time:
where the riot cops stand (count the shields you see; rank across the street or loose cluster). Never describe what you
did not see. `frames.json`: keep at most 15 rows; if the tool's upsert makes 16, drop the `cop_sn_walk64.mp4` row (do NOT
delete any file). Append "## Wall-only retake (b49)" to `sig_wall.md` (command, sha, spawn ticks from
`evidence/n31/foes/takes/sig_wall_riot_iso.json`, ffprobe, the frame table). Delete raw `.avi`s under
`build/n31/takes/sig_wall_riot_iso/`. Commit md + jpg + take json (pathspec, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`, never `--no-verify`).

Rules: pathspec commits only; new file `git add -- <path>`. No stash, amend, rebase, `add -A/./-u`, `add -N`, reset, push.
Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. One Godot of yours
at a time (Astra runs one more: it writes `evidence/n33/foes/item5/final/**` and `tools/gauntlet/kind_ratio*`; never
stage those). If `git commit` waits on `index.lock`, wait and retry. Free only PIDs you started.
Owned: `evidence/n33/foes/item1/sig_wall/**`, `evidence/n31/foes/takes/sig_wall_riot_iso*`, masters `sig_wall_riot_iso_*` +
`frames.json`, `build/**`. Anything else: stop and report a NEED.

Report: commit, ticks, ffprobe, the frame table, what you could not do. END.

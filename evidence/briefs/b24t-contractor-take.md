# Brief b24t (foes n33, item 1): one contractor "fire, then shift" take

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. **Hard stop 40 minutes after launch: report and END; commit by 35 minutes in** (pathspec commit:
`git commit -m "..." -- <paths>`, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never
`--no-verify`). Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at
a time (Astra holds the lane's other slot and edits code in this tree right now: `enemies.json`, its schema,
`foe_shield.gd`, `foe_sig_row.gd`, `foe_sig_screen.gd` and its test are Astra's: never stage, revert or edit them).
**Never `taskkill /IM`, never `Stop-Process -Name`: free only a PID you started.** Fix lint and format findings in your
own edit and go on. No mutate in this call.

## Why

The contractor signature (`--foe-sig=contractor`, round 1 in `evidence/n33/foes/item1/sig_shift/sig_shift.md`) passed 5 of
6 bars: after each burst it strafes about 40 degrees round Rivet at its preferred range, holds fire while shifting, and
fires again on arrival. It enters the default flip only with a take where a player can see it. What the owner must see:
a contractor fires a burst, then runs across to a new angle, then fires again.

## Do

1. The candidate window: seed 3, contractor 71 (`evidence/n33/foes/item1/sig_shift/on/runs/average-3.tracks.json`):
   releases through tick 5958, flank movement through 6186, next release by 6198. Find its wave (the result json or the
   tracks' wave field) and confirm the window from the track. If the clip would show more than ~6 other foes near Rivet
   in that window, find one better window (fewer foes, a contractor shift of >= 4 m) from the other `on/runs/average-*`
   tracks; say seed, wave, ticks, contractor id.
2. Take: `node tools/gauntlet/play_takes.mjs --seed=<s> --wave=<n> --seconds=20 --ppm=32 --follow=contractor
   --left=flags:--foe-sig=none --right=flags:--foe-sig=contractor --out=C:/Users/kazda/kiro/gtai-masters/n33/foes
   --name=sig_shift_contractor` (read the tool's header and how `evidence/n33/foes/item1/sig_pair/take3.json` /
   `take4` set `--take-tick` so the window starts ~1 s into the clip). ffprobe each mp4 (1080p60, 15-40 s).
3. Read at least 4 frames of the right side inside the window yourself (extract with ffmpeg to `build/n33/b24t/`, make one
   `take_frames.jpg` contact sheet into `evidence/n33/foes/item1/sig_shift/`): a burst (muzzle/rounds), then the
   contractor moving across (position changes between frames), then a burst from the new spot. If it does not show
   that, one retry at 64 px/m (`--ppm=64`, name `sig_shift_contractor64`) or the second window; no more.
4. Write a "Take" section in `sig_shift.md`: window, frames read, ffprobe, and one honest sentence on what a player sees
   right vs left. If the take shows the shift, its `frames.json` row (the tool upserts one) gets a `note` that says so;
   if not, delete the take's files and its row, and say so. Delete raw `.avi` files. Commit `sig_shift.md` + the jpg +
   the tool's `evidence/n31/foes/takes/<name>.json`.

## Owned files

`evidence/n33/foes/item1/sig_shift/**` (your section and files), `evidence/n31/foes/takes/sig_shift_contractor*.json`,
`C:/Users/kazda/kiro/gtai-masters/n33/foes/sig_shift_contractor*` + its frames.json row, `build/**`. Forbidden:
everything else (code, data, `docs/decisions.md`, JOURNAL, REPORT, other worktrees). No stash, amend, rebase,
`add -A/./-u`, reset, push.

## End

Report: the window, the take + ffprobe, per-frame reading, the sentence, the frames.json change, commit sha, what you
could not do. END.

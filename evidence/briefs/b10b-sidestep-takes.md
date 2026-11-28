# Brief b10b (foes n33, item 2): the sidestep takes in play at 64 px/m + the claw decision line

You are a builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Worktree
`C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read `AGENTS.md` first (repo law). Wall clock:
hard stop 50 minutes after launch: report and END. Commit each finished part as soon as it exists (pathspec
commit `git commit -m "..." -- <paths>`; never `--no-verify`). Before every Godot run
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
If `.git/index.lock` exists, check `Get-Process git` for a live holder: wait; never delete a live one.

## Why

Owner: "a sidestep out of a drawn baton or claw swing is safe". This run redrew the thug's claw strike as a
forward thrust (`c03ac0335`) and narrowed its hit to the drawing (`5657701dd`, `claw.hit_half_width_m` 0.57 ->
0.25). Lab: `evidence/n33/foes/item2/claw_shipped.md`. Not yet seen in real play: that is this call.

## Do

1. **The decision line.** Append the decision text at the top of `evidence/n33/foes/item2/claw_shipped.md` as ONE
   line to `docs/decisions.md` (end of file). Commit it alone first.
2. **The takes**, `node tools/gauntlet/play_takes.mjs` (read its header), `--out=C:/Users/kazda/kiro/gtai-masters/n33/foes`:
   - thug: `--ppm=64 --follow=robot_thug --seconds=20 --left=rev:e4927ff3c --right=HEAD`, a seed and wave where a
     thug lives >= 10 s near the bot (find one in `evidence/n33/foes/item1/base/runs/average-*.json`; thugs from
     wave 6), `--name=sidestep_thug64`.
   - riot cop: `--follow=riot_cop`, wave 3, same otherwise, `--name=sidestep_riot64` (the baton did not change this
     run; left = `e4927ff3c` too: say in the md that both sides show the n32 baton).
   Each take runs two Godot sides through the lane lock (queueing behind another builder is normal): expect 15-25
   min a take. `ffprobe` each mp4 (15-40 s). Then LOOK: pull frames around 3 swings per side (`ffmpeg -ss`, Read the
   png) and write `evidence/n33/foes/item2/takes.md`: per swing, did the bot move out of the line during the tell,
   was it hit, and one honest sentence per take on what a player sees differently left vs right. If the average bot
   never sidesteps a swing, say so plainly (then the take shows the tell, not the dodge).
3. **The 64 px/m still**: one frame per side at the claw's strike (the thrust drawn) from the thug take, saved as
   `claw_strike64_before.png` / `claw_strike64_after.png` in the masters dir; append rows to its `frames.json`
   (keep existing rows; fields `file`, `title`, `ppm`, `before`, `note`). Commit `evidence/n33/foes/item2/**`.

## Owned files (allowlist)

`docs/decisions.md` (one line), `evidence/n33/foes/item2/**`, `C:/Users/kazda/kiro/gtai-masters/n33/foes/**`
(only your files + frames.json rows), `build/**`. Forbidden: everything else (code, data, art,
`project/dev/gauntlet/**`, JOURNAL.md, REPORT.md, other worktrees). Any other path: stop and report a NEED. No
stash, amend, rebase, `add -A/./-u`, reset; never push. One Godot of yours at a time, through the repo tools.

## End

Report: commits, each take path + duration + what you saw per swing, the sentence per take, what you could not do. END.

# n32 ghost call 07c: Dent's shove, readable in play (item 3 play take, second pass)

Worktree `C:\Users\kazda\kiro\gtai-wt\n25-yard` (branch `n32-ghost`). Launch and hard stop in the
director's prompt. Commit each part as soon as it is done. Never end uncommitted.

Call 07b (`evidence/n32/ghost/07b-dent-take.md`) filmed seed 2 but its sheet is a full street frame
scaled to 640 px: the ram and the shoved machines are a few px, nothing reads. Its raw films are
still on disk: `build/n32/s07b/film/{before,head}.avi` (1920x1080 60 fps, 32 px/m, tilt 70; the camera
follows Rivet, so Rivet is near the frame centre) with deploy logs `{before,head}.json` (`frame` =
video frame of the deploy when it falls inside the film). Deploys with survivors in those films:
HEAD tick 6718 frame 126 (3 hits, 1 kill), HEAD tick 7254 frame 690 (2 hits, 0 kills: BOTH foes
survive and are shoved: the best one), before tick 6888 frame 306 (2 hits, 1 kill).
The runs are identical up to tick 4957 (a 1-hit, 0-kill deploy in both): that is the only
same-seed same-tick before|after pair.

## Part A (ffmpeg only, no Godot; commit by launch + 20 min)
1. For each of the three deploys: a crop 800x450 around the frame centre (shift it if Rivet is not
   there: Read one frame first), scaled to 1600x900, frames deploy-30 .. deploy+150. Crop sheet of 6
   frames (deploy -10, +10, +30, +50, +70, +90) at 800x450 each; Read each sheet yourself and write
   in `evidence/n32/ghost/07c-dent-crop.md` what is visible: where the survivors go (sideways out of
   the ram's lane or along it), do they step back in within 1.5 s (90 frames), is the lane empty.
2. Master `C:\Users\kazda\kiro\gtai-masters\n32\ghost\k3-dent-shove-play-crop-32ppm.mp4`: HEAD 7254
   then HEAD 6718 then before 6888 (labelled "n32 ghost HEAD seed 2 t7254" etc.), 0.5x speed, 15-40 s
   (ffprobe). Append an entry to the folder's `frames.json` (keep the others; valid JSON).
## Part B (only if Part A is committed and >= 25 min remain): the same-tick pair at 4957
Render seed 2 `--from=4837`, 420 frames, on HEAD (this worktree, under the lane lock) and on
`c81235e33` (temp worktree `build/n32/wt07c-before`, DLLs from `project/native/bin/`, the git-ignored
`project/override.cfg` copied in, one `--import`), with 07b's recipe `build/n32/s07b/film.sh` BUT
through `node tools/dev/run.mjs` (Godot only via runGodot; 07b's raw `$GODOT_BIN` call broke that
rule). Same crop, hstack before | HEAD, `k3-dent-shove-same-tick-32ppm.mp4`. Remove the worktree.

## Rules
`export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ghost`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
Lane Godot lock `build/n32/godot.lock` (exclusive create "07c <pid>", poll 20 s, delete after each
Godot run, never delete one not yours). Windowed only at `--position 0,1440`. Free only your PIDs.
Allowlist: `evidence/n32/ghost/07c-*`, `build/n32/s07c/**`, `build/n32/wt07c-*`, the masters folder.
Product code: stop and report a NEED. Commit per path (`git add -- <new>`, `git commit -m "n32 ghost
07c: ..." -- <paths>`), end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Never
stage JOURNAL.md / REPORT.md. No stash, add -A/./-u, amend, rebase, reset --hard, --no-verify.
Report `evidence/n32/ghost/07c-report.md`, commit, END.

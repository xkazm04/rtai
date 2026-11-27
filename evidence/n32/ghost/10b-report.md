# n32 ghost 10b: Kerf relock re-film after 10a

Builder 10b, 2026-11-27, 03:56-04:45. Branch n32-ghost. Table and sheets: `evidence/n32/ghost/10-jump-readable.md`,
`evidence/n32/ghost/10-sheets/<tag>-crop-sheet.png` (8).

## Commits
- `809daab97` n32 ghost 10b: Kerf relock re-film, 8 crop sheets and readable table
- this report.

## Readable table (window | before | now)
| window | before (06b) | now |
|---|---|---|
| s29a | no | yes |
| s20 | yes | yes, better |
| s08 (wall) | yes | partly (target at the crop edge) |
| s32 | no | yes |
| s42 | no | partly (both cops within 1 m, short arrow, ghost covers the new cop) |
| s51 | no | yes |
| s58 | no | yes |
| s29b | no (partly) | yes |
6 yes, 2 partly, 0 no. I read all 8 sheets with the image reader. The bar of 8/8 is not strictly met: s08 is a crop limit, s42 is a real
weak case (a minimum streak length at melee range is the one value a call 10c could try).

## Masters (`C:\Users\kazda\kiro\gtai-masters\n32\ghost\`)
- `k2-kerf-relock-06b-vs-10-32ppm.mp4`: 15.65 s, 1920x540 (both sides 1280x720 scaled to 960x540), s29a then s20, 3.5x slow.
- `k2-kerf-relock-reel-10-32ppm.mp4`: 18.6 s, 1920x1080, 8 windows.
- `k2-kerf-relock-s29a-10-cut-crop3x-32ppm.png`: still, 3x crop of the 32 px/m render (see below).
- `frames.json`: 3 entries added in front, 10 total, valid JSON.

## Commands
- `git worktree add --detach build/n32/wt10-head 65f7653fa` was very slow (13k+ evidence files); killed, stale index.lock removed, `git sparse-checkout set --cone project`, `git checkout -f HEAD`; DLLs + override.cfg copied (from `build/prologue-film/override.cfg`), `--import` exit 0.
- Films: `build/n32/s10/filmall.sh` (kerf_take scene, d3d12 `--position 0,1440`, 1920x1080, `--fixed-fps 60`, lock tag 10b per run); every window gave 06b's cut tick and cut frame (s29a 105, s20 104, s08 110).
- Processing: `build/n32/s10/proc.mjs`, `proc1080.mjs`, ffmpeg (git-ignored scratch).

## Could not do
- 64 px/m still of s29a: the gauntlet take rejects `--ppm` (`invalid argument --ppm`, exit 2), so the still is a 3x crop of the 32 px/m render, named so. A real 64 px/m still needs the take to accept `--ppm` (product-side dev code, out of this call's allowlist): NEED.
- Mutate (`kerf_redirect_mark.gd`): not run, the worktree took until 04:25 and the films ended 04:32.
- Watching the videos: I read stills only, not the mp4s.
- Removal of `build/n32/wt10-head` was still running (locked worktree, `remove -f -f`) at report time; scratch only, git-ignored.

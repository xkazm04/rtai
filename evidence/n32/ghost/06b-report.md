# n32 ghost 06b report: Kerf relock film (item 2, the play take)
Builder 06b, 2026-11-27, 02:32-03:10. Branch n32-ghost.

## Commits
- `n32 ghost 06b: kerf_take probe (death log)`: `project/dev/ghost_n32/kerf_take.{gd,gd.uid,tscn}` + `tools/debt/baseline.json` (debt tool with --accept-regression; lint 19/19 pass).
- `n32 ghost 06b: Kerf relock scan seeds 41-60`: table rows + `06-deploys/dep-{42,44,46,49,51,53,58}.json`.
- `n32 ghost 06b: relock windows read, 14 crop sheets and visibility table`: `06-sheets/*-crop-sheet.png`, table in `06-relock-take.md`.
- this report (+ small text fixes in 06-relock-take.md).

## What ran (all Godot runs under build/n32/godot.lock, APPDATA ghost)
- Scan seeds 41-60 headless (`build/n32/s06b/scan.sh`, 10 s a seed): 7 more relocks (6 dead: 42, 44, 46, 49, 51, 58; 1 wall: 53). 14 relocks in 60 seeds.
- Film: temp worktree `build/n32/wt06-head` at 9ce7d4cde (DLLs, override.cfg 1920x1080, one --import), 14 windows `--from=<death-90>`, `--write-movie`, d3d12 windowed at `--position 0,1440`, `--fixed-fps 60`, scene `res://dev/ghost_n32/kerf_take.tscn`, flags as 06. Every window reproduced the headless cut tick exactly (deploy json tick matches). Tools: `build/n32/s06b/{film,filmall,proc.mjs,main}.sh` (git-ignored).
- Part 5: temp worktree `build/n32/wt06-main` at 71ef7a745, scene `ghost_n31_take.tscn`, seed 29, from 874, 159 frames: same cut tick 973 and frame 105 as HEAD.
- ffprobe: reel 32.5 s 1280x720 60 fps; main-vs-head 2.3 s 1920x540.

## Outputs (masters `C:\Users\kazda\kiro\gtai-masters\n32\ghost\`)
`k2-kerf-relock-reel-head-32ppm.mp4`, `k2-kerf-relock-main-vs-head-32ppm.mp4`, `frames.json` appended (valid JSON).

## What I saw (full table in 06-relock-take.md; I read all 14 crop sheets and 3 frames of the main|HEAD clip)
- Open ground, old target 4-9 m away (s1, s20, s49, s8, s28, s53, s46, s44): the teal sight line (about 2 px) and white arc pair read, and the line lands on the new target; best are the wall breaks s8, s28, s53 and s49.
- Melee range (7 of 11 dead rows within 1.5 m: s29a, s29b, s32, s42, s44, s51, s58): no line length, the brackets share the cop with Rivet's claw arcs (same white and weight), the cyan ghost sprite and bodies hide them; the jump is not readable there. The claw killed 9 of 11 old targets, so the common case is the hidden one.
- main vs HEAD seed 29 window 1: identical sim, I could see no difference in the three frames I looked at.
- Product code untouched.

## Could not do / caveats
- Crop sheets are 2x crops of 480x270 round Rivet (the camera keeps him near the middle); wider crowd context is only in the reel itself, which I did not watch (no video player); I read stills only.
- Death frame of wall rows is not defined; the wall sheets use cut-12..cut.
- The main-vs-head clip is 2.3 s, under the 15 s target, and shows no difference.
- 19 MB of PNG sheets are committed under 06-sheets.
- Temp worktrees removed at the end; mine only.

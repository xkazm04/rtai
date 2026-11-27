# n32 ghost 04: ghost kills filmed in gauntlet play (partial)

Builder 04, 2026-11-27. Scene `res://dev/ghost_n31/ghost_n31_take.tscn`, seed 3, `--bot=average --pick=greedy --controls=wheel --waves=3 --pick-view --fit=relaxed`, d3d12, 1920x1080 (needs a git-ignored `project/override.cfg` with the 1920x1080 viewport profile, else the movie is 1280x800), 60 fps. Before = temp worktree main `71ef7a745`, after = `c81235e33` ("n32 ghost c81235e"). Films in `C:\Users\kazda\kiro\gtai-masters\n32\ghost\` with `frames.json`.

| clip | from tick | frames | ffprobe length | deploys (tick: hits/kills) |
|---|---|---|---|---|
| `k1-dent-main-vs-head-32ppm.mp4` (3200x900) | 1050 | 1600 | 26.67 s | dent: 253 2/2, 734 2/2, 1249 2/2, 2009 0/0; identical main and HEAD |
| `k1-tonnage-main-vs-head-32ppm.mp4` | 1250 | 1650 | 12.08 s | tonnage: 265 4/4, 746 3/3, 1227 8/8, 1708 9/9; identical main and HEAD |

Dent: frame at 6.4 s shows Dent mid-shove at the plaza with cops around him; on HEAD the dead lie flung along the lane with a blood trail, on main they drop where they stood. Tonnage: contact sheet shows the cracked ring under the drop and the cyan body, then the crowd gone; I did not inspect the throw detail frame by frame. The Tonnage clip is under 15 s.

Not done: Ohm, Kerf, 64 px/m clips, frame cost (not measured), a seed search (seed 3 only, taken from n31 and a headless Dent run).

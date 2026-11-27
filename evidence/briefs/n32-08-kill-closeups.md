# n32 ghost call 08: the ghost deaths up close, before | after (item 1 evidence)

Worktree `C:\Users\kazda\kiro\gtai-wt\n25-yard`. Launch and hard stop in the director's prompt.

Call 04's 32 px/m films (`gtai-masters/n32/ghost/k1-*`, `evidence/n32/ghost/04-takes.md`) show the
fight, but the change of item 1 (Tonnage dump-ring kills now play `tonnage_wave` instead of the
generic bullet fall; Dent kills play `dent_shove`) is not readable at 32 px/m in them, and the
Tonnage clip is 12 s. Deliver, per ghost, a **64 px/m** clip centred on a kill tick, main
`71ef7a745` | `c81235e33` (item 1 rows; for Dent, use `c81235e33` so the shove change does not
mix in), same seed and ticks, half speed allowed (`setpts=2.0*PTS`), 10-20 s: Tonnage first
(`k1-tonnage-64ppm-main-vs-head.mp4`, seed 3 deploy at tick 1227 or 1708: 8 and 9 kills), then Dent
(`k1-dent-64ppm-main-vs-head.mp4`, seed 3, tick 253/734/1249), then Ohm and Kerf HEAD only. The
closeup scene is `res://dev/ghost_n31/ghost_n31_take_closeup.tscn` (read its header; it follows a
tick window `--from`). Then re-cut the 32 px/m Tonnage film to 15-25 s centred on the dump at 1708
(`--from=1500`). For each clip make a 6-frame contact sheet from kill tick -5 to +40, Read it, and
write in `evidence/n32/ghost/08-closeups.md` what differs between the sides (body motion,
direction, blood, hat) in one honest sentence per ghost. Temp worktrees: `build/n32/wt-main`,
`build/n32/wt-head` (DLLs from `project/native/bin/`, the git-ignored `project/override.cfg`, one
import each; remove both at the end). Rules as in brief 07 (APPDATA, GODOT_BIN, lane lock,
`--position 0,1440`, per-path commits, prefix `n32 ghost 08:`, no product code). Report
`evidence/n32/ghost/08-report.md`, then END.

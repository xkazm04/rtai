# n32 ghost call 04: ghost kills in real gauntlet play, filmed (item 1 evidence tail)

Worktree: `C:\Users\kazda\kiro\gtai-wt\n25-yard` (branch `n32-ghost`). Launch time and hard stop
are in the director's prompt (hard stop = launch + 50 min). Never end uncommitted.

## Goal
The owner judges by films. Item 1 ("ghost kills play their own deaths in the gauntlet") needs: per
ghost (Tonnage, Ohm, Kerf, Dent) one take of **real gauntlet play** (`--pick-view`, wheel controls
= the default, 32 px/m, tilt 70, 1920x1080, 60 fps) where that ghost's deploy kills cops on a real
cluster, **main `71ef7a745` | HEAD** at the same seed, and a 64 px/m clip of each death.
Read `evidence/n32/ghost/01-report.md` and `01-kill-styles-*.md` first (call 01's result: which
rows now play; on main Tonnage/Ohm/Kerf already played their rows, Dent fell generic).

## Recipe (proven in n31, `evidence/n31/ghost/take-drop.md`)
Scene `res://dev/ghost_n31/ghost_n31_take.tscn` (`--form=<tonnage|ohm|dent|kerf>`, `--deploys=<abs
json>` logs every release with tick, hits, kills; `--fit=relaxed`, `--from=<tick>`), closeup
`ghost_n31_take_closeup.tscn` at 64 px/m. Flags `--seed --bot=average --pick=greedy
--controls=wheel --waves=3 --pick-view`. Find, per form, a seed in 1-10 where a deploy kills 2+
(headless first, one Godot per run, `node tools/dev/run.mjs`), then film windowed:
`--rendering-driver d3d12 --windowed --position 0,1440 --resolution 1920x1080 --fixed-fps 60
--write-movie <avi> --quit-after <n>`. Before = a temp worktree at `71ef7a745` under
`build/n32/wt-main` (`git worktree add`; it needs the native DLLs: copy `project/bin/*.dll` from this
worktree if the films say the extension is missing; remove the worktree after). Clips 15-40 s
(check with `ffprobe`), side by side labelled "main 71ef7a7" | "n32 ghost <sha>" via ffmpeg hstack.

Output to `C:\Users\kazda\kiro\gtai-masters\n32\ghost\` (films and stills only, no scripts):
`k1-dent-main-vs-head-32ppm.mp4` first (the one that changed), then `k1-<form>-head-32ppm.mp4` for
tonnage, ohm, kerf (HEAD only is fine when the 01 table shows main already plays the row - say so
in the note), and `k1-<form>-64ppm.mp4` (half speed allowed, `setpts=2.0*PTS`). Write/extend
`frames.json` there: `[{ "file", "title", "ppm", "before", "note" }]`, best first. LOOK at a mid
frame of every clip (extract a png with ffmpeg and Read it) and write in `note` what is on screen.
Write `evidence/n32/ghost/04-takes.md` (seed, ticks, deploy rows, clip times, ffprobe lengths, and
one honest sentence per ghost: what a player now sees when that ghost kills).

## Rules
- `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ghost`,
  `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
- Lane Godot lock `build/n32/godot.lock` (exclusive create with tag 04 + pid; poll 20 s; delete
  after each run). One Godot at a time. Never kill processes by name.
- If a scene needs a flag change, the only files you may edit are under `project/dev/ghost_n32/`
  (copy the n31 scene there). Commit `evidence/n32/ghost/04-takes.md` and any dev file (staged per
  path, `git commit -- <paths>`, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`).
  No stash, `add -A/./-u`, amend, rebase, reset --hard. Lint your own edits.
- Allowlist: `project/dev/ghost_n32/**`, `evidence/n32/ghost/04-*`, the masters folder above,
  `build/n32/**`. Anything else: stop and report a NEED.

## Report
`evidence/n32/ghost/04-report.md`: files, commits, commands, clip list with lengths, what you could
not do. Then END.

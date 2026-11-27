# n32 ghost call 06: Kerf's lock jump in real gauntlet play (item 2 evidence)

Worktree: `C:\Users\kazda\kiro\gtai-wt\n25-yard` (branch `n32-ghost`). Launch time and hard stop
in the director's prompt (hard stop = launch + 50 min). Never end uncommitted.

## Goal (owner: "Kerf shows when its lock jumps")
Call 02 built the view (`KerfLockJump`, `kerf_sight_line.gd`; commits 0d698368a, c772bc70d;
`docs/decisions.md` "ghost n32 02"). The lab stills had no cops drawn. Now prove it where the
owner plays: the gauntlet, `--pick-view`, wheel controls (default), 32 px/m, tilt 70, 1920x1080.
Bar: **a take holding 10 relocks** (lock broken in the wind-up or at the cut and a second foe cut),
from which a viewer marks every relock from the frames alone; main `71ef7a745` | HEAD at the same
seed for at least 3 of them.

## Recipe
`res://dev/ghost_n31/ghost_n31_take.tscn -- --form=kerf --fit=relaxed --seed=<n> --bot=average
--pick=greedy --controls=wheel --waves=<n> --pick-view --deploys=<abs json>` (read its header in
`project/dev/ghost_n31/ghost_n31_take.gd`; its `--deploys` rows come from GhostN31Strike: check they
carry `broke` / `relocked` from `KerfDrop`; if not, copy the scene into `project/dev/ghost_n32/`
and log them there). Relocks are rare in play (n31: ~6 lock-killed in 60 drops), so: headless
scan seeds 1-30 (one Godot process per batch if the scene allows; else short runs) and list every
drop with `relocked` true or a break; pick the seeds that hold the most. Film windowed
(`--rendering-driver d3d12 --windowed --position 0,1440 --resolution 1920x1080 --fixed-fps 60
--write-movie <avi> --quit-after <n>`, `--from=<tick>` to start near the deploys), cut each
relock as a 3 s window (break tick - 60 .. cut + 60) and concatenate to one reel of 10 relocks
`k2-kerf-relock-reel-head-32ppm.mp4` (labels per window: seed, tick), plus a main | HEAD hstack
`k2-kerf-relock-main-vs-head-32ppm.mp4` of 3 windows (before = temp worktree at `71ef7a745` in
`build/n32/wt-main`, copy `project/bin/*.dll` if needed, remove after), and one 64 px/m clip
(`ghost_n31_take_closeup.tscn`) of one relock at half speed. Make a contact sheet per window (the
6 frames break-1, break+2, +4, +7, +11, cut) and LOOK at it (Read the png): write per window
whether the jump is visible in the frames (yes/no and why). If the brackets do not read in a
crowd at 32 px/m (too thin, hidden), say exactly why with the frame; do not change product code.

Output: films to `C:\Users\kazda\kiro\gtai-masters\n32\ghost\` (append entries to `frames.json`
there, keep valid JSON, best first is the director's call: append), sheets + table
`evidence/n32/ghost/06-relock-take.md` (seed, break tick, cut tick, broke reason, old/new target
distance, visible y/n), commit it (and any `project/dev/ghost_n32/` file).

## Rules
- `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ghost`,
  `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
- Lane Godot lock `build/n32/godot.lock` (exclusive create with tag 06 + pid; poll 20 s while held
  by another tag; delete after each run). One Godot at a time. Never kill by name.
- Allowlist: `project/dev/ghost_n32/kerf_take*` (new), `evidence/n32/ghost/06-*`, masters folder,
  `build/n32/**`. Anything else: stop and report a NEED.
- Commit per path (`git commit -- <paths>`), message ends
  `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. No stash, `add -A/./-u`, amend,
  rebase, reset --hard. Lint your own edits.

## Report
`evidence/n32/ghost/06-report.md`. Then END.

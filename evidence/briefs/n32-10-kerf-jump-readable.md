# n32 ghost call 10: make Kerf's lock jump readable in a claw fight (item 2, second pass)

Worktree `C:\Users\kazda\kiro\gtai-wt\n25-yard` (branch `n32-ghost`). Launch and hard stop in the
director's prompt (about 45 min). Commit each part when its check passes; never end uncommitted.

## Why (read `evidence/n32/ghost/06-relock-take.md`, section "Filmed windows", and look at
`evidence/n32/ghost/06-sheets/s29a-crop-sheet.png`, `s20-crop-sheet.png`)
Call 02's view (`project/features/souls/kerf_lock_jump.gd`, `kerf_sight_line.gd`, decision "ghost n32
02") was filmed in 14 real relocks (call 06b). It reads in open space (wall breaks, far targets) and
NOT in the common case: Rivet's claw killed the locked cop at <= 1.5 m (7 of 11). Three causes seen in
the frames:
1. The brackets are 1-2 px white open arcs: the same colour, weight and shape as the claw swing arcs
   on the same cop, so the eye cannot tell a lock bracket from a swing.
2. The window is short: the old target dies 4-13 ticks before the cut, and the brackets' 7-tick
   travel mostly happens under the ghost sprite; in s20 / s01 the sight line simply VANISHES at the
   death frame and the ghost appears at the new cop: "line, then no line", no jump seen.
3. At claw range the sight line has no length and lies under Rivet and the body.

## Change (view only: which target is picked must not change; read the files first, ask yourself
which node draws what and its z order)
- A **redirect mark that outlives the cut**: when a broken lock relocks, draw a teal (souls) streak
  from the old lock spot to the new target, starting at the break tick and held until cut + 18 ticks
  (about 0.3 s after the ghost lands), fading out; at least 3 px wide at 32 px/m (scale with ppm), an
  arrow head or a chevron at the new end, drawn ABOVE bodies and above the Kerf ghost sprite. The
  colour law: teal is souls only (Kerf is a soul: allowed); no red, no vermilion.
- **Brackets distinct from claw arcs**: corner brackets (four L ticks, a square-ish frame) instead of
  open arcs, at least 3 px at 32 px/m, teal or white with a dark outline, above bodies.
- **The sight line swings, not vanishes**: from the break, the line's far end travels to the new
  target with the brackets (same easing) instead of disappearing; at claw range keep its 0.6 m minimum
  and draw it above Rivet.
Keep each new value one const (tick counts, widths, colour) and write one `DECISION` line in
`docs/decisions.md` (ghost n32 10, what changed and why, the frames that showed it). Update or add
unit tests next to `project/tests/unit/test_kerf_lock_jump.gd` / the sight line's test for every new
rule (the redirect lasts until cut + 18, the line end travels, brackets above bodies by z or draw
order). Lint and format your own edit (`node tools/lint/lint.mjs`), `node tools/tests/run_unit.mjs
--changed`, `node tools/gate/quick.mjs` before the commit.

## Prove it (the same 14 windows, before = 06b's reel)
Re-film with call 06b's recipe (`evidence/n32/ghost/06b-report.md`, scratch in `build/n32/s06b/`:
reuse its scripts, scene `res://dev/ghost_n32/kerf_take.tscn`, same seeds and `--from` ticks) at least
s29a, s29b, s32, s42, s51, s58 (the claw-range windows that failed) plus s20 and s08, from a temp
worktree at your commit (`build/n32/wt10-head`, DLLs from `project/native/bin/`, the git-ignored
`project/override.cfg` copied the way 06b did, one `--import`, remove it at the end). Crop sheets
the same six frames; Read each yourself and fill a table in `evidence/n32/ghost/10-jump-readable.md`:
window | readable before (06b) | readable now | why. Bar: a viewer marks the relock from the frames
in every window (8/8). Hstack 06b | now for s29a and s20 to
`C:\Users\kazda\kiro\gtai-masters\n32\ghost\k2-kerf-relock-06b-vs-10-32ppm.mp4`, and a new reel
`k2-kerf-relock-reel-10-32ppm.mp4` (append valid entries to that folder's `frames.json`).
Then `node tools/mutate/mutate.mjs --file=project/features/souls/kerf_lock_jump.gd --max=8
--tests=test_kerf_lock_jump` (quote the score; pin survivors if time).

## Rules
`export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ghost`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
Lane Godot lock `build/n32/godot.lock` (exclusive create "10 <pid>", poll 20 s, delete after each
Godot run, never across a mutate batch). Windowed only at `--position 0,1440`. Free only your PIDs.
Allowlist: `project/features/souls/kerf_lock_jump.gd`, `kerf_sight_line.gd`, the Kerf view file that
owns them (`kerf_view.gd` or whichever adds them: read first) and a new `kerf_redirect_mark.gd` (+
`.uid`), their unit tests, `docs/decisions.md` (one line), `evidence/n32/ghost/10-*`, masters folder,
`build/n32/wt10-*`, `build/n32/s10/**`. Any other path: stop and report a NEED. Commit per path
`git commit -m "..." -- <paths>`, prefix `n32 ghost 10:`, end with
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. No stash, add -A/./-u, amend, rebase,
reset --hard, --no-verify (hook ~12 min; if it fails on `kill_reel_*.break.test.mjs`, one Godot
`--import` then commit again). Fix lint and format findings in your own edit and go on.
Report `evidence/n32/ghost/10-report.md`, commit, then END.

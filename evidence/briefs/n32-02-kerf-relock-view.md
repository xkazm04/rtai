# n32 ghost call 02: Kerf shows when its lock jumps (view only)

Worktree: `C:\Users\kazda\kiro\gtai-wt\n25-yard` (branch `n32-ghost`). Launched 00:17.
**First commit by 00:50. Hard stop 01:15: commit what passes, write your report to
`evidence/n32/ghost/02-report.md`, and END.** Never end with an uncommitted change or a commit
still in the pre-commit hook (budget ~12 min for the hook).

## Goal (owner, verbatim): "Kerf shows when its lock jumps"

Today (read first, confirm the cause before you change anything, and write the cause in your
report): Kerf's drop deploy locks a target on the press (`project/features/souls/kerf_drop.gd`
`lock`, picker `GhostDeploySpot.kerf_target`). Through the 0.2 s wind-up `KerfSightLine`
(`kerf_sight_line.gd`) draws a teal beam to `ghost.dump.kerf.target` with white lock brackets
(`kerf_view.gd` `_sight`, brackets at the cut line's ends). When the locked cop dies first (most
often Rivet's own claw), `show_for` hides everything (`foe.alive()` false), and on the cut tick
`KerfDrop.cut_target` re-picks (`relock nearest`: `kerf_target(stage, aim_spot, aim, attacks)`)
and Kerf cuts someone else **with no sign on screen**. Also: at ~1 m range the beam is hidden
under the body (it ends `radius + GAP_M` short and is drawn below the body cards).

## What to build (view only: no sim state, no digest moves)

1. While the lock is broken in the wind-up (target dead / out of range / behind a wall: mirror
   `KerfDrop._broken`), the view previews the pick the cut WILL make - call the same picker with
   the same arguments the cut uses, read-only (check `kerf_target` has no side effects and draws no
   RNG; if it does, stop and report). The **brackets travel** from the old body to the new body
   over `TRAVEL_TICKS` (pick 6-8 ticks, ease-out; a short travel, not a cut), the beam swings with
   them, and on arrival the brackets flash once (scale 1.3 -> 1.0 over 4 ticks). If the preview is
   null, the brackets shrink to nothing over the same ticks (the cue that the cut will whiff; the
   refusal cue on the chip already exists). Also cover a relock that first happens on the cut tick
   (`kerf.relocked` true): same travel, drawn from the lost body (`kerf.lost`).
2. The beam and brackets draw **over** the bodies at short range (z-index / draw order above the
   cast cards for the wind-up only), and at <= 1.5 m the beam still shows at least 0.6 m of line
   (shorten `START_M` / gap adaptively).
3. Colours: teal only for the soul's beam (as now), brackets white/ink as now. No red, no vermilion.
   Write the values you chose (ticks, scale, z) in one `DECISION` line (below).

## Acceptance (numbers)
- `which target is cut` unchanged: run the replay/scenario subset that covers ghosts
  (`node tools/tests/run_unit.mjs --changed`, plus any `test_kerf*` / `test_ghost*` unit and
  integration files by `--select=`) - all green, no digest re-pinned.
- A unit test of the view state: given a broken lock and a preview target, the bracket centre at
  tick 0 is the old body, at `TRAVEL_TICKS` the new body, monotonic in between; null preview ->
  bracket scale 0 at `TRAVEL_TICKS`.
- A 64 px/m still pair (main | HEAD, same tick: a broken-lock wind-up tick mid-travel) made with
  the n31 Kerf probe `project/dev/ghost_n31/ghost_n31_kerf_beats.tscn` (copy it into
  `project/dev/ghost_n32/` if you need a variant that kills the lock in the wind-up; render
  "main" from a temp worktree at `71ef7a745` via `git worktree add` under `build/n32/wt-main`,
  remove it after) through `node tools/dev/run.mjs` with `--rendering-driver d3d12
  --position 0,1440`. Save to `evidence/n32/ghost/02-relock-main.png` / `02-relock-head.png`
  and LOOK at both (Read the png) before committing: the jump must be visible in the head still.

## Shared-tree rules
- `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ghost` and
  `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
- Builder 01 (tag 01) shares this worktree. Lane Godot lock: before ANY Godot launch create
  `build/n32/godot.lock` exclusively (`set -C; echo "02 $$" > build/n32/godot.lock`), poll every
  20 s while another tag holds it, delete it right after your run. Do code first; your first
  Godot run will likely wait for 01's import.
- `docs/decisions.md`: builder 01 owns it until its commit. Append your ONE line
  `- [2026-11-27] DECISION ghost n32 02: ...` only when `git diff docs/decisions.md` is empty
  (01 committed); if it never empties by 01:05, put the line in your report instead.
- Checks: `node tools/lint/lint.mjs`, `node tools/godot/check.mjs <files>`, the tests above. Fix
  lint and format findings in your own edit and go on. After the code commit:
  `node tools/mutate/mutate.mjs --file=<your main changed .gd> --max=20 --lines=<changed lines>
  --tests=<your test basenames>` and quote killed/(killed+survived).
- Commit staged per path (`git commit -- <paths>`), message ends with
  `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. No stash, `add -A/./-u`, amend,
  rebase, reset --hard. Typed GDScript, <= 200 lines per file (300 hard), functions <= 40 lines,
  <= 5 params, `Log` not `print`. Commit `.uid` with every new `.gd`.

## Owned files (allowlist; any other path: stop and report a NEED)
`project/features/souls/kerf_sight_line.gd`, `kerf_view.gd`, `kerf_drop_beats.gd`, a new
`project/features/souls/kerf_lock_jump.gd` (+ `.uid`), new tests
`project/tests/unit/test_kerf_lock_jump.gd`, `project/dev/ghost_n32/kerf_*` (new),
`evidence/n32/ghost/02-*`, one line of `docs/decisions.md`. Forbidden: `kerf_drop.gd` sim logic,
`ghost_deploy_spot.gd` logic, `signature_kills.json` (builder 01), `project/dev/gauntlet/**`,
combat ai/squad, any other lane's files.

## Report (evidence/n32/ghost/02-report.md)
Cause, files, commits (sha), commands with their last lines, the still paths, mutate score, what
you could not do. Then END.

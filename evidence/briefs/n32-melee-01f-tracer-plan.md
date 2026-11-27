# n32 melee 01f: make the enemy round drawing testable (shot_draw.gd tracer plan), pin it

Hard stop: report and END **30 minutes after you start** (run `date +%H:%M` first, write the stop time down).
Commit by minute 20 (the pre-commit hook can take ~10 min; never end with a commit in the hook).
Worktree `C:\Users\kazda\kiro\gtai-wt\n23-street`, branch `n32-melee`. Read `AGENTS.md` first; `STANDARDS.md` binds.

## Why
Mutate on `project/features/combat/shot_draw.gd` (lines of commits 596ab6dd2 + d256cf28a, tests
test_enemy_round_look + test_shot_draw_look) scored 40 % = 4/10 (log `build/n32/mutate/shot_draw.txt`). Every
survivor sits in `tracer()`'s per-weapon branch (about :111 the look gate, :113, :115, :123 the head-dot circle add
and its radius `widths.y + 1.0`): it draws straight to the RenderingServer, so no test sees it.

## Deliver
1. Split `tracer()` into a pure static plan function (on `ShotDraw` or on the look class, whichever owns the look)
   that returns a typed plan (a small RefCounted or a Dictionary: tail, head, widths, colours, dot yes/no, dot
   radius, whatever the branch decides) plus the thin canvas calls that draw the plan. No behaviour change: the same
   pixels for every round kind (pistol, rifle, cannon, the player's rounds).
2. Pin the plan in `project/tests/unit/test_shot_draw_look.gd` (extend it; or a new `test_shot_draw_plan.gd` + its
   Godot-made `.uid`, never hand-written): per kind, the gate (which look branch is taken), tail/head after the muzzle
   clamp, both widths, the dot and its radius, so each of the survivors above would fail a test.
3. `node tools/tests/run_unit.mjs --select=test_shot_draw_look,test_enemy_round_look[,test_shot_draw_plan]`
   (green), `node tools/lint/lint.mjs` (green), commit (stage per path, `git commit -- <paths>`).
4. Do NOT run mutate (the director runs it). Say which lines the plan now covers.

## Rules
- `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` and
  `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/melee` before every Godot run. Builder 01e films in this lane
  meanwhile and its tools hold the lane lock `build/n31/godot.lock` for long stretches. Your unit run (and any
  `--import` for a new `.uid`) goes under that lock: create it exclusively as `01f <pid> <HH:MM>` when it is free,
  remove it in a trap right after; while 01e's tool holds it, WAIT (poll every 30 s); never remove a live lock.
  A lock whose pid is dead (`tasklist /FI "PID eq <pid>"`) and older than 10 min may be removed.
  Note: 01e renders from temp worktrees at fixed revs, so your edit does not change its films.
- **Allowlist**: `project/features/combat/shot_draw.gd`, the look class file it uses (`enemy_round_look.gd`; check the
  path), `project/tests/unit/test_shot_draw_look.gd`, `project/tests/unit/test_enemy_round_look.gd`,
  `project/tests/unit/test_shot_draw_plan.gd(.uid)`. Anything else: stop and report a NEED. Forbidden: other lanes'
  files (`features/combat/ai/**`, `features/combat/squad/**`, `tools/gauntlet/**`, `features/souls/**`),
  `tools/melee/**` (01e), `docs/decisions.md`, `JOURNAL.md`, `REPORT.md`.
- No `git add -A/./-u`, no stash, no amend, no rebase, no reset --hard, no push, never `--no-verify`.
- Typed GDScript, files <= 300 lines (aim 200), functions <= 40 lines, <= 5 params. Fix lint and format findings in
  your own edit and go on.

## End with a report
Commit sha, the plan's shape, which survivor lines are now covered by which assertion, tests run + results. Then END.

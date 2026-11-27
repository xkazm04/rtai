# n32 melee 01d: the rifle tracer starts at the muzzle, and shot_draw's new lines are pinned

Hard stop: report and END **30 minutes after you start** (write it down from `date +%H:%M`); commit by minute 20.
Worktree `C:\Users\kazda\kiro\gtai-wt\n23-street`, branch `n32-melee`. Read `AGENTS.md`; `STANDARDS.md` binds.

## The fault (director's read of 596ab6dd2)
`project/features/combat/shot_draw.gd` `tracer()`: for a per-weapon look it sets `tail = head - dir * look.length_m`
with no clamp, so the rifle's 1.5 m tracer (and the pistol's 0.45 m) draws BACK past the muzzle through the
shooter for the first ticks after the shot. Clamp the tail to the round's start: the length drawn is
`minf(look.length_m, s.origin.distance_to(head))` (check `s.origin` is set for enemy rounds:
`FoeAttacks.equip_round` sets it). No other weapon's drawing changes.

## Deliver
1. The clamp, plus GUT tests in `project/tests/unit/test_enemy_round_look.gd` (or a new `test_shot_draw_look.gd`)
   that pin: a rifle round 0.4 m out draws a 0.4 m streak (not 1.5), at 3 m out 1.5 m; the pistol 0.45 m; the
   head dot only on the pistol; widths 9/5 and 4/2; a cannon round keeps the size look. Test the geometry through
   a pure helper (e.g. `EnemyRoundLook.streak(look, head, origin, dir) -> PackedVector2Array` or similar) so it is
   testable without a canvas.
2. `node tools/tests/run_unit.mjs --select=test_enemy_round_look,test_shot_draw`, `node tools/lint/lint.mjs`,
   commit (stage per path).
3. NO mutate in this call (the director runs it after the lane's renders: one Godot per lane). Commit
   message must contain the words "rifle tail" (builder 01c waits on `git log` for them).

## Rules
- `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/melee` before every Godot run. Lane lock
  `build/n31/godot.lock` (`01d <pid> <HH:MM>`, exclusive create; wait while another tag holds it < 30 min; remove
  only yours, in a trap so it goes even on failure; a lock whose pid is dead (check `tasklist /FI "PID eq <pid>"`) and
  older than 10 min may be removed; the test runner and mutate launch Godot: hold the lock around
  them). Never kill a process you did not start.
- **Allowlist**: `project/features/combat/shot_draw.gd`, `project/features/combat/enemy_round_look.gd`,
  `project/features/combat/enemy_muzzle_art.gd`, `project/tests/unit/test_enemy_round_look.gd`, a new
  `project/tests/unit/test_shot_draw_look.gd` (+ `.uid`). Anything else: stop and report a NEED.
- No `git add -A/./-u`, no stash, no amend, no rebase, no reset --hard, no push, never `--no-verify`.
- Fix lint and format findings in your own edit and go on.

## End with a report
Commit sha, tests run, mutate score + survivors. Then END.

# n32 ghost call 11: pin the mutate survivors of tonight's two changed files

Worktree `C:\Users\kazda\kiro\gtai-wt\n25-yard` (branch `n32-ghost`). Launch 05:10. Part A committed by
05:35, everything committed by 05:55, hard stop 06:00 (report and END). The lane's final gate takes the
Godot from 06:15: nothing of yours may run after 06:00. Never end uncommitted.

## Part A: `kerf_redirect_mark.gd` draw guard (call 10c's mutate: 4/8, three survivors on line 51)
`project/features/souls/kerf_redirect_mark.gd` `draw_streak()` starts with
`if alpha <= 0.0 or from.is_equal_approx(to): return`; no test reaches it (the draw needs a canvas).
Factor the guard into `static func draws(from: Vector2, to: Vector2, alpha: float) -> bool` (true when
the streak is drawn) and call it from `draw_streak` (`if not draws(from, to, alpha): return`). No
behaviour change. Tests in `project/tests/unit/test_kerf_redirect_mark.gd`: alpha 0 -> false, alpha -0.1
-> false, alpha 0.01 with a 2 m pair -> true, equal points -> false, points 0.001 m apart with alpha 1
-> true (or whatever `is_equal_approx` really does at that distance: read it, pin the truth). Checks:
`node tools/godot/check.mjs res://features/souls/kerf_redirect_mark.gd`,
`node tools/tests/run_unit.mjs --select=test_kerf_redirect_mark,test_kerf_lock_jump`, lint (fix your own
findings), commit. Then `node tools/mutate/mutate.mjs --file=project/features/souls/kerf_redirect_mark.gd
--max=8 --tests=test_kerf_redirect_mark --lines=<the guard's line and the changed lines of 2923b7ad9>`;
quote killed/(killed+survived).

## Part B: `ghost_deploy_strike.gd` Dent shove (bf64624f5, lines ~165-172 at HEAD)
`node tools/mutate/mutate.mjs --file=project/features/souls/ghost_deploy_strike.gd --max=8
--lines=165-172 --tests=test_dent_drop,test_ghost_deploy_attacks` (check the line numbers against
`git diff 71ef7a745..HEAD -- project/features/souls/ghost_deploy_strike.gd` first). Quote the score.
For each survivor that is not equivalent, add one pinning test in `project/tests/unit/test_dent_drop.gd`
(read how its existing survivor pins from 64d69373c are built), run the select, commit. Do not change
`ghost_deploy_strike.gd` itself. If the first mutate is not done by 05:45, stop it and report the partial.

## Rules
`export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ghost`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
Lane Godot lock `build/n32/godot.lock` SHARED with call 07d (Dent films): exclusive create "11 <pid>"
around each Godot-launching command (check, unit, mutate: hold it for one mutate run, not across both),
poll 20 s while another tag holds it, delete yours after, never delete a lock not yours.
Allowlist: `project/features/souls/kerf_redirect_mark.gd`, `project/tests/unit/test_kerf_redirect_mark.gd`,
`project/tests/unit/test_dent_drop.gd`, `evidence/n32/ghost/11-*`. Anything else: stop, NEED in the
report. No `docs/decisions.md` line needed (no behaviour change). Other lanes' worktrees are forbidden;
another call (07d) writes `evidence/n32/ghost/07d-*`: never stage those. Commit per path
`git commit -m "n32 ghost 11: ..." -- <paths>`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. No stash, add -A/./-u, amend, rebase,
reset --hard, --no-verify (the hook can take ~12 min; if it fails on `kill_reel_*.break.test.mjs`, one
Godot `--import` under the lock, then commit again). Fix lint and format findings in your own edit and go
on. Report `evidence/n32/ghost/11-report.md` (commits, scores, survivors left and why), commit, END.

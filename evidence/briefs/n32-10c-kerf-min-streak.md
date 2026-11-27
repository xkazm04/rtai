# n32 ghost call 10c: a close Kerf relock still draws a readable arrow (one value)

Worktree `C:\Users\kazda\kiro\gtai-wt\n25-yard` (branch `n32-ghost`). Launch 04:48, commit by 05:08,
hard stop 05:14 (report and END). Never end uncommitted: if the hook is still running at 05:14, say so.

Why: call 10b's re-film (`evidence/n32/ghost/10-jump-readable.md`, sheet `10-sheets/s42-crop-sheet.png`)
reads 6/8 relocks; s42 is only partly readable because the lost cop and the new one are both within
~1 m of Rivet, so the teal redirect streak is a short stub under the brackets.

Change (view only; which target is picked must not change): in
`project/features/souls/kerf_redirect_mark.gd` add `const MIN_STREAK_M: float = 0.8`; in
`draw_streak`, when `from.distance_to(to) < MIN_STREAK_M`, start the streak at
`to - dir * MIN_STREAK_M` instead of `from + dir * START_M` (the arrow keeps its direction and its tip
on the new target, and is at least 0.8 m long = 25.6 px at 32 px/m). Keep the early return for a
zero-length pair (`from == to`: nothing to point along). Factor the start point into a small static
function (e.g. `streak_start(from, to) -> Vector2`) so a unit test can pin it without a canvas.
Tests in `project/tests/unit/test_kerf_redirect_mark.gd`: a far pair (2 m) starts at from + dir*START_M;
a close pair (0.3 m) starts 0.8 m behind the tip along the same direction; length >= MIN_STREAK_M for
every pair with distance > 0. Append one line to `docs/decisions.md` (date 2026-11-27, `DECISION ghost
n32 10c: Kerf redirect streak min length 0.8 m ... s42 frames ... rejected: a longer chevron`).

Checks: `node tools/lint/lint.mjs` (fix your own findings), `node tools/godot/check.mjs
res://features/souls/kerf_redirect_mark.gd`, `node tools/tests/run_unit.mjs
--select=test_kerf_redirect_mark,test_kerf_lock_jump,test_kerf_sight_line` (whichever exist), then commit.
If time remains before 05:05: `node tools/mutate/mutate.mjs --file=project/features/souls/kerf_redirect_mark.gd
--max=8 --tests=test_kerf_redirect_mark --lines=<your changed lines>` and quote the score; do not start it later.

Rules: `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ghost`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
Lane Godot lock `build/n32/godot.lock` SHARED with call 09b (frame cost films): exclusive create
"10c <pid>" around each Godot-launching command (tests, check, mutate), poll 20 s while another tag
holds it, delete yours after, never delete a lock not yours. Allowlist:
`project/features/souls/kerf_redirect_mark.gd`, `project/tests/unit/test_kerf_redirect_mark.gd`,
`docs/decisions.md` (one line), `evidence/n32/ghost/10c-*`. Anything else: stop, NEED in the report.
Commit per path `git commit -m "n32 ghost 10c: ..." -- <paths>`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. No stash, add -A/./-u, amend, rebase,
reset --hard, --no-verify (hook up to ~12 min; if it fails on `kill_reel_*.break.test.mjs`, one Godot
`--import` under the lock, then commit again). Report `evidence/n32/ghost/10c-report.md`, commit, END.

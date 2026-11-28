# Brief a4 (foes n33): land the staged probe + claw art, then the `--foe-sig` frame + thug charge

You work in `C:\Users\kazda\kiro\gtai-wt\n23-prologue` (branch `n33-foes`). Read `AGENTS.md`. Hard stop 70
minutes after launch: report and END. Before every Godot or hook run:
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
Never `--no-verify`. Commit with a pathspec only (`git commit -m "..." -- <paths>`), never amend/rebase/stash/
`add -A`/reset. If `.git` index.lock exists, check with `Get-Process git` whether a live git process of
this worktree holds it before you remove it (a dead holder's lock may go; a live one: wait).

## Part 1 (first 25 minutes): land what a2 left staged

a2 (previous call) staged the per-kind probe and left the claw art unstaged; its commit died in the hook:
`tool-tests` failed on `tools/merge/morning_run.break.test.mjs:134` ("keeps partial writes and returns the
timeout diagnostic", a timing test that fails under machine load; not ours) and two `tools/merge/clash.test.mjs`
cases that failed only because a2 had set an env var to limit sibling checks (do not set such env vars).
The hook runs tool-tests only when a staged path is under `tools/` or read by a tool test
(`tools/lint/scope.mjs`). So split:
1. Commit A: `project/dev/foes_n33/**` + `evidence/n33/foes/item1/**` (the probe + base/parity evidence).
   If the debt ratchet fails without `tools/debt/baseline.json`, include it (that may turn tool-tests on).
2. Commit B: `tools/gauntlet/kinds.mjs`, `kinds_agg.mjs`, `kinds_agg.test.mjs` (+ baseline if not in A).
   If tool-tests fail ONLY on `morning_run.break.test.mjs:134` (and clash cases pass without env tweaks),
   re-run the hook once; if it fails the same way twice, leave B staged, write the exact failure in your
   report as `NEED director: morning_run.break.test.mjs:134 flakes under load, blocks every tools/ commit`,
   and go on to Part 2.
3. Commit C: the claw art `project/features/characters/art/view/p70/robot_thug_attack.png`,
   `.../p55/robot_thug_attack.png`, `tools/art/claw_width.py`, `tools/art/claw_splice.py`,
   `evidence/n33/foes/item2/**`. (A Godot `--import` first if the hook needs imports.) If tools/ in it
   triggers the same flaky failure, commit the two PNGs + evidence alone and leave the two .py staged.

## Part 2: the signature frame + robot thug charge

Do brief `evidence/briefs/b6-sig-frame-charge.md` (read it fully) with these changes:
- Work in THIS worktree (`n23-prologue`, branch `n33-foes`), not `n33-foes-sig`; skip its step 0
  (this worktree is ready) and its merge step.
- `--foe-sig=none` must be bit-identical to today (its parity check). This matters more than before: the
  remaining base seeds 4-20 will be measured later on this build with `--foe-sig=none`.
- Its hard stop is replaced by yours (70 minutes from launch for both parts). If Part 2 cannot finish,
  commit the frame alone (with its parity check) and say what is left.

## End

Report: every commit hash and what it holds, what stayed staged and why, the parity result, the unit
line, mutate score, NEEDs. END.

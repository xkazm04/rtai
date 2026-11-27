# Brief b5 (n32 foes item 2, part 3): a holder that does not walk back ends its blind at once

Builder sub-agent in `C:\Users\kazda\kiro\gtai-wt\n23-prologue` (branch `n32-foes`). Launched ~02:09. Commit the lever by 02:30. Hard stop 02:45: report and END. `git commit -- <paths>`, never amend/rebase/stash/`add -A`/`reset --hard`. Every Godot shell: `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/foes GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot at a time under `build/n31/godot.lock` (`build/n32/b3-locked.mjs`; never delete a lock that is not yours). Fix lint and format findings in your own edit and go on. Never end with uncommitted work or a commit in the pre-commit hook (~10 min).

## Why
b3 (`f95f3339f`, `evidence/n32/foes/walks/walks.md`): under `--foe-cover=sticky` a token holder whose peek ended walks back to its hide only within `SquadCoverHold.RETURN_M` 3 m, else strafes. The cover-walk share fell 31.7 -> 9.2 % (seeds 3+7), but idle rose 41.7 -> 45.4 % and firing fell 1.14 -> 0.95/s, because the blind (`_return_until = tick + BLIND_LIMIT`, 6 s, `available()` refuses a token while it runs) only ends early when the cop reaches its hide (`_update_peek`: within 0.45 m -> `tick + PLAN_TICKS`). A strafing cop never reaches it, so it sits out the whole 6 s.

## Part 1 (commit 1, by 02:30): the lever
Under sticky only, when `SquadCoverHold.walks_back` is false at the plan, end the blind the way arriving does: `_return_until = mini(_return_until, tick + SquadCoverHold.REST_TICKS)` with a new const `REST_TICKS: int = 12` (one value; = PLAN_TICKS today). Legacy bit for bit (run `node tools/gauntlet/waiting.mjs --profiles=average --seeds=1 --seed0=3 --waves=4 --tag=b5 --out=build/n32/b5-legacy-s3` and compare its `runs/*.result.json` with `build/n32/b3-legacy-*-s3` from b3: identical, or say what differs). Unit test in `test_squad_cover_hold.gd`: sticky, a holder pushed 5 m from its hide is available for a token again within REST_TICKS + PLAN_TICKS ticks; legacy is not. `node tools/tests/run_unit.mjs --select=test_squad_cover_hold,test_arena_squad,test_foe_squad_map,test_squad_budget,test_squad_burst`; `node tools/lint/lint.mjs`. Commit.

## Part 2: a 2-seed check (commit 2: evidence)
Re-run b3's sticky seeds 3 and 7 (the same commands b3 used, `evidence/n32/foes/walks/tools/`), add a "part C" table to `evidence/n32/foes/walks/walks.md`: cover-walk share, TRAVEL share, idle, firing/s, damage w1-4, b3 before | b3 lever | b5. Commit.

## Part 3 (only if done before 02:40): land the probe
`git apply evidence/n32/foes/walks/probe.patch`, `node tools/godot/check.mjs` on the changed probe files, `node tools/debt/debt.mjs --update --accept-regression="n32 foes: cover-walk probe"`, commit the probe files + `.uid` + `tools/debt/baseline.json`.

## Allowlist
`project/features/combat/squad/squad_mind.gd`, `squad_cover_hold.gd`, `project/tests/unit/test_squad_cover_hold.gd`, `project/dev/foes_n31/**`, `tools/debt/baseline.json` (only via the debt tool, part 3), `evidence/n32/foes/walks/**`, `build/n32/**`. Anything else: stop and report a NEED. Not `enemies.json`, `docs/decisions.md`, `project/dev/gauntlet/**`, other worktrees.

## Report
Files, commits, the part C table, legacy identical or not, tests, what you could not do. END.

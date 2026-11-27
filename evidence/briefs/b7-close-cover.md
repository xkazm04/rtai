# Brief b7 (n32 foes item 2, part 4): a cop with a line in range never walks far to cover

Builder sub-agent in `C:\Users\kazda\kiro\gtai-wt\n23-prologue` (branch `n32-foes`). Times in the launch prompt (lever committed by launch + 20 min, hard stop launch + 40 min). `git commit -- <paths>`, never amend/rebase/stash/`add -A`/`reset --hard`. Every Godot shell: `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/foes GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot at a time under `build/n31/godot.lock` (`build/n32/b3-locked.mjs`; never delete a lock that is not yours). Fix lint and format findings in your own edit and go on. Never end with uncommitted work or a commit in the pre-commit hook (~10 min).

## Why
`evidence/n32/foes/walks/walks.md` parts A-C: the walk back to the hide after a peek was 86-92 % of the cover walks (b3 lever `RETURN_M` 3 m cut it); with the blind ended early (b5 `REST_TICKS`), the walks came back as fresh cover picks ~7 m away (`end_token` bucket 64 -> 760 ticks, median 7.1 m). The rule that serves the owner ("they walk instead of shoot"): **under sticky, a token-less cop that sees Rivet within attack_m takes a cover spot only if it is within `SquadCoverHold.TAKE_M` (one const, 3.0 m) of itself; else it strafes (FIGHT) where it is.** Out of range or without a line it may still walk to cover as today. Legacy bit for bit.

## Part 1 (commit 1): the lever
In `SquadMind._plan`'s `seek_cover` branch (or `EnemySenses.best_cover` via a max-distance argument, whichever keeps `_plan` <= 40 lines and the file <= 220): reject a spot farther than TAKE_M when sticky and `e.sees` and Rivet within `e.arch.attack_m`. Unit test in `test_squad_cover_hold.gd` (keep it under 220 lines; a new `test_squad_cover_take.gd` if not): sticky, in range with a line, the only box 6 m away -> strafing, no COVER; a box 2 m away -> COVER; legacy -> COVER for the 6 m box. `node tools/tests/run_unit.mjs --select=test_squad_cover_hold,test_squad_cover_take,test_arena_squad,test_foe_squad_map,test_squad_budget,test_squad_burst`; lint. Legacy identical: `waiting.mjs --profiles=average --seeds=1 --seed0=3 --waves=4 --tag=b7 --out=build/n32/b7-legacy-s3` vs `build/n32/b5-legacy-s3` result json (`cmp`). Commit.

## Part 2 (commit 2): the 2-seed check
b3's sticky seeds 3 and 7 (commands in `evidence/n32/foes/walks/tools/`); add part D to `walks.md`: cover-walk share, TRAVEL share, idle, firing/s, react p50/p90, damage w1-4, walks by start reason: b3 before | b3 lever | b5 | b7. Commit.

## Allowlist
`project/features/combat/squad/squad_mind.gd`, `squad_cover_hold.gd`, `project/features/combat/ai/enemy_senses.gd`, `project/tests/unit/test_squad_cover_hold.gd`, `project/tests/unit/test_squad_cover_take.gd` (new, + `.uid`), `project/dev/foes_n31/**`, `evidence/n32/foes/walks/**`, `build/n32/**`. Anything else: stop and report a NEED. Not `enemies.json`, `docs/decisions.md`, `project/dev/gauntlet/**`, other worktrees.

## Report
Files, commits, part D table, legacy identical or not, tests, what you could not do. END.

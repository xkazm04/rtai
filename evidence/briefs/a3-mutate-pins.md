# Brief a3 (foes n33, Astra): item 5 hygiene, pin the n32 mutate survivors, mutate enemy_weapon.gd

Wall clock: hard stop 60 minutes after you start; commit each finished part as soon as its checks pass,
the first commit by 25 minutes in. Report and END before the hard stop. Never end with work uncommitted.

## Why

Run n32 left two mutation survivors in the enemy cover/fire code and never mutated the enemy weapon file
that decides whether an enemy melee strike lands. A survivor is a line whose fault no test notices.

## Work, in order

1. Read `evidence/n32/foes/mutate.md` (the survivors and the commands used) and `tools/mutate/README.md`.
2. `project/features/combat/ai/squad_fire_flags.gd` line ~22 (the `--foe-gun-damage` parse: `dmg.size() == 2`
   and the float checks) and `project/features/combat/squad/squad_cover_hold.gd` line ~27 (the reason
   bookkeeping `last` / `events`, or whatever the n32 survivor line actually is: check by line content,
   lines may have shifted): add the smallest unit tests (in the files' existing test files under
   `project/tests/unit/`, or a new `test_<thing>.gd`) that fail on the surviving mutation. Then re-run
   mutate on each file with the test subset and quote killed/(killed+survived):
   `node tools/mutate/mutate.mjs --file=<project-relative .gd> --max=20 --tests=<basenames>`.
3. `project/features/combat/ai/enemy_weapon.gd` (63 lines; `strikes` = the n32 capsule hit by the drawn
   weapon volume): `node tools/mutate/mutate.mjs --file=features/combat/ai/enemy_weapon.gd --max=20
   --tests=<the tests that name EnemyWeapon: find them with node tools/tests/test_map.mjs
   project/features/combat/ai/enemy_weapon.gd>`. Pin every survivor that is a real behaviour (a test
   that fails on it); an equivalent mutant (no behaviour change) is listed with one line why.
4. Write `evidence/n33/foes/item5/mutate.md`: per file, the command, the score before and after your
   tests, each survivor and what pins it or why it is equivalent.

Commit each file's tests as they pass (`n33 foes item 5: pin <file> mutate survivors`), then the md.
Mutate needs a clean commit first (it plants faults in a temp worktree at HEAD): commit the test, then
mutate. Run mutate with `--max=20`; one mutate at a time.

## Checks

`node tools/godot/check.mjs <test files>`; `node tools/tests/run_unit.mjs --select=<your test basenames>`
green; `node tools/lint/lint.mjs` (fix lint and format findings in your own edit and go on). Budget ~12
min for the pre-commit hook; never skip it. If the hook fails on `tools/film/kill_reel_*.break.test.mjs`,
the class cache is stale: run `"$GODOT_BIN" --headless --path project --import` through
`node tools/godot/check.mjs` or the test runner (which re-imports a stale cache) and commit again.

## Repo law (short)

Typed GDScript (GUT 9.7.1 tests: `extends GutTest`), `Log` not print, files ~200 lines, functions <= 40.
Stage per path, never `git add -A/./-u`, no stash, no amend, no rebase, no reset --hard, never push.
Commit `.uid` with new `.gd`. Before every Godot run (tests and mutate run Godot):
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
One Godot process of yours at a time (mutate runs one at a time); kill only your own PIDs. Other builders
run Godot in this worktree meanwhile: a `mem-budget: waiting` line means the machine is full, wait.

## Owned files (allowlist)

New or extended test files under `project/tests/unit/` that test SquadFireFlags, SquadCoverHold or
EnemyWeapon (+ `.uid`), `evidence/n33/foes/item5/**`. Product code is read-only for you: if a survivor
shows a real bug, report it, do not fix it. Forbidden: `project/features/**` edits, `project/dev/**`,
`tools/gauntlet/**`, art, `JOURNAL.md`, `REPORT.md`, `docs/decisions.md`. Any other path: stop and report
a NEED.

## End

Report: files, commits, each mutate score before/after, survivors left and why. Then END.

## Shared tree warning (added 11:57)

Other builders' files sit staged or modified in this worktree (b1's `project/dev/foes_n33/kind_*`,
`tools/gauntlet/kinds*`, `tools/debt/baseline.json`; b2's thug attack sheets, `tools/art/claw_*`,
`evidence/n33/foes/item2`). Never commit them: ALWAYS commit with an explicit pathspec,
`git commit -m "..." -- <your paths only>`, and never `git reset` / `git restore` anything you did not
create. Mutate builds its temp worktree from HEAD, so the others' uncommitted files do not reach it.

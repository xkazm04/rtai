# Brief b4 (n32 foes item 3): more shooters, one value at a time, under the damage rail

Builder sub-agent in `C:\Users\kazda\kiro\gtai-wt\n23-prologue` (branch `n32-foes`). Times are in the launch prompt (first commit by launch + 20 min, hard stop launch + 45 min). `git commit -- <paths>`, never amend/rebase/stash/`add -A`/`reset --hard`. Every Godot shell: `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/foes GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. One Godot at a time under the lane lock `build/n31/godot.lock` (waiting.mjs takes it itself; never delete a lock that is not yours). `mem-budget: waiting` = machine full, wait. Fix lint and format findings in your own edit and go on. Never end with uncommitted work or a commit in the pre-commit hook (~10 min).

## Goal
The owner: "then more shooters". Today `enemies.json` squad: `max_shooters_share` 0.75, `max_shooters_min` 3 (`EnemySquad` token cap = max(min, ceil(share * ranged_alive)), `project/features/combat/ai/enemy_squad.gd:76-81`). Raise it one step at a time toward idle < 35 % and at least a third of the ranged alive firing or advancing, while the average bot's damage taken in waves 1-4 stays within +15 % of the baseline (judged against the noise band).

## Part A: a flag to sweep without editing data (commit 1)
Add `--foe-shooters=<share>[:<min>]` (e.g. `0.9`, `1.0:4`), read in `enemy_roster.gd` after the squad block and after `apply_fire_preset` (so it wins over presets), declared in `project/boot/launch_args.gd` `KNOWN_FLAGS` (append one line; accept the debt rise with `node tools/debt/debt.mjs --update --accept-regression="--foe-shooters for n32 foes"` and commit the baseline) and in the waiting probe's `KNOWN` (`project/dev/foes_n31/waiting_probe.gd`). A unit test that the flag sets share and min and that absent it nothing changes. `node tools/tests/run_unit.mjs --changed`; lint.

## Part B: the sweep (commit 2: evidence)
The director gives the cover setting to run on (a `--game-flag`) in the launch prompt. For each step, `node tools/gauntlet/waiting.mjs --profiles=average --seeds=20 --waves=7 --tag=b4 --game-flag=<cover flag>,--foe-shooters=<s> --out=build/n32/b4-<s>` then `node tools/gauntlet/waiting_cause_pool.mjs build/n32/b4-<s>`. Steps in order: 0.9, 1.0, 1.0:4 (stop early when a step breaks the rail; if one breaks it, try that share with `own_weapon_damage` pistol/rifle 1.2 as a further game flag only if a flag for it already exists, else report it as the lever to build next). Per step: idle share, firing per second, the share of ranged alive firing or advancing (from the probe; if the probe has no such number, report the nearest one it has and say so), react p50/p90, damage w1-4 mean + sd, deaths of 20. Baselines: main `evidence/n32/foes/base-main/baseline.md` (average idle 43.1 %, damage w1-4 70.8 sd 39.6, deaths 13/20) and the director's cover row given in the prompt. Table in `evidence/n32/foes/shooters/shooters.md`, commit with the pool files.

## Allowlist
`project/features/combat/ai/enemy_roster.gd` (flag read only), `project/boot/launch_args.gd` (one KNOWN_FLAGS line), `tools/debt/baseline.json` (through the debt tool), `project/dev/foes_n31/**`, `project/tests/unit/test_foe_shooters_flag.gd` (new), `evidence/n32/foes/shooters/**`, `build/n32/**`. Anything else: stop and report a NEED. Do NOT change `enemies.json` (the director flips the default), `docs/decisions.md`, `project/dev/gauntlet/**` (the gauntlet's own KNOWN_FLAGS: if `--foe-shooters` is refused by the gauntlet scene, write the one-line patch to `evidence/n32/foes/need_gauntlet_shooters_flag.patch` and report it), other worktrees.

## Report
Files, commits, the table, which step holds the rail, what you could not do. END.

## Director's addendum (02:44)
- After b8 the default is sticky cover: no cover game flag needed when running at a commit with `squad.cover_hold` "sticky"; before b8 lands, use `--game-flag=--foe-cover=sticky`.
- The cover row to beat (20 seeds, sticky at 26e1d1aa8): average `evidence/n32/foes/sticky-b5-avg/pool.md` idle 39.6 %, firing 1.21 /s, react p90 2.47 s, damage w1-4 65.5 sd 24.3, deaths 13/20; novice `evidence/n32/foes/sticky-b5-nov/pool.md` idle 42.3 %, damage 78.4 sd 30, deaths 20/20.
- The damage rail (+15 % of the MAIN baseline, w1-4): average <= 81.4 (70.8 x 1.15), novice <= 80.5 (70.0 x 1.15). Novice already sits at 78.4 with sticky: run each step on BOTH profiles (`--profiles=average,novice`) and report the rail per profile; if novice breaks it while average holds, report the step as "holds for average, breaks novice" (a call for the owner), do not stop the sweep on novice alone.
- Use `--rev=<commit>` for every sweep run (two builders may share the tree).

# n33 fight 03d: attribute the prologue drift, tune robot mass, commit the hit shove

You are a builder in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first.
**Unattended run: never ask a question, never wait for approval; decide and go on.** Hard stop: **70 minutes** from your start: report and END. **Commit the code by minute 45** (the hook takes ~10-20 min).
You work in YOUR OWN worktree (below), never in `C:\Users\kazda\kiro\gtai-wt\n23-street` (another builder and the
director use it). Never amend, rebase, push, stash, `reset --hard`, `git add -A/./-u`, `git commit -a`. Never skip the hook.

## What exists (your previous call, 03c, built it; read its report: `C:\Users\kazda\kiro\gtai-wt\n23-street\evidence\briefs\n33-fight-03c-hit-shove.out.txt`, tail)
The gun-hit shove: a surviving body recoils along the hit (FightAreas -> new `FightShove`), stagger hold by weapon,
`--hit-shove=off` = base. Lives UNCOMMITTED in `n23-street`'s tree, these paths only:
`project/boot/launch_args.gd`, `project/data/schemas/hit_feel.schema.json`, `project/data/tables/hit_feel.json`,
`project/features/combat/hit_feel/hit_feel.gd`, `project/features/combat/hit_feel/hit_link.gd`,
`project/features/combat/react/react_link.gd`, `project/features/combat/react/shield_sparks.gd`,
`project/features/combat/react/shock_arcs_view.gd`, `project/features/combat/weapons/fight_areas.gd`,
`project/features/combat/weapons/fight_shove.gd` (+`.uid`), `project/tests/unit/test_fight_shove.gd` (+`.uid`).
Its verification: `--changed` 4698 pass, **1 fail: a prologue pump test, tick 5744 vs 5742** (persistent);
scenarios 51/68 before timeout, quest 1 x7 + city replay + city parity PASS, **prologue pilot pins differ**.

## Step 0: your worktree (minutes 0-8)
1. Wait (poll `git -C C:/Users/kazda/kiro/gtai-wt/n23-street log --oneline -3`, every 2 min, at most until minute 10) for
   the director's commit of `project/dev/fight_n33/matrix/**` + `tools/debt/baseline.json` to land on `n33-fight`
   (its subject contains "matrix"). Then, or at minute 10 regardless:
   `git -C C:/Users/kazda/kiro/gtai-wt/n23-street worktree add -b n33-fight-03d C:/Users/kazda/kiro/gtai-wt/n33f-03d n33-fight`
2. `node tools/dev/wt_init.mjs C:/Users/kazda/kiro/gtai-wt/n33f-03d --donor=C:/Users/kazda/kiro/gtai-wt/n23-street`
   (DLLs + godot-cpp; the donor's DLLs are current: native/ unchanged since 11-19). Copy `project/.godot` from the donor
   if wt_init does not, then one `--import` through the repo tools.
3. **Baseline first (base numbers)**, before copying any 03c file: in the clean worktree run the failing prologue pump
   unit test alone (`node tools/tests/run_unit.mjs --test=<its name>`; find its name in
   `n23-street/build/test-results/unit-triage.json` or grep `5742` under `project/tests`) and the prologue pilot
   scenarios (`--only=<their names>` on `tools/tests/run_scenarios.mjs`, or the scenario runner's equivalent). Write the numbers down.
4. Copy the 03c paths above from `n23-street` into your worktree (same relative paths).

## Step 1: attribute (minutes 8-25)
Run the same test + scenarios with the 03c files, then with `--hit-shove=off` where the runner can pass user args
(or with `"enabled": false` in the `shove` block of `hit_feel.json`, temporarily, never committed).
- If base also fails / differs the same way: it is NOT ours. Say so with both numbers; do not touch it.
- If the shove moves them: digests may move this run when re-pinned deliberately. Re-pin ONLY the prologue pump
  test's expected tick and the prologue pilot pins that the shove moved, and append ONE line to `docs/decisions.md`:
  `- [2026-11-27] DECISION fight n33 03d: the gun-hit shove (FightShove) moves <test> <old>-><new> and <pins>; re-pinned; quest 1 script, owner lines, city parity unchanged.`
  If quest 1's scenarios or city parity move: STOP, do not re-pin, report.

## Step 2: two fixes (director's review of 03c)
1. **Mass by kind.** `hit_feel.json` `shove.mass_scale` lists only bosses; robots are pushed as far as humans (the
   flamethrower pushes robot_thug 0.20 m = a patrol cop). Set (director's DECISION, colour/effect value):
   `robot_thug 0.65, robot_gunner 0.65, shield_robot 0.45, sentry_turret 0` (a turret is bolted down: k = 0 must give
   NO travel and NO stagger hold from the shove: guard it in `FightShove.land`), humans stay 1.0 (unlisted). Add a unit
   test per rule (turret does not move; robot_thug travels 0.65x a patrol cop under the same pistol round).
2. **Flag through LaunchArgs.** `fight_shove.gd:12` reads `OS.get_cmdline_user_args()` directly; use the repo's
   `LaunchArgs` the way the other combat flags do (lint `launch-flags` must pass; `--hit-shove` is already in `KNOWN_FLAGS`).

## Step 3: checks and commit (by minute 45)
- `node tools/godot/check.mjs` on every changed `.gd`; `node tools/tests/run_unit.mjs --changed` (bar: 0 fail apart
  from what step 1 proved is not ours); `node tools/lint/lint.mjs` (fix lint and format findings in your own edit and go on).
- Debt: if `debt-ratchet` fails, `node tools/debt/debt.mjs --update --accept-regression="--hit-shove for n33 fight"`.
- ONE commit on `n33-fight-03d`: `git add <paths>` then
  `git commit -m "n33 fight 03d: gun hits shove the body along the hit, by weapon and mass (--hit-shove=off = base)" -- <paths>`
  run in the background with a log (`build/n33/03d/commit.log` in your worktree) and poll it; never inside one
  foreground call that can time out (it leaves a stale index.lock).
- Then `node tools/mutate/mutate.mjs --file=project/features/combat/weapons/fight_shove.gd --max=20 --tests=test_fight_shove`;
  quote killed/(killed+survived); pin survivors with tests if time allows (second commit).

## Step 4 (if time): look
With the matrix harness (`project/dev/fight_n33/matrix/react_matrix.tscn`, how 03c ran it), re-capture
`pistol_patrol_cop` and `flamethrower_robot_thug` at 64 px/m into `evidence/n33-fight/03-matrix/after-03d/cells/`.
Say whether the floating black pistol beside the cop in the hit frames is gone (03c fixed its stun check but never
re-captured) and the robot's push vs the cop's in metres. Commit the evidence (one commit, `evidence/` only).

## Machine law
- Before every Godot run: `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
  `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. Godot only through
  the repo tools (`runGodot`), ONE Godot process at a time, close what you start (by PID, never by name). Windowed runs
  `--position 0,1440`. `mem-budget: waiting` = machine full: wait, it is not a hang. Do not use `tools/melee/with_lock.mjs`.

## Owned files (allowlist)
The 03c paths above (in your worktree), the prologue pump test file and prologue scenario pin files ONLY for a
re-pin proven in step 1, one appended line in `docs/decisions.md`, `tools/debt/baseline.json` (debt tool only),
`evidence/n33-fight/03-matrix/after-03d/**`, `build/n33/03d/**`. Forbidden: `project/boot/prologue/**` code,
`project/features/combat/ai/**`, `project/features/combat/squad/**`, `project/features/gauntlet/**`,
`project/features/combat/arena_projectiles.gd`, `enemies.json`, anything in `n23-street`'s tree. Any other path: stop, report a `NEED`.

## Report
Worktree + branch, commit hashes, step 1 numbers (base / shove / shove off), mutate score, the two looks, what is left. END.

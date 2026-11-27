# n33 fight 03f: the assault rifle shoves like every gun; item 3's play take (light guns, shove off | on)

You are a builder in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first.
**Unattended run: never ask a question, never wait for approval; decide and go on.** Hard stop: **60 minutes** from
your start: report and END. **Commit the code by minute 30**, the film by minute 55. Never amend, rebase, push, stash,
`reset --hard`, `git add -A/./-u`, `git commit -a`; never skip the hook.

## Step 0 (minutes 0-8): your own worktree (never work in `C:\Users\kazda\kiro\gtai-wt\n23-street`)
1. `git -C C:/Users/kazda/kiro/gtai-wt/n23-street worktree add -b n33-fight-03f C:/Users/kazda/kiro/gtai-wt/n33f-03f n33-fight`
2. `node tools/dev/wt_init.mjs C:/Users/kazda/kiro/gtai-wt/n33f-03f --donor=C:/Users/kazda/kiro/gtai-wt/n23-street`
   (copy `project/.godot` from the donor if wt_init does not), then one Godot `--import` through the repo tools.

## Where it stands
Item 3 (how every enemy takes every weapon). `FightShove` (`project/features/combat/weapons/fight_shove.gd`, merged
`7f5b59a1a`, `--hit-shove=off` = base) pushes a living body along the hit with a short hold, scaled by weapon
(`hit_feel.json` `shove`) and mass (`mass_scale`: humans 1.0, robot_thug/gunner 0.65, shield_robot 0.45,
sentry_turret 0, bosses 0.24). It is called from `FightAreas.land()`, i.e. only for rounds with a `WeaponSpec`.
**The fault:** the assault rifle (picked up / quest rifle) fires rounds with `s.spec == null`; `ArenaProjectiles.step_shots`
(`project/features/combat/arena_projectiles.gd:28-31`, NOT ours, do not edit) then calls `arena.damage()` and emits
`arena.struck(victim, dir, lethal, weapon)` directly. So in the matrix (`evidence/n33-fight/03-matrix/after-03c/comparison.md`)
**8 of 8 assault-rifle contacts move 0 m / 0 ticks** (4 humans, 4 machines) while every other gun pushes.
Mutate of `fight_shove.gd`: 3/4 scored, the line-32 guard (`if not on or not f.alive() or f == arena.rivet ...`) survived.

## Part 1 (by minute 30): the rifle shoves, through fight code only
1. Read first: how the rifle shot is made (`grep -rn "assault-rifle" project/features project/data`), what `arena.struck`
   listeners exist, and whether a `WeaponSpec` for it exists anywhere. Name the smallest lever in one sentence.
2. Preferred lever: a fight-owned listener on `arena.struck` (e.g. in `project/features/combat/hit_feel/hit_link.gd` or
   `fight_areas.gd`) that, for a Rivet round with no spec (only those: never double-shove a spec round), calls the
   shove with the rifle's numbers from `hit_feel.json` (add a `weapons.assault-rifle` row: shove like the machine
   pistol / pistol class, your call, a `DECISION` line). If a lever needs `arena_projectiles.gd`, do NOT edit it: write
   `NEED director: <exact lines>` in your report and stop Part 1.
3. Bar: re-capture the 8 assault-rifle rows of the matrix (`project/dev/fight_n33/matrix/**`, read its README / the
   driver flags; capture only those rows) to `evidence/n33-fight/03-matrix/after-03f/`: humans > 0.1 m with a hold,
   machines by their mass (robot 0.65x, turret 0), along-hit cosine > 0.99, blood on humans only, metal on machines only.
4. Pin the survivor: a test in `project/tests/unit/test_fight_shove.gd` for each part of the line-32 guard (shove
   off, a dead fighter, Rivet himself, zero dir), plus the no-double-shove rule for spec rounds.
5. Quest 1 and the prologue: the rifle is quest 1's gun. Run `node tools/tests/run_unit.mjs --changed` and the quest 1 +
   prologue scenarios (`"$GODOT_BIN" --headless --path project -s res://tests/run_scenarios.gd -- --only=<quest1 and
   prologue names>` via the repo runner `node tools/tests/run_scenarios.mjs --only=...` if it exists). If a digest or
   pin moves, attribute it with `--hit-shove=off` (off must reproduce the old value), re-pin it once and write one
   dated line in `docs/decisions.md`: `- [2026-11-27] DECISION fight n33 03f: the assault rifle shoves (...); moved <pins>, re-pinned; quest 1 script, owner lines, city parity unchanged.`
   If quest 1's SCRIPT outcome changes (an objective, a line, a fail), stop and report instead.
6. `node tools/lint/lint.mjs` clean (fix lint and format findings in your own edit and go on). ONE code commit on
   `n33-fight-03f` (`git add <paths>` then `git commit -m "n33 fight 03f: ..." -- <paths>`), in the background with a
   log `build/n33/03f/commit.log`, polled (the hook takes 5-15 min). Then
   `node tools/mutate/mutate.mjs --file=project/features/combat/weapons/fight_shove.gd --max=20 --tests=test_fight_shove`;
   quote killed/(killed+survived).

## Part 2 (by minute 55): the play take (the owner judges by this)
Real gauntlet play: `tools/fight_n33/gauntlet_take.mjs` (read `tools/fight_n33/README.md`) with
`res://dev/gauntlet/gauntlet.tscn -- --pick-view`, default wheel controls, its bot, a light gun (pistol or machine pistol;
choose the seed / pick so Rivet fires it at cops and a robot thug for most of the clip), 32 px/m, tilt 70, 1920x1080,
60 fps, **15 to 40 s** (`ffprobe`): `--hit-shove=off` | default side by side at the same seed and ticks:
`C:\Users\kazda\kiro\gtai-masters\n33\fight\03-reaction\light_guns_shove_off_on.mp4`, plus one 64 px/m still pair at
a hit tick (off | on). Replays do not record sim flags: make both sides by running, not replaying. Add both to a
`frames.json` in that folder (`[{ "file", "title", "ppm", "before", "note" }]`, best first). LOOK at 3 hit frames
yourself and say in one sentence what a player now feels when he shoots a cop.

## Machine law
- Before every Godot run: `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
  `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
  Godot only through the repo tools (runGodot), ONE Godot process at a time, close what you start (by PID, never by
  name). Windowed runs: `--position 0,1440`. `mem-budget: waiting` = machine full, wait. Never mutate while a film renders.
- Typed GDScript, `Log` not `print`, files about 200 lines (hard 300), functions <= 40 lines, <= 5 params.

## Owned files (allowlist)
`project/features/combat/weapons/fight_shove.gd`, `fight_areas.gd`, `project/features/combat/hit_feel/**`,
`project/features/combat/react/**`, `project/data/tables/hit_feel.json` + `project/data/schemas/hit_feel.schema.json`,
`project/tests/unit/test_fight_shove.gd`, test files for those, scenario/test pins only when attributed as above,
`docs/decisions.md` (ONE appended line), `evidence/n33-fight/03-matrix/after-03f/**`, `build/n33/03f/**`, the masters
folder above. Forbidden: `arena_projectiles.gd`, `combat_arena.gd`, `project/features/combat/ai/**`, `squad/**`,
`enemies.json`, `project/boot/**` code, `project/features/characters/**` (another builder: hit cells), other worktrees.
Any other path: stop and report a `NEED`.

## Report
Worktree + branch, the lever sentence, commits, the 8 rifle rows before|after, pins moved (and attribution), mutate
score, film + still paths and durations, your look sentence, what is left. END.

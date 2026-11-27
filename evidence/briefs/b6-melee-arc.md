# Brief b6 (n32 foes item 4): a sidestep out of a drawn baton or claw swing is safe

Builder sub-agent in `C:\Users\kazda\kiro\gtai-wt\n23-prologue` (branch `n32-foes`). Times in the launch prompt (part A committed by launch + 25 min, hard stop launch + 50 min). `git commit -- <paths>`, never amend/rebase/stash/`add -A`/`reset --hard`. Every Godot shell: `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/foes GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot at a time under `build/n31/godot.lock` (never delete a lock that is not yours; windowed runs `--rendering-driver d3d12 --position 0,1440`). Fix lint and format findings in your own edit and go on. Never end with uncommitted work or a commit in the pre-commit hook (~10 min).

## The owner
"Enemy melee: a sidestep out of a drawn baton or claw swing is safe (narrow the lock)."

## What is known (verify)
- `project/features/combat/squad/foe_attacks.gd` `swing` (gauntlet/quest squad path): the aim locks at the tell start (`e.aim = to.normalized()`); at the strike it hits if `to.length() <= reach_m + rivet.radius_m` and `e.aim.dot(to.normalized()) >= EnemyPit.MELEE_ARC_COS` (0.5 = +-60 deg, `project/features/combat/ai/enemy_pit.gd:10`; the legacy pit path `enemy_pit.gd:165` uses the same constant). Centre-only angle test: Rivet's body radius is not in the angle.
- Tell lengths: riot_cop baton 0.55 s, reach 1.6; robot_thug claw 0.8 s, reach 2.0, lunge 3 m at 9 m/s along the locked aim (`enemy_brain.gd:165-197`). A 3 m/s sidestep from 2 m out moves 1.65 m in 0.55 s = 39 deg: inside 60, so it hits.
- Melee lane's n31 measure: `tools/melee/foe_reach.mjs` + `project/dev/melee_n31/foe_reach*.gd` (read-only for you), `evidence/n31-melee/01-foes/before/before.md`: 42 of 58 hits landed while Rivet walked sideways out of the tell.

## Part A (measure, no rule change; commit 1)
1. The drawn arc: find the code and cells that draw the riot cop's baton strike and the thug's claw strike (grep `swing_tick` in `features/arena/arena_squad_looks.gd`, the card views, the rigs; melee owns them, read only). Measure the swept angle the drawing covers either side of the facing, at 32 px/m, from the real strike frames (a still per weapon: tell start, strike, with the angle drawn over it, saved under `evidence/n32/foes/melee/`). If the art carries no measurable sweep (a single strike frame), say so and use the visible weapon's angular extent from the body centre at the strike frame.
2. A sidestep measure of your own: copy `foe_reach_trial.gd`/`foe_reach.gd` into `project/dev/foes_n32/` (new probe scene) and `tools/melee/foe_reach.mjs` into `tools/gauntlet/foe_sidestep.mjs` if you need changes. Trials: riot_cop and robot_thug, Rivet starts straight on at the swing start distance, delay 0..telegraph step 3, mode `side` (sideways at 3 / 5 / 6.75 m/s) and `straight_on` (Rivet keeps walking at the foe, or stands). Count: hits on sidesteps; hits on sidesteps where Rivet's whole body is outside the drawn sector at the strike tick ("unfair hits"); hits on straight-on / standing. Table at main rules = the before.

## Part B (the rule; commit 2)
Per-weapon hit arc, one data value: an optional `hit_arc_deg` (full angle) on the `baton` and `claw` rows of `project/data/tables/enemies.json` `weapons` (plus its schema `project/data/schemas/enemies.schema.json`), read in `enemy_weapon.gd`; absent = 120 (today's +-60, so every other weapon and the legacy pit stay bit for bit). The strike test becomes: Rivet's body (circle, `rivet.radius_m`) intersects the drawn sector (radius `reach_m` measured to the drawn tip + body touch as today, half-angle `hit_arc_deg / 2`) around the locked aim. Set each row to the drawn arc from part A. Unit tests: a still Rivet straight on is hit; a Rivet whose body is fully outside the sector is not; absent field = old behaviour. `node tools/tests/run_unit.mjs --changed`, lint. Re-run part A's table at HEAD: unfair hits -> 0, sidestep hits down (report the number), straight-on/standing hits unchanged (>= 95 % of before).

## Part C (if time; commit 3)
A 64 px/m take of Rivet stepping out of a riot cop's baton and a thug's claw, main | HEAD side by side at the same tick (scripted Rivet, the probe scene windowed through `tools/dev/run.mjs` and `tools/film/` encoders), to `C:\Users\kazda\kiro\gtai-masters\n32\foes\` + a `frames.json` row; check the length with ffprobe.

## Allowlist
`project/features/combat/squad/foe_attacks.gd`, `project/features/combat/ai/enemy_weapon.gd`, `project/features/combat/ai/enemy_pit.gd` (only if the legacy path must read the per-weapon arc; keep it bit for bit for absent), `project/data/tables/enemies.json` (`hit_arc_deg` on baton and claw only), `project/data/schemas/enemies.schema.json`, `project/tests/unit/test_foe_melee_arc.gd` (new), `project/dev/foes_n32/**`, `tools/gauntlet/foe_sidestep*.mjs`, `evidence/n32/foes/melee/**`, `build/n32/**`, `C:\Users\kazda\kiro\gtai-masters\n32\foes\`. Anything else (Rivet's hurt radius, any player melee value, art, `docs/decisions.md`): stop and report a NEED. Digests that move (scenarios, gauntlet pins): list them, do not re-pin; the director re-pins once.

## Report
Files, commits, the drawn arcs (deg) with the stills, the before/after table, tests, digests that moved, what you could not do. END.

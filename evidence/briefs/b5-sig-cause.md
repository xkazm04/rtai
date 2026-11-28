# Brief b5 (foes n33, item 1): why every kind fights the same way (cause, read-only) + the signature plan

You are a builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Worktree
`C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read `AGENTS.md` first (repo law).
Wall clock: hard stop 40 minutes after launch: write the file and END.

**Read-only call: no Godot, no edits to any file except your one output file. Do not commit.** A
measurement is running on the live tree; do not touch `project/`.

## The measured complaint (base, `evidence/n33/foes/item1/base/kinds.md`, gauntlet, average bot, 3 seeds)

Close + back is 74-91 % of alive ticks for patrol_cop, contractor, swat, riot_cop, robot_thug and
robot_gunner: they all strafe the same ring. FLANK is 0 % for every kind (swat and contractor have
`flanks: true`). Cover <= 7 % (patrol_cop has `cover_bias: 1` yet 2 %). robot_gunner: 0 % tell and 0 %
fire, 0.22 releases/s, although its row doc says "stops to plant and charge a slow heavy bolt (long glow
tell), then repositions sideways". The class rules are in `project/dev/foes_n33/kind_class.gd`
(staged, uncommitted; read it from the tree).

## Questions (answer each with file:line and the exact condition)

1. Why is FLANK 0 % and cover so low? Read `project/features/combat/squad/squad_mind.gd` `_plan`
   (flank and cover both need `not e.token`), `EnemySquad.assign` (`project/features/combat/ai/enemy_squad.gd`)
   with `squad.max_shooters_share` 0.9 / `max_shooters_min` 3 in `project/data/tables/enemies.json`,
   and the n32 note "at 0.9 a ranged group under 10 has no cap (everyone holds a token)". Compute, for
   a gauntlet wave of 4, 6 and 8 ranged foes, how many hold a token. Is that the whole cause? What else
   (blind limit, `cover_bias` draw, `cover_ceiling`, sticky hold, `uses_cover`, `peek_s`) gates them?
2. robot_gunner: which code path drives its shots in the gauntlet (`FoeOwnGun`, `foe_attacks.gd`,
   `arena_squad.gd` `_ranged`, the `production_weapon` `assault-rifle` vs its `cannon` row, `own_weapons`)?
   Is a plant / charge / glow tell implemented anywhere (grep `plant`, `charge`, `glow`, `gunner`)? Why
   does the probe see 0 % tell and 0 % fire? (A probe misread is a valid answer: then say what the
   probe should read.)
3. For each kind, list the levers that ALREADY exist (row fields, code branches) and which kind-specific
   code exists (FoeShield, FoeRocket, FoeTurret, FoeWalker, shield_cover, gaits): one table.
4. The signature plan. For each kind below, propose the smallest change that makes its fight its own,
   built so that ONE game flag `--foe-sig=<none|all|kind+kind>` (default to be decided after evidence)
   switches it, with the exact insertion point (file, function) and the new data fields (an
   `enemies.json` row field per kind, e.g. `"signature": {...}`; give the schema shape). Respect
   GDScript law: files <= 300 lines (squad_mind.gd and arena_squad.gd are ~200-220 already, so name the
   new file(s)), functions <= 40 lines, <= 5 params, determinism (no global RNG; hashing by id/slot as
   `_plan` does is fine). The signatures wanted (director's read of the owner's brief):
   - patrol_cop: holds cover and pops out to fire (a token holder fires from cover, peeks, returns).
   - swat: advance in pairs, one suppressing (holds the token and fires) while the other moves / flanks, then swap.
   - riot_cop: push as a shield wall: line up side by side facing Rivet, advance together; front blocked, open from behind.
   - robot_thug: charges straight, does not flinch (no strafe ring, no stagger break of its approach).
   - robot_gunner: plants and fires long bursts, slow to turn while planted; repositions sideways between plants.
   - contractor: your read of its row (rifle, cover_bias 1, flanks, fast strafe 2.4): one sentence + the change.
   - shield_robot: screens the gunners (stands between Rivet and the nearest ranged ally).
   - rocket_trooper: keeps distance and punishes a standing Rivet (fires sooner / only when Rivet has been still for N s).
   - appliance_warden, sergeant_mulroney: what their rows already say (no story); say if they appear in the gauntlet at all.
   Order them by what a player would feel most for the least code, and size each as a 25-40 minute builder call.
5. What each signature does to the gauntlet's difficulty (waves 1-4: patrol, contractor, riot, swat):
   which ones raise damage to Rivet, which lower it. Guard rail: the average bot's damage taken in
   waves 1-4 within +15 % of the base.

## Output

One file: `evidence/n33/foes/item1/b5_cause_and_plan.md`. Answers 1-5, with file:line cites. No other edits.

## Forbidden

Any edit outside that one file, any Godot run, any commit, `JOURNAL.md`, `REPORT.md`. END after writing it.

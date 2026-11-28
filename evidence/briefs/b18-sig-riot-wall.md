# Brief b18 (foes n33, item 1): riot cops push as a shield wall, front blocked, open from behind (`--foe-sig` wall)

You are a builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Worktree
`C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read `AGENTS.md` first. Wall clock: hard stop 65
minutes after launch: report and END. Commit each finished part as soon as its checks pass: the plate + tests by 25
minutes in, the wall + tests by 40, evidence by 60; commit with a pathspec (`git commit -m "..." -- <paths>`, message
ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`); budget 15-25 min per pre-commit hook; never
`--no-verify`. Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
Fix lint and format findings in your own edit and go on.

## First thing

`git status --short` and `git log --oneline -12`. If `foe_sig.gd`, `foe_sig_row.gd`, `enemies.json`,
`enemies.schema.json`, `test_foe_sig.gd` or `squad_mind.gd` show uncommitted edits (the previous builder, b7e peek fix,
died mid-change), do not edit or stage them: report a NEED and END.

## Context (read, then copy the pattern)

The per-kind signature frame `FoeSig` (`project/features/combat/squad/foe_sig.gd`), `--foe-sig=<kind>` (combine with
`+`), the row `signature` parsed by `foe_sig_row.gd`, the built signatures: thug charge (`foe_sig_charge.gd`), gunner
plant (`foe_sig_plant.gd`), patrol peek (`foe_sig_peek*.gd`), swat pair (`foe_sig_pair*.gd`: the closest pattern,
a group behaviour keyed by member id). `FoeSig.make(arch, h)` is called at `squad_mind.gd:40`. `arena_squad.gd` is at
200 lines: do not grow it; logic goes in your sig file(s). Plan row: `evidence/n33/foes/item1/b5_cause_and_plan.md`
section 4, row 5 (riot_cop) and the waves 1-4 table under it.

Facts (verified by the director, 17:10): riot_cop base (20 seeds, `evidence/n33/foes/item1/base/kinds.md`): close 82 %,
back 6, hold 2, tell 10, dist p50 6.8 m, dmg/min 8.70, life p50 5.2 s, deaths mostly `claw` (Rivet's melee, 78 of
192). Its front plate is **not live** in the gauntlet: `FoeArmor.k` returns 1.0 for any row without `explicit_spawn`
(`features/combat/squad/foe_armor.gd:53`); `shield_front_mult` 0.2 is in the row. `FoeArmor.k` callers:
`features/player/melee_lethal.gd:100` (via `FoeArmor.impact`), `features/souls/ghost_deploy_strike.gd:60`,
`features/souls/kerf_behind.gd:69`, dev trials. Those files are NOT yours: the change is only inside `foe_armor.gd`
and reaches them through data. Rivet's claw kills a human in one hit (`MeleeLethal`, returns `e.hp`) and is then
scaled by `damage_scale` = `FoeArmor.impact * damage_k`: check that a 0.2 front plate makes a front claw NOT kill,
that a rear/side claw still kills in one, and how shots and blasts (blasts bypass plates) behave. Write it down.

## Build: signature `wall` for riot_cop

1. **The plate** (`foe_armor.gd`, +3 lines): `k` accepts `arch.explicit_spawn or FoeSig.front_plate(squad, arch)`
   (a static helper in `foe_sig.gd` or your sig file: true only when the riot signature is on for that row). With the
   signature off, nothing changes (default off: `--foe-sig` none). Unit test: signature on -> front hit 0.2, rear
   `rear_mult`, side 1.0; off -> 1.0 everywhere.
2. **The wall** `project/features/combat/squad/foe_sig_wall.gd` (<= 150 lines): live riot cops (>= 2; one alone is
   solo = today's behaviour) take slots on a line perpendicular to the ray from their centroid to Rivet, sorted by
   their lateral offset (stable: tie by id), `wall_gap_m` apart, centred on the centroid. Each walks to its slot
   facing Rivet; the line advances together: its distance to Rivet = the members' max distance minus a step, so no
   one runs ahead. The token holder still swings (`FoeAttacks.swing` unchanged; it may leave its slot only for its
   swing, inside `attack_m`). Rivet behind the line (bearing from a member's facing > 90 deg) or within `danger_m`:
   that member turns at its row's turn rate (no snap: the gap behind is the point), no override that tick.
   Row `riot_cop`: `"signature": {"kind": "wall", "wall_gap_m": 1.1}` (schema field `wall_gap_m` number 0.6-3).
   Unit tests `project/tests/unit/test_foe_sig_wall.gd`: three riot -> three slots `wall_gap_m` apart on one line
   perpendicular to Rivet; a lone riot gets no override; the slot order is stable across ticks; a member facing away
   from Rivet does not snap round in one tick.

## Measure (the bar)

`node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_wall/on --seeds=10 --waves=10
--game-flag=--foe-sig=riot_cop` (lane lock; queueing is normal). The none arm = base seeds 1-10
(`evidence/n33/foes/item1/sig_charge/none`, aggregated `none/kinds.md`). Add to your md, from the tracks or a small
extra count: **wall share** = of riot ticks with >= 2 riot alive and not swinging, the share within 1.0 m of its slot.
Bars, riot_cop with the signature: wall share >= 50 %; close <= 70 % (base 82); dmg/min within +-25 % of none;
life p50 <= +60 % (a plate that makes them unkillable fails); deaths by `claw` from behind or side: report the share
(new number, no bar); guard rail: the bot's damage taken in waves 1-4, paired mean diff and sd against the none arm
(pattern `sig_charge/sig_charge.md`; rail mean <= 71.2, `evidence/n33/foes/item1/base/rail.md`). If the plate alone
breaks life p50 or the rail, report it with the numbers: a plate value is one data number (`shield_front_mult`), do
not tune it past 0.35 without saying so. Write `evidence/n33/foes/item1/sig_wall/sig_wall.md` (table PASS/MISS,
per-seed damage pairs, the plate/kill-path notes, your decision line at the top:
`- [2026-11-27] DECISION foes n33 riot wall: ...` with the numbers). Commit.

## Acceptance

`node tools/godot/check.mjs` clean on your files; `node tools/lint/lint.mjs` clean; `node tools/tests/run_unit.mjs
--changed` green (and `--select=test_foe_turret,test_foe_walker,test_tonnage_crack,test_ohm_short_circuit` since
`foe_armor.gd` moved); `--foe-sig=none` unaffected (one seed, result JSON byte-identical to base seed 1:
`evidence/n33/foes/item1/base/runs/average-1.result.json`); mutate
`node tools/mutate/mutate.mjs --file=project/features/combat/squad/foe_sig_wall.gd --max=15 --tests=test_foe_sig_wall,test_foe_sig`
and quote killed/(killed+survived).

## Take (after the evidence commit, if time is left)

The take is a wave where riot cops are the majority or at least 3 of them: pick a seed/wave from your on runs.
`node tools/gauntlet/play_takes.mjs --seed=<s> --wave=<n> --seconds=20 --follow=riot_cop
--left=flags:--foe-sig=none --right=flags:--foe-sig=riot_cop --out=C:/Users/kazda/kiro/gtai-masters/n33/foes
--name=sig_wall_riot`; ffprobe (15-40 s, 1080p60); look at 3 frames yourself; say what the line does on each side.

## Shield-block feedback (report only)

A blocked front hit must read as blocked to a player (fight owns the reaction: `features/combat/react/shield_sparks.gd`,
`react_link.gd`). Read whether ShieldSparks (or any block reaction) fires for a riot cop's plated hit in the gauntlet
path. If not, write the exact NEED in your md: `NEED fight: <file:line> <what is missing>`. Do not edit react files.

## Owned files

`project/features/combat/squad/foe_sig_wall*.gd` (+ `.uid`), `foe_armor.gd` (the plate line only), `foe_sig.gd`
(the `make` line + the plate helper), `foe_sig_row.gd` (the `wall_gap_m` field), `enemies.json` (riot_cop's
`signature`), `enemies.schema.json` (the field), `project/tests/unit/test_foe_sig_wall.gd` (+ `.uid`), a plate test
file `project/tests/unit/test_foe_sig_plate.gd` (+ `.uid`), `project/tests/unit/test_foe_sig.gd` (only an assertion
that pins `make(riot_cop) == null`, if one does: switch it to an unsigned kind), `evidence/n33/foes/item1/sig_wall/**`,
`build/**`. Forbidden: `docs/decisions.md` (the line goes in your md), react/kills/decay, souls, player,
`project/dev/gauntlet/**`, prologue, weapons.json, combat.json, art, JOURNAL.md, REPORT.md, other worktrees, other
sig files (peek, pair, plant, charge). Any other path: stop and report a NEED. No stash, no amend, no rebase, no
`add -A/./-u`, no reset, never push. One Godot of yours at a time (a sub-agent of the director holds the other).

## End

Report: files, commits, the plate kill-path notes, the table before -> after with PASS/MISS, the damage pairs,
parity, unit line, mutate score, the take and what it shows, the shield-block NEED if any, what you could not do. END.

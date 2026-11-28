# n33 fight 03z-a: a hit on a heavy machine reads with little motion (sparks, chips, a plate; bolts only from current)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Worktree: the director names it; branch it off
`n33-fight-03u` (it has `MachineJolt`) or off `n33-fight` after 03u is merged: the director says which. `--import` once.
Read `AGENTS.md`, `tools/fight_n33/README.md`. **Unattended: never ask, decide and go on.** Hard stop 50 minutes from your
start; commit the code by +25 (pathspec only: `git add <paths>` then `git commit -m "..." -- <paths>`; the hook takes up to
12 min, wait; never END with a commit in the hook; never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the
hook; when the hook fails on `tools/film/kill_reel_*.break.test.mjs` run `--import` and commit again). Fix lint and format
findings in your own edit and go on. `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`;
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot of yours at
a time. `mem-budget: waiting` = wait. Kill only your own PIDs. Windowed runs `--position 0,1440`.

## Cause (read all): `evidence/n33-fight/03-matrix/03z-cause.md` (on `n33-fight`)
War machine and sentry turret: a 12-tick pale hit drawing in foes' views, no motion (push scale 0.24 / 0), and yellow
electric bolts on every BULLET hit on the war machine (the sim stun from `FightShove._hold` drawn as current by
`shock_arcs_view.gd:98`). Reaction scores 1 (war machine) and 0-1 (turret).

## Do (view only; no sim change, no digest move)
1. F1: `shock_arcs_view.gd` draws the stun bolts only when the hold's source is electric (electro baton, claw shock, any
   weapon whose row says electric/current: find the field); the stun itself stays (sim). Bullets on the war machine then
   draw F2 instead.
2. F2: metal sparks and chips at the contact point on every machine kind (robots, turret, war machine), by blow class
   (light / heavy / blast: use `MachineJolt.class_of` or the weapon's `hit_class` if 03u-c landed it): 6 / 12 / 20
   sparks, 0 / 2 / 4 chips; sparks cream-white with an amber core only for heat weapons (colour law: never red, never
   teal); 6-10 ticks; drawn over the card. Reuse the existing spark code (`shield_sparks.gd`, `deflect_marks.gd`, the
   impact fx) rather than a new system; say which.
3. F5: `MachineJolt` gets a per-kind scale: war_machine 0.35, sentry_turret lean 0.25 with no push, the three robots 1.0
   (a table: `hit_feel.json` or the jolt's own const map; tests pin it). Calling it from the foes' views is foes' work
   (NEED foes already posted in fight's JOURNAL); do not edit `foe_*_card_view.gd`.
4. F3 (if time is left): one plate thrown loose on a heavy/blast hit on the war machine and the turret (0.4-0.8 m, a
   decay piece that settles; `features/combat/decay/**` or kills' wreck parts).
5. Tests (GUT, `project/tests/unit/test_machine_cues.gd` + `.uid`): bolts only for electric sources; spark/chip counts by
   class; the per-kind jolt scale. `node tools/tests/run_unit.mjs --changed`, load_all 0 failed, lint. COMMIT.
6. Bars: `react_matrix.mjs --rev=<commit>` (and `--game-flags=--machine-jolt` if 03u is in your base) on pistol,
   gatling, katana, hand_cannon, electro_baton x war_machine, sentry_turret, robot_thug at 64 px/m, before | after into
   `build/n33/03z-a/{before,after}/`; read the cells; score hit/reaction 0-3 with the rubric of
   `evidence/briefs/n33-fight-03s-score-before.md` (target: hit >= 2 on all 15, reaction >= 2 on the war machine under the
   heavy weapons); `evidence/n33-fight/03-matrix/03z-a.md` (numbers, cells read, scores, a DECISION line for the director)
   + a 64 px/m before | after still `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/machine_cues_64.png`. COMMIT.
   Then mutate the main changed file `--max=12 --lines=<changed> --tests=test_machine_cues` (15 min budget).

## Owned files (allowlist)
`project/features/combat/react/**`, `project/features/combat/kills/**`, `project/features/combat/decay/**`,
`shock_arcs_view.gd` and the impact fx files it names, `project/data/tables/hit_feel.json` (a jolt-scale field only) +
schema, `project/tests/unit/test_machine_cues.gd` (+ `.uid`), tests that pin those (keep green), `tools/fight_n33/**` (a
filter option only), `evidence/n33-fight/03-matrix/03z-a*`, `build/n33/03z-a/**`,
`C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/**`.
Forbidden: every `foe_*_card_view.gd`, `features/combat/ai/**`, `squad/**`, `fight_shove.gd` and every sim number,
`project/dev/gauntlet/**`, `souls/**`, `boot/prologue/**`, `docs/decisions.md`, JOURNAL/REPORT/briefs. Any other path:
stop and report a NEED.
Report: base, commits, the bars, the cells read and scores, tests, load_all, lint, mutate. END.

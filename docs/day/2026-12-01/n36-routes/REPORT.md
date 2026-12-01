# RTAI n36, lane routes: report (2026-12-01)

Branch `n36-routes`, slot `gtai-wt/n23-loop`, base `28ab137b1`. Builder: Claude sub-agent (Opus), about 150 min. The builder could not write this
file; the director saved its final message here, condensed. Commits `43ddc0af0`, `049783a48`, `561028c53`. Images 0 of 6.

**In short:** robot type deaths are declared in data and the register reads them: the four small robots pass `deaths_by_type`; the war machine
passes `fatality` and reaches 7 of 8 types (electric missing). A blade kill on the war machine is its own fatality, on by default
(`--war-fatality`). In play the katana kill now has a core blow-out and shock ring visible over Rivet; the chainsaw version barely differs at 32 px/m.

## R1 robot type deaths in data
`project/data/tables/robot_deaths.json` + schema (`gtai.robot_deaths/1`): each damage type's death and the effect that draws it (fall, cut, hole,
burst); the three fatality blades; arena death kinds that imply a type (burned = fire, blown = blast); the war machine as the boss with its two
finishes (blast, rend) and `blade_finishes`. Electric has no row (robots' electric deaths stay the shutdown rows in `signature_kills.json`).
`RobotDeathTable` reads it; `RobotDeathType` and `RobotDeaths.make()` take deaths, blades, kind types, effect and the boss flag from the table.
No behaviour change: `test_robot_death_table` pins the n35 map and dispatch; broken rows are reported, never played. `tools/enemy/stages.mjs`
`routeTypes` gives every robot kind the table's types as routes (still needs a matrix death score >= 2); node tests for pass/fail/human/unknown.

## R2 war machine fatality
`war_machine` variants on `katana_split`, `plasma_sword_split`, `chainsaw_grind` (variant schema accepts `hitstop_ticks`, `streak_m`,
`streak_w_m`). Katana / plasma sword: a 12-tick hold, a 2.2 m streak, the cut, then 14 ticks after the halves part the core blows out of the
seam (flash, spark column, smoke, the cream shock ring); the plasma sword gives up its hole death for this cut. Chainsaw (extend the rend finish):
held on the bar 20 ticks while the saw grinds low (`RobotDeathGrind`, shared with the small-robot cut, identical output there), then the n35
plate peel. Matrix war machine death cells katana 2 -> 3, plasma 3 -> 3, chainsaw 3 -> 3.
Takes (`C:\Users\kazda\kiro\gtai-masters\n36\routes\`, `frames.json`): `war_katana_32_before_after.mp4`, `still_war_katana_64_before_over_after.png`,
`matrix_war_blades_64_before_after.png`, `matrix_war_chainsaw_64_before_after.png`, `war_chainsaw_32_before_after.mp4`. Katana: before, the halves
part behind Rivet; after, the pop and ring land over Rivet, a clear "boss down" beat. Chainsaw at 32 px/m: nearly the same. Take scene
`project/dev/routes_n36/war_take.tscn` (env `GTAI_TAKE_WEAPON`, `_DX`, `_DY`, `_PPM`).

## R3 scores
`evidence/n36/routes/scores.json` (register-ready; robot death cells scored fresh at 64 px/m: 70 cells, mean 2.87 -> 2.89 after R2, none under 2;
hit and reaction copied from `scores_n35.json`, not re-judged). Score-2 cells: chainsaw and katana on thug and gunner (halves part behind Rivet),
claw on gunner; war machine claw, electro baton (plain power-down), hand cannon (blunt reads like the pierce topple).

## Checks
Full unit 5245 passed, 0 failed (1 known flaky); robot tests 60 after the flip; node `tools/enemy` 48/48; lint 20/20; mutation
`robot_death_table.gd` 9/10 (survivor skips a `Log.warn`). Scenarios not run (render only). Debt accepted twice (flag lists, gauntlet `ON_OFF` now
one flag per line, dev scene). DECISION lines `n36 routes R1`, `n36 routes R2`.

## Waivers retired
robot_thug, robot_gunner, sentry_turret, shield_robot `deaths_by_type` (`robot_deaths.json` + `evidence/n36/routes/scores.json`); war_machine
`fatality` (`signature_kills.json`). war_machine `deaths_by_type` stays waived: "7 of 8 types; missing electric (no route)".

## NEED director
1. Register: overlay the robot rows of `evidence/n36/routes/scores.json` onto the matrix source; `deaths_by_type` `how` text and
   `docs/enemies/pipeline.md` name `robot_deaths.json`; `--sync` / `--update`.
2. Merge clash with n36-soften on `launch_args.gd`, `gauntlet.gd`, `survival.gd` flag lists: keep both lines.
3. War machine electric: `robot_finish.gd` / `robot_finishers.json` (`never_finish: war_machine`) never shut it down: it needs its own electric death.

## Call for the owner
Chainsaw on the war machine: keep the subtle held grind before the plate peel, or give it the katana's core blow-out and ring so it reads at 32 px/m?

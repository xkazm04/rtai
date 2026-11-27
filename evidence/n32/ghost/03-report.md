# n32 ghost 03: Dent opens a path - report

## Commits
- `77ff5b751` n32 ghost 03: Dent path lab (dent_path.tscn) and the before on the current tree (landed 01:54, after the 01:41 target: a lint run and the hook took about 25 min)
- `bf64624f5` n32 ghost 03: Dent's ram shoves out of the lane (shove_dir side, shove_m 2.6, stagger 60)

## Files
- Lab: `project/dev/ghost_n32/dent_path.gd`, `dent_path.tscn`, `dent_path_case.gd`, `dent_path_input.gd`, `dent_path_table.gd` (+ `.uid`)
- Shove: `project/features/souls/ghost_deploy_strike.gd` (`_dent`), `project/features/souls/dent_lane.gd` (`side_dir`, `stagger`), `project/features/souls/ghost_attacks.gd` (DeployRow `shove_dir`, `shove_m`, `stagger_ticks`), `project/data/tables/ghost_attacks.json` (deploy.dent + doc sentence), `project/data/schemas/ghost_attacks.schema.json`
- Tests: `project/tests/unit/test_dent_drop.gd` (re-pinned + 2 new), `project/tests/unit/test_ghost_deploy_attacks.gd` (re-pinned)
- Evidence: `evidence/n32/ghost/03-dent-path-main.{json,md}`, `evidence/n32/ghost/03-dent-path-head.{json,md}`; one DECISION line in `docs/decisions.md`; `tools/debt/baseline.json` (dev_loc for the lab, +1 test line accepted)

## Commands (last lines)
- `node tools/dev/run.mjs res://dev/ghost_n32/dent_path.tscn -- --out=.../03-dent-path-{main,head}`: `ok exit 0; SCRIPT ERROR 0; unknown arg 0; flags checked: 2 against KNOWN_FLAGS`
- `node tools/lint/lint.mjs` (on Part A): `lint: all 19 checks pass over 2434 GDScript files`
- `node tools/tests/run_unit.mjs --select=test_dent_drop,test_ghost_deploy_attacks,test_dent_jab` (Part B): `unit-tests: 23 passed, 0 failed, 0 skipped`
- `node tools/debt/debt.mjs --check`: passes after `--update --accept-regression`

## Before / after (10 seeds, 4 foes 3-5 m along and within 1.2 m of a 7 m lane, 90 ticks from the ram)

| foes | clear_k >= 0.95 | mean left of 4 | walks untouched | dealt hp a deploy | dead |
|---|---|---|---|---|---|
| patrol_cop main | 10/10 | 4.0 | 10/10 | 4.0 | 40 |
| patrol_cop head | 10/10 | 4.0 | 10/10 | 4.0 | 40 |
| robot_thug main (lane, 0.4 m) | 0/10 | 0.0 | 0/10 | 4.0 | 0 |
| robot_thug try (side 2.2 m, stagger 60) | 5/10 | 3.3 | 10/10 | 4.0 | 0 |
| robot_thug head (side 2.6 m, stagger 60) | 9/10 | 3.7 | 10/10 | 4.0 | 0 |

The brief's group (patrol cops) meets the bar both before and after, but only because the 1 hp jab
kills all 4. riot_cop and swat also spawn at 1 hp in this street and die the same way (swat: 3 walks
took 1.5 hp from a shot already in flight, 0 contacts). robot_thug survives the jab, so it measures the
shove alone: side + stagger meets both bars (9/10 clear, 10/10 walks), damage not raised. Shipped ON:
shove_dir side, shove_m 2.6, stagger_ticks 60. Going back to the old behaviour takes one value: shove_dir lane.

## What I could not do
- Mutate (`tools/mutate/mutate.mjs --file=project/features/souls/ghost_deploy_strike.gd ...`): not run,
  no time before the hard stop. No score to quote.
- `run_unit --changed` and the full lint on Part B were not run. Only the 3 Dent unit files ran, plus
  the pre-commit hook. I did not run `tests/integration/test_gauntlet_ghost_kill_feed.gd` (it names
  deploy_dent, and a digest there may move).
- Part A landed 13 min late.
- The head json was recorded before a refactor that changes no behaviour: the alive and 0-tick check
  moved into `DentLane.stagger`.

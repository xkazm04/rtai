# tests/scenarios

`scenario_*.gd` extending `Scenario`, run by `tests/run_scenarios.gd` (TST-03).

`--changed` picks a scenario for a changed file when the scenario names its class or path, or when
one of its `## Watches: <path beginning> ...` lines covers it (`tools/tests/scenario_map.mjs`): use
those lines when the scenario reaches the code only through the game it plays.

`street_wave` and `torque_duel` watch the mends of run 45 by rules, not digests. Their red line names
the mend first. More seeds, or a mend broken on purpose (one line a seed in
`build/test-results/scenario-tests.log`):

    GTAI_WATCH_SEEDS=1-10 node tools/tests/run_scenarios.mjs --only=street_wave
    GTAI_WATCH_BREAK=--walk-in-n45/--street-wrecks-n45/vault/boxed node tools/tests/run_scenarios.mjs --only=street_wave
    GTAI_WATCH_BREAK=--torque-walls-n45/leaps/idle node tools/tests/run_scenarios.mjs --only=torque_duel

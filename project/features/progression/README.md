# features/progression

Feature `progression` (wk 02 lane ledger): what survives a waves run. `ProgressLedger` holds
salvage, runs, best waves, bosses, owned unlock rows, known weapons and campaign unlocks; it is
stored through `Save.progress()` (`core/save/progress_store.gd`, its own rotating GTSV pair).
`RunMeta` banks a finished run under `--meta=on` (off: no file is touched) or reads a fixed
`--meta-fixture=<abs json>` ledger that is never written. Tables: `data/tables/progression.json`.
Depends only on `core/`, `features/gauntlet` and WorldContext (LAY-05).

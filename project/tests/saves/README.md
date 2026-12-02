# tests/saves

`vN.sav` fixtures for every released save version (SAV-04). `v1.sav` is a GTSV container (save_version 1,
seq 1, a collect-call checkpoint at b2-payphone); `test_gtsv_container.gd` loads it and checks the
encoder still reproduces its bytes. Never edit a released fixture; add `v2.sav` with the v2 format.

`settings_v1.json` is a `gtai.player-settings/1` settings file (the n36 shape: volume, reduced motion, frame cap,
rumble, pacing, the three HUD bools, three key rebinds); `test_settings_migrate.gd` migrates it to the v2 store
(SAV-10) and checks every value.

`progress_v1.sav` (wk 02 CL-11) is the between-run progress pair's first body version: a GTSV container
whose body is `{schema: gtai.progress/1, version: 1, data: <ledger>}` (salvage 42, hull_1 owned, the
chainsaw known). `test_progress_store.gd` loads it. Never edit it; add `progress_v2.sav` with a v2 body.

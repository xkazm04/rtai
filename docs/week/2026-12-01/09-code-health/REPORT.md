# 09 Code health: week report (session 1)

The director saved this report from the builder's final message, because the harness refuses REPORT files written by a sub-agent. Branch `wk-09-code`, last commit `52000caaf`.

## Items

| Item | State | Commit | Bar → measured |
|---|---|---|---|
| CH-05a lint plug-ins | DONE, merged to int-week (`5bd9916e2`) | `55f721dc0` | A fixture plug-in shows up in `lint.mjs --json` (21/21). A plug-in that throws, fails to import, returns a promise or returns the wrong shape becomes a failing check, not a crash (4 tests). |
| CH-01a flag registry | DONE, merged to int-week (`7bcf3d59c`) | `3f02f5079` | See "CH-01a gates and numbers" below |
| CH-01b test-map rule | DONE | `09176c642` | See "CH-01b test-map rule" below |
| CH-01b row fields; the other 8 entry lists | NOT STARTED | | 129 copies remain in 56 dev and test lists. All 144 rows still have `kind`/`area` = `unclassified`. |
| CH-01c, CH-03 | NOT STARTED | | |
| CH-04 phase 1 GUT state guard | DONE | `688590b37` | A planted InputMap action gives exactly one LEAK line and is restored (4 tests). Full unit with the guard: 5375 tests, 0 failed. 23 scripts leak (75 lines). |
| CH-06 debt ratchet v2 | DONE | `28b3ddbb6` | A two-lane fixture merges and checks green. The 633 v1 reasons are kept as legacy ledger lines. |
| CH-07 dev/ ownership | PARTIAL | `250a36df2` | Draft `dev.json` in all 52 dev directories; `dev_manifest.mjs --check` finds 0 unowned. No archiving: that needs owner call OC-3. |
| CH-02 protocol and census | PARTIAL | `52000caaf` | See "CH-02 protocol and census" below |
| CH-05b, CH-08..CH-12 | NOT STARTED | | |

### CH-01a gates and numbers
- **Gates:**
  - lint 20/20;
  - unit 5353 passed, 0 failed (the one FLAKY is the known radio test, area 10's);
  - scenarios 68/68, including the three replay scenarios;
  - release compile: 1113 scripts loaded, 0 failed.
- **Line counts:**
  - `launch_args.gd` 276 → 109 (bar 130);
  - `gauntlet.gd` 288 → 222 (bar 245);
  - `survival.gd` 219 → 200 (bar 205).
- **Flags:** 144 rows, of which 24 are `sim: true`, the same set as the old `SIM_FLAGS`. A fixture listing all 144 int-n36 flags stays known.
- **Migration:** `migrate.mjs` is idempotent. `--adopt` was tested on a lane that had added a flag to the old list.

### CH-01b test-map rule
- A one-row diff selects 3 test files (bar 20).
- Replaying the 135 int-n36 commits that added list lines selects a median of 3 files and a maximum of 14, with 0 full-suite fallbacks (bar: median 30).

### CH-02 protocol and census
- `tools/flags/README.md` holds the flag protocol, FP-0 to FP-11.
- `census.mjs` counts 144 live rows: 56 name their before value, and 14 are read by no shipped file.
- Retirement wave 1 and `retire.mjs` are not started.

## Deviations from the plan
- **Entry-own flags:** `--seed`, `--bot` and `--result` stay in the gauntlet, survival and prologue lists. The dev runner forwards `--result` only to entries that declare it, and these three take their entry's own values.
- **Lane-name debt metric:** it went from 13 to 21 directories once `_nNN` suffixes count. That rise is one ledger line, "metric definition fixed".

## Decision lines
- [2026-12-02] DECISION tools/lint-plugins: a lint check is a file `tools/lint/checks/<name>.mjs` that exports `name` and a synchronous `check({scope, root})`. `lint.mjs` loads the files once and runs them after its own checks. A plug-in that throws or misbehaves is a failing check, never a crash. Why: five areas planned a registration line in `lint.mjs`. Rejected: a registry array in `lint.mjs` (still one hotspot); async checks.
- [2026-12-02] DECISION flags/registry: every launch flag is a row of `project/data/tables/launch_flags.json` (`gtai.launch_flags/1`), read by `FlagRegistry`. `LaunchArgs` gains `known/is_known/row/invalid`. `ReplayLog.SIM_FLAGS` becomes `FlagRegistry.shared().sim_flags()`. Entries declare only their own flags. After a conflicting merge, recover with `node tools/flags/migrate.mjs --adopt`. Why: `launch_args.gd` was over its debt cap and caused 18 of 23 full-suite fallbacks. Rejected: a sorted const; per-area registration directories.
- [2026-12-02] DECISION debt/ratchet-v2: `baseline.json` (`gtai.debt-baseline/2`) holds numbers only. Acceptances are union-merged lines in `tools/debt/accepted.jsonl`. `--accept-regression` only appends, and `--update` is the merge step's job. The lane-name metric counts `_nNN` suffixes (13 → 21, one ledger line). Rejected: `accepted` arrays in the baseline (19 of 39 merges conflicted on them).
- [2026-12-02] DECISION tests/state-guard: `TestStateGuard` takes a baseline in `gut_pre_run` and prints `LEAK: <script> <what>` after every script. Phase 1 only reports. The 75 leak lines cover the shipped InputMap installs, the melee and guard rebinds that alternate between wheel and legacy, and `ViewMode.revision`. In this run `radio_next` is first added by `test_bonus_rank.gd`, not only by `test_cast_prologue_tracks.gd`.
- [2026-12-02] DECISION dev/ownership: every `project/dev/<dir>` has a `dev.json` with `{owner_area, purpose, users, keep}`. 16 load-bearing directories are `permanent`; the rest are kept `until 2026-12-15`.

## Needs
- **Director:** merge `wk-09-code` for CH-01b, CH-04, CH-06 and CH-07. CH-06 changes the baseline format. `merge_baseline.mjs` converts a v1 side.
- **Area 10:** still owns the radio-test fix (AF-01).
- **Lanes:** after a conflict on a flag list, keep the registry side, then run `migrate.mjs --adopt`.

## For the owner
- **OC-1 to OC-3:** none built; there are no retirements or archives yet. Archiving `ghost_n32` and `recoil_n34` would delete code other lanes use, and `dev/melee` is not empty (it holds `swing_measure.tscn`).
- **OC-7 to OC-9:** left to the director.
- **A failure that predates this lane:** the guard in `tools/lint/scope.test.mjs` fails on int-week too. `tools/film/cast_door_films.mjs` and `tools/film/cast_war_films.mjs` read `tools/art`.
- **Full lane-end gate:** not run yet.

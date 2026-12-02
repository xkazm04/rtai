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


# Session 2 (saved by the director from the builder's final message)

`wk-09-code` last commit `b9c625919`; last code commit `aa5a7486d`.

- **Merged into int-week:** `87829f009`, `61452ea10`, `5bc9f6245`.
- **Committed, not merged:** CH-09 and CH-10. The int-week worktree was in the middle of the director's area-03 merge.
- **Gates on these batches:** lint on every commit; the full unit suite four times, with the last two green on the first pass; scenarios 68/68; release compile with 0 failures.
- **Not run:** the full lane-end gate.

| Item | State | Commits | Bar → measured |
|---|---|---|---|
| CH-01b row fields | DONE | `cbd92f34c`, `5c6645656` | See "CH-01b row fields" below. |
| CH-01b entry lists | PARTIAL | `cbd92f34c` | `react_matrix`, `quest1_clip` and `city_bench` now accept any registry row. Copied flag lists went from 129 to 103 (bar 0). `dev/foes_n3x` is untouched, at area 04's request. |
| CH-01c | PARTIAL | `ce10b1d0a` | See "CH-01c" below. |
| CH-02 retire tool | DONE | `469111a0d` | `tools/flags/retire.mjs` prints a per-flag dossier; `--apply` marks the row retired. |
| CH-02 wave 1 | DONE, 7 of 21 | `05767806e` `4b263402e` `8b43244ed` `ba6016695` `3b0b6dca7` `09ea41e5c` `c460fbc33` | See "Wave 1 retirements" below. |
| CH-03 sim tapes | PARTIAL | `5c6645656` | See "CH-03 sim tapes" below. |
| CH-04 phase 2 | DONE | `eb2a9c92a` | See "CH-04 phase 2" below. |
| CH-05b tool-test tiers | DONE | `1a66b07b5` | `run_tools.mjs` gates all 174 tool test files: 159 fast, 13 slow, 3 quarantined (bar ≤ 5). |
| CH-08 | PARTIAL | `9f96efdd3`, `92c95638e` | See "CH-08" below. |
| CH-09 boot boundary | DONE, not merged | `661ec69fc` | Layers rule 5: a features file may not name a boot class. A shrink-only ratchet holds today's 16 classes across 228 feature files, and a planted reference fails lint. |
| CH-10 sweep | DONE, not merged | `aa5a7486d` | `tools/merge/sweep.mjs` is a dry run by default. It finds 17 Temp leftovers, 8 of them stale. `.gitignore` gains `*.stackdump` and `/.spark/`. |
| CH-12 | PARTIAL | | Mutation testing on `flag_registry.gd`: 12/12 mutants killed. |
| Scope-guard failure | FIXED, merged | `7421a6ed1` | The two film tools are now exempt. |
| CH-07 archive, CH-11 | NOT STARTED | | The archive waits on owner call OC-3. |

### CH-01b row fields
- All 144 rows are classified: arm 81, dev 37, capture 10, setting 9, experiment 5.
- Every arm has `before` and `default`, and every row has an FP-3 retire trigger.
- One correction: `--plasma-wide` moved from arm to experiment.

### CH-01c
Done:
- Lint v2 fails on a retired flag literal and on a value the row doesn't allow.
- Boot warns about a retired argument.
- `LaunchArgs.on()` is added.

Not done: rows for the roughly 98 flags whose code reads OS arguments directly.

### Wave 1 retirements
- **Retired:** `--strike-sync`, `--hit-class`, `--pullback`, `--torch-off-arm`, `--gun-off-claw`, `--ray-ink`, `--flame-embers`.
- **Gates after retiring:** unit 5374/0, scenarios 68/68, release compile 1113/0.
- **Skipped, 12 flags** whose decision line still has an open re-check: `--boss-cam-ease`, `--throw-sync`, `--throw-windup`, `--rig-order`, `--shot-trail`, `--held-pitch`, `--shot-lift`, `--showcase`, `--pickup-hover`, `--pickup-disc`, `--saw-part`, `--weapon-rack`.
- **Skipped, 2 flags** whose before is a test fixture: `--weapon-rim`, `--held-small`.

### CH-03 sim tapes
- Six more flags are sim rows, taking the count from 24 to 30: `--damage-types`, `--foe-sig`, `--foe-press`, `--foe-wall`, `--foe-flank`, `--robot-deaths`.
- Tapes now name these flags and replay them faithfully. Before this, a tape replayed typed damage as on.
- Not done: the default-flip half.

### CH-04 phase 2
- The guard restores shared state after every test script.
- `run_unit` fails when a leaking script isn't listed in `leak_allow.json`, which holds 77 scripts and only shrinks.
- Three full runs in a row were green on the first pass (5482/0, 5482/0, 5498/0), with 0 FLAKY. The radio-test flake is gone.

### CH-08
- `run_scenarios --changed` is added. Over the last 200 commits it fell back to the full suite on 17 % of them (bar 20 %), with a median of 5 of 68 scenarios (bar 15).
- A schema change now maps to the same tests as its table.
- 7 files moved to the slow tier.
- Not done: the import stamp and the compile guard.

### Quarantined tool tests
- `tools/evidence/cites.test.mjs` (area 09): a decision line cites `evidence/n35/swatriot/feet.md`, but the file is at `feet/feet.md`. The fix belongs in `docs/decisions.md`.
- `tools/gauntlet/tune.test.mjs` (area 02): expects 3.2, gets 2.
- `tools/ground/props/strip_cards.test.mjs` (area 05): expects 8 cards, gets 3.

## Decision lines (session 2)
- [2026-12-02] DECISION flags/rows: all 144 launch-flag rows are classified (arm 81, dev 37, capture 10, setting 9, experiment 5). Arms carry `before` and `default`. Retire triggers follow FP-3: arms retire 7 days after the default turns on; area 08's perf arms are kept. Rejected: leaving rows unclassified (lint v2 needs the kinds).
- [2026-12-02] DECISION flags/retire: retired in wave 1 (OC-1 A): --strike-sync, --hit-class, --pullback, --torch-off-arm, --gun-off-claw, --ray-ink, --flame-embers. Each one's before is its row's `before_commit`; film it with `node tools/film/compare.mjs <shot> --a=<sha>`. 14 OC-1 rows were skipped: 12 with an open re-check, 2 used as test fixtures.
- [2026-12-02] DECISION flags/sim-tapes: --damage-types, --foe-sig, --foe-press, --foe-wall, --foe-flank and --robot-deaths are now sim rows, so tapes name them. Effective defaults are not recorded: FoePress treats an absent flag (follow the data) differently from on, so recording a default would change behaviour until readers use `LaunchArgs.on()`.
- [2026-12-02] DECISION tests/state-guard phase 2: the GUT guard restores the baseline after every script. `run_unit` fails on a leaking script missing from `tools/tests/leak_allow.json`, which only shrinks (77 scripts: 74 InputMap, 3 ViewMode.revision). The radio-test flake is gone.
- [2026-12-02] DECISION tools/tool-tiers: every `tools/**/*.test.mjs` goes through `tools/tests/run_tools.mjs`. The commit hook runs the fast tier and a full lint runs all of them. A slow or quarantined entry needs a reason; a quarantined one also needs an owner area. Rejected: lint's list of 5 directory globs (79 files ran in no gate).
- [2026-12-02] DECISION tests/selection: `run_scenarios --changed` maps changes through the reach index. A change that reaches no scenario runs a 5-scenario smoke set. The full suite runs only for autoloads, tests/support, schemas and project.godot.
- [2026-12-02] DECISION arch/boot-boundary: layers rule 5. A features file may not name a boot/ class. Today's 16 classes are held by a shrink-only ratchet over 228 files. Rejected: a hard ban now.

## Needs and owner items (session 2)
- **Director:** merge `wk-09-code` (CH-09, CH-10).
- **Lanes:**
  - A features file that names a boot class (`Ink`, `CollectCallStage`, …) now fails lint.
  - A new test that installs the shipped InputMap must erase it in `after_all` or add an allowlist line.
- **Owner calls:**
  - the 12 OC-1 flags with open re-checks;
  - OC-3, OC-7, OC-8 and OC-9 are still open.


# Session 3 (saved by the director from the builder's final message)

This batch is merged into int-week at `1f6b6b5de`.
- **Gate:** the full lane-end gate passed on `ae75951fa`.
- **Merge conflict:** `launch_flags.json` conflicted with 02's `boss_counter`/`boss_intel` rows. All the rows are kept.

| Item | State | Commit | Result |
|---|---|---|---|
| StageCells move | DONE | `81bdc89b6` | See "StageCells" below |
| CH-11 | DONE | `81bdc89b6` | See "CH-11" below |
| CH-12 | PARTIAL | `c91192fdd` | See "CH-12" below |
| CH-08 | DONE | `c91192fdd` | See "CH-08" below |
| CH-01c | DONE | `c91192fdd` | See "CH-01c" below |
| CH-01b | DONE (bar not met) | `c91192fdd`, `ae75951fa` | See "CH-01b" below |

## StageCells
StageCells moved to `features/city/`, not `core/`. It wraps the feature classes `CityGen`, `CitySimSolid` and `CitySystem`, which `core/` may not name (layers rule 3).

`first_solid` and `first_solid_in` are untouched, and the ratchet row is dropped. Tests reached by the move pass: unit 958/0, scenarios 37/37.

## CH-11
- **STANDARDS 1.1:**
  - section 2 tree;
  - LAY-08 (flags in the registry);
  - TST-09 (tests restore shared state);
  - LAY-05 as a ratchet;
  - TST-02 → GUT 9.7.1;
  - section 21 rewritten.
- **AGENTS.md:** cut from 18.5 to 7.5 KB (bar 10 KB). The rare commands moved to `tools/README.md`.
- **`docs/deviations.md`:** lists the 22 DEVIATION lines with their trigger status.

## CH-12
- **`replay_flags.gd`:** 6 of 6 mutants killed.
- **`replay_log.gd`:** 2 of 7 killed. Two survivors are equivalent mutants, and tests now cover the three real gaps.
- **Stopped:** `rng_registry`, `sim_clock` and `launch_args`. Each one's mutants run almost the whole suite, which takes over 2 hours under the resource rule. These need the quiet window.

## CH-08
- **Import stamp:** `run_unit` skips `--import` when HEAD and `project/` match the last successful import. `--import` forces it.
- **Compile guard:** `--changed` load-checks the dev scripts that name a changed class or path. A planted rename was caught.

## CH-01c
- **New rows:** 98 rows for flags that shipped code reads straight from the OS args: 61 arms, 32 dev, 3 experiments, plus the `--art-` and `--ghost-` families. The kind of each was set by a rule applied to its reader line.
- **Lint:** fails any shipped flag literal without a row.
- **Total:** 276 rows on int-week.

## CH-01b
- 50 more dev entries take registry rows, and copied lists dropped from 90 to 46.
- The 46 left are:
  - `dev/foes_n3x` (left alone);
  - `range` (06's);
  - two `rivet_motion` courses;
  - test files.

## Things to know
- **Commit-hook trap:** if other paths are staged when you commit with a pathspec, the hook lints an export of the index, and that export lacks real PNG content. The `textures` check and `tools/ground/props/audit.test.mjs` then fail falsely. The fix belongs in `tools/gate/staged_tree.mjs`.
- **Slow tool tier:** `tools/gauntlet/batch.test.mjs` (02) moved there, because it asserts a wall-clock ratio.
- **Debt ledger:** 11 lines appended (gdformat reflows, and `load_all.gd --only`).

## Decision lines (session 3)
- [2026-12-02] DECISION arch/stage-cells: StageCells (with 07's first_solid) moves from boot/collect_call to features/city, and its boot ratchet row is dropped. Rejected: core/, because it wraps CityGen, CitySimSolid and CitySystem, and core may not name features (layers rule 3).
- [2026-12-02] DECISION docs/standards-1.1:
  - STANDARDS 1.1 adds LAY-08 (flags live in the registry) and TST-09 (tests restore shared state), notes LAY-05 as a ratchet, and resolves TST-02 to GUT 9.7.1.
  - AGENTS.md stays under 10 KB, with the rare rows moved to tools/README.md.
  - docs/deviations.md lists each DEVIATION line's trigger status.
- [2026-12-02] DEVIATION LAY-01: quest 1 (boot/collect_call/) and the prologue (boot/prologue/) are feature code in the composition root. Re-check: when layers rule 5 and area 01 allow a pure-move lane.
- [2026-12-02] DECISION flags/direct-reads: rows for the 98 flags that shipped code reads straight from the OS args, each classified from its reader line. Lint now fails any shipped flag literal without a row or family.
- [2026-12-02] DECISION tests/import-stamp + compile-guard: run_unit skips --import when HEAD and project/ match the last successful import (--import forces it). --changed load-checks the dev scripts that name a changed class or path, through tests/load_all.gd --only.

## For the owner
- Should the owning areas skim the CH-01c rows that were classified automatically?
- OC-1: 12 flags with open Re-check clauses are still waiting.
- OC-3, OC-7, OC-8 and OC-9 are still open.
- The rest of CH-12 needs the quiet window.


# Session 4 (saved by the director from the builder's final message)

`int-week` is at `e38af0735`. The last commit on `wk-09-code` is `8a95463c2`.

| Item | State | Commit | Result |
|---|---|---|---|
| Hook trap | DONE, merged (`a2e8487f9`) | `9de6c477e` | See "Hook trap" below |
| OC-1 wave 1b | DONE, merged (`00ecd2874`) | `726d98ed7` … `234c25222` | Retired one commit each: `--throw-sync`, `--rig-order`, `--shot-trail`, `--shot-lift`, `--saw-part`, `--weapon-rack`, `--weapon-rim`, `--held-small`. Full unit 5750/0, scenarios 11/11 (changed set), release compile 1192/0 |
| Retire dossier fix | DONE, merged | `fa6a77d04` | The dossier now lists tests and dev scripts that use the reader's static without naming the flag |
| `docs/flags.md` | DONE, merged (`e38af0735`) | `8a95463c2` | See "`docs/flags.md`" below |
| CH-12 heavy files | LEFT for the quiet window | | `rng_registry`, `sim_clock`, `launch_args` |
| CH-07 archive | WAITING on owner call OC-3 | | |

## Hook trap
- **Cause:** the hook's snapshot left out binary files and kept LFS pointers.
- **Fix:** a binary that is unchanged in the working tree is copied from the tree. One that differs is checked out of the index with LFS smudge.
- **Tests:** they cover a clean PNG, an edited PNG, and a full hook run with an unrelated path dirty.
- **Skipped in the snapshot:** three tool tests that need the real checkout, each with a stated reason.

## `docs/flags.md`
- Generated by `node tools/flags/census.mjs --doc`.
- Lists 261 live rows and 15 retired ones.
- 75 of 131 arms show READY. That count does not yet apply the seven-day rule or the owner's tick.

## Still needs the owner (6 OC-1 flags)
- **`--boss-cam-ease`:** waits on the owner's eye on the King and Servo clips.
- **`--throw-windup`:** waits on the owner's judgement of the holds. No decision recording it was found.
- **`--held-pitch`:** waits on three things: a view70 row, the owner's verdict on the side read, and the equipped Rivet frames. It has two befores, `off` and `squash`.
- **`--showcase`, `--pickup-hover`:** wait on the showcase sheets and a true 70 long-gun sheet.
- **`--pickup-disc`:** waits on the owner's armory walk and an in-motion check.

## Decision lines (session 4)
- [2026-12-02] DECISION gate/staged-tree: the pre-commit snapshot carries real binary bytes. A binary unchanged in the working tree is copied from the tree; one whose staged copy differs is checked out with LFS smudge. Tool tests that need git history, git worktrees or evidence data skip in the snapshot with a stated reason (`tools/lib/checkout.mjs`). Rejected: keeping binaries out of the snapshot.
- [2026-12-02] DECISION flags/retire wave 1b: retired --throw-sync, --rig-order, --shot-trail, --shot-lift, --saw-part, --weapon-rack, --weapon-rim and --held-small, after reading each Re-check against the code. Each before is its row's `before_commit`. Six OC-1 rows stay with the owner.
- [2026-12-02] DECISION flags/census-doc: `docs/flags.md` is generated by `node tools/flags/census.mjs --doc`. The seven-day clock and the owner's tick are still read by hand.

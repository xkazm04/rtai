# RTAI week plan 2026-12-02 .. 2026-12-08, area 09: code health

Planner: area 09 (architecture, launch-flag retirement, `dev/` and `tools/` sprawl, the debt ratchet,
test and tooling velocity). Base: `main` at `28ab137b1` and `int-n36` at `502fba491` (all 11 n36
lanes, 92 commits; expected on main before Day 1). Every number below was measured on 2026-12-01
with read-only tools; Appendix A has the commands, so a builder can re-measure the "before".

Scope rule for the week: code health serves the other nine areas. Every item names the lanes it
makes faster or safer. Nothing here moves gameplay code for tidiness alone.

## 1. Summary

1. **Flags get one home by 12:00 on Day 1 (CH-01).**
   - `project/boot/launch_args.gd` is 268 lines on main and 276 on `int-n36`. Its `KNOWN_FLAGS` has
     136 entries (144 on `int-n36`, `launch_args.gd:4-183`).
   - The gauntlet entry copies 35 game flags plus 14 in `ON_OFF`. It is 288 lines on `int-n36`,
     12 under the 300-line hard stop.
   - Survival copies 18 game flags, and 8 more entries copy up to 11 each. `ReplayLog.SIM_FLAGS`
     (`project/core/replay/replay_log.gd:10`) is a third hand-kept list.
   - Areas 03-07 alone plan 30 or more new flags this week, and 01, 02, 08 and 10 add more. Without
     a move, `launch_args.gd` and `gauntlet.gd` cross the 300-line lint stop mid-week.
   - Since 2026-11-28, `launch_args.gd` was resolved in 14 of 39 merges and `gauntlet.gd` in 13.
     Five of the nine n36 lanes edit `launch_args.gd`.
   - `launch_args.gd` is also an autoload, so editing it makes `run_unit --changed` run every test.
     It caused 18 of the 23 FULL fallbacks over the last 200 commits.
   - CH-01 moves every list into one data table, `project/data/tables/launch_flags.json`. After
     that, a new flag is one row.
2. **A flag protocol the other plans can cite, and the first retirements (CH-02, section 5.1).**
   - 516 distinct `--name` literals are in project GDScript (526 on `int-n36`). 98 are read in
     shipped code without being in any list.
   - At least 74 shipped flags keep an off/before arm only to reproduce a before. 43 of those
     before-arms have no tool, reel or dev user. 33 test files exercise off arms.
   - FP-1..FP-11 make each flag a row with an owner, kind, sim bit and retire trigger.
   - A retired before stays filmable from its commit (`node tools/film/compare.mjs <shot> --a=<sha>`).
   - Wave 1 retires up to 21 cold, view-only befores that the owner ticks (OC-1).
3. **Unit runs stop failing on shared state (CH-04, with area 10's AF-01).**
   - Since 2026-11-24 the flake ledger has 228 records, and 210 are one test:
     `test_audio_driving.gd` `test_the_radio_action_changes_the_station_only_while_driving`.
   - Cause, measured here:
     - `tests/integration/test_cast_prologue_tracks.gd:7-9` re-installs the shipped InputMap after
       each test.
     - Integration scripts run first in a full run.
     - The radio test then adds `radio_next` unconditionally (`test_audio_driving.gd:66`) and gets
       "Unexpected Errors: Condition input_map.has(p_action) is true".
   - Every full run in every lane fails once, re-runs the file (6.5-22.4 s) and reports FLAKY.
   - Area 10 fixes the test. CH-04 adds the GUT state guard, so this class of failure (also the
     42/23/10-test burst flakes on shared view state) cannot return, and names the leaker.
4. **The debt ratchet stops being a merge hotspot (CH-06).**
   - `tools/debt/baseline.json` was touched by 222 of 2,112 commits since 2026-11-24. It was
     resolved in 19 of the 39 merges since 2026-11-28.
   - It stores 579 accepted-regression strings (633 on `int-n36`), 355 of them for `dev_loc`.
     `dev_loc` still grew from 18,080 to 53,613 lines since 2026-11-06 (55,077 on `int-n36`).
   - CH-06 turns acceptances into union-merged ledger lines, so lanes never rewrite the baseline.
     The lane-name metric also learns the `_nNN` suffix it misses today.
5. **Every tool test runs somewhere, nothing slow sits in the commit hook, and lanes run only what
   their change reaches (CH-05, CH-08).**
   - 79 of the 164 tool test files run in no gate. Timing-bound adversarial tests sit in the
     commit hook.
   - JOURNAL FRICTION lines record commits killed after 20-45 min in the hook.
   - `tools/lint/lint.mjs` gets one registration line from each of five areas this week.
   - The 68-scenario suite (494 s summed) has no selection mode. Every unit run re-imports
     (10-24 s).
   - CH-05 adds a lint plug-in directory and two test tiers. CH-08 adds `run_scenarios --changed`,
     an import stamp and a real slow tier.

## 2. Current state (measured)

### 2.1 Code by layer (main; own `.gd` = 2,662)

| Layer | Files | Lines | Notes |
|---|---|---|---|
| `boot/` | 88 | 9,777 | The composition root, plus quest 1 (`boot/collect_call/`: 34 files, 3,721 lines) and the prologue (`boot/prologue/`: 36 files, 4,060 lines and 114 PNGs). Both are feature code in the root (LAY-01). |
| `core/` | 58 | 5,196 | `world_context.gd`, `world_system.gd`, events, rng, clock, replay, render, save. Small and clean. |
| `features/` | 949 | 98,988 | combat 289 / 29,097; souls 142 / 14,508; characters 112 / 12,854; player 74 / 7,706; city 63 / 7,621; bosses 55 / 6,718; gauntlet 42 / 4,024; arena 32 / 3,277. `menus`, `input`, `crowd` and `camera` hold no `.gd` (README-only since 2026-11-02). |
| `dev/` | 544 | 53,613 | 49 dirs and 7 loose scripts. `int-n36` adds 49 files (`range` 20, `test_menu` 9, `routes_n36` 3, ...) for 55,077 lines. |
| `tests/` | 1,023 | 98,700 | 914 unit and integration files (5,259 tests); 68 scenarios. |

### 2.2 Size caps and the debt ratchet

- The hard caps hold: no file over 300 lines and no function over 40.
- Debt piles up right under the caps:
  - 15 files at 270 lines or more (17 on `int-n36`).
  - 99 files over 200 lines (105 on `int-n36`).
  - 161 functions of 36-40 lines, 25 of them at exactly 40.
- Lanes edit these near-cap shipped files weekly (commits since 2026-11-17 in brackets):
  - `features/arena/arena_rigs.gd` 294 [17]
  - `features/combat/react/react_link.gd` 296 [10]
  - `boot/collect_call/view/fx_view.gd` 277 [7]
  - `features/combat/weapons/art/weapon_fx_art.gd` 287 [6]
  - `boot/collect_call/collect_call_stage.gd` 286 [6]
  - `boot/quest1_game.gd` 273 [5]
  - `features/combat/kills/kill_view.gd` 296 [4]
  - `features/player/rivet_held_view.gd` 282 [4]
- On `int-n36`, `dev/gauntlet/gauntlet.gd` is 288 lines and `boot/launch_args.gd` is 276.

| Debt metric (`tools/debt/baseline.json`) | main | int-n36 | Accepted-regression strings (main / int-n36) |
|---|---|---|---|
| `files_near_cap` | 15 | 17 | 27 / 40 |
| `files_past_soft_cap` | 99 | 105 | 154 / 171 |
| `direct_cmdline_reads` | 177 (shipped 70) | 178 | 29 / 30 |
| `dev_loc` | 53,613 | 55,077 | 355 / 377 |
| `lane_named_dev_dirs` | 12 | 13 | 13 / 14 |
| `unused_class_names` | 29 | 29 | 1 / 1 |

- `node tools/debt/debt.mjs --check` passes on main.
- Blind spot: `LANE_NAME` (`tools/debt/metrics.mjs:13`) matches a lane prefix only (`n7_...`).
  - The 14 suffix-named dirs (`foes_n31`, `fight_n33`, `armedrun_n35`, ...) count only when
    nothing references them.
  - So 8 of them (10.9k lines) are invisible to the metric.

### 2.3 Launch flags

| | main | int-n36 |
|---|---|---|
| `KNOWN_FLAGS` in `boot/launch_args.gd` | 136 | 144 (+ `--hit-answer --hud-fx --light-floor --own-pieces --ranged-tell --war-fatality --war-overload --war-saw-pop`) |
| Distinct `--name` literals in project GDScript | 516 | 526 |
| ... read in shipped code (`boot/ core/ features/`) | 219 | 227 |
| ... read in shipped code but in no list (`static var x := not OS.get_cmdline_user_args().has(...)`, `CastFlags`, `ArenaArgs`) | 98 | 98 |
| ... read only under `dev/` / only in tests | 286 / 11 | 288 / 11 |
| `KNOWN_FLAGS` read only by dev or tests / read by nothing | 15 / 1 (`--devtools`) | 15 / 1 |
| Game flags copied into entry lists | | 125 entries in 11 lists |
| `ReplayLog.SIM_FLAGS` | 24 | 24 |

- **Copied lists.** The 125 copies on `int-n36`:
  - gauntlet 35 + `ON_OFF` 14, survival 18
  - `dev/fight_n33/matrix/react_matrix.gd` 11, `dev/foes_n33/kind_probe.gd` 11
  - `dev/foes_n31/play_take.gd` 9, `dev/frames/quest1_clip.gd` 9, `dev/foes_n31/waiting_probe.gd` 7
  - `boot/prologue/prologue_game.gd` 4, `dev/bench/city_bench.gd` 4, `dev/ghost_n31/ghost_n31_take.gd` 3
  - The gauntlet also hand-codes value checks per flag (`int-n36:project/dev/gauntlet/gauntlet.gd:240`).
- **Befores.**
  - A regex census finds at least 74 shipped flags with an `off`/`before`/`legacy`/`grid` arm. 18
    more have other before values (`--rivet-walk=bob|4|walk8`, `--rivet-flame=cone|side|all`, ...).
  - 43 of the 74 have no `tools/`, reel or `dev/` user of the before arm. 33 test files pass an
    `=off` arm.
  - 24 of the 53 early (n7-n17) befores are read only by files untouched since 2026-11-24
    (section 6, OC-1).
- **Replay gap (SIM-05).** Sim-affecting flags flipped since n33 are not in `SIM_FLAGS`:
  `--damage-types`, `--foe-sig`, `--foe-press`, `--foe-wall`, `--foe-flank` and `--robot-deaths`.
  - A tape recorded with one of them does not say so.
  - Replaying it without the same command-line flag diverges.
  - The one default flip handled so far was hand-coded: the claw graze (`features/player/replay_flags.gd:28-31`).
- **Silent misses.** `LaunchArgs.value("--x")` is `""` for any flag missing from `KNOWN_FLAGS`
  (`tools/style/launch_flags.mjs`, n15 FRICTION).
  - The main scene warns about every flag that `CastFlags` and the direct readers accept
    (`boot/boot.gd:9-10`), because they are not in the list.

### 2.4 Merge hotspots

| File | Merges resolving it since 11-17 (174) | Since 11-28 (39) | Commits touching it since 11-24 (2,112) |
|---|---|---|---|
| `tools/debt/baseline.json` | 74 | 19 | 222 |
| `project/boot/launch_args.gd` | 28 | 14 | 61 |
| `project/dev/gauntlet/gauntlet.gd` | 15 | 13 | 63 since 11-17 |
| `project/data/tables/ghost_hover.json` | 12 | 0 | |
| `docs/decisions.md`, `steam/ai-provenance/*.jsonl` | 84, 32 | 30, 12 | union-merged, never conflict |

- **Active lanes.** Of the nine active n36 lanes, 5 edit `launch_args.gd`, 6 edit `gauntlet.gd`
  and 6 edit `baseline.json`.
- **Next week, from the sibling plans:**
  - Flag lists: 01, 02, 03, 04, 05, 06, 07, 08 and 10.
  - `tools/lint/lint.mjs`, one registration line each: 01, 05 (`art-imports`), 06 (`po-lint`),
    08 (`textures`) and 10 (`audio-assets`, plus a `LANE_TABLE_DIRS` line).
  - `baseline.json`: every area.
- **Lane docs.** Root `JOURNAL.md`/`REPORT.md` conflicts no longer occur: `tools/merge/morning.mjs`
  moves them, and there are 0 since 11-28.

### 2.5 Tests and gates

- **Unit.**
  - The n35-humans full run: 914 files and 5,259 tests, with GUT's summed suite time 100.6 s.
  - The five full runs on 2026-12-01 spent 126-404 s inside GUT, plus an explicit `--import` of
    10-24 s every run (`tools/tests/run_unit.mjs:189`).
  - All five exited 1 and re-ran the radio file.
  - A one-file selection still costs import 9.9-19.5 s plus GUT 6.6-20.4 s.
  - The top 10 files are 32 % of suite time, yet the slow tier holds one file (`tools/tests/tiers.json`).
- **`--changed` over the last 200 commits** (`node tools/tests/test_map.mjs --history=200`):
  - 124 commits touch `project/`. 23 of them (19 %) fall back to FULL: `launch_args.gd` 18,
    `data/schemas` 4, `tests/support` 1.
  - Selection size of 911 files: p25 3, median 25, p75 153.
  - Hub files: `combat_arena.gd` reaches 390 tests, `sim_loop.gd` 256.
- **Scenarios.**
  - 68 scenarios, 493.9 s summed on the last integration gate. The 8 slowest are 300 s:
    `prologue_pilot` 74.8, `arena_squad` 58.5, `brutality_kills` 51.1, `corpse_horde` 32.5,
    `showcase_reel` 23.8, `quest1_input` 23.5, `autosave_input` 18.2, `showcase_director` 18.0.
  - There is no selection mode, so lanes run all 68 ("~8 min on a loaded machine",
    `tools/tests/run_scenarios.mjs:24`).
- **Integration gate** (`build/gate/*/gate.json` in `gtai-wt/int-n24`):
  - 22 runs from 11-23 to 12-01. Evidence took 676-2,702 s (median 919 s), plus reels of about 283 s
    per view x 3.
  - 6 of the 22 failed: real unit failures 5, a scenario 1, lint tool-tests 1, and a `load_all`
    access violation (exit 3221225477) 1.
  - A lane-end gate holds the lane's one Godot for about 30-40 min (`tools/gate/run.mjs` header).
- **Release compile.** `node tools/tests/release_compile.mjs` was green on the last gate (1,112
  loaded, 0 failed).
- **Mutation.**
  - Per-file scores exist in lane REPORTs: `riot_attack_card.gd` 17/18, `robot_death_type.gd` 15/16,
    `foe_sig_scan.gd` 13/16.
  - None is recorded for `core/replay`, `core/rng`, `core/clock` or `boot/launch_args.gd`.
  - `mutate.mjs` is GDScript-only (n35-register REPORT).

### 2.6 Flakes

- **Ledger.** `%LOCALAPPDATA%/gtai/flakes.jsonl` holds 356 records since 11-07, and 21 tests have
  3 or more. Since 11-24 there are 228 records, 210 of them the radio test.
  - The log says `InputMap already has action "radio_next"`.
  - At least 20 test files call `PlayerActions...install()`, and only 2 ever erase an action.
- **Bursts.** Single runs failed 42 tests (n19-move, 11-19), 23 + 23 (n11-combat, 11-10) and 10
  (n23-street, 11-28).
  - All were "straight down" / "default view" tests: shared `ViewMode` state.
  - `tests/support/gut_pre_run.gd:8` sets the view once per run.
- **Static state.** 369 `static var` in 202 shipped files hold state, much of it flag state set
  from OS args when the class loads.

### 2.7 Tool tests and the commit hook

- **Coverage.** 164 tool test files hold about 1,300 tests.
  - Lint's `tool-tests` step runs 5 dirs, 52 files (`tools/lint/lint.mjs:165`).
  - The AGENTS.md manual glob covers 46 more: lib, lint, tests, debt, evidence, dev, selftest
    and enemy.
  - 79 run in no gate: gauntlet 22, ground 18, melee 10, mutate 9, perf 4, export 3, fight_n33 3,
    godot 3, reel 3, handheld 2, art 1, ghost 1.
  - A new tools dir, such as area 03's planned `tools/balance`, is ungated unless someone edits
    AGENTS.md.
- **Hook path.** 25 tests are adversarial `*.break.test.mjs` files, 15 of them inside lint's dirs.
- **FRICTION** (n33-n35 JOURNALs):
  - Commits killed after 20-45 min in the pre-commit lint, leaving stale `index.lock` files.
  - Hook failures under load from `tools/merge/morning_run.break.test.mjs:134` (a 0.04-minute
    step budget) and `tools/merge/step_guard.break.test.mjs:277`.
  - `tools/merge/clash.test.mjs` failing on an inherited env var.

### 2.8 `dev/`

- **Size.** 544 files and 53,613 lines (55,077 on `int-n36`), +35.5k lines since 11-06 (about
  1,400 a day).
- **Lane-named dirs.** 14 suffix-named dirs hold 13,014 lines, and `int-n36` adds `routes_n36`.
- **Orphans.** 6 dirs nothing references: `ghost_n32` 910, `foes_n34` 283, `recoil_n34` 245,
  `deaths_n35` 170, and empty `cheats` and `overlays`. `melee` is empty too.
- **Stale.** 25 dirs (24,588 lines) are untouched since 11-24.
- **Dev rot breaks gates.** `tests/load_all.gd:2` compiles all of `dev/`.
  - The n33 gate failed twice on dev probes naming constants that shipped code had moved or
    removed: `dev/fight_n33/flash/flash_take.gd:61` and `dev/fight_n33/moves/move_shape.gd:64`
    (n33 JOURNAL 23:20, 23:46).
  - `--changed` skips `load_all`, so a lane cannot see this before the gate.
- **Exports.** The showcase exports ship `dev/` (`project/export_presets.cfg:85`).
- **Test users.** 17 test files load `res://dev/...` paths: gauntlet, rivet_arsenal, bots,
  foes_n31, arena, survival, test_player, rivet_motion, prologue_yard and cast.

### 2.9 Architecture

- **LAY-05 does not hold.** It says "features depend only on core and WorldContext".
  - 438 of 949 feature files name another feature's class.
  - 188 name a `boot/` class, a dependency on the composition root.
  - The `boot/` classes named most: `Ink` 99 files, `CollectCallStage` 48, `ArenaArgs` 29,
    `StagePilot` 19, `CollectCallView` 16.
  - `Ink` (`boot/collect_call/view/ink.gd`) is a 66-line colour and draw helper with no game
    dependency.
- **No lint guards this.** The layers lint covers `dev/`/`tests/` names and core-to-features only
  (`tools/lint/layers.mjs:37`). Its allowlists: 6 naming entries and 2 core-to-features
  (`SimConst`).
- **Placeholder features.** `features/menus|input|crowd|camera` are README-only:
  - camera code is in `core/render/camera_rig.gd` and `features/bosses/boss_cam.gd`;
  - input is in `features/player`;
  - menus are in `boot/quest1_card.gd` and `quest1_settings_panel.gd`;
  - crowd is in `features/city`.
- **The core is sound.** `WorldContext` is typed and built once (`boot/world.gd`), and there are
  7 of 7 autoloads.

### 2.10 Repo hygiene

- **`.git` is 8.2 GB.**
  - Objects are 2.4 GB: 121,975 loose objects (1.63 GiB), 33 pack files without an `.idx`
    (323 MB of garbage) and 19 packs (150 MB). LFS is 5.7 GB.
  - A stale `.git/gc.pid` dates from 11-24.
- **`evidence/`.** 17,465 of the 29,717 tracked files (59 %) are under `evidence/`: 7,620 JSON,
  4,187 `.log`, 2,379 PNG.
  - At HEAD that is 3.4 GB of LFS plus about 312 MB of plain blobs: JSON 234 MB, logs 35 MB, and
    25 MB of GIFs not tracked by LFS.
  - Every lane worktree checks out 3.6 GB of it. 12 worktrees take 6.1-12 GB each; C: has 347 GB
    free.
- **Untracked at the root:** 3 `*.stackdump` files, `.spark/` and `docs/spike3d/`.
- **Leftovers in `%LOCALAPPDATA%\Temp`:**
  - 4 `gtai-mutate-*` worktrees and `gtai-gate-502fba491578` (prunable);
  - `gtai-melee-baseline-*` (locked, 213 MB);
  - 4 `gtai-precommit-*`, 2 `gtai-merge-clash-*`, `gtai-break-git-*`, `gtai-lintscope-*` and
    `gtai-release-compile`.
- **Remote and CI.** `origin/main` is 212 commits behind main.
  - `.github/workflows/ci.yml` has not changed since 11-02 and still says "Not yet run remotely"
    (`:3`), though the remote now exists.
  - It checks out LFS in 3 jobs. Its run status is unknown.

### 2.11 Stale standards

- **STANDARDS.md is still v1.0 of 2026-11-02:**
  - The §2 tree (`STANDARDS.md:42`) misses 13 of the 27 feature folders (souls, player, bosses,
    gauntlet, arena, quest, save, survival, ...) and `boot/collect_call`, `boot/prologue` and
    `quests/`. Four of the folders it lists are empty placeholders.
  - TST-02 (`:510`) still asks for a gdUnit4-vs-GUT spike, but GUT 9.7.1 was chosen.
  - §20 "Measured today" is the spike gate.
  - §21 (`:732`) describes the spike.
  - §22 (`:759`) is the done day-one checklist.
  - §23 (`:840`) has Q1 resolved and Q3 partly decided (the Linux depot, 2026-11-08).
- **Fired DEVIATION triggers:**
  - GIT-01 "when the GitHub remote exists" (`docs/decisions.md:8`): origin exists.
  - TST-04 "the first export ticket" (`:26`): windows-slice and showcase exports exist, but
    `tools/pck_audit` is still a README.
- **Decisions log.** 481 decision lines carry a `Re-check` clause (151 of them name a flag), and
  24 lines are DEVIATIONs. `docs/decisions.md` is 1.15 MB.
- **AGENTS.md** is 14.8 KB, read by every agent session.

### 2.12 Gaps, ranked by what they cost the other areas

| # | Gap | Who pays | Item |
|---|---|---|---|
| 1 | Flags in three or more hand-kept lists at the line caps: merge hotspots, FULL test fallbacks, a 300-line stop mid-week | every area adding flags (30+ this week) | CH-01 |
| 2 | About 75-100 befores and no retirement rule | every lane reading flags; 33 test files | CH-02, CH-03 |
| 3 | Order-dependent unit failures and shared static state | every full unit run (about 230 FLAKY records a week) | CH-04 (+ 10 AF-01) |
| 4 | Debt baseline churn (49 % of merges) and the suffix blind spot | every merge | CH-06 |
| 5 | 79 ungated tool test files, timing tests in the hook, `lint.mjs` as a registration hotspot | every commit; 5 areas adding checks | CH-05 |
| 6 | Scenarios all-or-nothing, re-import every run, FULL 19 % | every lane's inner loop | CH-08 |
| 7 | `dev/` growth and rot (`load_all`) | gates, disk, showcase exports | CH-07 |
| 8 | Features naming `boot/` classes, unguarded | the later quest/prologue move | CH-09 |
| 9 | `.git` garbage, Temp leftovers, 3.6 GB of evidence per worktree | disk, worktree setup | CH-10, OC-5, OC-7 |
| 10 | Stale STANDARDS/AGENTS, fired DEVIATIONs | agent accuracy | CH-11 |
| 11 | Replay, rng, clock and flag code never mutation-scored | safety of every A/B | CH-12 |

## 3. Work items

Sizes are builder-hours (a builder day is about 6-8 focused hours). "Lane" is the section 4 lane.

### CH-01 Launch-flag registry (Lane F; Day 1, landing by 12:00, then Day 1 p.m. and Day 2)

- **Why.** Gap 1, section 2.3/2.4. It is the item every other plan waits for. Areas 02, 03, 04, 06
  and 07 ask for it on Day 1 morning, with accepted size debt as their fallback (their section 5
  rows).
- **Change, part a (by 12:00, the minimum that unblocks everyone):**
  - `project/data/tables/launch_flags.json` (`gtai.launch_flags/1`) plus
    `project/data/schemas/launch_flags.schema.json`.
    - `flags` is keyed by snake_case id (`riot_tell`).
    - Row fields as FP-2 (section 5.1). Part a may leave `kind`/`area` as `"unclassified"`.
    - A `family` row (FP-6) covers a prefix such as area 05's `--art-` and `CastFlags`'s `--ghost-`.
  - `project/core/flags/flag_registry.gd` (`class_name FlagRegistry`, RefCounted). It loads the
    table once through `DataTable.open`, typed rows in a small class (GDS-01).
    - If the table is unreadable it logs an error, and `LaunchArgs.unknown()` then reports every
      arg. A unit test loads the shipped table.
  - `boot/launch_args.gd` loses its list:
    - `known() -> PackedStringArray` (including family prefixes);
    - `row(flag)`;
    - `invalid(flag, value) -> String`, which replaces per-entry `match` value checks.
  - `parse/has/value` keep their meaning.
  - `ReplayLog.SIM_FLAGS` becomes `FlagRegistry.sim_flags()` (`sim: true`; the same 24 flags).
  - `tools/flags/migrate.mjs` is an idempotent codemod. It:
    1. builds rows from `KNOWN_FLAGS` and its comments (lane tag, before text into `note`);
    2. marks the 24 sim rows;
    3. rewrites `LaunchArgs.KNOWN_FLAGS` call sites to `LaunchArgs.known()` (10 unit tests,
       `tests/support/gut_pre_run.gd:21`, 3 scenarios, `features/player/replay_flags.gd:9`);
    4. drops the copied game flags and `ON_OFF` from `dev/gauntlet/gauntlet.gd`,
       `dev/survival/survival.gd` and `boot/prologue/prologue_game.gd`. Those entries accept
       `OWN.has(flag) or LaunchArgs.known().has(flag)` and validate values through
       `LaunchArgs.invalid()`;
    5. `--adopt`: in a merged tree, moves any leftover `"--x"` line of a `KNOWN_FLAGS`/`ON_OFF`/
       `SIM_FLAGS` block into a row (lint then asks for its fields);
    6. `--to-const`: the escape hatch that regenerates a `KNOWN_FLAGS` const from the table.
  - `tools/style/launch_flags.mjs` reads the table instead of parsing the const.
  - `tools/dev/entries.mjs` accepts an entry's declared flags plus every live row, so
    `node tools/dev/run.mjs gauntlet --foe-sig=none` still launches.
- **Change, part b (Day 1 p.m.):**
  - Fill `kind`, `area`, `default`, `before`, `sim` and `retire` for every row. The census
    (CH-02) proposes values; the builder checks each against the reading code and its DECISION line.
  - Drop the copies from the other 8 entry lists (table in 2.3).
  - Test map: a diff of `launch_flags.json` maps to `test_launch_args.gd` plus the tests naming the
    changed flags' literals, not FULL through the autoload rule (`tools/tests/reach_index.mjs:16`).
  - `tools/flags/README.md` holds FP-0..FP-11 (section 5.1), so other lanes cite a repo file from
    Day 1 afternoon.
- **Change, part c (Day 2):**
  - Rows for the 98 shipped flags outside the old list (`CastFlags`, `static var` readers,
    `ArenaArgs` readers in features).
  - Lint `launch-flags` v2:
    - every `"--x"` literal read in `boot/ core/ features/` has a live row (or a family);
    - required fields are present;
    - exact-value literals (`"--x=offf"`) are in `values`;
    - a `retired` row's literal anywhere in `project/` fails.
  - `boot/boot.gd:9` warns only for args without a row, and for retired flags.
  - `LaunchArgs.on(flag) -> bool`: the row's default unless the arg names the before (FP-4).
- **Bar:**
  - `grep -c '^\s*"--' project/boot/launch_args.gd` is 0. The file is 130 lines or fewer (276 on
    `int-n36`).
  - `dev/gauntlet/gauntlet.gd` is 245 lines or fewer (288) and `dev/survival/survival.gd` 205 or
    fewer (219).
  - `node tools/flags/census.mjs --copies` reports 0 copied game flags (125 today).
  - A committed fixture of the 144 `int-n36` flags all parse as known (unit test).
  - `ReplayLog.SIM_FLAGS` is gone; `scenario_replay_60s`, `scenario_city_replay`,
    `scenario_moves_replay` and `test_replay_flags.gd` pass with unchanged digests.
  - Gauntlet value checks come from `values`: `node tools/dev/run.mjs gauntlet --dry-run
    --foe-sig=none --waves=1` and `--gun-cadence=old` are accepted, and `--gun-cadence=bogus` is
    refused.
  - Part b: `node tools/tests/test_map.mjs project/data/tables/launch_flags.json` with a one-row
    diff is not FULL and selects 20 files or fewer.
  - Part b: replaying the flags added by the 18 historic FULL commits gives a median of 30 files
    or fewer.
  - Part c: planted reads of an unregistered flag, a retired flag and a bad exact value each fail
    lint (Node tests). The `CastFlags` main-scene warnings are gone.
  - Every part: lint passes; full unit is green on the first pass (the radio flake excepted until
    10's fix lands, reported); scenarios 68/68; `release_compile` 0 failed.
- **Tests:**
  - `tools/flags/*.test.mjs`: migrate on a fixture tree (idempotent, `--adopt`, `--to-const`).
  - `tools/lint/launch_flags.test.mjs` cases.
  - `tests/unit/test_launch_args.gd`: registry load, `known()`, `on()`, `invalid()`, the family row.
  - `tests/unit/test_flag_registry.gd`.
  - A test_map registry-rule test, and an entries test for the gauntlet.
  - `node tools/mutate/mutate.mjs --file=core/flags/flag_registry.gd --max=20 --scratch`, 80 % or
    better.
- **Size.** a 4.5 h, b 5 h, c 4 h.
- **Depends on.** Nothing. Part a lands at the first merge window of Day 1 and is merged before
  any other Day-1 lane.
- **Risk and rollback.**
  - `LaunchArgs` is on every run's path: a loader bug silences every flag. Mitigation: the
    loud-failure path, the fixture test and the replay scenarios.
  - Lanes branched before 12:00 conflict on the old lists. Recipe: keep main's file, then
    `node tools/flags/migrate.mjs --adopt`; morning.mjs prints this (CH-06).
  - Rollback: revert the merge, or `migrate.mjs --to-const`.

### CH-02 Flag protocol, census and retirement wave 1 (Lane F; Day 1 p.m. .. Day 5)

- **Why.** Gap 2. About 75-100 befores remain, most as `static var` OS-arg initialisers (shipped
  direct reads: 70).
  - Each is a dead branch in shipped code and a test burden, and part of why "flags nobody can
    reason about".
  - A retired arm's before stays reproducible from git: film the commit before the retirement with
    `tools/film/compare.mjs --a=<sha>`.
- **Change:**
  - `tools/flags/census.mjs` covers every `"--x"` literal in project GDScript, `tools/**/*.mjs`,
    `evidence/briefs/` and `docs/decisions.md`. For each flag it reports:
    - readers by layer, and each before arm and its users (tools, reel chapters, briefs,
      scenarios, dev entries, tests);
    - the DECISION lines and any open `Re-check:` clause;
    - the reading files' last commit, and whether an active lane branch touches them (diff of
      `n*`/`wk*` branches vs main);
    - eligibility under FP-7.
  - Output: `build/flags/census.json`, plus a generated `docs/flags.md` (DO NOT EDIT header) the
    owner page can read.
  - `tools/flags/retire.mjs --flag=--x [--apply]`:
    - the per-flag dossier: code sites, before-only tests, users, decisions, hot/cold;
    - `--apply` marks the row `status: retired` with `retired: <date>` and
      `before_commit: <main HEAD>`.
  - Wave 1: the OC-1 list the owner ticks (21 proposed in section 6), one commit per flag. Each
    commit:
    1. removes the before branch and its static;
    2. deletes before-only tests and keeps the after tests;
    3. `--apply`;
    4. adds the DECISION line in FP-8 form.
  - Batches: about 7 flags on Day 3, 7 on Day 4, the rest on Day 5. Before each batch re-run the
    census: a file that turned warm (touched by an active branch) is skipped, never forced.
  - Day 5: a wave-2 dossier for the next owner page:
    - the d7-calls owner-pick befores in `CastFlags` (`--ghosts-free`, `--rivet-form`,
      `--rivet-visor`, `--rivet-tan`, `--gun-grey`, picked 2026-11-05);
    - about 17 `--rivet-*` strip befores in `features/characters/cast_flags.gd` (warm: touched
      11-30);
    - the sim arms (`--melee-sweep`, `--claw-graze`, `--kill-feed`, `--hit-shove`, `--quest-guns`);
    - 04's old foe flags (listed for next week).
- **Bar:**
  - Every ticked flag retired, or skipped with a named reason (target: 15 or more).
  - The census before-arm count drops by the same number.
  - The debt `direct_cmdline_reads` shipped count drops from 70 to 55 or fewer, and the ratchet
    is tightened.
  - Per batch: lint; `run_unit --changed` per flag; full unit at the batch end; scenarios 68/68
    with unchanged digests (the after arm was already the default); `release_compile` green.
  - No tool, reel or brief names a retired flag (lint/census).
- **Tests.** Before-only tests are deleted, not rewritten. `tools/flags/retire.test.mjs` and
  `census.test.mjs` run on fixtures. A lint case covers a retired literal.
- **Size.** Census 3 h, retire tool 2 h, wave 1 about 25 min a flag (about 9 h for 21).
- **Depends on.** CH-01b, OC-1.
- **Risk and rollback.**
  - A before someone still wants: the cold check, the owner's ticks and one commit per flag.
    `git revert <sha>` restores the arm and its row.
  - Sim arms are excluded until CH-03.

### CH-03 Replays name every sim flag (Lane F; Day 2)

- **Why.** The replay gap in 2.3:
  - A tape is not self-describing for sim flags added after the hand list.
  - Every default flip of a sim arm needs hand-written compatibility (`replay_flags.gd:28-31`).
  - Areas 04 and 07 add about 12 sim flags this week (nine AI flags; `--car-combat`,
    `--city-cover`, `--car-arrivals`).
- **Change:**
  - The tape header's `flags` records every `sim: true` row's effective value (`--x=on|off|<v>`)
    from `FlagRegistry`.
  - A tape without explicit values replays exactly as today; the claw-graze special case stays
    for old tapes.
  - Lint requires `sim` on every `arm`/`experiment` row.
- **Bar:**
  - A 600-tick tape recorded with `--damage-types=off` replays identical with no command-line
    flag. Show the "before" (diverged) in the REPORT.
  - A tape recorded with defaults replays identical after flipping a fake row's default in a test.
  - The replay scenarios pass, and `tests/saves/v1.sav` still loads.
- **Tests.** `tests/unit/test_replay_flags.gd` cases; `tests/integration/test_replay.gd`.
- **Size.** 4 h.
- **Depends on.** CH-01a.
- **Risk.** Header fixtures change: keep the legacy path and pin new fixtures in the same commit.
  Rollback: revert.

### CH-04 Shared-state guard for GUT (Lane T; Day 1 phase 1, Day 3 phase 2)

- **Why.** Gap 3 (2.6). Area 10's AF-01 fixes `test_audio_driving.gd`. CH-04 removes the class of
  failure behind it, which also produced the burst flakes.
- **Hand-off to area 10.** 09 does not edit `test_audio_driving.gd`. The root cause:
  - `tests/integration/test_cast_prologue_tracks.gd:7-9` installs the shipped actions in
    `after_each()`.
  - Integration scripts run before unit scripts in a full run (junit order).
  - `test_audio_driving.gd:66` adds `radio_next` unconditionally, and `:75` erases the shipped
    action for every later test.
  - Isolated re-runs can never reproduce it. `--select=test_cast_prologue_tracks,test_audio_driving`
    should.
  - The fix in the test: remember `has_action` and the events, add only when missing, restore
    afterwards.
- **Change:**
  - `project/tests/support/state_guard.gd` (`class_name TestStateGuard`, RefCounted):
    - `snapshot()` takes the InputMap action names and event counts, `ViewMode`'s current id and
      revision, LaunchArgs's args, `Engine.time_scale`, `Engine.physics_ticks_per_second` and
      `get_tree().paused`;
    - `diff()` returns `LEAK <what>` strings;
    - `restore()`.
  - `gut_pre_run.gd`, in `run()` only: take the baseline after the pre-run setup, then connect
    GUT 9.7.1's `start_script`/`end_script` signals (`addons/gut/gut.gd:36-38`). At `end_script`,
    print `LEAK: <script> <what>` per item.
  - Phase 1 (Day 1): report only, no restore. This counts leakers and hidden dependents without
    turning the suite red.
  - Phase 2 (Day 3):
    - restore after every script;
    - `tools/tests/run_unit.mjs` counts `LEAK:` lines in the summary and triage;
    - the run fails on a leaking script that is not in `tools/tests/leak_allow.json`. That
      allowlist is shrink-only and seeded with the phase-1 leakers, each with its owner area;
    - fix the tests that passed only because an earlier test set state (test-only edits, each
      named in the REPORT).
- **Bar:**
  - A planted test that leaves an InputMap action prints exactly one `LEAK:` line naming it, and in
    phase 2 the next script sees the baseline (test).
  - Phase 2, with area 10's fix merged: 3 consecutive full runs show GUT exit 0 on the first pass
    (no `gut rerun` step in `unit-tests.log`) and 0 FLAKY.
  - No new `test_audio_driving` record in the flake ledger for 3 days after merge (was about
    30 a day).
  - The leak allowlist count is reported on Day 3 and Day 7.
- **Tests.**
  - `tests/unit/test_state_guard.gd` (real InputMap and ViewMode).
  - `tools/tests/leaks.test.mjs` for the parser.
  - `mutate.mjs` refuses files under `tests/`, so the guard is not mutation-testable. The
    planted-leak test is its proof that it can fail; say so in the REPORT.
- **Size.** Phase 1 4 h, phase 2 3 h.
- **Depends on.** None. Coordinate the Day-1 merge order with 10's AF-01 (either order works).
- **Risk.**
  - Restoring state exposes hidden dependents, so phase 1 is report-only and phase 2 has an
    allowlist.
  - CH-01a edits `gut_pre_run.gd:21` the same day; that is a different hunk.
  - Rollback: revert the support commit.

### CH-05 Lint plug-ins and tool-test tiers (Lane T; plug-ins Day 1 by 10:00, tiers Day 2)

- **Why.** Gap 5 (2.7). Five areas each plan one registration line in `tools/lint/lint.mjs`
  (2.4). Two of those appends at the same spot conflict.
- **Change, part a (Day 1, first commit, by 10:00):**
  - `tools/lint/checks/` loader. Every `tools/lint/checks/<name>.mjs` (not `*.test.mjs`) exports
    `name` and `check({scope})` returning `{name, ok, issues, warnings?}`.
  - `lint.mjs` imports them all at module load (top-level await) and appends them after its own
    checks. A throwing plug-in becomes a failing check, not a crash.
  - Contract in `tools/lint/checks/README.md`.
  - Lanes that already added a line keep it; the director keeps both lines at merge.
- **Change, part b (Day 2):**
  - `tools/tests/tool_tiers.json` (`gtai.tool-tiers/1`): a `slow` list with a reason per file
    (spawns a process, timers or timeouts, more than 2 s, or Godot). Every other
    `tools/**/*.test.mjs` is fast.
  - `tools/tests/run_tools.mjs [--fast|--slow|--all] [--changed]` uses the Node 24 glob form per
    dir and the env without `GIT_*` (`withoutGitEnv`). It prints per-file time and failures.
  - `lint.mjs`:
    - the scoped hook runs `run_tools --fast`, only when the commit stages tool inputs (today's
      scope logic);
    - a full lint (gate, evidence) runs `--all`;
    - this replaces the 5 globs at `lint.mjs:165`. No edit to `tools/gate/run.mjs` or
      `tools/evidence/run.mjs` is needed (area 08 edits both).
  - Deflake: timing tests get bounds of at least 10x their idle time, or fake timers. The two
    named `.break` tests and the env-dependent `clash.test.mjs` are fixed or moved to slow with a
    reason.
  - `lint.mjs --timing` prints wall ms per check.
  - The AGENTS.md "Node tool tests" row becomes `node tools/tests/run_tools.mjs --all`. One row;
    Lane D merges it into CH-11.
- **Bar:**
  - A guard test: every `tools/**/*.test.mjs` is in exactly one tier. The fast tier holds no file
    that spawns a child or sets a timer unless it is listed with a reason.
  - All 164 files pass, or at most 5 are quarantined with a reason and an owner area.
  - New dirs (03's `tools/balance`) are gated without an AGENTS edit.
  - `lint.mjs --timing` before and after is in the REPORT.
  - On a quiet machine, a 1-file `project/` commit's hook takes 30 s or less and a `tools/`
    commit's hook 120 s or less.
  - 0 tool-test failures in hooks after landing (grep JOURNAL FRICTION through Day 7).
  - A fixture plug-in shows up in `lint.mjs --json`.
- **Tests.** `tools/tests/tool_tiers.test.mjs`, `run_tools.test.mjs`, `tools/lint/plugins.test.mjs`.
- **Size.** a 1.5 h, b 6 h.
- **Depends on.** None.
- **Risk.**
  - A rotted ungated test fails when first run: quarantine it with a reason, never delete it.
  - Rollback: revert the `lint.mjs` hunk to the 5 globs. The loader is additive.

### CH-06 Debt ratchet v2: ledger, honest lane names, no lane rewrites (Lane D; Day 1-2, landing Day 2 by 12:00)

- **Why.** Gap 4 (2.2, 2.4). Every sibling plan lists `baseline.json` as a shared file.
- **Change:**
  - `tools/debt/accepted.jsonl` is union-merged (one `.gitattributes` line): one line per
    acceptance `{date, metric, file, from, to, reason, branch}`. The 579 (633) existing reasons
    migrate as legacy lines.
  - `baseline.json` moves to `gtai.debt-baseline/2` and holds numbers only.
  - `debt.mjs --check` accepts a regression when the ledger has a line for (metric, file) with
    `to` at or above the current value. A line no longer matters once the baseline reaches its
    `to`.
  - `--accept-regression="why"` appends ledger lines and never writes `baseline.json`.
  - `--update` (tighten and fold) is the director's merge step. `tools/merge/morning.mjs`'s debt
    step already runs it. Lanes stop running `--update` (README, AGENTS).
  - `merge_baseline.mjs` merges a v1 side into v2: it converts `accepted` arrays to ledger lines,
    so branches started before the landing still merge.
  - `LANE_NAME` (`metrics.mjs:13`) also matches `[-_]n\d+` suffixes. The honest re-baseline
    (12 to about 20 dirs) is recorded as a ledger line, "metric definition fixed".
  - If the owner picks OC-2 B, a separate commit makes `dev_loc` report-only and adds two
    ratcheted metrics: `dev_dirs_unowned` (a `project/dev/<dir>` without `dev.json`) and
    `dev_dirs_expired` (its `keep` date passed; it warns for 7 days, then counts). Until the owner
    picks, `dev_loc` stays ratcheted as today.
  - `morning.mjs`:
    - conflict advice for `launch_args.gd`, the entry lists and `replay_log.gd` is
      `node tools/flags/migrate.mjs --adopt` (CH-01);
    - the debt step stops asking `--debt-reason` for ledger-accepted regressions.
- **Bar:**
  - A two-lane fixture merges with 0 conflicts and checks green: lane A grows file X with an
    acceptance and shrinks Y; lane B adds a dev dir with an acceptance.
  - The v1-to-v2 conversion keeps every reason (count 579 on main, 633 on `int-n36`).
  - Lane commits touching `baseline.json` after landing: 0 for branches started after it
    (measure Day 3-7; it was 222 commits in 8 days).
  - `--check` takes 2 s or less.
- **Tests.** `tools/debt/debt.test.mjs` (ledger accept, a spent ledger line, suffix regex),
  `merge_baseline` v1 side, `tools/merge/morning_baseline.test.mjs`.
- **Size.** 8 h.
- **Depends on.** OC-2 for the dev metrics; the rest has no call.
- **Risk.**
  - In-flight branches write v1 entries: the converter handles them.
  - Rollback: revert, plus the converter's reverse mode (ledger back to `accepted` arrays).

### CH-07 `dev/` ownership, archive and expiry (Lane D; Days 3-5)

- **Why.** Gap 7 (2.8).
- **Change:**
  - Add `project/dev/<dir>/dev.json` for every dir (49 on main plus `range`, `test_menu` and
    `routes_n36`). Fields: `{owner_area, purpose, users, keep}`, where `keep` is `"permanent"` or
    `"until YYYY-MM-DD"`. The schema lives in `tools/debt`.
  - Drafts are generated from the census:
    - users: reel gate, scenario, test, tool or other dev dir;
    - owner from lane history;
    - load-bearing dirs are `permanent`: arena, showcase, bench, bots, gauntlet, survival, range,
      test_menu, selftest, frames, sim, cast, test_player, rivet_arsenal, view and controls;
    - lane dirs are `until 2026-12-15`, which their owner renews by editing one line.
  - Archive the OC-3 set in one commit: `docs/dev-archive.md` records each dir with its lines,
    last lane, what it measured, its users, and `git checkout <parent sha> -- project/dev/<dir>`.
  - `tools/evidence/cites.mjs`: a path under an archived dir resolves as ARCHIVED (with the
    sha), not MISSING.
  - `foes_n3x` is untouched this week (area 04's request). `deaths_n35` stays until 12-15
    (fresh).
- **Bar:**
  - Every dev dir has a `dev.json` (`dev_dirs_unowned` = 0 with OC-2 B; otherwise the census
    count is 0).
  - With OC-3 (A): `cheats`, `overlays` and `melee` (empty) and `ghost_n32` and `recoil_n34`
    (1,155 lines) are archived.
  - Lane-named dirs under the fixed regex: about 20, down to 18 or fewer.
  - `node tools/evidence/cites.mjs --all` MISSING count not higher than before.
  - `release_compile`, reels and scenarios unaffected: the census shows no user of an archived
    dir.
- **Tests.** Debt metric tests (unowned, expired), a cites ARCHIVED test.
- **Size.** 7 h.
- **Depends on.** CH-06, OC-2, OC-3.
- **Risk.** A probe needed later: restore it by sha in 2 min. Rollback: revert.

### CH-08 Run only what a change reaches (Lane T; Days 3-5)

- **Why.** Gap 6 (2.5), and the dev rot of 2.8.
- **Change:**
  - `tools/tests/scenario_map.mjs` plus `run_scenarios.mjs --changed[=<ref>]`:
    - the scenarios reached from the changed files, with reach_index's one-hop rules and scenario
      files as targets;
    - FULL fallback with a reason (autoloads, support, schemas, `project.godot`);
    - it prints the selection and the why.
  - `run_unit.mjs` skips the explicit `--import` when the stamp `build/test-results/import-stamp.json`
    (HEAD, a hash of the dirty `project/` paths, the class cache) matches and no asset is stale
    (`tools/film`'s MD5 check). It logs `import skipped (stamp <sha>)`.
  - `tools/tests/tiers.json` gains the files at 2.0 s or more in the last full junit (7 today:
    `cast_prologue_tracks` 8.4, `pressure_takes` 5.2, `ghost_flight_hosts` 3.5, `prologue_pump_tell`
    3.3, `dead_body_size` 2.6, `city_zebra_clear` 2.1, `city_police_parity` 2.0). `--changed`
    still runs them when mapped.
  - `reach_index`: `data/schemas/<t>.schema.json` maps like `data/tables/<t>.json` (the tests
    naming the table) instead of FULL.
  - Compile guard: `run_unit --changed` load-checks, in one Godot run, the `dev/` and test files
    that name a changed class or `res://` path. It uses `tests/load_all.gd -- --only=<list file>`.
- **Bar:**
  - Over the last 200 commits, the median scenario selection is 15 of 68 or fewer and FULL is
    20 % or less.
  - `run_unit --changed` on an unchanged tree skips import and takes 15 s or less on a quiet
    machine (16-44 s today).
  - `--fast` summed test time drops 20 % or more.
  - `test_map --history=200` FULL is 6 % or less (with CH-01b).
  - A planted dev rot (a const renamed in shipped code and still named by a dev probe) is caught
    by `run_unit --changed`.
- **Tests.** `scenario_map.test.mjs`, an import-stamp test (a `.gd` edit, a PNG change and a new
  class all re-import), the reach_index schema rule, a compile-guard fixture.
- **Size.** 10 h.
- **Depends on.** CH-01b: its reach_index edit lands first, and Lane T merges main before editing
  `reach_index.mjs`.
- **Risk.**
  - One-hop mapping misses a scenario: every gate still runs all 68, and REPORTs say which mode
    ran.
  - Rollback: the flags are additive.

### CH-09 Guard the boot boundary (Lane D; lint Day 3; `Ink` move Day 6 only with area 01's OK)

- **Why.** Gap 8 (2.9). Nothing stops new feature-to-`boot/` edges, which make the later move of
  quest 1 and the prologue out of `boot/` harder.
- **Change:**
  - `tools/lint/layers.mjs` rule 5: a `features/` file may not name a class declared under
    `boot/`. `BOOT_CLASS_ALLOWLIST` is shrink-only, seeded with today's 16 classes and their file
    counts as a ratchet: Ink, CollectCallStage, ArenaArgs, StagePilot, CollectCallView, World,
    StageCells, QuestArt, FxView, ObjectiveHint, StageView, StageLayout, CastView, FrameCap,
    Quest1Session, StagePolice and Quest1Game.
  - Area 01 asked for no restructuring of `boot/collect_call/` this week. So the `Ink` move
    (`git mv` of `ink.gd` and `.uid` to `core/render/ink.gd`; the class name is unchanged, so no
    other file changes) happens on Day 6-7 only if 01's lanes have merged and 01 agrees. Otherwise
    it waits for next week.
- **Bar:**
  - A planted `features/x.gd` naming `Quest1Game` fails lint.
  - Feature files naming a `boot/` class: 188 now, and 106 or fewer after the `Ink` move.
  - `release_compile` and full unit green.
- **Tests.** `tools/lint/layers.test.mjs`.
- **Size.** 3 h.
- **Risk.** Low. Rollback: revert, or `git mv` back.

### CH-10 Hygiene kit (Lane D Day 3; director at the Day-5 quiet point)

- **Change:**
  - `.gitignore`: `*.stackdump`, `/.spark/` (and `docs/spike3d/` if OC-9 says B).
  - `tools/merge/sweep.mjs [--apply]`, reusing `tools/mutate/sweep.mjs`'s marker and lock logic for
    mutate worktrees:
    - lists `gtai-*` leftovers in `%LOCALAPPDATA%\Temp` (gate, mutate, precommit, merge-clash,
      break-git, lintscope, release-compile, melee-baseline) with age, size and worktree
      registration;
    - removes only those older than 6 h that are not live in the run ledger and not locked, then
      runs `git worktree prune`;
    - `morning.mjs` calls it after the merge steps (the owner's rule "every merge removes
      gtai-gate-*/gtai-mutate-* leftovers").
  - Director runbook (OC-7):
    1. at a quiet point, `git fsck --connectivity-only`;
    2. `git gc` (default prune window);
    3. move the 33 idx-less packs to `.git/quarantine-packs-2026-12/` after a second fsck without
       them; delete them on 12-15;
    4. remove the stale `.git/gc.pid`;
    5. `git count-objects -vH` before and after.
  - CI status (OC-8): `gh run list --limit 10`, read-only, in the REPORT.
  - Only if OC-5 says B: `node tools/dev/wt_init.mjs <wt> --lean` gives a new lane worktree a
    sparse checkout of `evidence/`. It keeps the paths that tools and tables read (the `evidence/`
    literals in `tools/**/*.mjs`, `project/data/tables/*.json` and the enemy register's sources).
    Measure checkout size and time with and without it.
- **Bar:**
  - `git status --porcelain` on main lists no untracked root files.
  - With OC-5 B: a `--lean` worktree checks out at least 3 GB less, and `node tools/enemy/register.mjs
    --check` and the evidence kinds behave the same in it.
  - Sweep dry-run lists today's 14 leftovers with sizes and never touches a live or locked one
    (test).
  - After OC-7: loose objects fall from 121,975 to under 5,000, garbage from 323 MB to 0, and
    `.git/objects` from 2.4 GB to under 0.6 GB.
- **Tests.** `tools/merge/sweep.test.mjs` (fixture temp dirs, a live ledger entry, a locked
  worktree).
- **Size.** 3 h, plus the director's 1 h.

### CH-11 STANDARDS, AGENTS and DEVIATION refresh (Lane D; Days 6-7)

- **Change:**
  - STANDARDS.md:
    - §2 to the real tree. Quest 1 and the prologue in `boot/` get a recorded `DEVIATION LAY-01`
      with a re-check.
    - TST-02 resolved to GUT 9.7.1.
    - §21 rewritten as "Where we stand (2026-12-08)" with this week's measured table.
    - §22 marked historical; §23 resolved items marked.
    - Rule text only as OC-6 decides. §20 is left to area 08.
    - Version 1.1 with a changelog line.
  - AGENTS.md at 10 KB or less:
    - the flag protocol in 3 lines;
    - debt v2 in 2 lines;
    - `run_tools.mjs`, `run_scenarios --changed`, the lint plug-in dir;
    - rarely used rows moved to `tools/README.md`.
  - `docs/deviations.md`: each of the 24 DEVIATION lines with its trigger status (fired, open or
    n/a). The fired ones go on the owner page.
  - The four placeholder READMEs name where the code lives today.
- **Bar.**
  - `node tools/evidence/cites.mjs STANDARDS.md AGENTS.md docs/deviations.md` shows no MISSING.
  - AGENTS.md is 10 KB or less.
  - Every DEVIATION line has a status.
- **Size.** 6 h.
- **Depends on.** All other items' final numbers; OC-6.

### CH-12 Mutation baseline for the infrastructure (Lane T; Day 6, stretch)

- **Change.** `node tools/mutate/mutate.mjs --scratch --max=20` on:
  - `core/replay/replay_log.gd`, `features/player/replay_flags.gd`;
  - `core/rng/rng_registry.gd`, `core/clock/sim_clock.gd`;
  - `boot/launch_args.gd` and `core/flags/flag_registry.gd` (after CH-01).
- Scores go in the REPORT and `evidence/ch/mutation.json`. Fix cheap survivors.
- **Bar.** Each file at 80 % or better, or its survivors explained (equivalent mutants named).
- **Size.** 4 h.
- **Depends on.** CH-01, CH-03.

## 4. Schedule

Three builder lanes, each in its own worktree. Day 1 is Wednesday 2026-12-02. The write sets are
below the table.

| Day | Lane F `ch-flags` | Lane T `ch-tests` | Lane D `ch-debt` | Director |
|---|---|---|---|---|
| 1 Wed 12-02 | CH-01a by 12:00 (merged first in the noon window); p.m. CH-01b and `tools/flags/README.md` (FP) | CH-05a lint plug-ins by 10:00; CH-04 phase 1 (report-only) | CH-06 build (ledger, regex, converter, morning step) | Morning brief to all lanes: FP-0 (no flag-list edits before noon). Owner page OC-1..OC-9. Merge CH-05a, then CH-01a at 12:00, then the rest. |
| 2 Thu 12-03 | CH-01c (98 rows, lint v2, boot warning, `on()`); CH-02 census and `docs/flags.md`; CH-03 sim tapes | CH-05b tiers, `run_tools`, deflake, `--timing`; review area 08's PF-14 diff (REPORT section) | CH-06 lands by 12:00 (merged first in its window) | Merge CH-06 first; in-flight `baseline.json` conflicts use `merge_baseline.mjs` (now converts v1). |
| 3 Fri 12-04 | CH-02 retire tool; wave 1 batch 1 (about 7 ticked flags) | CH-04 phase 2 (restore, leak allowlist); CH-08 import stamp, slow tier, schema rule | CH-09 boot-boundary lint; CH-10 `.gitignore`, sweep tool; CH-07 `dev.json` drafts | Owner answers OC-1/2/3 needed by now. |
| 4 Sat 12-05 | Wave 1 batch 2 | CH-08 `run_scenarios --changed` and compile guard (after merging main for CH-01b's reach_index edit) | CH-07 manifests land; archive (OC-3), `docs/dev-archive.md`, cites ARCHIVED | |
| 5 Sun 12-06 | Wave 1 batch 3; wave-2 dossier for the owner page | CH-08 measurements (`--history` for units and scenarios); buffer | CH-10 runbook ready; CI status | Quiet point: repo maintenance (OC-7), sweep `--apply`. |
| 6 Mon 12-07 | Buffer; wave 2 only if ticked and cold | CH-12 mutation baseline | CH-11 docs; `Ink` move only with area 01's OK | |
| 7 Tue 12-08 | Final census, `docs/flags.md` | Final numbers table | CH-11 with final numbers | Final integration gate; week table. |

**Write sets (the only paths each lane edits).**

- **Lane F `ch-flags`** (`C:/Users/kazda/kiro/gtai-wt/ch-flags`):
  - New: `project/data/tables/launch_flags.json`, `project/data/schemas/launch_flags.schema.json`,
    `project/core/flags/**`, `tools/flags/**`, `docs/flags.md`.
  - Edits:
    - `project/boot/launch_args.gd`, `project/boot/boot.gd` (warning lines),
      `project/core/replay/replay_log.gd`, `project/features/player/replay_flags.gd`;
    - the flag-list and value-check blocks only of `project/dev/gauntlet/gauntlet.gd`,
      `project/dev/survival/survival.gd`, `project/boot/prologue/prologue_game.gd` and the 8 entry
      lists in 2.3;
    - `LaunchArgs.KNOWN_FLAGS` call sites (one line each);
    - `tools/style/launch_flags.mjs`, `tools/dev/entries.mjs`, `tools/dev/flag_index.mjs`;
    - the registry rule in `tools/tests/reach_index.mjs`/`test_map.mjs` (Day 1 p.m. only);
    - `project/tests/unit/test_launch_args.gd`, `test_replay_flags.gd`, new flag tests;
    - wave 1: only the ticked cold files and their before-only tests, one commit per flag.
  - Never: `tools/lint/lint.mjs`; `features/characters/cast_flags.gd` (warm); any file an active
    branch touches that day.
- **Lane T `ch-tests`** (`C:/Users/kazda/kiro/gtai-wt/ch-tests`):
  - New: `tools/lint/checks/**`, `project/tests/support/state_guard.gd`,
    `project/tests/unit/test_state_guard.gd`, `tools/tests/{tool_tiers.json,run_tools.mjs,
    scenario_map.mjs,leak_allow.json}` and their tests.
  - Edits:
    - `tools/lint/lint.mjs` (loader line, tool-tests line, `--timing`);
    - `project/tests/support/gut_pre_run.gd` (`run()` only);
    - `tools/tests/{run_unit,run_scenarios,reach_index,test_map}.mjs` (`reach_index` and
      `test_map` only after Lane F's registry rule is on main, expected Day 2; merge main first),
      `tools/tests/tiers.json`, `project/tests/load_all.gd`;
    - timing lines of the flaky tool tests;
    - teardown lines of leaking tests (each named in the REPORT).
  - Never: `project/tests/unit/test_audio_driving.gd` (area 10), feature code,
    `tools/lib/{godot,run_ledger}.mjs` (area 08's PF-14), `tools/gate/run.mjs` and
    `tools/evidence/run.mjs` (area 08).
- **Lane D `ch-debt`** (`C:/Users/kazda/kiro/gtai-wt/ch-debt`):
  - Edits and new files:
    - `tools/debt/**` (`baseline.json`, new `accepted.jsonl`), `.gitattributes` (one line),
      `.gitignore`;
    - `tools/merge/morning.mjs` (debt step and conflict advice), `tools/merge/sweep.mjs`;
    - `tools/lint/layers.mjs`, `tools/evidence/cites.mjs`, and `tools/dev/wt_init.mjs` (`--lean`,
      only if OC-5 says B);
    - `project/dev/*/dev.json`, the archived dirs (deletions, OC-3), `docs/dev-archive.md`;
    - Days 6-7: `STANDARDS.md`, `AGENTS.md`, `tools/README.md`, `docs/deviations.md`, the four
      placeholder READMEs, and `boot/collect_call/view/ink.gd` to `core/render/ink.gd` (with
      area 01's OK).
  - Never: any `dev/foes_n3x` (area 04), feature code, `lint.mjs`.

**Merge order.** CH-05a before 10:00. CH-01a at 12:00, before any other Day-1 lane. CH-06 first in
the Day-2 window. CH-01b's `reach_index` edit merges before Lane T's CH-08 `reach_index` work
(Day 3). Everything else in any order. Lanes F, T and D never touch the same file on the same day,
except `gut_pre_run.gd` on Day 1: F changes line 21 and T `run()`, which are different hunks.

**Fallback.** If CH-01a has not merged by 13:00, the director gives each lane that needs a flag
one `--accept-regression` (as area 04's plan already proposes). The codemod adopts those lines
when CH-01a lands.

## 5. Cross-area interfaces

### 5.1 Flag protocol (cite as "09 FP-n"; home `tools/flags/README.md` from Day 1 p.m.)

- **FP-0 Transition (Day 1 only).** Until CH-01a merges (target 12:00), add no line to `KNOWN_FLAGS`
  in `boot/launch_args.gd`, to an entry's `KNOWN_FLAGS`/`ON_OFF`, or to `SIM_FLAGS`. Write the
  reading code now and add the row after merging main. Lines added anyway are moved by
  `node tools/flags/migrate.mjs --adopt` at merge.
- **FP-1 One home.** Every flag a game scene or shipped script reads is a row in
  `project/data/tables/launch_flags.json`. A dev entry declares only its own flags (`--out`,
  `--seeds`, `--pick`, ...) and accepts every live row. A game flag is never copied into an entry
  list, `ON_OFF` or `SIM_FLAGS`.
- **FP-2 A row.** Keys are sorted (canonical JSON) and the schema is linted:
  - `flag`;
  - `kind`: `arm` | `experiment` | `setting` | `capture` | `dev`;
  - `family` (a prefix row);
  - `area`: `01`..`10` | `tools`;
  - `values`, `default`, `before` (arm and experiment);
  - `sim`: true when it changes anything a replay hashes;
  - `lane`, `added`, `decision`, `retire`;
  - `status`: `live` | `retired` (`retired`, `before_commit` when retired);
  - `note`.

  ```json
  "riot_tell": {
    "added": "2026-12-01", "area": "03", "before": "off", "decision": "2026-12-01 DECISION coverage n35 V1",
    "default": "on", "flag": "--riot-tell", "kind": "arm", "lane": "n35-coverage",
    "note": "the riot cop's drawn baton swing; off = the swing on the cut parts",
    "retire": "7 days after default ON", "sim": false, "status": "live", "values": ["off", "on"]
  }
  ```
- **FP-3 Every new flag's DECISION line names its kind, before, sim bit and retire trigger**, in
  the row's words: `... Flag --x (arm, before off, sim false; retire: 7 days after default ON).`
  - Triggers:
    - `7 days after default ON` (the default for arms; N per OC-1);
    - `owner verdict`;
    - `when <observable condition>`;
    - `keep: <reason>`, for settings, capture and dev tools, and the perf A/B arms area 08 keeps:
      `--strip-prefetch`, `--frame-cap`, `--menu-idle`, `--hud-fx`, `--kill-feed`,
      `--warm-kills`, `--fight-cuts`, `--strip-cap`.
- **FP-4 Reading.** Shipped code reads flags through `LaunchArgs` (`has`, `value`, `on(flag)`).
  - `on()` returns the row's default unless the arg names the before. A default flip is then a
    one-field row edit plus its DECISION line.
  - No new `OS.get_cmdline_user_args()` read in `boot/ core/ features/` (the debt ratchet counts
    them; area 10 is already moving its audio reads).
- **FP-5 Sim flags.** `sim: true` rows are written into replay tapes with their effective value
  (CH-03). A default flip of a sim arm needs the replay scenarios green, and its DECISION line says
  how older tapes replay.
- **FP-6 Families.** One `family` row covers `--<prefix><id>`: area 05's `--art-<id>=on|off` and
  `CastFlags`'s `--ghost-`. `values` applies to every member.
  - A variant's retirement is 05's rule: after the flip, a later commit renames the variant over
    the shipped file and drops the row.
- **FP-7 Retire-ready (arms).** All of:
  - default ON on main for N days, or an owner verdict accepted the after;
  - no open `Re-check:` naming it;
  - no tool, reel chapter, brief, scenario or dev entry passes the before;
  - its reading files are on no active branch;
  - not `sim` (sim arms wait for a replay review).
- **FP-8 Retirement steps.**
  1. `node tools/flags/retire.mjs --flag=--x` for the dossier.
  2. Delete the before branch and the before-only tests.
  3. `--apply`.
  4. One DECISION line: `- [date] DECISION flags/retire: --x (<area>): before = <sha>, film it with
     node tools/film/compare.mjs <shot> --a=<sha>; removed <n> lines, <k> tests.`
  5. Gates: `run_unit --changed`, scenarios 68/68 with unchanged digests, `release_compile`.
- **FP-9 Retired flags.** A retired flag's literal fails lint in `project/` and in tool shot
  lists. `LaunchArgs` warns when one is passed: "retired <date>; before = <sha>".
- **FP-10 Experiments** (default OFF) are flipped (becoming arms) or deleted within N days of
  their verdict. Owner-picked old defaults (d7-calls) are arms like any other.
- **FP-11 Ownership.** The owning area retires a row when its lane next touches the reading file.
  09 sweeps cold retire-ready rows weekly from `docs/flags.md` onto the owner page.

### 5.2 What 09 gives every area

- **Day 1 12:00: the flag registry.** A new flag is one row (FP-2 template). Sim flags are
  recorded by replays (CH-03, Day 2). Area 06's test-mode menu can list `setting`/`arm` rows from
  the table instead of hard-coding names.
- **Day 1 10:00: lint plug-ins.** A new check is `tools/lint/checks/<name>.mjs` exporting `name`
  and `check({scope})`. This is for 05 `art-imports`, 06 `po-lint`, 08 `textures` and 10
  `audio-assets`.
  - No `lint.mjs` edit is needed. `LANE_TABLE_DIRS` stays a `lint.mjs` line for 10's packs, and
    the director keeps both sides if two lanes add one.
- **Day 2: every `tools/**/*.test.mjs` is gated.** Area 03's `tools/balance` needs no AGENTS.md
  edit. Slow and timing tests are listed in `tools/tests/tool_tiers.json`.
- **Day 2 noon: debt v2.** Lanes run `node tools/debt/debt.mjs --accept-regression="why"`, which
  appends to `tools/debt/accepted.jsonl` (union-merged). They never run `--update`; the merge step
  does.
- **Day 3: the GUT state guard.** A test that leaves InputMap, ViewMode, LaunchArgs or Engine state
  behind prints `LEAK:`, and from phase 2 it fails unless allowlisted.
- **Day 4: `node tools/tests/run_scenarios.mjs --changed`**, an import stamp that skips the 10-24 s
  re-import, and a compile guard that catches dev probes broken by a shipped rename before the
  gate.
- **Day 4: `dev.json` in every dev dir.** A new dev dir needs one (`owner_area`, `purpose`,
  `users`, `keep`) and a functional name (01's `dev/missions/` is the model). Lane-named dirs
  count as debt.
- **Near-cap list.** These files sit within 30 lines of the stop and should be split by the
  owning area when its lane next touches them. 09 does not split hot files:
  - 03/05: `arena_rigs.gd` 294, `react_link.gd` 296, `kill_view.gd` 296, `weapon_fx_art.gd` 287,
    `combat_blood.gd` 297;
  - 01: `collect_call_stage.gd` 286, `fx_view.gd` 277, `quest1_game.gd` 273;
  - 05/03: `rivet_held_view.gd` 282;
  - dev: `dev/foes_n33/tell_stills.gd` 298 (05's GA plan shrinks it).

### 5.3 Per area

| Area | 09 gives | 09 needs | Files both touch |
|---|---|---|---|
| 01 narrative-quests | Registry rows for quest flags; lint plug-ins; boot-boundary rule with `CollectCallStage`, `StagePilot` and the rest allowlisted | OK for the `Ink` move on Day 6-7 (else next week); `test_cast_prologue_tracks.gd`'s `after_each` may stay (the guard restores) | `boot/prologue/prologue_game.gd` (09: the `KNOWN_FLAGS` const only), `gut_pre_run.gd` |
| 02 core-loop-economy | Gauntlet and survival lists shrink by 35 + 14 and 18 entries; value checks from rows | Which old gauntlet flags are retire-ready; if the owner picks 02's call 7 (b), 09 moves `dev/gauntlet` and `dev/survival` out of `dev/` on Day 6-7 as a pure move | `dev/gauntlet/gauntlet.gd`, `dev/survival/survival.gd` (09: flag blocks only, Day 1 a.m.) |
| 03 combat-balance | FP rules for every new flag; tool tiers gate `tools/balance` | Ticks on the 03-owned wave-1 rows (`--hit-class`, `--pullback`, `--saw-part`); split near-cap combat files when touched | `data/tables/launch_flags.json` |
| 04 ai | Rows with `sim: true` for the nine AI flags, recorded in tapes from Day 2 | No retirement of `--foe-*` or moves of `dev/foes_n3x` this week (honoured); the list of dead foe flags for next week's page | `core/replay/replay_log.gd` (09 Day 1-2) |
| 05 graphics-art | The `--art-` family row (FP-6); plug-in for `art-imports` | Ticks on the 05-owned wave-1 rows (most of them); the variant retirement rule (in FP-6) | `launch_flags.json` |
| 06 frontend-ux | `--settings` as a `setting` row; plug-in for `po-lint`; rows as data for the test menu | `--hud-weapon=off` kept until 06's HUD work ends; no split of `quest1_game.gd`, `quest1_card.gd` or `dev/test_menu/*` (honoured) | `launch_flags.json`; `dev/range`'s flag list (09 removes copied game flags only if 06 agrees on Day 1) |
| 07 vehicles-city | Rows with `sim: true` for `--car-combat`, `--city-cover`, `--car-arrivals`; no gauntlet copies needed | Owner call on retiring `--traffic-yields`, `--bikes`, `--car-doors` (sim arms: after CH-03, wave 2) | `replay_log.gd` |
| 08 performance | `keep:` triggers for the perf arms; plug-in for `textures`; a review of PF-14 (Lane T, Day 2) | `tools/lib/{godot,run_ledger}.mjs`, `tools/gate/run.mjs`, `tools/evidence/run.mjs` stay 08's (09 does not edit them); 08 may retire `--crowd-readback`, `--delta-smooth` itself (FP-10) | `tools/lint/lint.mjs` (plug-in instead) |
| 10 audio-feel | The radio flake's root cause (CH-04 hand-off); the state guard; plug-in for `audio-assets` | AF-01 lands the `test_audio_driving.gd` fix; 10 retires `--hit-cues`, `--tell-cues`, `--end-cue` itself under FP-8 (note: the prologue entry accepts `--hit-cues=off`) | `project/tests/unit/test_audio_driving.gd` (10 only) |

## 6. Calls for the owner

**OC-1 Flag retirement policy and wave 1** (blocks CH-02 from Day 3).

- Options:
  - **A.** FP-1..FP-11 as written with N = 7 days. Wave 1 is the 21 rows below that you tick.
    Areas retire their own (10's three audio flags, 08's two experiments) under FP-11. Sim arms
    go to wave 2 after CH-03 and a replay review.
  - **B.** The same protocol with N = 14 days. Wave 1 is only what you tick.
  - **C.** No retirement this week: registry and protocol only.
- Recommendation: **A**. Every row below is read by one file untouched since 11-24 (the latest
  11-22) and is not a sim flag.

| # | Flag (before) | What the before shows | Area | Reading file (last change) | Tests of the before |
|---|---|---|---|---|---|
| 1 | `--boss-cam-ease=off` | BossCam framing with no CamFollow ease (n9-handheld it8) | 10 | `features/bosses/boss_cam.gd` (11-09) | 0 |
| 2 | `--strike-sync=off` | Rivet's view strike restarts from 0 when seen (n7-melee) | 05 | `features/characters/rig_input.gd` (11-11) | 0 |
| 3 | `--throw-sync=off` | the throw clip restarts from 0 when seen (n7-ranged) | 05 | `features/characters/rig_throw.gd` (11-06) | 1 |
| 4 | `--throw-windup=off` | a ready molotov held out at the aim (n7-ranged) | 05 | `features/characters/rig_throw.gd` (11-06) | 1 |
| 5 | `--hit-class=off` | no hit-class cell on a living wound (n17 npc-react) | 03 | `features/characters/street_hit_class.gd` (11-12) | 0 |
| 6 | `--rig-order=before` | cast rigs read the frame's sim before it ticks (n17) | 05 | `features/arena/rig_tick_order.gd` (11-11) | 1 |
| 7 | `--weapon-rim=off` | no paper rim under held parts | 05 | `features/combat/weapons/art/weapon_art.gd` (11-18) | 1 |
| 8 | `--ray-ink=off` | ray-gun hoops without the ink pass | 05 | `.../art/weapon_fx_ray.gd` (11-05) | 1 |
| 9 | `--flame-embers=off` | no ember flecks on fire | 05 | `.../art/weapon_fx_ember.gd` (11-06) | 0 |
| 10 | `--held-small=off` | no small-cell LOD for held weapons | 05 | `.../art/held_lod.gd` (11-04) | 1 |
| 11 | `--weapon-rack=off` | no weapon wall in the arena hub | 05 | `.../art/arena_weapon_rack.gd` (11-19) | 0 |
| 12 | `--shot-trail=off` | no fading path behind a round that hit (n7-ranged) | 05 | `.../art/weapon_fx_trail.gd` (11-18) | 0 |
| 13 | `--held-pitch=off\|squash` | top-down held weapon under a tilt; the 55 squash (d8) | 05 | `.../art/held_pitch_art.gd` (11-07) | 0 (3 decision lines: dossier checks their re-checks) |
| 14 | `--shot-lift=off` | rounds and hits drawn on the ground under a tilt (d8) | 05 | `.../art/shot_lift.gd` (11-08) | 0 |
| 15 | `--showcase=off` | shipped pickup parts under a tilt (n8-hud) | 05/06 | `.../art/showcase/weapon_showcase.gd` (11-18) | 0 |
| 16 | `--pickup-hover=off` | a floor gun lies on its disc, no hover (n8-hud) | 06 | `features/player/pickups_view.gd` (11-09) | 0 |
| 17 | `--pickup-disc=off` | a pickup without its loot ring | 05/06 | `features/player/pickups_view.gd` (11-09) | 0 |
| 18 | `--pullback=off` | every timed strike cocks back at the night's depth (n7-melee) | 03 | `features/combat/react/strike_depth.gd` (11-06) | 0 |
| 19 | `--saw-part=off` | chainsaw halves part sideways, under Rivet (n7-melee) | 03 | `features/combat/kills/brutality_hook.gd` (11-22) | census |
| 20 | `--torch-off-arm` | d7-held hold A/B before (RigOffClaw) | 05 | `features/characters/rig_off_claw.gd` (11-05) | 0 |
| 21 | `--gun-off-claw` | d7-held hold A/B before (RigGrip) | 05 | `features/characters/rig_grip.gd` (11-06) | 0 |

- Not proposed:
  - `--kerf-glide=off` (a dev user);
  - `--strip-prefetch=off` (08 keeps it);
  - `--hud-weapon=off` (a tool and two dev users, and 06's HUD work);
  - every `cast_flags.gd` before (warm), which goes to the wave-2 dossier on Day 5.

**OC-2 The `dev_loc` ratchet** (CH-06, CH-07).

- Options:
  - **A.** Keep the line ratchet. The ledger removes the conflicts, but the acceptances stay
    (355 so far).
  - **B.** `dev_loc` is reported only. Ownership is ratcheted instead: every dev dir has a
    `dev.json` with an owner and a keep date, and dirs that are unowned or past their date count
    as debt.
  - **C.** Per-dir line budgets in `dev.json`.
- Recommendation: **B**. The line ratchet did not slow growth (+35.5k lines in 25 days) and costs
  a ceremony per lane. Expiry targets dead probes, which are what break gates.

**OC-3 The `dev/` archive set** (CH-07, Day 4).

- Options:
  - **A.** Archive now the empty `cheats`, `overlays` and `melee`, and the unreferenced `ghost_n32`
    (910 lines) and `recoil_n34` (245). Every other lane dir gets `keep: until 2026-12-15` and
    expires unless its owner renews it. `dev/foes_n3x` is untouched this week.
  - **B.** Archive only the three empty dirs.
  - **C.** Keep everything.
- Recommendation: **A**. Each archived dir is restorable by one `git checkout <sha> -- <dir>`
  listed in `docs/dev-archive.md`.

**OC-4 Lane-end gate scope.**

- Options:
  - **A.** Status quo: the full gate plus all three reel views at every lane end (about 15 min of
    evidence plus 14 min of reels on the lane's Godot).
  - **B.** The full gate at lane end. Reels only when the lane touched view, art, fx, camera or
    feel paths. Integration always runs all reels.
  - **C.** Lint, `--changed` unit and scenarios, and `release_compile` at lane end; everything
    else at integration.
- Recommendation: **B**. It keeps attribution for visual changes and frees about 14 min of
  contended Godot per non-visual lane.

**OC-5 `evidence/` in lane worktrees.**

- Options:
  - **A.** Keep the full checkout: 3.6 GB and 17,465 files per worktree.
  - **B.** New lane worktrees sparse-check out `evidence/`, keeping the paths tools read
    (`node tools/dev/wt_init.mjs --lean`). Opt-in on Days 3-4, the default from Day 5 if no tool
    misses a file.
  - **C.** Move `evidence/` out of git into gtai-masters with a manifest. Not this week.
- Recommendation: **B**.

**OC-6 STANDARDS rules.**

- Options:
  - **A.** Keep LAY-05 and ratchet toward it (the boot-boundary lint now, shrink-only
    allowlists). Add two rules: flags live in the registry (FP-1/FP-3) and tests restore shared
    state (TST-09). Refresh §2/§15/§21/§22/§23 as documentation.
  - **B.** Rewrite LAY-05 as a layered model: combat, characters, player and city become shared
    features others may use; no feature names `boot/`; no cycles. Lint that.
  - **C.** A documentation refresh only, with no rule changes.
- Recommendation: **A** this week, and **B** as next week's design question once the boot rule
  has a week of data.

**OC-7 Shared-repository maintenance** (CH-10).

- Options:
  - **A.** The director at the Day-5 quiet point: fsck, `git gc` (default prune), quarantine the
    33 idx-less packs, remove the stale `gc.pid`, worktree prune, Temp sweep.
  - **B.** Only worktree prune and the Temp sweep.
  - **C.** Defer.
- Recommendation: **A**. Nothing is deleted that fsck needs, and the quarantined packs stay a
  week.

**OC-8 GitHub CI.**

- Options:
  - **A.** After a read-only `gh run list`, make CI lean (LFS only for `project/`, lint plus unit)
    and keep it as a second signal.
  - **B.** Disable Actions until release work.
  - **C.** Leave it as is (status unknown; three jobs pull the full LFS set).
- Recommendation: **A**.

**OC-9 Untracked `docs/spike3d/`** (the frozen 3D spike plan, 28 KB).

- Options:
  - **A.** Commit it as a frozen document.
  - **B.** Gitignore it and keep it local.
  - **C.** Move it out of the repo.
- Recommendation: **A**. `*.stackdump` and `.spark/` get gitignored without a call.

## 7. Out of scope / later

- **Moving quest 1 and the prologue out of `boot/`** (LAY-01; 70 files and 114 PNGs). Area 01
  asked for no restructuring this week. After CH-09 has a week of data, plan it as a pure-move lane
  at a quiet point.
- **`dev/gauntlet` and `dev/survival` out of `dev/`**, only if the owner picks 02's call 7 (b).
- **Splitting the near-cap shipped files** (5.2): the owning areas do it.
- **The EXP-05 PCK audit** (`tools/pck_audit` is a README; the DEVIATION TST-04 trigger has fired).
  Listed in `docs/deviations.md` for the owner.
- **Routing the remaining direct OS-arg reads through `LaunchArgs`**, beyond retirements and
  area 10's audio files.
- **Wave-2 retirements**: `cast_flags.gd` befores, d7-calls picks, sim arms, 04's foe flags and
  07's sim flags.
- **Renaming lane-named tool dirs** (`tools/fight_n33`, `tools/armedrun_n35`), when cold.
- **Splitting `docs/decisions.md` by month** (22 line-number citations would need a resolver).
- **Gitattributes for `*.gif`/`*.zip`** (25 MB plain GIFs): attribute changes make existing files
  read as modified.
- **Tests and sprawl in the Python art tools** (247 `.py` files in `tools/art`), and consolidating
  `tools/gauntlet` (111 files).
- **A Node mutator for `tools/`**; sharding unit or scenario runs; `git lfs prune`.
- **The one-off `load_all` access violation** of 12-01 01:44: watch it, and capture a dump if it
  recurs (07/08).

## 8. Builder briefs

### 8.0 Common header (paste above each lane brief)

```
You are a builder in the RTAI game repo (Godot 4.7.2, internal id gtai, C:/Users/kazda/kiro/gtai).
Read AGENTS.md, STANDARDS.md sections 1, 3 and 15, and docs/week/2026-12-01/09-code-health/PLAN.md
(your items are named below; section 5.1 is the flag protocol). Unattended: never ask; decide and go
on; anything you cannot decide goes under NEED in your report.
Wall clock (`date`): <director fills: milestones and END time>.
Git: stage per path and commit with a pathspec (`git commit -m "..." -- <paths>`). Never `git add
-A/./-u`, `commit -a`, stash, `reset --hard`, rebase or amend; never skip the hook. You may merge main
into your branch when this brief says so.
Env: export APPDATA=C:/Users/kazda/kiro/gtai-wt/appdata/<lane>  (create it)
     export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe
One Godot at a time. Any windowed Godot run passes --position 0,1440. Stop only PIDs you started
(never taskkill by image name).
Worktree: git worktree add C:/Users/kazda/kiro/gtai-wt/<lane> -b <lane> main (main must contain the
int-n36 merge; if not, tell the director and wait). Fresh worktree: copy native/godot-cpp from an
existing worktree (node tools/dev/wt_init.mjs <wt> --dry-run shows what it would copy; let it copy
godot-cpp, the baked city and the import cache) but do NOT copy DLLs: build them with
`cd native && scons platform=windows arch=x86_64 target=template_debug` and `target=template_release`,
then "$GODOT_BIN" --headless --path project --import once.
Before any code commit: node tools/godot/check.mjs <each changed .gd>. Delete temp dirs you make;
mutate runs use --scratch. No .avi files.
Report: your final message IS the report (the director saves it as docs/day/<date>/<lane>/REPORT.md).
Sections: header (branch, worktree, base, commits newest first); In short; per item a before -> after
table with the plan's bar; Checks (each command's result line verbatim, unit "first pass" or "after
rerun"); DECISION lines you appended; NEED director; Calls for the owner; Leftovers.
```

### 8.1 Lane F `ch-flags` (CH-01, CH-02, CH-03)

```
Lane ch-flags. Goal: one launch-flag registry by 12:00 today, then the protocol, census, sim tapes and
retirement wave 1 (PLAN.md CH-01, CH-02, CH-03; protocol section 5.1).

Day 1 a.m. (merge request by 11:30; the director merges you first at 12:00):
 1. tools/flags/migrate.mjs (+ tests on a fixture tree): rows from KNOWN_FLAGS and its comments, the
    24 SIM_FLAGS marked sim, LaunchArgs.KNOWN_FLAGS call sites -> LaunchArgs.known(), copied game
    flags and ON_OFF removed from dev/gauntlet/gauntlet.gd, dev/survival/survival.gd and
    boot/prologue/prologue_game.gd (entries accept OWN.has(f) or LaunchArgs.known().has(f) and check
    values with LaunchArgs.invalid()), --adopt, --to-const, idempotent (second run changes nothing).
 2. project/data/tables/launch_flags.json + schema (gtai.launch_flags/1; family rows supported),
    project/core/flags/flag_registry.gd (DataTable.open, typed rows, loud failure), launch_args.gd
    without its list (known, row, invalid; parse/has/value unchanged), ReplayLog reads
    FlagRegistry.sim_flags(), tools/style/launch_flags.mjs reads the table, tools/dev/entries.mjs
    accepts declared flags + live rows.
 3. Gates: lint; full unit (state the radio test separately: it is area 10's); scenarios 68/68
    (replay scenarios' digests unchanged); release_compile; node --test "tools/flags/*.test.mjs"
    "tools/lint/*.test.mjs" "tools/dev/*.test.mjs" "tools/tests/*.test.mjs"; node tools/dev/run.mjs
    gauntlet --dry-run --foe-sig=none --waves=1 (accepted) and --gun-cadence=bogus (refused);
    node tools/debt/debt.mjs --check (tighten if it says so).
Day 1 p.m.: fill kind/area/default/before/sim/retire for every row (read the reading code and the
 DECISION line; do not guess), remove the copies from the other 8 entry lists (PLAN 2.3), the test-map
 rule for a launch_flags.json diff (tools/tests/reach_index.mjs / test_map.mjs + test), and
 tools/flags/README.md = FP-0..FP-11 from PLAN 5.1 verbatim.
Day 2: CH-01c (98 rows for shipped direct reads, lint v2, boot.gd warning, LaunchArgs.on()), CH-02
 census.mjs -> build/flags/census.json + docs/flags.md, CH-03 sim tapes. mutate --scratch --max=20 on
 core/flags/flag_registry.gd and boot/launch_args.gd (>= 80 % or survivors explained).
Days 3-5: tools/flags/retire.mjs; wave 1 = ONLY the rows the owner ticked on the OC-1 page (the
 director gives you the list), one commit per flag, FP-8 steps, census re-run before each batch: skip a
 file an active branch touches. Day 5: the wave-2 dossier (PLAN CH-02).
Owned: PLAN section 4 "Lane F" write set. Never: tools/lint/lint.mjs, features/characters/cast_flags.gd,
 any file outside the write set.
DECISION lines (append-only, one each): flags/registry (what, why, rejected: sorted const; per-area
 registration dirs), flags/sim-tapes, flags/protocol (FP summary, N), one flags/retire line per flag.
REPORT also: rows by kind/area/sim; copies 125 -> 0; launch_args.gd and gauntlet.gd line counts; the
 --adopt recipe tested on a branch with a leftover KNOWN_FLAGS line; test_map numbers.
```

### 8.2 Lane T `ch-tests` (CH-05, CH-04, CH-08, CH-12)

```
Lane ch-tests. Goal: lint plug-ins (by 10:00 today), the GUT state guard, tool-test tiers, and
selective scenario/unit runs (PLAN.md CH-05, CH-04, CH-08, CH-12).

Day 1: (a) first commit, merge request by 09:45: tools/lint/checks/ loader in lint.mjs (top-level
 await import of every checks/*.mjs except tests, appended after the built-in checks, a throwing plug-in
 = a failing check), checks/README.md contract, tools/lint/plugins.test.mjs with a fixture plug-in.
 (b) CH-04 phase 1: project/tests/support/state_guard.gd + tests/unit/test_state_guard.gd; gut_pre_run.gd
 run() connects start_script/end_script (addons/gut/gut.gd:36-38) and prints LEAK lines, report-only.
 Do NOT edit tests/unit/test_audio_driving.gd (area 10's AF-01). Put the root cause in your report
 (PLAN CH-04 hand-off). Run 1 full unit; list every LEAK line by script and owner area.
Day 2: CH-05b tool_tiers.json, run_tools.mjs, lint tool-tests line -> run_tools (fast in the scoped hook,
 all in a full lint), deflake (morning_run.break.test.mjs:134, step_guard.break.test.mjs:277, clash env),
 lint --timing. Run every tool test file once; quarantine (slow + reason + owner area) at most 5.
 Also: a read-only review of area 08's PF-14 diff in tools/lib/{godot,run_ledger}.mjs (correctness of
 the wait/ETA, a dead reservation file, never waiting on --import) as a REPORT section; no edits there.
Day 3: CH-04 phase 2 (restore, run_unit counts LEAK lines, tools/tests/leak_allow.json shrink-only,
 fix hidden dependents in test files, teardown lines only); CH-08 import stamp, tiers.json (+7 files),
 reach_index schema rule (merge main first: Lane F's reach_index edit must be on main).
Day 4-5: scenario_map.mjs + run_scenarios --changed; compile guard (tests/load_all.gd -- --only=<file>);
 measurements: test_map --history=200 and a scenario history replay.
Day 6 (stretch): CH-12 mutation baseline.
Gates per change: lint; node tools/tests/run_unit.mjs --changed; the tool tests of every dir you touched.
 End of each day: full unit (first-pass result line), scenarios when run_scenarios changed, release_compile.
Owned: PLAN section 4 "Lane T" write set. Never: test_audio_driving.gd, feature code, tools/lib/godot.mjs,
 tools/lib/run_ledger.mjs, tools/gate/run.mjs, tools/evidence/run.mjs.
DECISION lines: tools/lint-plugins, tests/state-guard (+ the radio root cause), tools/tool-tiers,
 tests/selection (scenarios --changed, import stamp, compile guard).
REPORT also: lint --timing before/after; hook seconds (1-file project/ commit, tools/ commit) on a quiet
 machine; flake ledger records for the radio test before and after 10's fix; LEAK counts Day 1 / Day 3.
```

### 8.3 Lane D `ch-debt` (CH-06, CH-09, CH-10, CH-07, CH-11)

```
Lane ch-debt. Goal: debt ratchet v2 landed by Day 2 noon, then the boot-boundary lint, hygiene,
dev/ ownership and archive, and the STANDARDS/AGENTS refresh (PLAN.md CH-06, CH-09, CH-10, CH-07, CH-11).

Day 1-2: CH-06: tools/debt/accepted.jsonl (+ .gitattributes merge=union line), baseline schema
 gtai.debt-baseline/2 (numbers only), check reads the ledger, --accept-regression appends only,
 merge_baseline.mjs converts a v1 side, LANE_NAME suffix rule (re-baseline line "metric definition fixed"),
 morning.mjs debt step and the conflict advice "keep main's launch_args.gd / entry lists / replay_log.gd,
 then node tools/flags/migrate.mjs --adopt". Two-lane fixture test. Merge request by 11:30 Day 2 (merged
 first in that window). The OC-2 dev metrics are a separate later commit, only after the director passes
 you the owner's pick; until then dev_loc stays ratcheted.
Day 3: CH-09 layers rule 5 + BOOT_CLASS_ALLOWLIST (+ planted test); CH-10 .gitignore lines, tools/merge/
 sweep.mjs (+ test; dry-run default), the director's runbook in your report; dev.json drafts (CH-07);
 only if OC-5 says B: tools/dev/wt_init.mjs --lean (+ test, size and time with and without).
Day 4-5: dev.json for every dev dir (owner_area from lane history; load-bearing dirs permanent; lane dirs
 until 2026-12-15), the OC-3 archive set ONLY as the owner ticked it (never dev/foes_n3x), docs/dev-archive.md
 with restore commands, cites.mjs ARCHIVED (+ test). CI: gh run list --limit 10 (read-only) into the report.
Day 6-7: CH-11 STANDARDS (sections per PLAN; rule text only as OC-6 says), AGENTS.md <= 10 KB (fold in
 Lane T's run_tools row and Lane F's flag protocol lines), docs/deviations.md, the four placeholder READMEs;
 the Ink move only if the director confirms area 01's OK.
Gates: lint; node --test "tools/debt/*.test.mjs" "tools/merge/*.test.mjs" "tools/lint/*.test.mjs"
 "tools/evidence/*.test.mjs"; node tools/debt/debt.mjs --check; full unit + scenarios + release_compile
 after the archive and after the Ink move; node tools/evidence/cites.mjs --all (MISSING not up).
Owned: PLAN section 4 "Lane D" write set. Never: dev/foes_n3x, feature code, tools/lint/lint.mjs.
DECISION lines: debt/ratchet-v2, arch/boot-boundary, dev/ownership, dev/archive (list + restore sha),
 and DEVIATION LAY-01 for quest 1 / prologue in boot/ with a re-check (if OC-6 A).
REPORT also: baseline.json lane commits after landing; lane_named before/after with the fixed regex;
 dev lines and dirs before/after; leftovers listed by the sweep; AGENTS.md bytes before/after.
```

### 8.4 Director checklist (not a builder brief)

1. **Day 1 morning brief to all areas:** FP-0. No flag-list edits before noon; after 12:00 a flag
   is a row (FP-2 template); lint checks go in `tools/lint/checks/` after 10:00.
2. **Day 1:** publish the owner page with OC-1..OC-9 (OC-1 rows are tickable). Merge `ch-tests`
   part a by 10:00 and `ch-flags` part a at 12:00, before other lanes.
   - For branches with leftover `KNOWN_FLAGS` lines: keep main's file, then
     `node tools/flags/migrate.mjs --adopt`.
   - If `ch-flags` slips past 13:00, use the fallback (one `--accept-regression` per lane).
3. **Day 2 noon:** merge `ch-debt` first. A `baseline.json` conflict is resolved by
   `node tools/debt/merge_baseline.mjs`, which now converts v1 sides.
4. **Day 3:** pass the owner's OC-1/OC-2/OC-3 answers to Lanes F and D.
5. **Day 5 quiet point:** the OC-7 runbook, then `node tools/merge/sweep.mjs --apply`.
6. **Day 7:** the final integration gate, then the week table from the three REPORTs (2.x metrics,
   before and after).

## Appendix A. How each number was measured (re-run for the "before")

| Number | Command |
|---|---|
| Lines and files per layer | `git ls-files 'project/<layer>/*.gd' \| xargs cat \| wc -l` |
| Debt metrics and offenders | `node tools/debt/debt.mjs`; `node tools/debt/debt.mjs --check`; `int-n36`: `git show int-n36:tools/debt/baseline.json` |
| `KNOWN_FLAGS` count | `sed -n 4,183p project/boot/launch_args.gd \| grep -v '^\s*#' \| grep -o '"--[a-z0-9-]*"' \| sort -u \| wc -l`; `int-n36` via `git show int-n36:project/boot/launch_args.gd` |
| Flag literals by layer, copies, befores | regex `"(--[A-Za-z0-9][A-Za-z0-9_-]*)(=[^"\\]*)?"` over `project/**/*.gd` with comments stripped (as `tools/dev/flag_index.mjs`); CH-02's `census.mjs` replaces this |
| Merge hotspots | `for h in $(git log --merges --since=<date> --format=%H); do git show --cc --name-only --format= $h; done \| sort \| uniq -c \| sort -rn` |
| Hot files on active branches | `git diff --name-only main...<branch>` for each `n36-*` branch |
| `--changed` selection | `node tools/tests/test_map.mjs --history=200` |
| Unit timing | `testsuite time=` in `build/test-results/unit-tests.junit.xml`; `grep '^=====' build/test-results/unit-tests.log` for step wall times (lane worktrees, 12-01) |
| Scenario timing | `grep 'run_scenarios: \[' build/gate/<sha>/evidence.log` in `gtai-wt/int-n24` |
| Gate history | `build/gate/*/gate.json` (`outcome`, `timing`, `lines`) in `gtai-wt/int-n24` |
| Flakes | `node tools/tests/flakes.mjs report`; per day from `%LOCALAPPDATA%/gtai/flakes.jsonl` |
| Tool-test coverage | `git ls-files 'tools/*.test.mjs'` against `TOOL_TEST_GLOBS` (`tools/lint/lint.mjs:165`) and the AGENTS.md glob |
| `dev/` census | per dir: lines, last `git log -1`, references from `tools/`, tests, shipped code, other dev, AGENTS |
| Cross-feature edges | `buildIndex()` from `tools/lint/layers.mjs`, class names per file, grouped by feature folder |
| Repo | `git count-objects -vH`; `du -sh .git/objects .git/lfs`; `git ls-tree -r -l HEAD evidence`; `git lfs ls-files -s` |

# Area 06 (front end, HUD, input): report, session 1

Branch `wk-06-frontend`, last commit `b03363309`, with int-week merged in (`4719701b9`). The harness refused the builder's write to this file, so the director saved it from the builder's final message.

**In short:**
- **Pause in test modes:** a test mode opened from the test menu now pauses on Esc or the pad's Start button, with the game frozen. The pause menu has five entries:
  - Resume;
  - Restart (same seed);
  - Options (today's settings card);
  - Back to the test menu (asks first);
  - Quit game (asks first).
- **The test menu itself:** pad B now works on it, and Esc there asks before quitting.
- **Behind the scenes:**
  - every front-end string goes through one `Loc` class, and English is loaded for every scene;
  - settings are on a SAV-10 store;
  - prompt labels have moved out of `boot/`;
  - the run-end results card, the glyph policy and the first-time hints are built, each off until its bar is met.

## Items

| Item | State | Commit | Bar → measured |
|---|---|---|---|
| UX-12a `Loc`, `Loc.boot`, `add_translation` sites, po-lint report | DONE | `1a7f73bb6` | Report lists the 51 missing keys → 51 (40 SLICE, 6 PROLOGUE, 3 HUD, 2 SAVE), plus 18 missing `WEAPON__` names |
| UX-12b the 51 keys in en.po, po-lint error classes | DONE | `ed02a41fa` | 51 → 0 missing; po-lint ok |
| UX-12c po-lint as lint check 21 | DONE | `1cfcbe0d1` | lint 21/21 |
| UX-12 pseudo-loc arm | NOT STARTED | | Goes with UX-15 |
| UX-04a store contract | DONE | `f25b99e2f` | Store, migration and binding tests all pass (see "UX-04" below) |
| UX-04b pump, `Game.quit`, `PlayerSettings` facade | DONE | `a11ff1986` | Full unit suite green |
| UX-04c `--settings` | DONE | `f8ad19d35` | 4 tests |
| UX-04 mutation (≥16 of 20 killed) | NOT RUN | | The machine was contended; still owed |
| UX-07a `ActionLabels`, `InputDevice` + `InputTap`, menu tab rows | DONE | `89b346462` | 12 prompts byte-identical for keyboard and pad; hold timelines pass; the tap passes every event through |
| UX-07b `input_glyphs` policy | PARTIAL | `a9d1e78f4` | Built and tested, default `legacy`. Not flipped: no stills compare `auto` with `legacy` yet |
| UX-01 shell (theme, stack, page, confirm, option row, scale, footer) | DONE | `431ebd279` | Focus-graph tests pass, including 12 rows reachable by `ui_down`; every font ≥ 16 px |
| UX-01 stills, 2 % page-height check | NOT DONE | | |
| UX-02a test-mode pause | DONE, flipped on | `431ebd279`, flip `b03363309` | `test_menu_flow.gd`, windowed: 3 of 3 modes paused on Esc and came back to the menu unpaused; exit 0, 0 SCRIPT ERROR |
| UX-02b quest-1 and prologue pause on the shell, `scenario_test_mode_pause.gd` | NOT STARTED | | |
| UX-03 results card + Retry / Next seed / Back | PARTIAL | `431ebd279` | `ux_results` stays off: the novice-bot death run and the batch-hash check were not run. The quest-1 failed and paid pages have not moved to it |
| UX-05a `MotionPolicy` | DONE | `d9578df41` | 9 flag-only reads now go through it (the plan counted 4); a test fails on any new one |
| UX-05 buses, display window, aim assist, prologue overlay mount | NOT STARTED | | |
| UX-09a `hints.json` + pure `HintRules` | PARTIAL | `73024ef75` | 12 rule timelines pass; the on-screen hint layer and its mount are not built |
| UX-06, UX-08, UX-10, UX-11, UX-13, UX-14, UX-15, UX-16 | see session 2 | | |

### Session 4 (2026-12-02)

| Item | State | Commit | Bar → measured |
|---|---|---|---|
| Mutation re-run with the new tests (`--max=10`) | DONE | on `b1f11329b` | `menu_stack.gd` 4/14 → 6/8 + 1 timeout (75 %); `pause_host.gd` 10/15 → 9/10 (90 %); `range_log.gd` 7/15 → 7/10 (70 %); `hud_vitals.gd` 5/10 (50 %). Tests for the survivors left after that are in `916289629` (echoed cancel and pause, range-log save and seed default, zero-time DPS). Equivalent or view-only survivors: `menu_stack.gd:97` (the deferred focus only runs outside a tree, a scenario's case), `range_log.gd:15` (the seed default is overwritten by the range), all 5 `hud_vitals.gd` survivors (`_draw` geometry: plate padding, the tail plate, the number's offset; the vitals stills judge these) |
| results_page / rebind_model survivors | see below | `916289629` | tests for every listed survivor (the Back and Workshop rows, the footer, `seed` / `wave_reached` defaults, the ticks → seconds divisor; rebind rows kept per action and device, a released key neither binds nor cancels); re-run (`--max=10`): `results_page.gd` 7/8 (88 %), `rebind_model.gd` 8/9 (89 %). The two survivors are equivalent or now covered: `results_page.gd:62` (a death with no wave, test added after the run), `rebind_model.gd:22` (`_since_ms`'s initial value, always set by `begin()`) |
| 02's spend bar on the new actions | DONE | (this commit) | `PickSpendBar` re-rolls on `card_reroll` (and still `weapon_slot_4`) and buys the second card on `card_extra` since `2366241c0`; both buttons now name their key for the device in hand. 02's new prices (re-roll 20, second card 40) are 02's data; nothing in 06 hard-codes them |
| Car numbers still | DONE | `3843d8eed` | `stills/car_numbers.png` (1920x1080, `--range-cars`, each car hit once): every "3.5" sits on its hull, so `ArenaCarCombat.screen_anchor` and the damage numbers share the world canvas; no anchor fix. The parked row moved to 3.2 m spacing (2.6 m drew the hulls overlapping) |
| HeatZoneCue mounted | DONE | `916289629` | the city sandbox (`boot/world.gd`, +1 line: World registers `CityHeat` through `HeatZoneCue.track`, the city view mounts the cue) draws 02's zone only under `--heat-zone=on`; quest 1 has no search zone (CityHeat builds it only without a quest meter). Not filmed: the zone needs `--heat-ladder=on --heat-zone=on` and a chase |
| Vitals stills at 1920x1080 | DONE | `3843d8eed` | `--resolution 1920x1080`: `vitals_32ppm_1920x1080.png`, `vitals_48ppm_1920x1080.png` (the 48 px/m take reads like 32: the range's `--pick-view` tilt70 camera keeps its own scale; flagged) |

Session 4 full gate (`node tools/evidence/run.mjs --no-bench` on `bcf492d77`, int-week incl. 02 session 2 merged): **PASS**. Lint 22/22; unit 5788 passed, 0 failed, 2 skipped; scenarios 71/71; parity bit-exact, planted mutation caught; selftest pass; export audit 1196 loaded, 0 failed.

### Session 3 (2026-12-02)

| Item | State | Commit | Bar → measured |
|---|---|---|---|
| Merge int-week (twice) | DONE | `23d6706a5`, `d4367a709`, `b4b247d8b` | `export_presets.cfg` taken as int-week holds it (windows-test at `[preset.9]`) |
| Range log `k` (03) | DONE | `92db00feb` | every hit row carries `k` (RangeRead.k along Rivet → dummy); schema updated |
| Pad-only menu walk | DONE | `92db00feb` | `test_menu_pad_walk`: pad events through the viewport only (d-pad, A, B, RB, Start): title → Options → all 5 tabs → change a row → B back with focus on Options; test-mode pause → Options → back → leave asks (No focused) → B → Start resumes. It found a real fault: InputDevice asked `get_joy_info` for a pad that is not connected (engine error on any scripted pad event); fixed |
| UX-03 batch hashes | PARTIAL | `92db00feb` | `batch.mjs --entry=survival --profile=average --pick=greedy --seeds=2 --waves=3 --jobs=1` on this branch: 2/2 ok, median wave 3, results in `evidence/week/06-frontend-ux/batch-survival-average-{1,2}.json`. No A/B against a pre-week tree: that needs a second worktree at the base (the director's; `night_worktree`). A directly launched batch run never takes the handoff path the card hangs on |
| Stills of every new page and the vitals | DONE | `66e59c8e3` | 27 page stills (9 pages x 3 sizes) + 2 vitals stills. They showed 4 faults, all fixed in the same commit: the vitals bar drew off-screen (a CanvasLayer child has no size), the footers' engine `ui_*` key labels were blank, the options tabs clipped "Gameplay & HUD", rumble and the frame cap read as raw numbers |
| 07's car hooks | DONE | (this commit) | car hits show damage numbers on the hull (`CombatOverlays` ← `ArenaCarCombat.car_damaged`, `DamageNumbers.add_at`); hints "Drive: [car]" (`car_near`), "It's burning. Get out: [car]" (`car_burning`), "Only one-hand guns fire from a car" (`driveby_refused`, under `--drive-by=on`) from `HintCarState` over `ArenaCarSeat` / `ArenaCarCombat`; `--range-cars` (range-local) parks the street's car kinds east of Rivet with car combat forced on |
| Full unit suite (session 3) | DONE | `36bed3667` | after the HintLayer fix and 02's merge: 5767 passed, 1 failed (`test_player_input` keeps G and Q unbound; `card_extra` moved G -> X), the 3 affected files re-run green. Full evidence gate not re-run this session |
| Mutation, 8 files | DONE (scores below the bars on 5) | (on `b4b247d8b` and `36bed3667`) | `--max=15` each: `menu_stack.gd` 4/14 (29 %), `pause_host.gd` 10/15 (67 %), `results_page.gd` 7/11 (64 %), `input_device.gd` 10/11 + 4 timeouts (91 %), `rebind_model.gd` 9/14 (64 %), `range_log.gd` 7/15 (47 %), `hud_vitals.gd` 5/14 (36 %, 6 survivors are `_draw` geometry, judged by the stills), `loc.gd` 10/14 (71 %). Tests that kill the named survivors were added after each run (stack wash / close signal / fit / tab dispatch / opener fallback; pause clears / quit unpauses / handled; range-log ratings, min of unsorted kills, zero-time DPS; vitals with no Rivet, fresh tail, zero max hp); not re-mutated |
| A parse error I committed | FIXED | `2366241c0` | `74d74db31` passed a Variant to `HintCarState.fill`'s typed parameter: HintLayer failed to compile and took CombatOverlays (and the prologue, which mounts it) with it, on this branch for about an hour; never merged. The full unit suite after the fix is below |
| 02's asks | DONE | `2366241c0` | Workshop row on the test menu and on the run-end card (opens `dev/gauntlet/workshop_panel.tscn`, unpaused); `card_reroll` (R, pad Y) and `card_extra` (X, pad X) actions in the `menu` group with their own rebind context (`weapon_slot_4` still re-rolls); the boss banner on an ink plate with a danger edge, the spend bar on the menu theme (two lines in 02's `gauntlet_pick_view.gd`, a few in `pick_spend_bar.gd`); `HeatZoneCue` draws `CityHeat.zone()` as a dashed ring (the mode that owns a CityHeat mounts it: no 06 file holds one) |

### Session 2 (2026-12-02)

| Item | State | Commit | Bar → measured |
|---|---|---|---|
| UX-02b quest-1 and prologue pause on the shell, `scenario_test_mode_pause.gd` | DONE | `2fad0e6d4` | Scenario green (prologue + test mode: pad Start pauses with Resume focused, pad B resumes, leave runs unpaused, a planted leave-without-unpause is caught); `scenario_handheld_focus_pause` and `prologue_handover` green; `quest1_game.gd` not grown (277) |
| UX-03 results bars + flip | DONE, flipped on | `9b88572a2`, flip `f7c7dfe61` | `results_flow.gd` windowed, survival seed 1 `--bot=novice`: dies in wave 5 (war cannon), card 11 frames after the run ends, tree paused through 300 frames, Retry rebuilds the same first-wave roster, Back reaches the menu unpaused, 0 SCRIPT ERROR. Batch-hash check not run: a mode launched directly still quits as before (only the menu handoff shows the card) |
| UX-05b buses, display window, aim assist, prologue overlay mount | DONE | `5d09603a2` | Unit tests (table dB + user dB; window modes; aim assist device/on/off). One line in area 10's `audio_service.gd` (they are not running) |
| UX-06a/b options page from `settings.json`, hosts swapped | DONE | `64b90244d`, `d4bfe9f80` | Every ui key exactly one row per device row; tabs wrap; reset with confirm; quest-1, prologue and test-mode pause open it; live apply of master volume, frame cap/pacing, rumble, window mode. `Quest1SettingsPanel` kept (the shell-off before still uses it) |
| UX-08 rebinding keys and pad (C5 a) | DONE | `cde8ab3e2` | `test_rebind_model` (each event kind round-trips, captures, Esc/Start/timeout cancel, conflicts per context with swap, reset, saved rows survive a reinstall, TickInput bits unchanged), `test_controls_tab` (read-only on handheld rows) |
| UX-09b hint layer in the test modes (C6 a) | DONE | `ec80bd4f4` | `test_hint_layer` (done hints saved, a second run shows none, reset brings them back, `hints_enabled` off hides). Not judged by hand ("teaches without nagging" needs a pad session). `ghost_ready`, `guard_broken` and the subtitle check are not wired into the snapshot yet |
| UX-11 range read-out | DONE | `9b8bc90cc` | Example plan (five robot counters, front): 5 of 5 legs landed, 7 kills, log schema-valid. TTK vs `evidence/n35/types/ttk.json`: gunner/katana -3 %, shield/plasma sword -12 %, thug/chainsaw +33 %, sentry/chainsaw +69 %, war machine/chainsaw +107 %. The chainsaw residuals over 15 % come from cadence: the demo holds fire half of every 18-tick swing, the n35 trial holds it all the time |
| UX-13 Rivet's vitals bottom-left (C4 a) | BUILT, key off | `fc7523b68` | Unit tests (fraction, tail holds then drains, hidden off and headless). Off until stills are judged |
| UX-15a fit check + pseudo-loc | PARTIAL | `2f63bbcdc` | 0 off-screen controls on pause, confirm, results and every options tab at 1280x800, 1280x720, 1920x1080, 2560x1080, and under pseudo-loc (+40 %) at 1280x800; planted overflow caught. No legibility-walker stills, no pad-only `scenario_menu_walk` |
| UX-10 title page on the shell | BUILT, key off | `39019ad69` | `test_title_page` (Continue text from a canned meta, New game asks with a save and not without, Test mode only in dev builds, the card's `start_button` still starts the game). `ux_title` off: no stills, no deck legibility walk, no idle probe yet |
| UX-14 HUD follow-ups | DONE | `f1a4a0f61` | Damage numbers' floor 16 px on handheld rows (13 desktop); `subtitle_size=large` x1.25 and still fits the box (test). The n36 hudfx answers (1 hp kill pop, small-hit tone) are not applied: no verdict has reached me |
| UX-16 test exe | PARTIAL | `b4cc6dbaf` | `windows-test` preset (feature `test` → the test menu); Arena is the 4th entry. The showcase main scene is untouched (the fight gate exports it). Not exported or probed by me (export is the director's); the paused-mode idle probe not run |
| UX-09 mutation | DONE (bar met counting timeouts) | (on `b4cc6dbaf`) | `hint_rules.gd` 12 killed, 5 survived, 3 timeouts (a mutated rule loops: caught by the timeout) = 15 of 20 caught (bar 15); the survivors are default literals in `.get(..., 0)` reads (equivalent on real snapshots) |
| Requests from 07 and 03 (int-week merged at `a62f4100a`) | PARTIAL | `bae8751bf` | Done: City drive row (`TestModeLaunch.CITY`, strings, a test over every `MODES` row); `RangeRead.rate` / `k` delegate to `DamageReadout.read`. Not done: car hits in `CombatOverlays` via `ArenaCarCombat.car_damaged` and the "1: drive" / "get out" hints (see Needs). `test_menu_flow` still walks the 3 pause-capable modes (survival, waves, range): Arena and City drive do not attach the test-mode pause |
| UX-04 mutation | DONE | (on `2f63bbcdc`) | `settings_store.gd` 16 / 20 killed (80 %, bar 16). Survivors: a literal at :29, the v1-migration call in `shared()` (real files, not unit-testable), the bindings `changed` signal and reset's `and` (both now covered by new tests in `f1a4a0f61`) |

## Notes per item

### UX-12
- There were 5 scenes with their own `add_translation` call, not 4: the range HUD had one too.
- po-lint gained a `drift` check, which flags a code fallback that differs from en.po. It proves the extraction changed no English on screen.
- The Dock 9 blade hint built its English at run time. It now has its own key, `SLICE__HINT_FIGHT_BLADE`.

### UX-04
- **Store tests cover:**
  - defaults with no file; merge, clamp and unknown keys;
  - a corrupt file is renamed, with one notice;
  - 10 changes in 1 s give exactly 1 write;
  - a planted SAV-03 tmp fault leaves the old file byte-identical;
  - the v1 file migrates value for value;
  - binding rows round-trip for keys, mouse, pad buttons and pad axes.
- **Option labels** use `SETTINGS__ROW__<ID>`, because n36 already uses `SETTINGS__HIT_REACTION` for "Hit reaction: %s".
- **Headless runs never write the settings files.**
- **No direct autoload names:** core loc and settings code names no autoload, because a `-s` script compiles them before the autoloads exist.

### UX-07
- `ObjectiveHint` keeps thin wrappers over `ActionLabels`, and there is now one pad-button table.
- `InputTap` keeps itself the root's last child, so it sees each event first.

### UX-01, UX-02, UX-03
- The menu canvas is a new `menu` row (layer 50) in `render_layers.json`.
- The test-mode pause and the results card are dev-only code, in `dev/test_menu/test_mode_pause.gd`.
- `dev/test_menu` grew from 374 to 514 lines; the growth is accepted in the debt ledger.

## Flags and settings keys

**New flag:** `--settings` (kind setting, area 06, sim false, retire "keep: films and A/B takes").

**`settings.json` defaults:**
- `ux_pause_menu` = **true**, flipped on this session. Off is n36's behaviour, where Esc leaves the mode.
- `ux_results` = false.
- `ux_title` = false.
- `input_glyphs` = legacy.
- `hud_vitals` = false.
- HUD options = true (owner call C3, recommendation a).
- `hints_enabled` = true. No hint layer is mounted yet, so it has no effect.

## Gates

- **Lint:** 21/21.
- **Unit:** 5449 passed, 0 failed, 2 skipped, 1 known flaky.
- **Scenarios:** 68 ran, all ok. The `city_chase` nav budget was CONTENDED and is not judged.
- **Release compile:** 1136 scripts loaded, 0 failed.
- **po-lint Node tests:** 12/12.
- **Not run:** mutation, the full evidence gate, stills.
- **Session 2, full gate** (`node tools/evidence/run.mjs --no-bench` on `bae8751bf`, int-week merged): lint 22/22; unit 5672 passed, 0 failed, 2 skipped, but FAIL on 4 leak-guard scripts (they installed the shipped InputMap; fixed in `c19a9d352`, the 4 files re-run green with no LEAK); scenarios 71/71; parity pass; selftest pass; export audit 1174 loaded, 0 failed. Windowed checks: `test_menu_flow.gd` 3/3, `results_flow.gd` all checks, 0 SCRIPT ERROR each. Mutation: `settings_store.gd` 16/20, `hint_rules.gd` 12 killed + 3 timeouts of 20. Not run: mutation on `menu_stack.gd`, `pause_host.gd`, `results_page.gd`, `input_device.gd`, `rebind_model.gd`, `range_log.gd`, `hud_vitals.gd`, `loc.gd`; stills; reels (no view/art change beyond menus). The mutate tool keeps its reusable worktree `%LOCALAPPDATA%/Temp/gtai-mutate-0a98439f` (remove with `--remove-worktree` or at maintenance).

## Decision lines

- [2026-12-02] DECISION ux/loc-front-door: `Loc` (`core/loc`) is the single entry point for strings. `Loc.boot()` in `Game._ready` loads our English PO for every scene. `Loc.t` fills `{named}` placeholders and shows `!!KEY!!` in debug builds, and `QuestText` delegates to it. The 5 per-scene `add_translation` sites are gone. Rejected: per-scene loads (quest 1 never loaded English).
- [2026-12-02] DECISION ux/loc-po-lint: `po-lint` (a lint plug-in, rules in `tools/po_lint/po_lint.mjs`) gates en.po. It checks:
  - missing static keys;
  - a `WEAPON__<id>` name for every weapon row;
  - placeholder sets;
  - the exact Plural-Forms whitelist (LOC-03);
  - `@joke` bases;
  - duplicates;
  - `drift` (a code fallback that differs from en.po).

  Rejected: extraction without the drift check.
- [2026-12-02] DECISION ux/settings-store: settings move to `SettingsStore` (`core/settings`, SAV-10).
  - Files: `user://device/settings.json` (`gtai.settings/2`: device keys and binding rows) and `<profile>/prefs.json` (`gtai.prefs/1`).
  - Writes: by SlotFile, 1 s after the last change and on quit.
  - A corrupt file becomes `*.corrupt-<unix>.json`, with one notice.
  - Headless runs never write.
  - The v1 file is read once and left in place.
  - `PlayerSettings` becomes a facade.

  Rejected: a Settings autoload (all 7 autoload slots are used, ARC-02).
- [2026-12-02] DECISION ux/settings-flag: flag `--settings` (kind setting; before: none; sim false; retire: keep for films and A/B takes). `--settings=<id>:<value>,...` overrides keys in memory and is never saved. `--settings=defaults` ignores the files.
- [2026-12-02] DECISION ux/input-labels: prompt labels move to `features/input/action_labels.gd`, and `ObjectiveHint` and `PadGlyphArt` delegate to it (one pad table). `InputDevice` waits 0.5 s before treating a device switch as real (STM-09), behind an observe-only `InputTap`. `input_glyphs=auto` is built and stays `legacy` until there are stills comparing the two. Rejected: a tap that consumes events.
- [2026-12-02] DECISION ux/shell-pause: test modes opened from the menu pause on Esc or the pad's Start button (PauseHost, tree pause). The pause menu offers Resume, Restart (same seed), Options, Back to the test menu and Quit game; the last two ask first. `ux_pause_menu` defaults on after `test_menu_flow` passed 3/3 with 0 SCRIPT ERROR. Rejected: editing `gauntlet.gd` and `survival.gd`.
- [2026-12-02] DECISION ux/shell-results: the run-end card (ResultsPage, built on `GauntletRun.to_result`, with 02's `extra_rows` hook) is behind `ux_results`. It stays off until the death-run and batch-hash bars are measured.
- [2026-12-02] DECISION ux/settings-motion: `MotionPolicy.reduced()` is true when the setting or `--reduced-motion` is on, and all 9 view sites read it. A unit test fails on any new flag-only read.
- [2026-12-02] DECISION ux/shell-pause-quest1: quest 1 pauses on the shell (Quest1PauseShell over the kept Quest1Card API and Quest1Game.set_paused; Restart = the last checkpoint) and the prologue gets a PauseHost (tree pause: Resume, Options, Quit to the title, Quit game; no Restart until a prologue checkpoint reload exists), one line in `boot/new_game_path.gd`. Both follow `ux_pause_menu`. Rejected: growing `quest1_game.gd`.
- [2026-12-02] DECISION ux/shell-results (supersedes the line above): `ux_results` defaults on after `results_flow.gd` (novice death in wave 5, card 11 frames after the run ended, paused through 300 frames, Retry same roster, Back unpaused, 0 SCRIPT ERROR). Off = n36 straight back to the menu. A mode launched directly still quits.
- [2026-12-02] DECISION ux/settings-apply: per-bus user gains (audio_music/sfx/voice/ui) go through AudioBuses.set_user_gain when a session builds its buses (one line in area 10's `audio_service.gd`); `pad_aim_assist` on/off overrides the device row; `display_window` through a seam; options-page changes to master volume, frame cap, pacing, rumble and window act at once. Every default reproduces the before.
- [2026-12-02] DECISION ux/settings-headless: a headless run's shared settings store is the table defaults (no file read or write), so tests, scenarios and batches never depend on the owner's settings or bindings. Rejected: reading the owner's file read-only (a rebind would change test labels).
- [2026-12-02] DECISION ux/input-rebind: rebinding keyboard and pad (C5 a): `input_actions.json` rows carry `group`, `label` and `rebind` (pause, menu tabs and the aim stick are `none`); conflicts count inside a context (vehicle rows vs the rest) and offer a swap; saved rows (SAV-10) are laid over the table defaults by `PlayerActions.install`, so sessions that reinstall keep them; TickInput bits are per action and never move. Handheld rows show a read-only list.
- [2026-12-02] DECISION ux/input-hints: the first-time hints (C6 a, `hints.json`, HintRules + HintLayer) show in survival, waves and the range only, one plate at a time, done ids saved in the profile's `hints_done`; quest 1 and the prologue keep their own lessons.
- [2026-12-02] DECISION ux/range-log: the range writes `gtai.range-log/1` (`--range-log=<abs.json>`, the pause row, on exit) from the posts' own plate fields, and `--range-plan=<abs.json>` drives RangeDemo through legs {weapon, kind, side, distance_m, seconds} and exits 1 when a leg lands no hit. Both flags are range-local (KNOWN_FLAGS of `dev/range/range.gd`).
- [2026-12-02] DECISION ux/hud-vitals: Rivet's health bar bottom-left (C4 a, HudVitals in CombatOverlays, every mode) behind `hud_vitals`, off until the stills are judged.

## Needs from other areas
- **01:** an OK for the one-line prologue `CombatOverlays` mount (UX-05) and for the taught-hint marks (UX-09).
- **10 (not running this week):** `AudioBuses.set_user_gain`. UX-05 uses the plan's fallback, amplifying on the bus.
- **02:** `ResultsPage.extra_rows` is the hook for its rows.
- **03:** sign-off on the `gtai.range-log/1` schema (`project/dev/range/range_log.schema.json`, example log `evidence/week/06-frontend-ux/range-log-robot-counters.json`), and their real range plans.
- **10:** note the one line added in `features/audio/audio_service.gd` (`SettingsApply.audio(buses)`).
- **07 (open):** car hits in `CombatOverlays` need a handle from the arena (or stage) to its `ArenaCarCombat` (the overlays only hold the `CombatArena`), and a car's screen anchor (the car's drawn body; DamageNumbers anchors on a fighter's drawn figure). With `stage.car_combat` (or `arena.car_combat`) exposed, 06 adds `DamageNumbers.add_at(car_id, amount, at)`. The "1: drive" / "get out" hints need a snapshot field for "a car within reach" and "in a car" (`HintRules` triggers `car_near`, `in_car`); tell me which state to read and the rows are data only.
- **03:** `RangeLog` rows carry no `k` field yet (the post holds no squad); add `RangeRead.k(...)` per hit if you want it in the schema.
- **01:** the prologue now mounts `CombatOverlays` (one line in `boot/prologue/prologue_game.gd`) and gets a pause host (one line in `boot/new_game_path.gd`).

## For the owner

**Session 3 stills to look at** (1280x800 in `evidence/week/06-frontend-ux/stills/`; all three sizes, 1280x800, 1920x1080 and 2560x1080, in `C:\Users\kazda\kiro\gtai-masters\week-2026-12-01\06-frontend-ux\stills\`):
- `pause_1280x800.png`, `confirm_1280x800.png`, `results_1280x800.png`, `title_1280x800.png` (the title is still off: say if it should replace the card);
- `options_gameplay_hud_1280x800.png`, `options_audio_…`, `options_display_…`, `options_controls_…` (bindings with keys and pad columns), `options_accessibility_…`;
- `vitals_32ppm_1920x1080.png`, `vitals_48ppm_1920x1080.png`: Rivet's health bar bottom-left above the ghost strip (C4 a; the windowed still came out 1280x800). It is still off: say if it reads, and it flips on.
- **Pause in test modes:** Esc and the pad's Start button now pause instead of leaving. "Back to the test menu" in the pause menu leaves; `--settings=ux_pause_menu:false` restores the old behaviour.
- **No pad:** the builder had no pad, so pause and the results card haven't been played with one.
- **Owner calls:** the builder used the recommendations for C3, C4, C5 and C6, option (a) in each case.
- **Your settings file and scenarios:** (session 2) headless runs now use the settings defaults, never your file.
- **Session 2, what changed for you:** Esc / Start pauses quest 1 and the prologue on the new pause page too; a test-mode death shows the run card (Retry / Next seed / Back); Options in every pause is the new tabbed page (Gameplay & HUD, Audio, Display, Controls with rebinding, Accessibility); survival, waves and the range show first-time control hints (Options > Control hints turns them off). Rivet's health bar is built but off: try `--settings=hud_vitals:true` and say if bottom-left reads.
- **To look at:** none of the new pages have stills yet; the fit check proves nothing is off-screen at four sizes, not that it looks right.

## Next
1. UX-02b: quest-1 and prologue pause, and the pause scenario.
2. UX-03: measure the bars and flip `ux_results`.
3. The rest of UX-05.
4. UX-06: the options page.
5. UX-08.
6. UX-09b: the hint layer.
7. UX-11.
8. UX-13.
9. UX-15.
10. The mutation runs.

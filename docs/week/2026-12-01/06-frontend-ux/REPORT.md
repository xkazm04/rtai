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
| UX-06, UX-08, UX-10, UX-11, UX-13, UX-14, UX-15, UX-16 | NOT STARTED | | |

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

## Needs from other areas
- **01:** an OK for the one-line prologue `CombatOverlays` mount (UX-05) and for the taught-hint marks (UX-09).
- **10 (not running this week):** `AudioBuses.set_user_gain`. UX-05 uses the plan's fallback, amplifying on the bus.
- **02:** `ResultsPage.extra_rows` is the hook for its rows.
- **03:** sign-off on the `gtai.range-log/1` schema once UX-11 lands.

## For the owner
- **Pause in test modes:** Esc and the pad's Start button now pause instead of leaving. "Back to the test menu" in the pause menu leaves; `--settings=ux_pause_menu:false` restores the old behaviour.
- **No pad:** the builder had no pad, so pause and the results card haven't been played with one.
- **Owner calls:** the builder used the recommendations for C3, C4, C5 and C6, option (a) in each case.
- **Your settings file and scenarios:** a headless scenario run reads your real settings file. If you turn reduced motion on there, view-only scenario output follows it; the replay digest is unaffected.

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

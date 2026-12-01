# RTAI week plan, 2026-12-02 to 2026-12-08: area 06 frontend-ux

> **Director note (2026-12-01, cross-area resolution; see `../README.md`).**
> - **UX-12 is the single Loc owner.** It lands `Loc`, `po-lint` and the 51 missing keys on Day 1. Area 01's NQ-10 adds
>   only the narrative extractor on top, from Day 2.
> - **UX-03 is the single run-end screen.** Area 02's CL-12 supplies the run model and rows through `extra_rows(run)` and a
>   Workshop button, not a second summary scene.
> - **UX-11 owns the range read-out** (`RangeLog`, `gtai.range-log/1`). Area 03 keeps `DamageReadout` and signs off the
>   schema by Day 4. `FoeDummy` is not built unless `RangePost` lacks something 03 names.
> - **The hit reaction:** owner call C3 here (HUD option defaults) and 10's C4 (hit-reaction strength) are shown as one
>   call on the verdict page.

Area: menus, the test-mode start menu and shooting-range shell, the HUD (incl. enemy health bars and damage
numbers), settings, input/pad and onboarding. Written 2026-12-01 by the area 06 planning lead from main
`28ab137b1` and the unmerged n36 integration branch `int-n36` `502fba491` (read with `git show`; nothing was
run on the shared machine). A number marked "static read" was read from code, not measured. `int-n36:` in front
of a path means the file or line exists only on that branch today.

**Baseline.** The n36 lanes `testmenu` and `hudfx` already built the owner's n35 asks on `int-n36`: the
test-mode menu, the shooting range, enemy health bars, the player's hit reaction and damage numbers
(`int-n36:docs/day/2026-12-01/n36-testmenu/REPORT.md`, `int-n36:docs/day/2026-12-01/n36-hudfx/REPORT.md`). They
are not on main, and the owner's n36 verdict is pending. This plan starts from main **after** that merge. If the
verdict rejects part of n36, the affected items say what changes (UX-02, UX-03, UX-11, UX-14, UX-16).

## 1. Summary

The owner's asks exist as n36 test tooling. What is missing is the front end around them: a pad player can't
pause outside quest 1, a death in a test mode throws the run away, settings break the standard, and the
range shows its numbers only on screen. This week turns that shell into a front end, puts settings on SAV-10, and
gives area 03 a range it can read by machine. These are the five most valuable outcomes:

1. **Pause, results and retry in every mode** (UX-01, UX-02, UX-03). Start or Esc in a test mode leaves the run at
   once (`int-n36:project/dev/test_menu/test_mode_launch.gd:75-82`, class `Back`). A death goes straight back to
   the menu with no figures (`TestModeLaunch.leave`, `:61`, called by `gauntlet.gd`/`survival.gd` at run end).
   The prologue, which New game opens first, cannot be paused at all: `project/boot/quest1_game.gd:141-142`
   pauses only when a quest-1 session exists, and `project/boot/prologue/` has no pause handling. After this
   week, Start pauses in quest 1, the prologue, survival, waves and the range. A death shows the wave, time, killer
   and picks, and one press retries the same seed.
2. **Settings on SAV-10 that reach every mode** (UX-04, UX-05, UX-06). Today `PlayerSettings` has these faults:
   - It writes `user://settings.json` with a bare `FileAccess.WRITE` on every click
     (`project/features/player/player_settings.gd:13,66-67`).
   - It silently resets a damaged file to defaults (`:33-42`).
   - It stores rebinds as key names for 7 keyboard actions (`:15`).
   - n36 bolted three HUD bools onto it (`int-n36:project/features/player/player_settings.gd:37`).
   - The reduced-motion setting never reaches the city camera, the markers, the kill and brutality views or the
     ghost forms. They read only the launch flag (`project/boot/world.gd:69-70`,
     `project/features/combat/kills/quest_kill_feed.gd:89`, `project/features/combat/kills/brutality_hook.gd:115`,
     `project/features/souls/ghost_form_view.gd:67`).

   After this week, one data-driven store holds the settings: a device/profile split, SAV-03 writes debounced by
   1 s, and a notice when the file is corrupt. One options screen is generated from the key table, and every
   setting reaches every mode.
3. **Pad parity and STM-09 glyphs** (UX-07, UX-08, UX-09). These gaps exist today:
   - The test menu ignores pad B (`int-n36:project/dev/test_menu/test_menu.gd:131-132` handles only
     `InputEventKey`).
   - The range turns its dummies only on keyboard B and N (`int-n36:project/dev/range/range_keys.json`,
     `joy_buttons: []`).
   - Desktop pads see bracketed text instead of glyphs (`project/features/pad_glyphs/pad_glyph_art.gd:35-44`).
   - The last-device flag flips with no hysteresis (`project/features/player/live_input.gd:63-76`). STM-09 asks
     for 0.5 s.
   - The settings card prints raw action ids, including a stale `car [1]`
     (`int-n36:project/boot/quest1_settings_panel.gd:113`). Key 1 has been Dent's since `docs/decisions.md:1518`.

   After this week, every menu and prompt can be reached and reads correctly for the device in hand. Keyboard and
   pad rebinding covers every player action, stored as SAV-10 rows. First-time control hints teach the test modes.
4. **A range that area 03 can read by machine** (UX-11). The n36 range shows plates per dummy
   (`int-n36:project/dev/range/range_post.gd`) but writes nothing. 03's TTK matrix comes from a synthetic trial
   outside the scene (`project/dev/enemy_ai/foe_ttk_trial.gd`, `evidence/n35/types/README.md`). After this week,
   the range writes `gtai.range-log/1`: every hit, kill, reaction and death route, plus a summary per weapon, kind
   and side with TTK and DPS. A scripted plan runner reproduces a measurement set in the real scene, and its
   results are cross-checked against `evidence/n35/types/ttk.json`.
5. **Strings and the Deck ready** (UX-12, UX-15).
   - 51 of the 81 static loc keys that shipped code and the n36 menus reference are missing from
     `project/data/loc/en.po`. All belong to the quest-1 front end: 40 `SLICE__`, 6 `PROLOGUE__`, 3 `HUD__`,
     2 `SAVE__` (static read of `int-n36`).
   - `Loc.t()` does not exist (`project/core/loc/README.md`).
   - English is loaded per scene in four places.

   After this week, `Loc.t` exists and a `po-lint` lint check enforces 0 missing keys. A pseudo-loc pass and a
   pad-only walk cover every page at 1280x800, 1280x720, 1080p and 21:9, with Valve's text floor checked.

Day 1 lands four small, testable pieces:
- the settings store contract;
- the test-mode pause card;
- the action-label move with hysteresis;
- `Loc.t` with the missing-key report.

## 2. Current state

### What exists (main + int-n36)

| Piece | Where | State |
|---|---|---|
| Title / pause / paid / failed cards | `project/boot/quest1_card.gd` (199 lines), code-built, layer 50 | Pad A/B work (`PlayerActions.install_menu_pad`, `project/boot/launch_args.gd:232`). The thick focus mark is on handheld rows only (`quest1_card.gd:181`). |
| Settings rows | `project/boot/quest1_settings_panel.gd` (222 lines on int-n36), inline in the pause card | volume, reduced motion, pacing (or cap + rumble on handheld rows), 3 n36 HUD rows, 7 keyboard rebinds |
| Settings model | `project/features/player/player_settings.gd` (144 lines on int-n36), `gtai.player-settings/1` | see gap 2 |
| Test menu | `int-n36:project/dev/test_menu/` (`test_menu.gd`, `test_mode_launch.gd`, `test_menu_style.gd`, `test_menu_flow.gd`), `run/main_scene.test` | Survival / Waves / Range, a seed row, a settings card, Quit. Esc in a mode returns to the menu. No export preset uses the `test` feature tag. |
| Shooting range | `int-n36:project/dev/range/` (9 scripts) | All 12 `enemies.json` kinds on posts with real reactions. Plates per dummy plus a last-hit plate. B/N keys turn dummies. Respawn after 2.5 s. |
| HUD options | `int-n36:project/features/hud/{combat_overlays,enemy_bars,damage_numbers,damage_number_feed,figure_top,hit_tone}.gd` | ON by default; `--hud-fx=off` is the before. Mounted in quest 1, gauntlet, survival and range. Not in the prologue. |
| Glyphs | `project/features/pad_glyphs/`, `project/core/platform/pad_glyphs.gd` | Drawn pad glyphs (Xbox / PlayStation / Nintendo families) on handheld rows only. The kb atlas is used only on the `desktop_kb_glyphs` study row. |
| Onboarding | `project/boot/collect_call/objective_hint.gd` (quest-1 objective prompts with keys), `project/boot/prologue/prologue_prompts.gd` (6 lessons) | Quest-specific. Nothing in the test modes. |
| Deck tooling | `project/dev/handheld/legibility_walk.gd` + `text_probe.gd`, `evidence/n9h/it5/legibility-deck/` | Quest-1 title, HUD and pause: x-height >= 10 px on the deck row (`docs/handheld/LEDGER.md` section 6) |
| Menu idle | `project/boot/menu_idle.gd` (L13) | Title 0.033 -> 0.004 cores. The pause card is a WASH, so `PAUSED_IDLE = false` (`menu_idle.gd:14`, `docs/perf/LEDGER.md:1038,1063`). |
| Empty | `project/features/menus/` (README + 2 d5 PNGs), `project/features/input/` (README), `project/core/settings/` and `project/core/loc/` (README only), `tools/po_lint/` (stub README) | |

### Gaps, ranked by value and risk

1. **No pause outside quest 1, and a run end throws the player out.**
   - Prologue: no pause sites.
   - Survival, waves and range: Start means leave.
   - A death returns to the menu with no result.
   - Launched directly, the dev entries quit the app.

   This is the owner's main test loop this week.
2. **Settings break SAV-10 in six ways** (`project/features/player/player_settings.gd`).
   - (a) The path is `user://settings.json`, not SAV-06's `device/settings.json` / `profile/prefs.json`.
   - (b) There is no SAV-03 write: no tmp, no verify, no rename (`:66-81`).
   - (c) A parse failure silently loads defaults (`:33-42`). SAV-10 says to rename the file to
     `settings.corrupt-<time>.json` and tell the player.
   - (d) Rebinds are stored as key names for 7 actions (`:15`), with no pad bindings. SAV-10 wants
     `action, kind, physical_keycode, joypad button/axis`.
   - (e) The file is written on every click. SAV-10 wants a 1 s debounce plus a write on exit.
   - (f) Each new option costs a field, load and save code and a hand-built UI row.
3. **Accessibility settings stop at the mode boundary.**
   - Reduced motion is read from the flag only at 4 sites (see Summary 2).
   - The HUD options are absent in the prologue. `PrologueView` extends `CollectCallView`
     (`project/boot/prologue/prologue_view.gd:2`) but never mounts `CombatOverlays`. Only quest 1, the gauntlet
     HUD and the range call it.
4. **The pause card likely overflows the 800 px canvas on desktop since n36** (static estimate). It holds:
   - the 48 px title;
   - a 4-line controls text;
   - 13 rows of about 33 px each;
   - 2 buttons and the margins.

   That totals about 900 px. Handheld rows hide the 7 rebind rows, which gives about 670 px. Day 1 verifies this
   with one 1920x1080 still. The options page (UX-06) removes the inline rows.
5. **Pad parity.**
   - Pad B is ignored on the test menu.
   - Range turning is keyboard only.
   - The range and test-menu hint lines name keys ("Esc: menu", "B: turn the aimed dummy") while a pad is in
     hand. STM-09 says no keyboard glyph while a pad is active.
6. **The label code lives in boot.** `ObjectiveHint.with_keys/pad_name/key_name`
   (`project/boot/collect_call/objective_hint.gd:62-117`) can't be called from features (LAY-05). So
   `PadGlyphArt` keeps a twin `PAD_BUTTONS` (`pad_glyph_art.gd:22`), and the settings panel prints
   `String(action).replace("_", " ")`.
7. **No player health in the campaign** (static read).
   - The default view is `combo` (`project/data/tables/view.json:3`), so quest 1 draws its cast on rigs
     (`project/features/combat/kills/quest_kill_feed.gd:27-29`).
   - `CastView` then skips Rivet's bar (`project/boot/collect_call/view/cast_view.gd:90`).
   - `HudState` has no health field, and the prologue draws none.
   - The test modes show "Health 99 / 100" only in the dev `GauntletHud` panel
     (`project/dev/gauntlet/gauntlet_hud.gd:61`).

   One quest-1 still on day 5 confirms this before UX-13 starts.
8. **Loc.**
   - 51 static keys are missing.
   - English is loaded per scene (`project/dev/gauntlet/gauntlet_hud.gd:38`, `gauntlet_pick_view.gd:21`,
     `int-n36:project/dev/test_menu/test_menu.gd:27`, `int-n36:project/dev/range/range.gd:24`).
   - `po_lint` is a stub.
   - The front end runs only on `QuestText.resolve(key, english)` fallbacks.
9. **The range has no machine output.** Turning dummies is keyboard only. The human-row plates scroll off the top
   when Rivet stands by the robots (n36 testmenu report, "Weakness").
10. **Test modes draw their UI unscaled.**
    - Every test-menu choice passes `--pick-view` (`TestModeLaunch.PLAY_FLAGS`).
    - `--pick-view` sets `CONTENT_SCALE_MODE_DISABLED` (`project/dev/gauntlet/gauntlet.gd:143`,
      `project/dev/survival/survival.gd:107`, `int-n36:project/dev/range/range.gd:83`).

    So one pause page would draw 1.35x smaller in a test mode than in quest 1 at 1080p, and tiny at 4K.
11. **Damage numbers sit at the Deck floor.**
    - `MIN_PX` is 13 (`int-n36:project/features/hud/damage_number_feed.gd:34`), and the POOR scale is x0.82
      (`:38`). A small resisted hit draws about 13 px numerals.
    - At 1280x800 that is a cap of about 9.5 px. The TextProbe table gives 16 px = cap 12
      (`docs/handheld/LEDGER.md` section 6).
    - So the numerals sit at Valve's 9 px floor, below its 12 px recommendation.
12. **Debt pressure on the files the front end runs through.** These are line counts on int-n36 (cap 300; see
    `tools/debt/baseline.json`, `files_near_cap` / `files_past_soft_cap`):
    - `project/boot/quest1_game.gd` 277
    - `project/boot/launch_args.gd` 276
    - `project/dev/gauntlet/gauntlet.gd` 288
    - `project/dev/survival/survival.gd` 219
    - `project/boot/quest1_settings_panel.gd` 222

    Autoloads are at the cap, 7 of 7 (`project/project.godot` `[autoload]`, ARC-02). So there is no Settings
    autoload; the store uses `shared()` statics like `DeviceProfile.shared()`.

Measured baselines quoted, not re-run:
- unit tests: 5245 passed, 0 failed;
- 68 scenarios; lint 20/20 (n36 reports);
- L13 idle cores (`docs/perf/LEDGER.md:1038`);
- deck legibility x-height >= 10 px (`evidence/n9h/it5/legibility-deck/legibility.json`);
- types TTK per robot counter (`evidence/n35/types/ttk.json`).

Test-API constraint: 11 test and dev files press `Quest1Card.start_button`, and scenarios use
`card.show_pause` / `game.paused` (`project/tests/scenarios/scenario_handheld_focus_pause.gd`). The
`Quest1Card` API stays; only its pages move onto the new shell.

## 3. Work items

Sizes are in builder-hours (a builder day is 6-8 focused hours). Lanes:
- **A** `ux-settings`
- **B** `ux-shell`
- **C** `ux-input`
- **D** `ux-range-loc`

Every behaviour change lands with a key off (the before) and flips on in a separate commit once its bar passes.
Reverting the flip commit is the rollback. The hidden keys live in the UX-04 table.

### UX-01 Menu shell: theme, scale, page stack, rows (lane B, 10 h)

- **Why.** Four lanes and three other areas need one page system: 02 (results and unlock rows), 07 (prompts) and
  10 (UI sounds). Today three cards each build their own styles: `Quest1Card`, n36 `TestMenuStyle` and
  `Quest1SettingsPanel`. The focus mark differs per device, and the test modes draw at another scale (gap 10).
- **Change.** New files in `project/features/menus/`:
  - `ui_theme.gd` (`UiTheme.shared() -> Theme`). The theme is built in code from palette tokens: `ink`, `paper`,
    `ink_2`, `wash`. Vermilion stays danger-only, per the n36 testmenu M1 decision. Idle is an ink plate with
    paper text. Focus or hover is a paper plate with ink text plus a 3 px ink border on every device (today
    handheld only). Sizes: title 40, heading 28, row 20, small 16. 16 is the floor. Styles for Slider,
    CheckButton, TabBar, Panel and ScrollContainer.
  - `ui_scale.gd` (`UiScale`). The menu layer scales by window height / 800 when the window's content scale is
    DISABLED (the test modes under `--pick-view`), and is the identity otherwise.
  - `menu_stack.gd` (`MenuStack`, a CanvasLayer, `process_mode = ALWAYS`) on a new `menu` row (layer 50) in
    `project/data/tables/render_layers.json`. API: `push(page)`, `pop()`, `clear()`. A popped page restores
    focus to the control that opened it. `ui_cancel` (Esc, pad B) pops. `menu_tab_prev/next` switch tabs (pad
    LB/RB, PageUp/PageDown; rows added by lane C on day 1). A page never opens without focus. Signals
    `page_opened(id)` and `page_closed(id)`. `UiSounds.play(id)` is a no-op until area 10 delivers cues.
  - `menu_page.gd` (`MenuPage`, one inheritance level).
  - `option_row.gd` (`OptionRow`: bool / enum / slider; pad left and right change the value, A toggles).
  - `confirm_page.gd` (`ConfirmPage`, default focus No).
  - `footer_hints.gd`: "[A] Select [B] Back", with labels from UX-07's `ActionLabels`.
- **Acceptance.**
  - Focus-graph test on a pause page, a confirm page and a 12-row options mock:
    - every focusable control is reachable from the first by `ui_down` / `ui_up`;
    - `ui_cancel` pops exactly one page and restores focus to the opener;
    - a planted fault (no initial focus) fails the test.
  - Every font size in the theme is >= 16 px.
  - In a 1920x1080 window with content scale DISABLED, a page's on-screen height fraction is within 2 % of
    quest 1's `canvas_items` stretch.
  - Stills of the pause page at 1280x800 and 1920x1080 (the director judges look; colour and line weight are the
    director's call).
- **Tests.** `test_menu_stack.gd`, `test_ui_theme.gd`, `test_option_row.gd`, `test_ui_scale.gd`.
- **Depends.** Lane C's `menu_tab_prev/next` rows and `ActionLabels` (day 1-2). It falls back to the engine's
  `ui_*` actions without them.
- **Risk / rollback.** New files only. The existing cards are untouched until UX-02, UX-03 and UX-10 move onto
  the shell.

### UX-02 Pause menu in every mode (lane B, 8 h)

- **Why.** Gap 1. A pad player pressing Start in survival expects a pause and loses the run instead. The prologue
  has no pause at all. Focus-loss pause (STM-07) exists only for quest 1 on handheld rows
  (`project/boot/handheld_focus_pause.gd:22`).
- **Change.**
  - `project/features/menus/pause_page.gd`. Rows: Resume, Options, Controls, Restart, Quit to menu or title
    (confirm), Quit game (confirm). Restart means the last checkpoint in quest 1 and the prologue, and the same
    seed in a test mode. An `extra_rows` hook serves the range (UX-11).
  - `project/features/menus/pause_host.gd` (`PauseHost`). It toggles on the `pause` action (Esc / P / pad
    Start) and on focus loss per the `pause_on_focus_loss` key.
    - Test modes and the prologue use the tree pause (`get_tree().paused`).
    - Quest 1 keeps `Quest1Game.set_paused` (world and live input off), so
      `scenario_handheld_focus_pause.gd` holds. Only its card UI changes.
  - Test modes. `TestModeLaunch.attach` (dev) mounts a `PauseHost` in place of `Back`. So `gauntlet.gd` (288
    lines), `survival.gd` and `range.gd` are not edited. "Back to test menu" unpauses, then calls
    `TestModeLaunch.leave`.
  - Quest 1. `Quest1Card.show_pause()` renders `PausePage` on the stack. The API stays: `show_pause`,
    `pause_up`, `resume_pressed`, `hide_all`. Options opens today's `Quest1SettingsPanel` inside a page until
    UX-06's `OptionsPage` lands. Lane B swaps the host on day 6.
  - Prologue. `Quest1Game` handles `pause` while `new_game_path.prologue != null`: tree pause plus
    `PausePage`. Restart means the prologue checkpoint. Quit to title writes the quit autosave, as the window
    close does.
  - `HandheldFocusPause` is generalized to any `PauseHost`.
  - Key `ux_pause_menu`; off is n36's behaviour (Esc leaves) and the old quest-1 card.
  - Every quit path calls `Game.quit(code)` (lane A, UX-04), which flushes Save and settings.
- **Acceptance.**
  - New scenario `scenario_test_mode_pause.gd` covers survival, waves, range and the prologue:
    - a pad Start event sets `get_tree().paused`;
    - the stage tick does not advance over 120 frames;
    - pad B resumes and the tick advances again;
    - a planted fault (leave without unpausing) fails "the menu is unpaused".
  - `scenario_handheld_focus_pause.gd` stays green.
  - `project/dev/test_menu/test_menu_flow.gd` is updated (Esc -> pause -> Back to test menu): 3 of 3, exit 0,
    no SCRIPT ERROR.
  - No replay digest moves (`scenario_replay_60s`, the quest scenarios).
  - `project/boot/quest1_game.gd` shrinks to 277 lines or fewer: the pause and settings-panel wiring moves into
    `PauseHost` glue.
  - The builder pauses mid-fight in all five modes with a pad and says how it feels.
- **Tests.** `test_pause_host.gd` (tree pause, focus-out policy, leave unpauses), `test_pause_page.gd` (rows per
  mode).
- **Depends.** UX-01. **If the n36 testmenu is rejected:** quest-1 and prologue pause still ship; the test-mode
  parts drop.
- **Risk / rollback.**
  - The tree pause stops audio players and view `_process`. That is intended: the pause frame is still, which
    also lets UX-16 try idling it.
  - A scene change while paused would start the next scene paused, so `leave` unpauses first (tested).
  - Rollback: `--settings=ux_pause_menu:off`.

### UX-03 Run end: results and retry (lane B, 6 h)

- **Why.** The owner replays waves and survival all week. Today a death returns to the menu at once, and a re-run
  costs menu, seed and mode presses. Quest 1's failed and paid cards are a third ad-hoc layout.
- **Change.**
  - `project/features/menus/results_page.gd` (`ResultsPage`). It reads `GauntletRun.to_result()`
    (`project/features/gauntlet/gauntlet_run.gd:26-46`): mode, seed, wave reached, death wave and killer kind
    (an `ENEMY__<id>` loc key), the picks made, and the seconds per wave. Buttons: Retry (same seed), Next seed
    and Back to test menu. A hook `extra_rows(run)` takes area 02's score, cash or unlock lines.
  - `TestModeLaunch.leave` (dev). When the menu opened the mode, it waits `combat.json` `rivet.death_beat_s`
    (1 s), applies the tree pause and pushes `ResultsPage`. A mode launched directly still quits with today's
    code, which keeps the batch contract.
  - Quest 1's `show_failed` / `show_paid` render on the shell (API kept).
  - Key `ux_results`; off goes straight back to the menu (n36).
- **Acceptance.**
  - A survival run with `--bot=novice` (seed 1) dies, and the results show within the death beat + 1 s.
  - Retry rebuilds the same first-wave roster (`run.waves[0].enemies` equal). Back returns to the menu.
  - No SCRIPT ERROR over 300 frames on the page. `_finish()` closes the session before `leave`, and the tree
    pause freezes the views.
  - `node tools/gauntlet/batch.mjs --entry=survival --profile=average --pick=greedy --seeds=2 --waves=3` gives
    unchanged result hashes.
  - A still of the card (director).
- **Tests.** `test_results_page.gd` (a canned result, one without a death block, a capped run), and
  `test_test_mode_launch.gd` extended (results when handed, quit when not).
- **Depends.** UX-01, UX-02. Area 02's extra rows are optional. Owner call C7 (bot row) adds a row to the n36
  test menu.
- **Risk / rollback.** The closed session behind the page is covered by the tree pause and the 300-frame check.
  Rollback: `ux_results:off`.

### UX-04 Settings store on SAV-10 (lane A, 10 h)

- **Why.** Gap 2. Every other item writes or reads settings. Without a store, every lane edits
  `PlayerSettings` and nothing meets SAV-10.
- **Change.**
  - `project/core/settings/settings_store.gd` (`SettingsStore`, RefCounted; `static func shared()`; no new
    autoload). API:
    - `b(id)`, `f(id)`, `i(id)`, `s(id)`;
    - `set_value(id, v)` (clamped, emits `changed(id)`);
    - `bindings() -> Array[Dictionary]` and `set_bindings(rows)`;
    - `override(id, v)` (in memory only);
    - `poll(now_ms)` (writes 1 s after the last change);
    - `flush()`;
    - `reset(id = &"")`.
  - `project/core/settings/settings_keys.gd` reads `project/data/tables/settings.json` (`gtai.settings-keys/1`)
    and `project/data/schemas/settings.schema.json`. Each row has `id`, `type` (bool, enum, float), `default`,
    `options` or `min/max/step`, `scope` (device or profile) and an optional `ui {tab, order, label}`. A key with
    no `ui` block is hidden.
  - Files:
    - `user://device/settings.json` (`gtai.settings/2`): the device keys plus `bindings`, never synced (SAV-07).
    - `<Platform.profile_dir()>/prefs.json`: the profile keys.

    Both are read with the JSON class only (SEC-02) and written through `SlotFile.write`
    (`project/core/save/slot_file.gd:17`, the SAV-03 protocol).
  - Corrupt file: it is renamed to `settings.corrupt-<unix>.json`, defaults load, and a notice line
    (`SETTINGS__RESET_CORRUPT`) is queued for the next HUD notice.
  - `project/core/settings/settings_migrate.gd`. It reads `gtai.player-settings/1` once and maps it:
    - `volume` -> `audio_master`;
    - `reduced_motion`, `frame_cap`, `rumble` and `pacing`;
    - the n36 bools;
    - `keys` -> binding rows via `OS.find_keycode_from_string`.

    It writes v2 and leaves the v1 file untouched.
  - `project/boot/game.gd`:
    - a `SettingsPump` child that polls every frame and flushes on `NOTIFICATION_WM_CLOSE_REQUEST`;
    - `Game.quit(code)`, which flushes `Save` and the settings, then quits.

    `Loc.boot()` (lane D, day 1) lands in the same `_ready` one day earlier, so the edits are sequential.
  - `project/features/player/player_settings.gd` becomes a facade over the store. It keeps the same fields (as
    properties), `shared()`, `apply()`, `save()` (now a flush) and `load_or_default(path)` (a private store, for
    tests). So quest 1, the n36 test menu, `CombatOverlays` and the n36 tests don't change.
  - `--settings=<id>:<value>,...` gives in-memory overrides for films and before/after takes; they are never
    saved. `--settings=defaults` ignores the files. The flag goes into `project/boot/launch_args.gd`
    `KNOWN_FLAGS` (+1 line in a near-cap file: accept with a reason, or let area 09's flag retirement offset
    it). It also goes into the declared `KNOWN_FLAGS` of `dev/gauntlet/gauntlet.gd`, `dev/survival/survival.gd`
    and `dev/range/range.gd`, one line each with the debt accepted, so `tools/dev/run.mjs` accepts it.
- **Key table** (the day-1 contract). Lane A writes every row. The other lanes never add or remove rows. A lane
  may change only the `default` of its own key, in that key's flip commit: lane B the `ux_*` keys, lane C
  `input_glyphs` and `hints_enabled`, lane D `hud_vitals`.

| id | type / values | default | scope | tab | replaces / item |
|---|---|---|---|---|---|
| `audio_master` | float 0-1, step 0.1 | 0.8 | device | Audio | v1 `volume` |
| `audio_music`, `audio_sfx`, `audio_voice`, `audio_ui` | float 0-1, step 0.1 | 1.0 | device | Audio | new (UX-05) |
| `display_window` | windowed / borderless / fullscreen | windowed | device | Display (desktop rows) | new (UX-05) |
| `frame_pacing` | efficient / steady | efficient | device | Display (desktop rows) | v1 `pacing` |
| `frame_cap` | 0 / 30 / 40 / 60 | 0 | device | Display (handheld rows) | v1 `frame_cap` |
| `rumble` | 1.0 / 0.5 / 0.0 | 1.0 | device | Controls | v1 `rumble` |
| `pad_aim_assist` | device / on / off | device | device | Controls | the `aim_assist` device row (UX-05) |
| `input_glyphs` | legacy / auto | legacy | device | Controls | new (UX-07) |
| `pause_on_focus_loss` | device / on / off | device | device | Gameplay & HUD | `HandheldFocusPause` (UX-02) |
| `reduced_motion` | bool | false | profile | Accessibility | v1 |
| `hit_reaction` | bool | per C3 (n36: true) | profile | Accessibility | n36 `hit_reaction` |
| `hud_enemy_bars` | bool | per C3 (n36: true) | profile | Gameplay & HUD | n36 `enemy_bars` |
| `hud_damage_numbers` | bool | per C3 (n36: true) | profile | Gameplay & HUD | n36 `damage_numbers` |
| `hud_vitals` | bool | false until C4 and its bar | profile | Gameplay & HUD | new (UX-13) |
| `hints_enabled` | bool | per C6 (true) | profile | Gameplay & HUD | new (UX-09) |
| `subtitle_size` | normal / large | normal | profile | Accessibility | new (UX-14) |
| `hints_done` | list of ids | [] | profile | hidden | new (UX-09) |
| `ux_pause_menu`, `ux_results`, `ux_title` | bool | false, flipped by their items | device | hidden | befores of UX-02 / UX-03 / UX-10 |
| `bindings` | SAV-10 rows | [] | device | Controls tab (UX-08) | v1 `keys` |

- **Acceptance.**
  - Unit tests with `TestTmp.dir`:
    - defaults with no file; merge over defaults; out-of-range values clamp; unknown keys are ignored;
    - a truncated or garbage file is renamed, defaults load, and the notice is queued once;
    - 10 changes within 1 s give exactly 1 write, at least 1 s after the last; `flush` writes at once;
    - a planted `SlotFile.after_tmp` corruption leaves the old file byte-identical;
    - the v1 fixture `project/tests/saves/settings_v1.json` migrates to the same values;
    - binding rows round-trip for a key, a mouse button, a pad button and a pad axis.
  - The existing tests pass unchanged: `test_player_settings`, `test_settings_panel_pad`, `test_hudfx`,
    `test_test_mode_launch`.
  - Mutation: `node tools/mutate/mutate.mjs --file=core/settings/settings_store.gd --max=20` kills at least 16 of
    20.
  - `node tools/tests/release_compile.mjs` exits 0. Core must not name a features class (rule 3 in
    `tools/lint/layers.mjs`).
- **Tests.** `test_settings_store.gd`, `test_settings_migrate.gd`, `test_settings_keys.gd` (every table row
  parses, defaults are in range, ids are unique), the `project/tests/saves/settings_v1.json` fixture, and
  `test_player_settings.gd` extended for the facade.
- **Depends.** Nothing. UX-05, UX-06, UX-08, UX-09 and UX-13 depend on the day-1 contract.
- **Risk / rollback.** Losing the owner's own settings is the main risk: the v1 file stays in place, and deleting
  the v2 files re-migrates. All worktrees share one `user://` (AGENTS.md), so tests never touch the real files.

### UX-05 Settings reach every mode (lane A, 8 h)

- **Why.** Gap 3, plus three practical holes:
  - one master volume only;
  - desktop pads get no aim assist (`PadAimAssist.wire` is row-bound,
    `project/features/player/pad_aim_assist.gd:12-14`);
  - the desktop never pauses on focus loss.
- **Change.**
  - `project/features/player/motion_policy.gd` (`MotionPolicy.reduced()` = the setting OR `--reduced-motion`).
    It replaces the four flag-only reads, one line each, at `project/boot/world.gd:69-70`,
    `project/features/combat/kills/quest_kill_feed.gd:89`, `project/features/combat/kills/brutality_hook.gd:115`
    and `project/features/souls/ghost_form_view.gd:67`. A change in the pause menu re-applies to mounted views
    on resume.
  - Audio: `audio_master|music|sfx|voice|ui` become a user gain per bus, composed with the design `volume_db`
    and the voice ducking (`project/data/tables/audio_mix.json` buses `sfx`, `voice`, `music`, `ui`, `sfx_far`).
    This needs area 10's `AudioBuses.set_user_gain(bus, linear)`. If it hasn't landed by day 3, the settings own
    an `AudioEffectAmplify` at the end of each bus chain instead.
  - `display_window` (desktop rows only), `pad_aim_assist` -> `PadAimAssist.wire`, `pause_on_focus_loss` ->
    `PauseHost`. The existing `frame_pacing` / `frame_cap` keep `PlayerSettings.apply_frame_cap`.
  - The prologue mounts `CombatOverlays` with one line in `project/boot/prologue/prologue_game.gd` `_open_view`
    (`:126`; area 01 is told). The HUD options and later the vitals then apply there too.
- **Acceptance.**
  - A test fails on any `"--reduced-motion"` read in boot, core or features outside `MotionPolicy` and
    `LaunchArgs`.
  - With `reduced_motion` on in the settings only (no flag), quest 1, the prologue and the three test modes show:
    - `CameraRig.reduced_motion` true;
    - no `FeelCam` kick;
    - a static marker bob.
  - On a test bus, design dB + duck + user gain combine as the sum of the dB values.
  - `pad_aim_assist=on` wires the assist on the desktop row.
  - A prologue still shows an enemy bar and a damage number with the settings on.
  - No replay digest moves. The defaults equal today's behaviour, and aim assist changes TickInput only when
    turned on.
- **Tests.** `test_motion_policy.gd` (includes the grep check for flag-only reads), `test_settings_apply.gd`
  (buses, frame cap, window mode through a seam, aim assist, focus policy), and `test_hudfx.gd` extended for the
  prologue mount.
- **Depends.** UX-04. Area 10's bus API (fallback above).
- **Risk / rollback.** Every default reproduces today, and each key is the rollback. The four one-line edits sit
  in other areas' files; they are announced in the REPORT and in section 5.

### UX-06 Options screen, data-driven (lane A, 10 h)

- **Why.** Gap 4 (overflow) and gap 6 (raw ids). Every option today needs hand-written UI. The owner's asks map to
  a front end with graphics, audio, controls (rebinding) and accessibility.
- **Change.**
  - `project/features/menus/options/options_page.gd` and `options_rows.gd`. Tabs: Gameplay & HUD, Audio,
    Display, Controls (`controls_tab.gd` from lane C) and Accessibility.
  - Rows are generated from the `ui` blocks in `settings.json` (`OptionRow` kinds). A new key with a `ui` block
    appears with no code.
  - Reset tab (with a confirm). A ScrollContainer follows the focus. Handheld rows hide desktop-only rows (window
    mode, pacing) and show the cap and rumble rows, as today's panel does.
  - Hosts: quest 1 pause, the title (UX-10) and the test-menu Settings button. Lane B swaps the hosts to
    `OptionsPage.new(stack)` on day 6.
  - `Quest1SettingsPanel` is deleted once no host or test uses it. Its pad-focus assertions
    (`project/tests/unit/test_settings_panel_pad.gd`) move to `test_options_page.gd`.
- **Acceptance.**
  - Each `settings.json` key with a `ui` block has exactly one row.
  - Left and right cycle enums, A toggles bools, sliders step 10 %.
  - A change applies within one frame (overlay visibility, bus gain) and reaches the disk within 1.1 s.
  - With a pad only, LB/RB switch tabs and B leaves with the focus returned to the opener.
  - Every tab keeps its focused row inside the viewport at 1280x800 and 1280x720 (the UX-15 check).
  - Stills per tab (director).
- **Tests.** `test_options_page.gd`, `test_options_rows.gd`.
- **Depends.** UX-01 (day 2), UX-04. Lane C's `controls_tab.gd` (day 4) fills its slot. Until then the Controls
  tab lists the bindings read-only.
- **Risk / rollback.** Deleting the panel early would break the n36 tests, so it is deleted last (day 6). Until
  then the hosts can still open it.

### UX-07 Input device, action labels, glyph policy (lane C, 8 h)

- **Why.** Gaps 5 and 6, and STM-09: glyphs by last device, with 0.5 s of hysteresis and no keyboard glyph while a
  pad is active.
- **Change.**
  - `project/features/input/action_labels.gd` (`ActionLabels`). `with_keys`, `key_name`, `pad_name` and
    `PAD_BUTTONS` / `PAD_AXES` move here from `project/boot/collect_call/objective_hint.gd:10-117`.
    `ObjectiveHint` delegates, and `PadGlyphArt` drops its twin table.
  - `action_name(id)` returns `Loc.t("ACTION__<ID>")`. `bbcode(prompt, px)` draws pad-family or kb glyphs, or
    bracketed text, by policy.
  - `project/features/input/input_device.gd` (`InputDevice`). The app-wide last-used device: `kbm`, or `pad` with
    its `PadGlyphs.family`.
    - It is fed by an observe-only input tap; it never consumes events.
    - It won't switch back within 0.5 s of a switch.
    - Stick input under `stick_deadzone` is ignored, and so is mouse motion on handheld rows (`click_flips`).
    - `LiveInput.pad_last` reads it, so session behaviour stays the same apart from the hysteresis.
  - Key `input_glyphs`. `legacy` (the default) is today: drawn pad glyphs on handheld rows only. `auto` draws the
    glyphs for the device in hand on every row, and the kb atlas while keys or the mouse are in use. The key flips
    to `auto` when its bar passes.
  - `project/data/tables/input_actions.json`: rows `menu_tab_prev` (LB, PageUp) and `menu_tab_next` (RB,
    PageDown) for UX-01, added on day 1.
- **Acceptance.**
  - A golden prompt test: the 6 prologue lessons and 6 quest-1 hints give byte-identical strings through
    `ActionLabels`, for keys and for pad. The before is `ObjectiveHint` today.
  - Hysteresis timelines: key, then pad at +0.1 s, then key at +0.3 s gives no flicker; a stick drift under the
    deadzone never switches.
  - With `auto`, no prompt site shows a kb glyph while the pad is the last device: the title and pause controls
    line, `ObjectiveView`, the prologue lessons, the `MenuPage` footers, and the test-menu and range hint lines.
  - The switch shows within 0.5 s + 1 frame.
  - The kb-atlas cells are missing for some default bindings; the list goes to area 05, with a text fallback
    until then.
  - Stills with a desktop pad, `auto` vs `legacy` (director).
- **Tests.** `test_action_labels.gd`, `test_input_device.gd`. These stay green: `test_pad_glyph_art`,
  `test_kb_glyph_set`, `test_live_input_pad_first`, `test_pad_glyphs`.
- **Depends.** UX-12's `Loc.t` for the action names (it falls back to `tr()`).
- **Risk / rollback.** A tap that consumed events would break gameplay input, so a test proves the tap passes
  every event through. Rollback: `input_glyphs=legacy`.

### UX-08 Rebinding for keyboard and pad (lane C, 12 h)

- **Why.**
  - Seven keyboard actions today, from a stale list: no fire, guard, dash, sprint, reload or ghost deploys, and
    `car` on 1 although 1 is Dent's deploy.
  - No pad rebinding, and no SAV-10 rows.
  - `PlayerActions.install()` reinstalls the defaults every time a session opens
    (`project/features/survival/survival_yard.gd:65`, `project/features/gauntlet/gauntlet_session.gd:29`,
    `project/boot/collect_call/quest1_session.gd:57`). That is why n36 had to re-apply the settings after
    gauntlet and survival open.
- **Change.**
  - `project/data/tables/input_actions.json` and its schema gain per row:
    - `group`: `move`, `combat`, `ghost`, `vehicle` or `system`;
    - `label`: `ACTION__<ID>`;
    - `rebind`: `keys`, `pad`, `both` or `none`.

    Conflicts count within a context: on foot vs in a vehicle. The designed overlaps stay legal: Space for sprint
    and handbrake, R for reload and radio, pad B for roll and handbrake. `pause`, `ui_*` and the menu tab rows
    are `none`, so a player can't lock themselves out of the menus.
  - `project/features/input/rebind_model.gd`:
    - it captures the next key, mouse button, pad button or trigger;
    - it cancels on a 5 s timeout or on Esc / pad Start;
    - a conflict in the same context offers swap or cancel;
    - it resets one action or all.
  - `project/features/input/binding_rows.gd` converts InputEvents to SAV-10 rows and back.
  - `PlayerActions.install()` (`project/features/player/player_actions.gd`) applies the saved rows after the
    table defaults. That fixes the root cause; the n36 re-apply lines become harmless no-ops.
  - `project/features/menus/options/controls_tab.gd`: groups, keyboard/mouse and pad columns with glyphs,
    conflict notes and Reset. On handheld rows it is a read-only reference (Steam Input remaps), per owner call C5.
- **Acceptance.**
  - Unit tests:
    - capture of each event kind;
    - a conflict inside a context is refused or swapped, across contexts it is allowed;
    - reset;
    - a round trip through UX-04's store;
    - an unknown action is dropped;
    - rebinding ghost deploys 1-4 keeps input bits 20-23 (`docs/decisions.md` n27 keys order).
  - A tape recorded with the defaults replays identical after every action is rebound. TickInput bits are
    action-based (`ControlsReplay`).
  - With a pad only: rebind dash to a free pad button, then see the survival dash hint (UX-09) or the prologue
    roll lesson show the new glyph.
  - The settings file holds binding rows, not key names.
- **Tests.** `test_rebind_model.gd`, `test_binding_rows.gd`, and `test_player_input` extended.
- **Depends.** The UX-04 contract (`bindings()`), UX-07 and UX-01. The UX-06 tab slot comes on day 4.
- **Risk / rollback.**
  - A bad rebind can't block the menus (the `none` rows), and Reset all is reachable by pad.
  - Area 07 may add vehicle rows to the same table (section 5).
  - Rollback: Reset all, or delete the `bindings` rows.

### UX-09 Control hints, the first-time onboarding layer (lane C, 10 h)

- **Why.** The owner asked for a first-time controls and onboarding layer. The test modes teach nothing: dash,
  guard, reload, the weapon wheel, ghost deploys, cover. Quest 1 and the prologue teach only their own lessons.
- **Change.**
  - `project/data/tables/hints.json` (`gtai.hints/1` plus a schema). Rows:
    - `id`;
    - `text`: a `HINT__*` key with `[action]` tokens;
    - `trigger`: e.g. `mode_start`, `weapon_count_up`, `ghost_ready`, `guard_broken`, `hp_below`;
    - `done`: `action_presses: n` or `shown_s`;
    - `priority`;
    - `modes`: `test`, `quest` or `all`.
  - `project/features/input/hint_rules.gd` is pure: it picks the hint to show from a snapshot. The snapshot is
    read each frame from the arena and pilot state, not from signals (ARC-07).
  - `project/features/input/hint_layer.gd` shows one plate at a time on the HUD canvas, labelled through
    `ActionLabels`. It never shows over a subtitle, and fades out once done.
  - Persistence and options: the profile keys `hints_enabled` and `hints_done`, and the Options rows "Control
    hints" and "Reset hints".
  - Mount: one line in `project/features/hud/combat_overlays.gd` on day 6, after UX-13's day-5 line.
    - Test modes: on.
    - Quest 1: off this week (`ObjectiveHint` owns its prompts).
    - Prologue: the ids its lessons already teach are skipped. Marking them is one optional line in
      `project/boot/prologue/prologue_prompts.gd`, with area 01's OK.
- **Acceptance.**
  - A fresh profile in survival (seed 1, pad):
    - the move / aim / fire hint goes once those actions are done;
    - a weapon-switch hint follows the first pickup, and a deploy hint shows when Tonnage is ready;
    - a second run shows none;
    - Reset hints brings them back;
    - keys show for keys and glyphs for a pad.
  - At most one plate at a time.
  - At least 12 rule timelines in unit tests. Mutation on `hint_rules.gd` kills at least 15 of 20.
  - The hint text x-height is >= 10 px on the deck row.
  - The builder reports whether it "teaches without nagging".
- **Tests.** `test_hint_rules.gd` (the timelines, the done rules, the priorities, one plate at a time),
  `test_hint_layer.gd` (no plate over a subtitle, the `hints_done` round trip, reset), and a schema test for
  `hints.json`.
- **Depends.** UX-04 (prefs), UX-07 (labels), UX-13's mount line. Owner call C6.
- **Risk / rollback.** Clutter: rollback with `hints_enabled` off. The default follows C6.

### UX-10 Title and main menu (lane B, 8 h)

- **Why.** The campaign title is a code-drawn card with Start, Continue, Quit and a 4-line controls paragraph
  (`project/boot/quest1_card.gd:57-82`). It lacks four things:
  - Options;
  - save context (SAV-08 wants `meta.json` on the title);
  - a confirm before New game overwrites the autosave rotation;
  - a route to the test mode in dev builds.
- **Change.**
  - `project/features/menus/title_page.gd`.
    - Backdrop: `project/features/menus/art/d5/loading_rivet.png`, which the n36 test menu already uses.
    - Continue shows the chapter, beat and last-played time from `Save.read_meta()` (`project/core/save/save.gd:97`).
    - New game asks first when a save exists (`ConfirmPage`).
    - Also Options (UX-06), Controls (the UX-08 reference) and Quit.
    - Debug and devtools builds only: Test mode, which opens `res://dev/test_menu/test_menu.tscn` behind an
      `OS.is_debug_build() or OS.has_feature("devtools")` guard. Lint rule 2 in `tools/lint/layers.mjs` accepts
      that guard.
  - `Quest1Card.show_title()` renders it. The API stays: `start_button` is the New game button, plus
    `continue_pressed` and `quit_pressed`, so the 11 files that press `card.start_button` keep working.
    `NewGamePath` is untouched.
  - `project/boot/menu_idle.gd` idles any visible still page in the group `menu_idle`: title, test menu, results.
    Today it reads `Quest1Game` only.
  - Key `ux_title`; off is today's card.
- **Acceptance.**
  - The scenarios that start quest 1 by `card.start_button` stay green.
  - The legibility walk passes on the deck row (title -> A -> stick -> Start).
  - Continue's text matches a canned `meta.json`, and New game with a save asks first (tests).
  - `release_compile` exits 0 with the guarded dev path.
  - `test_menu_idle` stays green. One idle probe on the title (`evidence/perf/l13-menu-idle/probe.ps1`) shows
    0.01 cores or less, against L13's 0.004.
  - Stills at 1280x800, 1920x1080 and 2560x1080 go on the owner's week page.
- **Tests.** `test_title_page.gd` (Continue text, the New-game confirm, the Test-mode row only in debug or
  devtools builds through a seam), `test_quest1_card.gd` extended (the `start_button` contract), and
  `test_menu_idle.gd` extended (the group rule).
- **Depends.** UX-01, then UX-06 for the Options host.
- **Risk / rollback.** Quest-1 start routing (prologue first) is unchanged. Rollback: `ux_title:off`.

### UX-11 Shooting-range read-out interface for area 03 (lane D, 10 h)

- **Why.** Owner ask 1: area 03 owns what the range measures, and area 06 owns the shell and an interface 03 can
  use. Today the readout is on screen only, pad players can't turn the dummies, and the plates leave the screen.
- **Change.**
  - `project/dev/range/range_log.gd` (`RangeLog`). It listens where `RangePost` does: `CombatArena` `wounded`,
    `kill_landed` (with its death `kind`, `project/features/combat/combat_arena.gd:12,187`) and n36 `damaged`.
    It writes `gtai.range-log/1`:

```json
{ "schema": "gtai.range-log/1", "build": "<sha>", "seed": 1, "flags": ["--damage-types=on", "..."],
  "posts":  [{"kind": "robot_gunner", "at": [0.0, 6.5], "max_hp": 6.0, "rear": false}],
  "hits":   [{"tick": 980, "kind": "robot_gunner", "life": 2, "weapon": "chainsaw", "type": "rend",
              "side": "front", "bearing": 0.97, "distance_m": 1.4, "hp_before": 6.0, "amount": 0.43,
              "k": 1.5, "rating": "effective", "lethal": false, "reaction": "flinch", "reaction_ticks": 8}],
  "kills":  [{"kind": "robot_gunner", "life": 2, "weapon": "chainsaw", "side": "front",
              "first_hit_tick": 860, "death_tick": 981, "ttk_s": 2.02, "hits": 8, "damage": 6.0,
              "death_kind": "rend"}],
  "summary":[{"weapon": "chainsaw", "kind": "robot_gunner", "side": "front", "kills": 3,
              "ttk_s_median": 2.0, "ttk_s_min": 1.9, "hits_per_kill": 8, "dps": 2.97,
              "ratings": {"effective": 24, "normal": 0, "poor": 0}}] }
```

  - The reaction is the one the game chose: the hit-feel class and the `TypeStagger` hold.
  - Output goes to `--range-log=<abs.json>` (a range-local flag, like `--demo`), to "Save log" in the range's pause
    rows, and on exit. Schema: `project/dev/range/range_log.schema.json`.
  - `project/dev/range/range_plan.gd`. `--range-plan=<abs.json>` drives Rivet through legs `{weapon, kind, side,
    distance_m, seconds}` with `RangeDemo`'s mechanism, writes the log and quits. Exit 0 when every leg ended,
    1 when a leg landed no hit.
  - Example plan: the five robot counters of `evidence/n35/types/README.md`, front. Area 03 owns the real plans,
    which live under `evidence/`, not `project/`.
  - Pad access: there is no free pad button. The gameplay map uses every face and shoulder button, both stick
    clicks, the d-pad, Back, Start and misc1 (`input_actions.json`). So the range adds two pause rows, "Turn the
    aimed dummy" and "Turn all", through UX-02's `extra_rows`. The hint line goes through `ActionLabels`, and the
    plates are clamped inside the screen (the n36 weakness).
- **Acceptance.**
  - `RangeLog` tests: hits, kills and the summary from scripted events equal `RangePost`'s readout fields exactly
    (damage, rating, side, TTK). A schema-validation test.
  - A headless run of the example plan writes a schema-valid log with 5 kills.
  - Each counter's TTK lands within ±15 % of the front rows in `evidence/n35/types/ttk.json`. Distance and
    cadence differ between the two, so the REPORT lists the residuals and explains any over 15 %.
  - Area 03 signs off the schema by day 4 (section 5).
- **Tests.** `test_range_log.gd` (events in, hits, kills and summary out; the median and DPS maths; a respawned
  life gets a new `life` number), `test_range_plan.gd` (parsing a plan and ending a leg), and the existing
  `test_range_post.gd` / `test_range_dummies.gd` staying green.
- **Depends.** UX-02 (pause rows), UX-07 (labels).
- **Risk / rollback.** Dev only: release exports drop `dev/`. The log is opt-in. **If the n36 range is
  rejected,** this item drops and its hours go to UX-15.

### UX-12 Loc infrastructure (lane D, 10 h)

- **Why.** Gap 8, plus GDS-08 and LOC-01 to LOC-06. Every other lane adds strings this week, so the key check has
  to land first.
- **Change.**
  - `project/core/loc/loc.gd` (`Loc`):
    - `Loc.boot()` loads `res://data/loc/<locale>.po` once, only the active locale with `en` as the fallback
      (LOC-02). It is called from `Game._ready` on day 1.
    - `Loc.t(key, args := {})` is `tr` with named `{placeholders}` (LOC-04).
    - The `@joke` overlay moves in from `project/features/quest/quest_text.gd` (LOC-06), which then delegates.
    - Debug builds show `!!KEY!!` for a key with no translation and no fallback.
  - Remove the 4 per-scene `TranslationServer.add_translation(ENGLISH)` sites.
  - Extract the English of the 51 missing static keys (`resolve(&"KEY", "English")` and `_t(&"KEY", "...")`
    pairs) into `en.po`. The code fallbacks stay as a safety net. Quest lines keep the package-English fallback
    `QuestText` documents.
  - `tools/po_lint/po_lint.mjs` plus `po_lint.test.mjs`. It errors when:
    - a static key in boot, core, features, `dev/test_menu` or `dev/range` is missing from `en.po`;
    - an id in `weapons.json` or the melee table has no `WEAPON__<id>` key;
    - the placeholder sets differ between locales;
    - `Plural-Forms` is off the whitelist (LOC-03);
    - an `@joke` key has no base (LOC-06).

    `--fix` sorts the msgids. It is wired into `tools/lint/lint.mjs` as check `po-lint`.
  - `--pseudo-loc=on|override` in the legibility walker (UX-15) uses Godot's pseudolocalization: expansion 0.4,
    double vowels, accents, placeholders skipped.
- **Acceptance.**
  - `po-lint` reports 0 errors on the merged tree (51 -> 0 missing), and lint is 21/21.
  - A debug test sees `!!KEY!!` for a missing key.
  - `release_compile` exits 0.
  - Pseudo-loc stills of the title, pause, each options tab, results, the test menu and the range HUD show 0
    clipped controls (UX-15's automated rect check).
- **Tests.** `test_loc.gd` (placeholders, the `@joke` overlay, the missing-key marker in debug, the fallback),
  `test_quest_text.gd` staying green on the delegation, and `tools/po_lint/po_lint.test.mjs` (each error class,
  with a fixture PO per class, plus `--fix` sorting).
- **Depends.** Nothing (day 1). `en.po` is shared; see section 5 for the merge protocol.
- **Risk / rollback.** Merge conflicts in `en.po`. Rollback: `Loc` falls back to plain `tr()`.

### UX-13 Rivet's vitals on the HUD (lane D, 6 h)

- **Why.** Gap 7. In the campaign the player can't see Rivet's health under the default view. In the test modes
  it sits in a dev panel.
- **Change.**
  - `project/features/hud/hud_vitals.gd` (`HudVitals`) draws Rivet's hp. Where the wheel's guard exists, it also
    shows `PlayerGuard.meter()`, read as `GauntletHud` reads it (`project/dev/gauntlet/gauntlet_hud.gd:66-67`).
  - It sits where owner call C4 says. It uses the `HudPaper` ink and paper, a pale tail for hp just lost (like
    `EnemyBars`), and goes see-through over Rivet as `HudCorner` does.
  - It is mounted in `CombatOverlays.attach`, so every mode gets it, including the prologue after UX-05.
  - Key `hud_vitals`; off is the before.
- **Acceptance.**
  - Stills at 32 and 64 px/m in quest 1 (combo), the prologue and survival. The director judges placement and
    legibility; the owner judges the form.
  - Unit tests: the fraction, the tail, hidden when the setting is off, never drawn headless.
  - Any number has an x-height >= 10 px on the deck row.
  - `_draw` costs under 0.05 ms a frame.
- **Tests.** `test_hud_vitals.gd` (the fraction, the tail decay, the guard meter present or absent, hidden with
  the key off), and `test_hudfx.gd` extended (`CombatOverlays` mounts the vitals once).
- **Depends.** C4 (by day 3). The item is built with the key off until then.
- **Risk / rollback.** It could cover the ghost strip or the weapon slot; the `HudSee` rules apply. Rollback:
  `hud_vitals:off`.

### UX-14 HUD option follow-ups (lane A, 5 h)

- **Why.** n36 left three owner calls open and two Deck issues (gap 11).
- **Change.**
  - Apply the owner's n36 answers:
    1. A 1 hp human's kill shows the "1" pop or no number (the kill rule in
       `int-n36:project/features/hud/damage_number_feed.gd`).
    2. The small-hit tone belongs to area 10 this week (`hit_tone.gd` is theirs). This lane doesn't touch it.
    3. Bars over the 2-hp humans appear by themselves once area 03 gives those kinds more than 1 hp.
       `EnemyBars` draws any max hp above 1.
  - Compact (handheld) rows: damage numbers get `MIN_PX` 16 (cap about 12 px). Two live numbers on one victim are
    offset by one line height.
  - `subtitle_size=large`: `project/features/hud/hud_dialogue.gd` scales its fit range by 1.25.
  - The C3 defaults go into `settings.json`.
- **Acceptance.**
  - Unit tests per rule.
  - A deck-row still, with the TextProbe showing a numeral cap >= 12 px on compact rows.
  - The subtitle box at `large` still fits the 236 px band (`HudView.subtitle_top`) and the cameras' lift
    (`project/features/hud/hud_view.gd:71`).
- **Tests.** `test_damage_number_feed.gd` extended (compact minimum, overlap offset, the kill-pop rule),
  `test_hud_dialogue.gd` extended (`large` fits), and `test_settings_keys.gd` (the C3 defaults).
- **Depends.** The owner's n36 answers and C3. **If hudfx is rejected,** only `subtitle_size` remains.
- **Risk / rollback.** Constants and keys.

### UX-15 Deck, 16:10 and ultrawide QA walk (lane D, 8 h)

- **Why.** Pad-first and Deck-ready is part of the brief. The n36 pages and this week's pages have never been
  probed. Valve's floor is 9 px, with 12 px recommended (`docs/handheld/LEDGER.md` section 1).
- **Change.**
  - `project/dev/handheld/legibility_walker.gd`.
    - New stops: the title, each options tab, the controls tab, pause (quest 1 and a test mode), results, the test
      menu, the range HUD, a hint plate and the vitals.
    - A fit check: every visible Control's global rect lies inside the viewport, and a ScrollContainer's focused
      child is visible.
    - A `--pseudo-loc` arm (UX-12).
  - `project/tests/scenarios/scenario_menu_walk.gd`, pad events only (A, B, Start, d-pad, LB/RB):
    1. title -> options -> each tab -> change one row -> back;
    2. (dev builds) test mode -> survival -> pause -> options -> back -> resume -> pause -> back to menu;
    3. range -> pause -> turn all -> resume -> back -> quit.

    Assertions: no dead end, the focus never null, no SCRIPT ERROR. It runs headless.
  - Runs: `--device=deck` (1280x800), `--device=switch_handheld` (1280x720), a 1920x1080 desktop window and a
    2560x1080 window.
- **Acceptance.**
  - `evidence/week-2026-12-01/ux-range-loc/legibility-<row>.json`:
    - every text has a cap >= 12 px and an x-height >= 9 px on deck, and >= 12 px on `handheld_1080`;
    - 0 controls off screen at all four sizes;
    - 0 clipped controls under pseudo-loc.
  - The scenario is green inside `node tools/tests/run_scenarios.mjs`.
  - Stills of every page at the four sizes are in the masters folder. The director judges; the owner sees the
    deck set.
- **Tests.** `scenario_menu_walk.gd` itself. `test_text_probe.gd` extended for the fit check (a control off the
  viewport is reported; a planted one fails). A walker unit for the pseudo-loc arm.
- **Depends.** The pages from UX-02, UX-03, UX-06, UX-08, UX-09 and UX-10, so this runs last (day 6-7).
- **Risk / rollback.** Dev tooling, plus one scenario.

### UX-16 The owner's test build and idle still menus (lane B, 4 h)

- **Why.** The owner tests from an exe. Today the `windows-showcase` preset boots the arena
  (`project/project.godot` `run/main_scene.showcase`). n36's `run/main_scene.test` has no preset that uses it.
  The test menu and paused test modes are still frames that can idle.
- **Change.**
  - Per C2:
    - either `run/main_scene.showcase` -> the test menu, with Arena added as a 4th menu entry
      (`res://dev/arena/arena.tscn`);
    - or a `windows-test` preset (custom feature `test`, the showcase filters) in `project/export_presets.cfg`.
  - MenuIdle covers the test menu (the `menu_idle` group) and tree-paused modes: `PAUSED_IDLE` applies only
    under the tree pause. A tree-paused view stops writing every frame, so L13's pause WASH may turn into a WIN.
    This is measured, not assumed.
- **Acceptance.**
  - The director exports the preset, and a double-click opens the test menu with no console flags.
  - Idle probe (the L13 method, 3 runs per arm, `--menu-idle=off` as the before): the test menu at 0.01 cores or
    less; a paused survival at 0.05 cores or less, or recorded as a WASH.
  - Still grabs: 0 client pixels differ by more than 15.
- **Tests.** `test_menu_idle.gd` extended (idle under the tree pause only when `PAUSED_IDLE` applies; never
  headless), and one test that the test menu lists Arena when C2 is (a).
- **Depends.** C1, C2, UX-02. **If the n36 test menu is rejected,** only the paused-mode idle remains.
- **Risk / rollback.** One preset line or one main-scene line.

**Total:** about 133 builder-hours. Lane A 33 h, lane B 36 h, lane C 30 h, lane D 34 h. That fits 4 lanes x 6
days, leaving day 7 for integration. With only 3 lanes:
- UX-12 moves to lane A after day 4;
- UX-11 moves to lane C on days 5-6, and UX-09 drops to a stretch item;
- UX-13 and UX-15 move to lane B on days 6-7.

## 4. Schedule

Calendar:

| Day | Date |
|---|---|
| 1 | Wed 2026-12-02 |
| 2 | Thu 12-03 |
| 3 | Fri 12-04 |
| 4 | Sat 12-05 |
| 5 | Sun 12-06 |
| 6 | Mon 12-07 |
| 7 | Tue 12-08 |

The director does these before the lanes start on day 1:
- Merge `int-n36` per the owner's n36 verdict.
- Cut four worktrees from that main.
- Publish the owner page for C1-C7 with the n36 stills (`C:\Users\kazda\kiro\gtai-masters\n36\testmenu\`,
  `...\n36\hudfx\`).

During the week:
- Each evening the director integrates the gated commits.
- Each morning, lanes merge main before starting.
- Answers to C1-C7 by day 3 keep the schedule. Until then a builder builds the recommendation with its key off.

| Day | A `ux-settings` | B `ux-shell` | C `ux-input` | D `ux-range-loc` |
|---|---|---|---|---|
| 1 | **UX-04a**: store, key table and schema, migration, tests. The contract commit is ready by 12:00, and the director merges it at midday. | **UX-01a**: theme, stack and page core. **UX-02a**: the test-mode pause card replaces `Back`, and pad B works on the test menu. `test_menu_flow.gd` is updated. | **UX-07a**: `ActionLabels` move (golden strings), `InputDevice` with hysteresis, `menu_tab_*` rows. | **UX-12a**: `Loc.t` and `Loc.boot` in `Game._ready`, the 4 add_translation sites removed, `po_lint` report-only (lists the 51). |
| 2 | **UX-04b**: pump, corrupt notice, `PlayerSettings` facade, `--settings`, `Game.quit` | **UX-01b**: rows, confirm page, `UiScale`, footers, focus-graph tests | **UX-07b**: `input_glyphs` policy and the prompt sites | **UX-12b**: 51 keys extracted, `po-lint` in lint, placeholder and Plural-Forms checks |
| 3 | **UX-05**: `MotionPolicy`, buses, display, policies, prologue overlay mount | **UX-02b**: quest-1 and prologue pause on the shell, `PauseHost` focus-out | **UX-08a**: row fields and schema, `RebindModel`, `BindingRows`, the install fix, replay identity | **UX-11a**: `RangeLog` and summary, save on exit, reaction and death capture |
| 4 | **UX-06a**: `OptionsPage` and 4 tabs from the table | **UX-03**: results and retry; quest-1 failed and paid pages | **UX-08b**: `controls_tab.gd` (read-only on handheld rows) | **UX-11b**: plan runner, cross-check against `ttk.json`, pause rows, plate clamp. The schema goes to 03. |
| 5 | **UX-06b**: reset, scroll-follows-focus, port the panel tests. **UX-14a** | **UX-10**: title page, Continue meta, the menu-idle group | **UX-09a**: `hints.json`, rules, layer, persistence | **UX-13**: vitals (per C4) and the `CombatOverlays` mount line |
| 6 | **UX-14b**, mutation, REPORT | **UX-16**; hosts swapped to `OptionsPage` (quest-1 pause, test menu, title), then `Quest1SettingsPanel` deleted; REPORT | **UX-09b**: triggers, options rows, overlay mount line, stills, REPORT | **UX-15**: QA walk at 4 sizes, pseudo-loc, `scenario_menu_walk` |
| 7 | Buffer: integration fixes, final gates | Buffer | Buffer | **UX-15** re-run on the integrated tree; REPORT; stills for the owner's week page |

Day 1 is small and verifiable per lane:

| Lane | Day-1 proof |
|---|---|
| A | Unit tests, and a v1 fixture migrated with identical values |
| B | The flow script exits 0 with Esc -> pause -> back, plus one pause-card still. That still also answers gap 4 for the quest-1 card at 1920x1080. |
| C | Byte-identical golden prompts and hysteresis tests |
| D | The `po_lint` report lists exactly the 51 keys, and lint stays green |

### Write sets (a lane edits only its own list; anything else is a NEED to the director)

**Lane A (`ux-settings`):**
- `project/core/settings/**` (new)
- `project/data/tables/settings.json` and `project/data/schemas/settings.schema.json` (new)
- `project/tests/saves/settings_v1.json`
- `project/features/player/player_settings.gd`, `motion_policy.gd` (new), `settings_apply*.gd` (new)
- `project/features/menus/options/**` except `controls_tab.gd`
- `project/boot/game.gd` (day 2 onward, after lane D's day-1 line)
- `project/boot/launch_args.gd`: the `--settings` line only
- The `KNOWN_FLAGS` line in each of `project/dev/gauntlet/gauntlet.gd`, `project/dev/survival/survival.gd` and
  `project/dev/range/range.gd`
- One line each in `project/boot/world.gd`, `project/features/combat/kills/quest_kill_feed.gd`,
  `project/features/combat/kills/brutality_hook.gd` and `project/features/souls/ghost_form_view.gd`
- One line in `project/boot/prologue/prologue_game.gd`
- `project/features/hud/{enemy_bars,damage_numbers,damage_number_feed,hud_dialogue}.gd`
- `project/features/player/pad_aim_assist.gd` (the policy read)
- Its block in `project/data/loc/en.po`
- Its tests in `project/tests/unit/`

**Lane B (`ux-shell`):**
- `project/features/menus/*.gd` (new: theme, scale, stack, page, rows, confirm, footer, pause, pause host,
  results, title)
- `project/boot/quest1_card.gd`, `project/boot/quest1_game.gd`, `project/boot/quest1_settings_panel.gd` (its
  deletion on day 6)
- `project/boot/menu_idle.gd`, `project/boot/handheld_focus_pause.gd`
- `project/dev/test_menu/**`
- `project/data/tables/render_layers.json` (the `menu` row)
- `project/project.godot` and `project/export_presets.cfg` (UX-16 only, after C2)
- Its block in `en.po`
- Its tests, and `project/tests/scenarios/scenario_test_mode_pause.gd`

**Lane C (`ux-input`):**
- `project/features/input/**` (new)
- `project/features/menus/options/controls_tab.gd`
- `project/features/pad_glyphs/*.gd`
- `project/data/tables/input_actions.json` and its schema
- `project/data/tables/hints.json` and its schema (new)
- `project/features/player/player_actions.gd`, `project/features/player/live_input.gd`
- `project/boot/collect_call/objective_hint.gd` (delegation)
- One line in `project/features/hud/combat_overlays.gd` (day 6)
- Optionally one line in `project/boot/prologue/prologue_prompts.gd` (with area 01's OK)
- Its block in `en.po`
- Its tests

**Lane D (`ux-range-loc`):**
- `project/core/loc/**` (new)
- `project/features/quest/quest_text.gd` (delegation)
- `project/boot/game.gd` (the day-1 `Loc.boot()` line only)
- `tools/po_lint/**`, and the `po-lint` hook in `tools/lint/lint.mjs`
- `project/data/loc/en.po`: the extraction, and `--fix` sorting at integration with the director
- `project/dev/gauntlet/gauntlet_hud.gd` and `project/dev/gauntlet/gauntlet_pick_view.gd`: removal of the
  `add_translation` line only
- `project/dev/range/**` except the `KNOWN_FLAGS` line
- `project/features/hud/hud_vitals.gd` (new), and `project/features/hud/combat_overlays.gd` (day 5)
- `project/dev/handheld/**`
- `project/tests/scenarios/scenario_menu_walk.gd`
- Its tests

The `add_translation` line in `dev/test_menu/test_menu.gd` is removed by lane B, on D's day-1 note.

**Shared protocol:**
- `en.po`: each lane appends its keys in one block headed `# <lane>`. The director runs
  `node tools/po_lint/po_lint.mjs --fix` after each merge.
- `project/data/tables/settings.json`: lane A owns the rows. Lanes B, C and D change only the `default` of their
  own keys, in their flip commits (see the UX-04 key table).
- `docs/decisions.md`: append-only.
- `tools/debt/baseline.json`: on a conflict, `node tools/debt/merge_baseline.mjs`.
- `boot/game.gd`: D edits it on day 1 and A on day 2; the edits are sequential.
- `combat_overlays.gd`: D edits it on day 5 and C on day 6.

## 5. Cross-area interfaces

| Area | We need from them | We give them | Files both might touch |
|---|---|---|---|
| 01 narrative-quests | OK for two one-line edits: the `CombatOverlays` mount in `boot/prologue/prologue_game.gd` (UX-05), and optionally "mark taught hints" in `prologue_prompts.gd` (UX-09). Loc keys for chapter and beat names (the title's Continue line). | `subtitle_size` in `HudDialogue`. `Loc.t` and `po-lint`; quest lines keep the package-English fallback. Title and pause pages to host a chapter list later. | `boot/prologue/*`, `boot/quest1_game.gd`, `features/hud/hud_dialogue.gd`, `data/loc/en.po` |
| 02 core-loop-economy | Rows for the results card (score, cash, unlocks) through `ResultsPage.extra_rows(run)`. Stable `GauntletRun.to_result()` keys. Word of any change to how survival or waves end. | `MenuStack` / `MenuPage` / `UiTheme` from day 2 for any meta or unlock screen. The results card. The test menu (and the bot row if C7 is (b)). | `dev/gauntlet/gauntlet.gd`, `dev/survival/survival.gd`, `features/gauntlet/gauntlet_run.gd`, `dev/test_menu/*` |
| 03 combat-balance | Sign-off of `gtai.range-log/1` by day 4. The range plans: what to measure, distances, facings. Any human hp change, which brings the bars over the 2-hp humans with no UI work. | `RangeLog`, the plan runner and the summary (UX-11). Range-shell changes they request through lane D. `--settings` overrides for takes. | `dev/range/*`, `features/combat/combat_arena.gd` (keep the n36 `damaged` signal's 5-argument shape) |
| 04 ai | `RangeSquad` (`dev/range/range_squad.gd`) suppresses the squad's AI step. Keep that `ArenaSquad` entry stable, or update `RangeSquad` in the same commit; `test_range_dummies.gd` catches a break. | Nothing new. | `features/combat/squad/arena_squad.gd`, `dev/range/range_squad.gd` |
| 05 graphics-art | kb-atlas cells for every default binding (lane C's list on day 2). A UI-font proposal (later). Any new menu backdrop or vitals art. | The palette-token theme (no ad-hoc colours). The request list. | `features/pad_glyphs/ui_*_glyphs_v1.{png,json}`, `features/menus/art/`, `features/hud/art/`, `data/tables/hud_art.json`, `data/tables/render_layers.json` |
| 07 vehicles-city | Every new vehicle action row carries `group` / `label` / `rebind` in `input_actions.json`. World prompts use `ActionLabels`. | `ActionLabels` / `InputDevice` / the glyph policy. Rebinding for the vehicle group. | `data/tables/input_actions.json` and its schema, `features/player/player_actions.gd` |
| 08 performance | The overlays' frame cost in the city fight gate, with `--hud-fx=off` and `--settings=` arms (`tools/perf/fight_gate.mjs`). Review of UX-16's idle numbers. | The menu-idle group, the tree-pause idle and the overlay switches. | `boot/menu_idle.gd`, `boot/game.gd`, `features/hud/combat_overlays.gd` |
| 09 code-health | Room for one `--settings` line in `boot/launch_args.gd`, or a flag retirement that offsets it. No split of `quest1_game.gd`, `quest1_card.gd` or `dev/test_menu/*` this week without telling lane B. | `Quest1SettingsPanel` retired. A net shrink of `quest1_game.gd`. The `PlayerSettings` facade (callers can move to `SettingsStore` later). The `po-lint` check. The label code out of boot. | `boot/launch_args.gd`, `boot/quest1_game.gd`, `tools/lint/lint.mjs`, `tools/debt/baseline.json`, `dev/*` |
| 10 audio-feel | `AudioBuses.set_user_gain(bus, linear)` composing with the ducking, by day 3. UI cues on the `ui` bus: `ui_move`, `ui_select`, `ui_back`, `ui_toggle`, `ui_pause_open`, `ui_pause_close`. Ownership of `hit_tone.gd` and `FeelCam.hurt` tuning, including n36 call 2 (tone for small hits). | The `hit_reaction` key and row, `MotionPolicy` for every kick, the `rumble` row, `UiSounds.play(id)` call sites. | `features/audio/audio_buses.gd`, `data/tables/audio_cues.json`, `features/hud/hit_tone.gd`, `features/combat/hit_feel/feel_cam.gd` |

The hit-reaction contract with area 10:
- Area 06 owns whether it plays: the `hit_reaction` setting, its row, the mount in `CombatOverlays`, and gating
  the kick by `MotionPolicy`.
- Area 10 owns how it feels: the tone curve and alpha in `HitTone`, and the kick size in `FeelCam.hurt`.
- If area 10 wants an intensity scalar, lane A adds a `hit_reaction_strength` row to `settings.json` on request.
  The options row then appears with no UI code.

## 6. Calls for the owner

Each call goes on the day-1 owner page with stills. Until an answer arrives, the builder builds the
recommendation with its key off.

**C1. Where does the test mode live?**

| Option | What it means |
|---|---|
| (a) | Dev only, as n36 built it. Release exports drop it. |
| (b) | Ship it as "Practice" in the release title: survival, waves, range. Moves the three entries plus `GauntletHud` and the pick view out of `dev/`, and needs release polish of the range readouts. |
| (c) | Dev only now, built on the shipped shell so that (b) is a later move with no rework. |

**Recommendation: (c).** The range readouts are balance tools, Practice needs area 02's meta decisions, and (b)
costs about 2 builder-days of moves in files that areas 02-04 also edit this week.

**C2. What does your test exe open?**

| Option | What it means |
|---|---|
| (a) | The test menu, with Arena added as a 4th entry |
| (b) | The arena as today, plus a separate test-menu exe |
| (c) | The campaign title, with Test mode in it |

**Recommendation: (a)**, one double-click to any test.

**C3. Defaults of the three HUD options,** unless the n36 verdict settled them.

| Option | What it means |
|---|---|
| (a) | All ON everywhere (n36 as built) |
| (b) | Bars and hit reaction ON, damage numbers OFF |
| (c) | All OFF until the player turns them on |

**Recommendation: (a)** this week. Every build is a test build, and the n36 films show all three reading at
32 px/m. Revisit before any store build.

**C4. Rivet's health on screen.** It is missing in the campaign under the default view.

| Option | What it means |
|---|---|
| (a) | A bar bottom-left above the ghost strip, so health, madness and ghosts sit together |
| (b) | A bar top-left under the beat panel |
| (c) | A bar over Rivet's head, like the enemies' |
| (d) | None: the red hit tone and his damage art carry it |

**Recommendation: (a).**

**C5. Rebinding scope.**

| Option | What it means |
|---|---|
| (a) | Keyboard and pad on desktop; a read-only list on handheld rows, where Steam Input remaps |
| (b) | Keyboard only |
| (c) | None until the Steam Input default configuration exists |

**Recommendation: (a).**

**C6. First-time onboarding.**

| Option | What it means |
|---|---|
| (a) | Contextual hints in survival, waves and the range: one plate at a time, can be turned off, reset in Options. Quest 1 and the prologue keep their own lessons. |
| (b) | A one-page controls card on first launch only |
| (c) | None |

**Recommendation: (a).**

**C7. Bot or difficulty in the test menu.** This is the n36 testmenu's open call.

| Option | What it means |
|---|---|
| (a) | Human play only |
| (b) | Add "Watch the bot: off / novice / average / expert" for Survival and Waves |
| (c) | (b) plus a difficulty row: enemy damage x0.75 / 1 / 1.25 |

**Recommendation: (b).** You can watch reproducible runs with the batch's own profiles. Difficulty is area 02 and
03 balance.

The n36 calls (hudfx 1-3: the "1" pop on a 1 hp kill, the tone for small hits, bars over 2-hp humans) belong to
the n36 verdict. UX-14 implements whatever comes back. If they are still open on day 2, they go on this week's
page.

Not owner calls (director's): colours, line weights and sizes on the pages; the 0.5 s hysteresis; the rule that
pause, menu and tab actions are not rebindable; the `en.po` merge protocol; the stills' framing.

## 7. Out of scope / later

- An always-on weapon slot in the gauntlet, survival or range HUD. The owner rejected it in the n35 verdict; the
  effectiveness pip stays on the weapon wheel readout only.
- Shipping a Practice mode (C1 (b)), which moves the gauntlet, survival and range entries and their dev HUDs into
  `features/`.
- Changing `run/main_scene` from `boot/main.tscn`. The SIM-05 replay command runs through it
  (`project/boot/world.gd:31-46`).
- Languages other than English, and a language row (LOC-08: no unreviewed machine translation). This week brings
  pseudo-loc only.
- A bundled UI font (AST-10; the engine fallback font is used in 37 places). Area 05 proposes OFL faces later.
- A Credits / `THIRD_PARTY_NOTICES` page (EXP-09), with the first export ticket.
- The Steam Input default configuration, action sets and Steam origin glyphs (STM-10;
  `SteamBackend.action_glyph_path`), at the Steam milestone.
- An on-screen keyboard. There are no text fields; the seed uses -/+ (STM-10).
- Manual save slots (descoped by SAV-06) and a loading screen (WLD-07 prewarm, area 08).
- A radial weapon wheel redesign, a HUD redesign beyond the vitals, and 3D of any kind.

## 8. Builder briefs

Paste one block per lane. Every block carries the common rules, so each stands alone.

### Lane A: `ux-settings`

```text
# ux-settings: builder brief (week 2026-12-02..08, area 06 frontend-ux, lane A)

Branch `ux-settings` in a free slot under C:\Users\kazda\kiro\gtai-wt\, cut from main after the director's n36
merge (git log must show "Merge n36-testmenu" and "Merge n36-hudfx"). A fresh worktree lacks the native DLLs and
godot-cpp: copy native/godot-cpp from the current integration worktree, then
`cd native && scons platform=windows arch=x86_64 target=template_debug` and `target=template_release`, then one
`--import`. Never copy old DLLs.

Read first:
- AGENTS.md, and STANDARDS.md sections 10 (SAV), 11 (LOC) and 4 (ARC-02: 7/7 autoloads, no new autoload).
- The plan, C:\Users\kazda\kiro\gtai\docs\week\2026-12-01\06-frontend-ux\PLAN.md: sections 2, 3 (UX-04, UX-05,
  UX-06, UX-14 hold your acceptance bars), 4 and 5.
- docs/day/2026-12-01/n36-testmenu/REPORT.md and n36-hudfx/REPORT.md.
- The code: project/features/player/player_settings.gd, project/boot/quest1_settings_panel.gd,
  project/core/save/slot_file.gd, project/features/hud/combat_overlays.gd, project/boot/game.gd,
  project/boot/world.gd.

Goal: settings on SAV-10 that reach every mode, and the data-driven options screen.

Items, in order:
1. Day 1, the contract by 12:00. Tell the director it is ready.
   UX-04 store, settings.json with every key in PLAN.md's UX-04 table, its schema, the v1 migration and the
   tests. After the contract commit the API is frozen:
   SettingsStore.shared(), b/f/i/s(id), set_value(id, v), signal changed(id), bindings(), set_bindings(rows),
   override(id, v), poll(now_ms), flush(), reset(id).
2. Day 2, the rest of UX-04:
   - SettingsPump under Game; Game.quit(code) flushing Save and the settings (lane D adds Loc.boot() to
     Game._ready on day 1: merge main first);
   - the corrupt-file rename and notice;
   - the PlayerSettings facade, so every existing test passes unchanged;
   - --settings=<id>:<v>,... and --settings=defaults: in LaunchArgs KNOWN_FLAGS and in the declared KNOWN_FLAGS of
     dev/gauntlet/gauntlet.gd, dev/survival/survival.gd and dev/range/range.gd. One line each, debt accepted with
     a reason. Overrides are never saved.
3. Day 3, UX-05:
   - MotionPolicy replaces the 4 flag-only reduced-motion reads;
   - per-bus audio: area 10's AudioBuses.set_user_gain if it has landed, else your AudioEffectAmplify fallback;
   - display_window, pad_aim_assist, pause_on_focus_loss;
   - the CombatOverlays mount line in boot/prologue/prologue_game.gd (area 01 is told through the director).
4. Days 4-5, UX-06:
   - OptionsPage and tabs on lane B's MenuStack / MenuPage / OptionRow (merge main on day 4);
   - rows generated from the settings.json ui blocks;
   - leave the Controls tab slot to lane C's controls_tab.gd;
   - port test_settings_panel_pad.gd's assertions.
   Lane B swaps the hosts on day 6. Don't edit boot/quest1_card.gd, boot/quest1_game.gd or dev/test_menu/*.
5. Days 5-6, UX-14, with the owner's n36 answers from the director. features/hud/hit_tone.gd belongs to area 10
   this week: don't edit it.

Write set (only these): project/core/settings/** (new); project/data/tables/settings.json and
project/data/schemas/settings.schema.json (new); project/tests/saves/settings_v1.json;
project/features/player/{player_settings,motion_policy,settings_apply*,pad_aim_assist}.gd;
project/features/menus/options/** except controls_tab.gd; project/boot/game.gd; the one --settings line in
project/boot/launch_args.gd; the one KNOWN_FLAGS line in each of the three dev entries; one line each in
project/boot/world.gd, project/features/combat/kills/quest_kill_feed.gd,
project/features/combat/kills/brutality_hook.gd, project/features/souls/ghost_form_view.gd; one line in
project/boot/prologue/prologue_game.gd; project/features/hud/{enemy_bars,damage_numbers,damage_number_feed,
hud_dialogue}.gd; your own block at the end of project/data/loc/en.po (headed "# ux-settings"); your tests;
docs/decisions.md (append).
Anything else is a NEED to the director in your report.

Common rules:
- Stage per path. No git add -A/./-u, no stash, no reset --hard. Commit each item as it lands. Don't merge or
  push.
- Typed GDScript. About 200 LOC per file (hard 300), functions of 40 lines or fewer, at most 5 parameters.
- Log, not print. Every UI string goes through Loc.t()/tr(), with its key in data/loc/en.po. InputMap actions
  only. No global RNG, no frame delta outside World._process, and view work never writes the sim.
- Data is JSON with a schema and sorted keys. Test scratch goes in TestTmp.dir(...); tests never write the real
  user:// files (every worktree shares one user://).
- Every behaviour change has a key off (the before). It lands off and flips on in its own commit once its bar
  passes.
- Godot windows open on the secondary screen: --position 0,1440. Encode Movie Maker AVIs, then delete the raw
  .avi.
- Stills and films go to C:\Users\kazda\kiro\gtai-masters\week-2026-12-01\ux-settings\ with a frames.json.
  Evidence files go to evidence/week-2026-12-01/ux-settings/.
- Before reporting, play these, with a pad if one is connected, and say how they FEEL:
  - res://boot/quest1.tscn: title, start, pause, options;
  - the gauntlet: res://dev/gauntlet/gauntlet.tscn -- --pick-view;
  - node tools/dev/run.mjs test_menu --windowed.
- Return questions instead of guessing. For an open owner call, build the recommendation with its key off.

Gates before each day's report:
- node tools/lint/lint.mjs: every check. For the debt ratchet, shrink or use --accept-regression="<why>".
- node tools/tests/run_unit.mjs --changed while working; the full node tools/tests/run_unit.mjs before the
  report.
- node tools/tests/run_scenarios.mjs. The replay and quest scenarios must stay identical.
- node tools/tests/release_compile.mjs: exit 0 (core/ must not name features classes).
- After committing: node tools/mutate/mutate.mjs --file=core/settings/settings_store.gd --max=20, plus every new
  logic file. Quote killed/(killed+survived).
- node tools/evidence/cites.mjs on your REPORT.md: exit 0.

REPORT: docs/day/<YYYY-MM-DD>/ux-settings/REPORT.md for each day you land work. If the harness blocks the write,
make the report your final message; the director saves it. Contents:
- In short: what a player feels, in one paragraph.
- Per item:
  - the files changed;
  - before -> after with figures;
  - the key or flag and its before;
  - the tests added;
  - the mutation score.
- Stills and films (the masters path and frames.json).
- Gates: lint n/n, unit passed/failed, scenarios, release_compile, cites.
- Debt accepted, with each reason.
- The DECISION lines added.
- NEED director: other areas' files, merges, host swaps.
- Calls for the owner: options and a recommendation.
- What did not work.

docs/decisions.md: one line per item that changes behaviour, data shape or a default:
`- [2026-12-0X] DECISION ux/settings-<topic>: what was chosen, why, what was rejected.`
For a rule you bend: `DEVIATION <RULE-ID>`, with a re-check trigger.
```

### Lane B: `ux-shell`

```text
# ux-shell: builder brief (week 2026-12-02..08, area 06 frontend-ux, lane B)

Branch `ux-shell` in a free slot under C:\Users\kazda\kiro\gtai-wt\, cut from main after the director's n36
merge. Fresh-worktree native setup: copy native/godot-cpp from the integration worktree, run scons
template_debug and template_release, then one --import. Never copy old DLLs.

Read first:
- AGENTS.md, and STANDARDS.md sections 2 (LAY), 4 (ARC), 13 (STM-07, STM-09, STM-10) and 17 (EXP-07, EXP-08).
- PLAN.md (C:\Users\kazda\kiro\gtai\docs\week\2026-12-01\06-frontend-ux\PLAN.md): sections 2, 3 (UX-01, UX-02,
  UX-03, UX-10, UX-16), 4, 5 and 6.
- docs/day/2026-12-01/n36-testmenu/REPORT.md.
- The code: project/boot/quest1_card.gd, project/boot/quest1_game.gd, project/boot/new_game_path.gd,
  project/boot/menu_idle.gd, project/boot/handheld_focus_pause.gd, project/dev/test_menu/*,
  project/dev/gauntlet/gauntlet.gd (read only: do not edit), project/features/gauntlet/gauntlet_run.gd,
  tools/lint/layers.mjs (the debug-guard rule for res://dev paths).

Goal: one page system, pause in every mode, run-end results with retry, the campaign title, and the owner's test
exe.

Items, in order:
1. Day 1:
   - UX-01 core: UiTheme, MenuStack and MenuPage in project/features/menus/, and the `menu` row in
     render_layers.json.
   - UX-02 first slice: TestModeLaunch.attach mounts a PauseHost and PausePage instead of Back (Resume, Restart
     same seed, Settings = today's card, Back to test menu, Quit). Back unpauses before leave.
   - Pad B / ui_cancel works on the test menu; Esc there asks before quitting.
   - Update dev/test_menu/test_menu_flow.gd (Esc -> pause -> Back) and run it windowed: exit 0, 0 SCRIPT ERROR.
   - One still of the pause card at 1920x1080. Also grab one still of the quest-1 pause card at 1920x1080 and
     report whether it overflows (PLAN gap 4).
   - Key ux_pause_menu: lands off, then flips on.
2. Day 2, UX-01 rest: OptionRow, ConfirmPage, UiScale, footer_hints (lane C's ActionLabels if merged, else
   tr()), the focus-graph tests.
3. Day 3, UX-02 rest:
   - quest-1 pause on the shell (keep the Quest1Card API and Quest1Game.set_paused);
   - prologue pause (tree pause, while new_game_path.prologue != null);
   - PauseHost focus-out (generalize HandheldFocusPause);
   - Quit to title with the quit autosave; every quit through Game.quit(code) (lane A, day 2);
   - scenario_test_mode_pause.gd.
4. Day 4, UX-03: ResultsPage from GauntletRun.to_result(), via TestModeLaunch.leave (death beat, tree pause,
   Retry / Next seed / Back); quest-1 failed and paid pages on the shell; key ux_results. Add the bot row if the
   owner picked C7 (b).
5. Day 5, UX-10: title page (Continue meta, New-game confirm, Options, Controls, Quit, the debug-guarded Test
   mode), the menu_idle group in MenuIdle, key ux_title.
6. Day 6:
   - UX-16 per C1/C2: the main scene or preset line; idle probe with evidence/perf/l13-menu-idle/probe.ps1.
   - Swap the hosts (quest-1 pause, title, test menu) to lane A's OptionsPage.
   - Delete boot/quest1_settings_panel.gd once nothing uses it.

Keep these intact: Quest1Card.start_button (11 test/dev files press it), show_pause/show_failed/show_paid/
hide_all/pause_up, Quest1Game.paused and set_paused, NewGamePath. boot/quest1_game.gd (277 lines) must not grow:
move the pause and settings wiring out of it. dev/gauntlet/gauntlet.gd and dev/survival/survival.gd are not
yours; the pause reaches them through TestModeLaunch.attach.

Write set (only these): project/features/menus/*.gd (new, outside options/); project/boot/{quest1_card,
quest1_game,quest1_settings_panel,menu_idle,handheld_focus_pause}.gd; project/dev/test_menu/**;
project/data/tables/render_layers.json (the menu row); project/project.godot and project/export_presets.cfg
(UX-16 only, after C2); in project/data/tables/settings.json, only the `default` of ux_pause_menu, ux_results and
ux_title, each in its own flip commit; your block at the end of project/data/loc/en.po ("# ux-shell"); your tests and
project/tests/scenarios/scenario_test_mode_pause.gd; docs/decisions.md (append). Lane D asks you on day 1 to
remove the TranslationServer.add_translation line in dev/test_menu/test_menu.gd: do it.

Common rules: as in lane A's brief, with these paths: masters
C:\Users\kazda\kiro\gtai-masters\week-2026-12-01\ux-shell\, evidence/week-2026-12-01/ux-shell/. Every page is
reachable by pad alone. Never a page without focus.

Gates: lint, unit (--changed, then full), node tools/tests/run_scenarios.mjs (scenario_handheld_focus_pause and
the quest-1 scenarios green), node tools/tests/release_compile.mjs (the guarded res://dev path in the title must
compile out), mutation on menu_stack.gd, pause_host.gd and results_page.gd, and cites.
Also: node tools/gauntlet/batch.mjs --entry=survival --profile=average --pick=greedy --seeds=2 --waves=3, with the
result hashes unchanged against main.

REPORT and decisions: as in lane A's brief, under docs/day/<date>/ux-shell/REPORT.md, with
`DECISION ux/shell-<topic>` lines.
```

### Lane C: `ux-input`

```text
# ux-input: builder brief (week 2026-12-02..08, area 06 frontend-ux, lane C)

Branch `ux-input` in a free slot under C:\Users\kazda\kiro\gtai-wt\, cut from main after the director's n36
merge. Fresh-worktree native setup as in the other briefs (copy godot-cpp, scons debug and release, --import; no
old DLLs).

Read first:
- AGENTS.md, and STANDARDS.md sections 13 (STM-09: glyphs by last device with 0.5 s hysteresis, no keyboard
  glyph while a pad is active; STM-10), 10 (SAV-10 binding rows) and 4 (ARC-07: no per-frame data through
  signals).
- PLAN.md (C:\Users\kazda\kiro\gtai\docs\week\2026-12-01\06-frontend-ux\PLAN.md): sections 2, 3 (UX-07, UX-08,
  UX-09), 4 and 5.
- docs/handheld/LEDGER.md section 1 (Deck Verified input rules).
- docs/decisions.md lines 1009-1091 (handheld glyphs) and 1518/1523 (keys).
- The code: project/boot/collect_call/objective_hint.gd, project/features/pad_glyphs/*,
  project/core/platform/pad_glyphs.gd, project/features/player/{live_input,player_actions}.gd,
  project/data/tables/input_actions.json, project/boot/prologue/prologue_prompts.gd.

Goal: every prompt and menu reads right for the device in hand; keyboard and pad rebinding; the first-time hint
layer.

Items, in order:
1. Day 1, UX-07 first half:
   - Move ActionLabels into project/features/input/ with ObjectiveHint delegating. A golden test: the 12 prompts
     (6 prologue lessons, 6 quest-1 hints) byte-identical for keys and for pad.
   - InputDevice with the 0.5 s hysteresis, behind an observe-only tap, with tests.
   - Rows menu_tab_prev (LB, PageUp) and menu_tab_next (RB, PageDown) in input_actions.json. Lane B needs them;
     tell the director when they're committed.
2. Day 2, UX-07 rest: the input_glyphs key (legacy/auto; lane A's table has it), every prompt site, the list of
   kb-atlas cells missing for default bindings (goes to area 05), stills of auto vs legacy. The key lands off
   (legacy) and flips to auto once the bar passes.
3. Day 3, UX-08 first half:
   - group / label / rebind on every input_actions.json row, plus the schema;
   - RebindModel and BindingRows;
   - PlayerActions.install() applies the saved rows (lane A's SettingsStore.bindings());
   - the replay-identity test (a tape with defaults replays identical after rebinding everything);
   - pause, ui_* and menu_tab_* stay rebind: none.
4. Day 4, UX-08 rest: project/features/menus/options/controls_tab.gd on lane B's OptionRow and in lane A's
   Controls tab slot. Read-only on handheld rows (C5).
5. Days 5-6, UX-09:
   - hints.json and its schema, hint_rules.gd (pure), hint_layer.gd;
   - the hints_enabled and hints_done keys;
   - the mount line in features/hud/combat_overlays.gd on day 6, after lane D's day-5 line: merge main first;
   - test modes on, quest 1 off;
   - prologue dedupe only with area 01's OK, through the director.

Write set (only these): project/features/input/** (new); project/features/menus/options/controls_tab.gd;
project/features/pad_glyphs/*.gd; project/data/tables/input_actions.json and its schema;
project/data/tables/hints.json and its schema (new); project/features/player/{player_actions,live_input}.gd;
project/boot/collect_call/objective_hint.gd; one line in project/features/hud/combat_overlays.gd (day 6);
optionally one line in project/boot/prologue/prologue_prompts.gd; in project/data/tables/settings.json, only the
`default` of input_glyphs and hints_enabled, in their flip commits; your block in project/data/loc/en.po
("# ux-input": ACTION__*, HINT__* keys); your tests; docs/decisions.md (append).

Common rules: as in lane A's brief, with these paths: masters
C:\Users\kazda\kiro\gtai-masters\week-2026-12-01\ux-input\, evidence/week-2026-12-01/ux-input/. The input tap
never consumes an event, and TickInput bits never change: recorded tapes must replay identically.

Gates: lint, unit (--changed, then full, including test_pad_glyph_art, test_kb_glyph_set,
test_live_input_pad_first and test_player_input), node tools/tests/run_scenarios.mjs (quest-1 keys scenarios and
replay_60s identical), release_compile, mutation on input_device.gd, rebind_model.gd and hint_rules.gd, and
cites. Play survival from the test menu with a pad, then with keys, and say whether the hints teach without
nagging.

REPORT and decisions: as in lane A's brief, under docs/day/<date>/ux-input/REPORT.md, with
`DECISION ux/input-<topic>` lines.
```

### Lane D: `ux-range-loc`

```text
# ux-range-loc: builder brief (week 2026-12-02..08, area 06 frontend-ux, lane D)

Branch `ux-range-loc` in a free slot under C:\Users\kazda\kiro\gtai-wt\, cut from main after the director's n36
merge. Fresh-worktree native setup as in the other briefs.

Read first:
- AGENTS.md, and STANDARDS.md section 11 (LOC-01 to LOC-08) and section 20 (Steam Deck text: 9 px, 12 px
  recommended).
- PLAN.md (C:\Users\kazda\kiro\gtai\docs\week\2026-12-01\06-frontend-ux\PLAN.md): sections 2, 3 (UX-11, UX-12,
  UX-13, UX-15), 4 and 5.
- docs/handheld/LEDGER.md section 6 (TextProbe method).
- evidence/n35/types/README.md and ttk.json.
- docs/day/2026-12-01/n36-testmenu/REPORT.md.
- The code: project/dev/range/*, project/features/quest/quest_text.gd, project/data/loc/en.po,
  tools/po_lint/README.md, tools/lint/lint.mjs, project/dev/handheld/*,
  project/features/hud/combat_overlays.gd.

Goal: strings on Loc with a lint gate; a range area 03 can read by machine; Rivet's vitals on the HUD; the
pad-only Deck walk of every page.

Items, in order:
1. Day 1, UX-12 first half:
   - core/loc/loc.gd: Loc.boot(), Loc.t(key, args), @joke, and !!KEY!! in debug builds;
   - Loc.boot() in boot/game.gd _ready (your only game.gd line; lane A edits that file from day 2);
   - remove TranslationServer.add_translation in dev/gauntlet/gauntlet_hud.gd, dev/gauntlet/gauntlet_pick_view.gd
     and dev/range/range.gd, and ask lane B (through the director) to drop the one in dev/test_menu/test_menu.gd;
   - tools/po_lint/po_lint.mjs report-only: it must list exactly the 51 missing static keys PLAN.md counts.
2. Day 2, UX-12 rest:
   - extract the 51 into en.po;
   - po-lint becomes a lint check: missing keys, WEAPON__<id> coverage, placeholders, the Plural-Forms whitelist,
     @joke base;
   - --fix sorts (the director runs it after merges).
3. Days 3-4, UX-11:
   - RangeLog (gtai.range-log/1, the exact shape in PLAN.md UX-11) plus its schema; --range-log=<abs.json>, save
     on exit and from the pause rows (lane B's PausePage.extra_rows);
   - range_plan.gd (--range-plan) with the example plan of the five robot counters;
   - the cross-check against evidence/n35/types/ttk.json: report residuals, explain any above 15 %;
   - glyph-aware hint line (lane C's ActionLabels); human-row plates clamped on screen;
   - send the schema to area 03 through the director by day 4.
4. Day 5, UX-13: hud_vitals.gd per owner call C4 (key hud_vitals, lands off), plus your mount line in
   features/hud/combat_overlays.gd. Grab a quest-1 still at 32 px/m first, confirming no player health shows
   today.
5. Days 6-7, UX-15:
   - legibility_walker.gd: stops for every page, the fit check and the --pseudo-loc arm;
   - project/tests/scenarios/scenario_menu_walk.gd, pad events only;
   - runs on deck, switch_handheld, 1920x1080 and 2560x1080;
   - re-run on the integrated tree on day 7.

Write set (only these): project/core/loc/** (new); project/features/quest/quest_text.gd; the one Loc.boot() line
in project/boot/game.gd; tools/po_lint/** and the po-lint hook in tools/lint/lint.mjs; project/data/loc/en.po
(the extraction); the add_translation removals in dev/gauntlet/gauntlet_hud.gd and gauntlet_pick_view.gd;
project/dev/range/** except the KNOWN_FLAGS line (lane A's); project/features/hud/hud_vitals.gd (new) and
project/features/hud/combat_overlays.gd (day 5); in project/data/tables/settings.json, only the `default` of
hud_vitals, in its flip commit; project/dev/handheld/**;
project/tests/scenarios/scenario_menu_walk.gd; your tests; docs/decisions.md (append).

Common rules: as in lane A's brief, with these paths: masters
C:\Users\kazda\kiro\gtai-masters\week-2026-12-01\ux-range-loc\, evidence/week-2026-12-01/ux-range-loc/. The range
stays dev only: boot, core and features never name a dev class (tools/lint/layers.mjs).

Gates: lint (21/21 once po-lint is in), node --test "tools/po_lint/*.test.mjs", unit (--changed, then full),
node tools/tests/run_scenarios.mjs (scenario_menu_walk green), release_compile, mutation on range_log.gd,
hud_vitals.gd and core/loc/loc.gd, and cites. Play the range with a pad, kill each robot with its counter, and
say whether the log matches what you saw on the plates.

REPORT and decisions: as in lane A's brief, under docs/day/<date>/ux-range-loc/REPORT.md, with
`DECISION ux/loc-<topic>`, `ux/range-<topic>` and `ux/hud-vitals` lines.
Include the legibility table per device row (text, font px, cap px, x-height px, verdict) and the
off-screen-control count per page and size.
```

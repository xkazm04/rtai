# Area 01 narrative-quests: week plan, 2026-12-02 to 2026-12-08

> **Director note (2026-12-01, cross-area resolution; see `../README.md`).**
> - **Loc infrastructure: one owner, 06.** UX-12 lands `Loc` (`project/core/loc/loc.gd`), the `@joke` overlay move and
>   `po-lint` on Day 1. NQ-10 shrinks to the narrative extractor only: `tools/loc/extract.mjs` (quest packages,
>   `prologue_lines.json`, `payphone_router.json`, the generated `en.po` block and `--check`). It builds on UX-12's
>   `Loc` from Day 2 and doesn't create a second `loc.gd` or `po_lint`.
> - The save v2 envelope (NQ-04) and 02's progress pair (CL-11) are separate stores. 01 owns `CampaignState` in the v2
>   save; 02 owns `profile/progress/*` under its SAV-06 deviation. Neither writes the other's keys.
> - The cyborg faction (C8) is an owner call before any design. Nothing cyborg-related is built this week.

Planner: area 01 (story, quests, missions, dialog). Written 2026-12-01 against `main` at `28ab137b1` (the n35 owner
verdict), with `int-n36` checked for overlap. The analysis was read-only. The only tools run were cheap Node ones:
`node tools/debt/debt.mjs --check` printed `debt-ratchet: ok`, plus `node tools/tests/test_map.mjs`.
Every figure below comes from a file or an evidence path named beside it.

Paths under `PoF/` are in the PoF repo, read-only from here: `PoF/` = `C:\Users\kazda\kiro\pof`. That repo holds
quest packages, voice bibles, the pitch and the quest council.

Terms used throughout:
- **Quest package:** a `gtai.quest/1` file. It holds the story: beats, verbs and lines. It is authored in PoF and
  copied verbatim to `project/quests/<id>/`.
- **Mission:** a package plus a stage row (where and how the fight happens) plus a floor.
- **Campaign:** an act's missions in order, plus the state they leave behind: story vars, unlocks, ghost acts and cash.

## 1. Summary

The five most valuable outcomes this week:

1. **The owner approves the act-1 story before anyone builds its content.**
   - Nothing beyond quest 1 exists for act 1. The pitch gives act 1 one table row
     (`PoF/games/gtai/pitch.md:47`).
   - The owner's 2026-11-20 brainstorm conflicts with approved canon in at least four places:
     - It wants the military to supply "their robot scientist". Kilohm is already in Don's crew
       (`PoF/games/gtai/pitch.md:73`, quest 1's `project/quests/collect-call/quest.json`).
     - It names a bride "Nursie". The cast has both a nurse, Juno Stitch, and a separate Nursie-9000.
     - It resolves the protected betrayer canon (`PoF/games/gtai/pitch.md:54`, `:284`).
     - It frames the cyborgs in a way that collides with STANDARDS LEG-08 (`STANDARDS.md:692`).
   - Lane N1 produces an act-1 outline of five missions with Don Fax as giver, including quest 1. The "Operation
     Dethrone" arc is the owner's own prologue line (`docs/decisions.md:1471`) and ends against King, whose
     three-phase fight already exists.
   - N1 also produces a dialog style guide with no franchise names in it, and eight owner calls. The verdict page
     goes up on D2.
2. **Missions become data on the stage every other mode already uses.**
   - Quest 1's world side is bespoke: 1,646 lines of stage code plus 2,075 of view under `project/boot/collect_call/`.
     It hardcodes Dock 9 (`project/boot/collect_call/collect_call_stage.gd:15`) and spawns only rifle contractors and
     Mertz (`project/features/combat/combat_arena.gd:71`, `:101`).
   - The prologue, the gauntlet, survival and King's fight all run on `ArenaStage` plus `ArenaHook`
     (`project/features/arena/arena_stage.gd:1`, `project/boot/prologue/prologue_encounter.gd:1`,
     `project/features/bosses/boss_hook.gd:1`). That stage fields the 12-kind roster through
     `ArenaSquad.spawn_member` (`project/features/combat/squad/arena_squad.gd:35`).
   - The week drives the existing `QuestSystem` on that stage through a generic `MissionWorld`. Encounter templates
     come from `data/tables/missions.json`: waves, push-through gates, a named target, grab or torch with an alarm,
     and a boss.
   - A draft vertical-slice mission proves it. Its mission-specific GDScript outside its dev bot must be 0 lines.
3. **The game continues after quest 1.**
   - Today `story.writes` and unlocks are recorded and then dropped (`project/features/quest/quest_package.gd:27`,
     `project/features/quest/quest_runner.gd:209`).
   - `acts_done` is a static empty array (`project/boot/collect_call/quest1_session.gd:30`).
   - The paid card offers only Quit (`project/boot/quest1_card.gd:98`), and Continue hides itself at the quest end
     (`project/boot/quest1_game.gd:90-93`).
   - The week adds a campaign state (story writes, unlocks, ghost acts, cash), a v2 save with a pure migration
     (SAV-04), and a quest 1, then hub, then mission 2 flow behind `--campaign`.
4. **Quest 1 plays as a mission on the new-game path.**
   - After the prologue, quest 1 introduces Don a second time ("Who is this?") and contradicts five prologue facts
     (`docs/day/2026-11-23/n25-path/REPORT.md`, table "The prologue's script vs quest 1's opening"). On 2026-11-23
     the owner left that rewrite for later (`docs/decisions.md:1517`).
   - 4 of quest 1's 23 lines contain literal "never says" tokens from the 2026-11-21 voice bibles. Three of them are
     Don's four lines (`PoF/games/gtai/voices/don-fax.md:26`, `PoF/games/gtai/voices/rivet.md:43-49`).
   - Picking up at the Toner Room (`--q1-opening=toner`) removes the duplicate introduction and two of those four
     lines without writing a single new line.
   - The week adds intro, PAID and SCRAPPED cards with stats, plus an optional retry from the beat.
5. **Narrative text gets keys, a lint and data-driven staging.**
   - `en.po` holds 44 keys, all gauntlet and survival, and only dev scenes load it
     (`project/dev/gauntlet/gauntlet_hud.gd:7`, `:38`). About 118 narrative and slice strings therefore resolve
     through English fallbacks.
   - `Loc.t()` is documented (`project/core/loc/README.md`) but has no code.
   - The week adds:
     - an extractor with a drift check;
     - the `Loc` entry point;
     - a voice-bible lint, starting from a baseline of 4 hits in quest 1 and 0 in the prologue;
     - dialog staging that generalises quest 1's four `line_hooks` (`project/data/tables/collect_call_stage.json:32`).

All five serve the owner's "gameplay first" rule. Every mission template is a combat delivery: a gang push, waves, a
named-target hunt, or a heist alarm. The owner's 2026-11-20 brainstorm asks for exactly this: a unique approach per
quest, combat-driven, with vehicles only as a complement.

## 2. Current state

### 2.1 What exists

| Piece | Where | Figures | Source |
|---|---|---|---|
| Quest runtime (F-12/F-12b) | `project/features/quest/` | 22 files, 1,989 LOC. It plays 14 verbs (go_to, deliver, steal, hijack, assassinate, kill, survive, defend, escort, evade, answer, meet, fight, sabotage). It has 6 fail rules, 8 bark event tags, 4 condition kinds and autosave points. It is deterministic and hashed for replay. | `project/data/tables/quest_rules.json`, `project/features/quest/README.md` |
| Quest 1 "Collect Call" | `project/quests/collect-call/quest.json` | Approved by the owner on 2026-11-02. It has 6 beats, 23 lines (9 with `when` conditions), 8 characters, 5 autosave points, a $1,500 reward, 5 unlocks and 3 story writes | the package's provenance `ownerNotes` |
| Quest 1 stage and view | `project/boot/collect_call/` (14 files) and `view/` (20 files) | 1,646 + 2,075 LOC. It is laid along one city street. Dock 9 sits on its real `dock_9` place only behind `--quest1-places`. The bot pays in 317 s with that flag off and 921 s with it on, because of a 348 s walk each way. | `docs/decisions.md:1330`, `:1336`, `:1352` |
| Prologue | `project/boot/prologue/` (4,060 LOC), `project/data/tables/prologue_lines.json` | The owner wrote its lines verbatim: 41 rows, 28 of them spoken. It runs on `ArenaStage` plus a `PrologueEncounter` hook, has checkpoints per beat and hands over into quest 1. The menu pilot reaches quest 1's first line after 161.27 s. | `docs/day/2026-11-22/n23-prologue/REPORT.md`, `docs/day/2026-11-23/n25-path/REPORT.md` |
| Saves | `project/core/save/`, `project/features/save/` | GTSV container with two rotating slots. `gtai.checkpoint/1` loads by re-simulating the input tape to the saved hash. `SaveMigrations.CURRENT = 1` with no steps, and one fixture, `project/tests/saves/v1.sav` | `project/core/save/save_migrations.gd:7-10` |
| Dialog presentation | `project/features/hud/hud_dialogue.gd`, `project/data/tables/portraits.json`, `project/features/bosses/boss_taunt.gd` | Busts for 11 speakers, including king, krump and servo. The boss taunt strip has no line source ("No boss line system exists yet", `boss_taunt.gd:8`). | as named |
| Bosses | `project/data/tables/bosses.json`, `docs/bosses/king.md` | Four rows: king (3 phases), king_gang, mulroney, servo. King is hosted only in the dev arena under `--boss=king`. A human-like bot downs him in 76.5-87 s with 0 deaths | `evidence/king/boss-numbers.json`, `project/data/tables/arena_stations/bosses.json` |
| General combat stage | `project/features/arena/`, `features/gauntlet`, `features/survival` | `ArenaStage` extends `CollectCallStage` and takes hooks. Enemies of any of the 12 `enemies.json` kinds spawn through `ArenaSquad.spawn_member`. `SurvivalYard.create` builds an authored floor with squad combat. | `project/features/survival/survival_yard.gd:15` |
| Design pipeline | `PoF/games/gtai/quest/` | A two-seat council, then a fuse page where the owner picks, then the director composes the package. It ships with guards for story, economy, lines and uniqueness. A seat answers in about 3 min. | `PoF/games/gtai/quest/README.md`, `PoF/games/gtai/quests/_council/20261102-act1-q1-r1/seats.json` |
| Act-1 economy band | `PoF/games/gtai/balance/quest-economy.json` (r2, provisional) | $500-2,500 per quest, heat at most 3, at most 60 enemies, at most 6 waves, 6-14 min | as named |

### 2.2 What is missing, ranked

1. **G1. There is no campaign layer, so the game ends after quest 1.**
   - Story writes and unlocks are dropped (`project/features/quest/quest_package.gd:27`,
     `project/features/quest/quest_runner.gd:209`).
   - Ghost locks read a static empty `acts_done` (`project/boot/collect_call/quest1_session.gd:30`).
   - A save holds exactly one quest checkpoint.
   - After "Paid." the only button is Quit (`project/boot/quest1_card.gd:98-102`), and the title then offers only
     Start, which replays the prologue (`project/boot/quest1_game.gd:90-93`).
2. **G2. There is no reusable mission stage, so a second mission costs another bespoke stage.**
   - The quest's encounters are a hardcoded constant (`project/boot/collect_call/collect_call_stage.gd:15`).
   - Death respawns Rivet at "The Toner Room" by name (`:274-279`).
   - The sabotage place is a constant (`project/boot/collect_call/collect_call_world.gd:12`, `:121`).
   - Objective hints switch on six beat ids (`project/boot/collect_call/objective_hint.gd:29`).
   - Ten place-name literals sit in four shipped files.
   - The quest stage spawns only `spawn_guard` contractors and `spawn_boss` Mertz. The roster, the bosses and the
     ghost powers live on `ArenaStage` hooks that no quest can drive.
3. **G3. The new-game path is incoherent, and quest 1's voice is stale.**
   - The five mismatches from the n25 table remain, and the owner deferred them (`docs/decisions.md:1517`).
   - 4 of 23 lines break the 2026-11-21 bibles: `fax-slow-motion` says "Kid", `fax-statistically` says
     "statistically", `fax-confirm-receipt` says "Confirm receipt", and `rivet-sorry-not-sorry` says "Sorry".
   - The Rivet bible calls every quest-1 Rivet line stale (`PoF/games/gtai/voices/rivet.md:49`).
   - PoF's prologue council logged the same conflict
     (`PoF/games/gtai/quests/_council/20261121-prologue-r1/NOTES.md:16`).
4. **G4. There is no act-1 story beyond quest 1, and the brainstorm is not reconciled with canon.** The pieces exist
   but are not connected:
   - King's fight;
   - the "Operation Dethrone" channel request;
   - Kilohm, whose first quest unlocks the car ghost (`PoF/games/gtai/pitch.md:73`). The owner's ghost order is
     Dent, Tonnage, Kerf, Ohm (`PoF/games/gtai/pitch.md:166`);
   - Krump "on the radio".

   The four conflicts listed in section 1 are open.
5. **G5. There is no localisation pipeline.**
   - `en.po` has 44 keys, and only the dev gauntlet (and, on `int-n36`, the dev test menu) loads it. `int-n36` adds
     51 more keys by hand (12 MENU, 34 RANGE, 5 SETTINGS).
   - 51 symbolic keys in shipped code (SLICE, PROLOGUE, HUD, SAVE), 37 quest-1 package keys and 30 prologue keys
     resolve only through fallbacks.
   - `Loc` does not exist, `tools/po_lint` is a stub (`tools/po_lint/README.md`), and the LOC-02 and LOC-06
     deviations have been open since 2026-11-02 (`docs/decisions.md:62`, `:83`).
6. **G6. Dialog is split, static and unvoiced.**
   - There are two line players: `QuestLinePlayer` and `PrologueLines`.
   - There are no staging steps for camera focus, walking, giving, travel or input locks. Quest 1's four
     `line_hooks` are the only primitive.
   - Barks exist only inside packages, and boss taunts have no source.
   - Voice is TEMP, and no more TTS is to be spent (`docs/decisions.md:169`). New lines are subtitles only.
7. **G7. Quest 1 does not feel like a mission.**
   - There is no intro framing, and the paid card shows neither stats nor a next step.
   - A death sends Rivet back to the Toner Room while Dock 9's waves keep running. This matches the approved package,
     but differs from the prologue's beat restart (`docs/decisions.md:1472`).
   - World labels are placeholder English (`docs/decisions.md:104`).

### 2.3 Constraints that shape the week

- **Debt ratchet.** These files are past the 200-line soft cap and must not grow, so split before adding:

  | File | Lines |
  |---|---|
  | `project/boot/quest1_game.gd` | 273 (277 on `int-n36`) |
  | `project/boot/collect_call/collect_call_stage.gd` | 286 |
  | `project/features/quest/quest_runner.gd` | 228 |
  | `project/boot/collect_call/quest1_session.gd` | 218 |
  | `project/features/quest/quest_objective.gd` | 206 |
  | `project/boot/launch_args.gd` | 268 (276 on `int-n36`) |

  See `tools/debt/README.md` for the metric. `collect_call_stage.gd` reaches 62 files and 185 test files, because it
  is the base of `ArenaStage` (`node tools/tests/test_map.mjs`). Treat it as frozen.
- **Flags.** Every shipped behaviour change goes behind a flag whose `=off` is the before, following the
  `--armed-run` model (`docs/decisions.md:1865`). Each new `KNOWN_FLAGS` line grows `launch_args.gd`, which is past
  the soft cap. This plan adds three shipped flags only: `--q1-opening`, `--campaign` and `--q1-retry`. Dev-only
  flags live in the dev entry's own `KNOWN_FLAGS`.
- **Pinned behaviour.** With every new flag off, the following must stay identical:
  - the quest-1 scenarios (`scenario_quest_collect_call`, `scenario_quest1_input`, `scenario_quest1_*`);
  - `scenario_prologue_handover`;
  - `scenario_autosave_*`;
  - the 60 s replay digest `cbeb734ff9b97c41`;
  - parity.
- **The PoF contract stays `gtai.quest/1` this week.** Combat delivery lives in a gtai-owned stage table keyed by the
  package's place words. This is how `gtai.questMarkers/1` already works (`docs/data-contracts.md:20`). No
  cross-repo schema bump.
- **Draft content never ships.** This covers draft packages and draft lines.
- **Legal.**
  - Franchise names (GTA, film titles) never appear in prompts, assets or game text (LEG-02, LEG-04;
    `STANDARDS.md:681-683`). The owner's "learn from San Andreas and Vice City" and "Kill Bill" become plain
    descriptions in the style guide.
  - The satire aims at institutions, never at protected groups (LEG-08).
- **Shared machine.** One Godot per lane. A full gate takes 30-40 min and the pre-commit hook about 12 min.
  Scenarios that measure wall-clock time pass as CONTENDED when the machine is busy.

## 3. Work items

Priority key: P1 must land, P2 should land, P3 is dropped first. Sizes are focused builder-hours; a builder day is
6-8 hours. Lanes are defined in section 4.

### NQ-01 Act-1 outline, style guide and canon reconciliation (design, owner-gated)

- **Lane, priority, size:** N1, P1, 10 h (7 h on D1-D2, 3 h after the verdict). Depends on nothing.
- **Why.** No act-1 content can be built before the owner approves it, and the 2026-11-20 brainstorm must be
  reconciled with approved canon first. This item is the owner's whole verdict page for the week.
- **Change.** Write docs only, under `docs/quests/`:
  - `docs/quests/act1/OUTLINE.md`:
    - A one-paragraph spine.
    - A mission table. Columns: id, working title, giver, offer device, area, templates, combat delivery,
      specialised rule (open or limited weapons, ghost power, temporary mission weapon), beats, new
      mechanic or weapon, reward (inside the act-1 band), hooks planted, car use, minutes, enemies and waves.
    - One page per mission: logline, why it is not filler, 3-7 beats, an over-expressive introduction for each new
      character, what the mission must not say, risks.
    - The starting proposal to develop. Offer alternatives, especially for M2-M4.

      | Mission | Giver | Area | Delivery | Notes |
      |---|---|---|---|---|
      | M1 Collect Call | Don | Dock 9 | Exists: sabotage, waves, Mertz | |
      | M2 Dethrone I | Don | King's toll street | Push through King's gang, hunt the toll collector, grab the tribute, hold out under the alarm | A temporary weapon from Brass |
      | M3 house call | Juno | A back-alley robot clinic | Wave defence protecting Juno and her patients | The romance hook |
      | M4 static | Kilohm | A crash-test scrapyard | Her experiment wakes Dent; his car seizures are the mission's weapon; cars are weapons, never chases | Unlocks Dent (`act_dent`), per `PoF/games/gtai/pitch.md:73`; Krump cuts into the radio at the end as first contact |
      | M5 Dethrone II | Don | King's palace district | A mass gang push, then the King fight that already exists | Human servants in livery flee; absurd, never imagery that reads as real-world slavery |

    - Optional jobs: Brass's favour (his approved line says "not today", so late act 1 or act 2), Krump's first
      "housekeeping" job, and Dent's own ghost quest (one per act, from his unlock).
  - `docs/quests/STYLE.md`:
    - The owner's dialog direction with no franchise names: introductions as over-the-top stunts, crises the world
      invents for itself, vulgar and irrational speakers pushed further by robot logic.
    - Joke targets per LEG-08.
    - Per-bible profanity registers and "never says" rows.
    - Line length for the subtitle box: at most 9 s on screen (`quest_rules.json` `line_max_s`), 3-4 rows.
    - Barks short enough to shout.
  - `docs/quests/act1/CANON.md`: every conflict with its sources, each mapped to an owner call (section 6):
    - the scientist (C6);
    - "Nursie" (C7);
    - the betrayer canon and the brainstorm's "all factions betray" (C1);
    - cyborgs against LEG-08 (C8);
    - the prologue's communicator channel against the payphone router (C5);
    - quest 1's opening (C2) and voice (C3);
    - King's act, which is protected canon in `PoF/games/gtai/voices/king.md` (C1);
    - the ghosts leaving before the final boss against the pitch's "every soul is used" in the finale. This one is
      for later and is not this week's call.
  - `docs/quests/act1/q1-opening.md`: variants A, B and C for quest 1's opening (C2), with the exact lines each
    variant shows or drops, and replacement-line slots for the four off-voice lines (C3).
  - After the verdict (D3-D4):
    - `docs/quests/act1/briefs/<mission>.md`, holding the PoF council's `--goal` and `--constraints` text per approved
      mission;
    - concept briefs for area 05 (new faces and places; Rivet's collar is rigid hazard plating, never cloth; enemies
      stay near Rivet's scale);
    - `docs/quests/act1/STORY-VARS.md`, listing act-1 `q_` variables and the protected canon for PoF's story guard.
- **Acceptance.**
  - The director publishes the verdict page from these docs on D2. It covers C1-C8, each with options, a
    recommendation and stills.
  - Each mission row fits the act-1 band.
  - Protected canon is broken 0 times: the betrayer, what the voices really are, CLEAN SWEEP, King's allegiance.
  - No mission depends on a car chase or a driving leg before M4.
  - `node tools/evidence/cites.mjs docs/quests/act1/OUTLINE.md` reports 0 MISSING.
- **Tests.** None (docs).
- **Risk.** The owner rejects the spine. The slice in NQ-09 is placeholder story on purpose, so it can be re-skinned
  through data and a new package.

### NQ-02 Quest 1 picks up at the Toner Room after the prologue (`--q1-opening=classic` or `toner`, default `classic`)

- **Lane, priority, size:** N2, P1, 6 h, lands on D1. Depends on nothing.
- **Why.** This is the first thing a new player meets after the prologue. Don's second "first call", "Who is this?",
  and two off-voice Don lines all disappear without writing any new line. It is the smallest coherent fix and the
  owner can judge it in one take.
- **Change.**
  - Split `project/features/quest/quest_runner.gd` first. Move `_release_lines`, `_hold_for_lines` and
    `_log_objective_changes` into `features/quest/quest_call_hold.gd` as a pure move, so the runner drops under
    200 lines.
  - Then add `QuestRunner.start_at(i)`. It emits `contract_started` once, never arms the barks of skipped beats, and
    logs the skip in the timeline.
  - `Quest1Session.open(..., opening)`: `toner` calls `start_at` with `b3-toner-room`'s index and sets heat to 0
    before tick 0. Move `_add_city` into `boot/collect_call/q1_city.gd` first so the session does not grow.
  - `Checkpoint` gains `opening`, and the replay log records it the way `ControlsReplay.record_cadence` records the
    cadence. Write the field only when it is not `classic`, so classic saves and tapes keep their bytes (the n24
    dash-state precedent).
  - `NewGamePath._handover` passes the flag. `--skip-prologue` and the embedded runners stay classic.
  - Add one `KNOWN_FLAGS` line, with `--accept-regression` or room freed by area 09.
- **Acceptance.** With `toner`:
  - The new-game pilot (`node tools/dev/run.mjs newgame_pilot --bot --seed=7`) shows 0 quest-1 lines between the
    prologue end card and b3. Classic shows 7: 3 in b1 and 4 in b2.
  - `rivet-who-is-this` is shown 0 times (classic 1).
  - Off-voice lines on the path to Dock 9 drop from 2 to 0.
  - Continue from the `prologue-handover` autosave resumes at b3 with the same state hash.

  With `classic`, every pinned run in section 2.3 is unchanged.
- **Tests.**
  - `test_quest_runner_start_at.gd`: skipped barks never fire; autosave points before the start do not fire.
  - `test_checkpoint.gd`: old files read as classic.
  - A new `scenario_q1_opening.gd` with two identical runs and one planted fault: `start_at` arms b1's barks, so
    `rivet-my-hands` fires, and the scenario catches it.
- **Risk and rollback.** Save and replay compatibility: an absent field means classic. Rollback is the flag off.
  The default flips only on C2=A plus the bars above.

### NQ-03 Mission cards: intro, PAID with stats, SCRAPPED with reason (`--campaign=off`, `cards` or `on`, default `off`)

- **Lane, priority, size:** N2, P1, 7 h. Depends on NQ-10a (keys) and on the `quest1_game.gd` split.
- **Why.** Framing is most of what "a mission, not a test scene" means. The cards are the game's own memo paper
  with a stamp: the spike's "passed/scrapped stamp" (`docs/decisions.md:65`), never GTA trade dress.
- **Change.**
  - `features/campaign/mission_card.gd` draws on the HUD's memo paper (`HudPaper`, `HudArt`):
    - an intro strip at `contract_started`: title, giver bust and first objective, 2.5 s, non-blocking;
    - a PAID card: time, kills, deaths with the tape bill, peak heat, cash;
    - a SCRAPPED card: the fail reason by code, then Retry or Quit.
  - `features/campaign/mission_stats.gd` counts from Events while the contract runs. It has no sim state.
  - `Events.contract_failed(id: StringName, reason: StringName)`: a row in `data/schemas/events.json`, a line in
    `core/events/events.gd`, and an emit in `QuestRunner._fail`. That makes 19 of the 40 signals.
  - Before hooking `_end` and the fail branch, move `_dev_rigs`, `_casts` and `_bind_live` out of
    `quest1_game.gd` into `boot/q1_casts.gd`.
  - Loc keys `MISSION__*`.
- **Acceptance.**
  - On a `--campaign=cards` bot run the replay hash equals `off`'s, because the cards are view-only.
  - PAID numbers equal the run's counters.
  - Each of the 5 fail codes renders its reason.
  - 0 unkeyed strings: the extractor sees every one.
  - Stills at 1920x1080 and 1280x800.
  - With `off`, `test_quest1_card.gd` is unchanged.
- **Tests.** `test_mission_card.gd`, `test_mission_stats.gd`.
- **Risk and rollback.** Area 06 restyles cards later; the flag goes `off`. The default flips to `cards` after the
  owner sees the take.

### NQ-04 Campaign state and the v2 save

- **Lane, priority, size:** N2, P1, 10 h. Depends on NQ-03 for the outcome counters. Interface with area 02 on cash
  and unlocks.
- **Why.** This closes G1. Without it no second mission can see that the first one happened.
- **Change.**
  - `features/campaign/campaign_state.gd` holds `done`, `vars`, `unlocks`, `acts_done` and `cash`. Ids only (DAT-04).
    `apply(outcome)` applies a finished contract's story writes, unlocks and cash. It converts to and from a
    validated dict.
  - `data/tables/campaign.json` plus a schema, `gtai.campaign/1`: act-1 missions in order, each with `requires`
    (story vars), `offer` (device, giver, place) and `status` (draft or approved).
  - Save body `gtai.campaign-save/1` = `{campaign, checkpoint or null, at: mission or hub}`.
  - `SaveMigrations.CURRENT = 2` with a pure v1 to v2 step: it wraps the bare checkpoint and infers `done` from its
    quest.
  - A new fixture `project/tests/saves/v2.sav`. `v1.sav` is never edited.
  - `meta.json` gains `mission`.
  - `Quest1Session` ghost locks read `acts_done` from the state.
- **Acceptance.**
  - After quest 1 is paid under `cards` or `on`: `vars` holds the package's 3 writes, `unlocks` has 5 entries, and
    `cash` is $1,500 minus the tape bill times deaths.
  - Save then load gives an equal state.
  - `v1.sav` migrates and resumes at b2 with the same hash.
  - The SAV-09 cold-path tests and `test_save_budget.gd` pass, with each slot under 256 KB.
  - `act_dent` in `acts_done` unlocks Dent.
- **Tests.** `test_campaign_state.gd`, `test_save_migration_v2.gd`, `test_gtsv_container.gd` with the v2 fixture, and
  `scenario_campaign_save.gd`.
- **Risk and rollback.** A save format cannot go behind a flag, so the before is proven by the v1 fixture and the
  autosave scenarios. No release save exists yet, so rollback is reverting the commit.

### NQ-05 Campaign flow: PAID, then hub, then offer, then mission (`--campaign=on`)

- **Lane, priority, size:** N2, P1, 8 h. Depends on NQ-04, on NQ-07's `MissionHost` API, and on NQ-09 (a stub
  mission works earlier).
- **Why.** This makes the week playable end to end.
- **Change.**
  - `boot/campaign/campaign_flow.gd`: the PAID card offers Continue, which shows the hub card
    (`features/campaign/hub_card.gd`: "The Toner Room", done missions, and offered jobs whose `requires` hold).
  - Start opens `MissionHost`. Its outcome is applied, the game autosaves at `hub`, and the hub comes back.
  - `NewGamePath.accept` and `resume` dispatch v2 bodies (prologue, collect-call, mission, hub). The title's Continue
    resumes at the hub.
  - This week the hub card stands in for the offer device. Ringing the payphone and the channel in the world (C5)
    comes later.
  - Draft missions are offered only in debug builds.
- **Acceptance.**
  - `scenario_campaign_flow.gd`, starting from a quest-1-done fixture: offer, then the bot plays the mission to PAID,
    then the writes are applied, then an autosave at `hub`, then Continue lands at the hub with both missions done.
  - Two runs are identical.
  - Planted fault: writes are not applied, so no offer appears. The scenario catches it.
  - With `--campaign=off`, paid still leads to Quit and Continue stays hidden.
- **Tests.** `test_campaign_flow.gd` for the offer rules, plus the scenario.
- **Risk and rollback.** The flag goes off. The default stays off this week: `on` needs an owner-approved mission 2
  package.

### NQ-06 Retry from the beat in quest 1 (`--q1-retry=respawn` or `checkpoint`, default `respawn`)

- **Lane, priority, size:** N2, P3, 6 h.
- **Why.** Dying in Dock 9 today means walking back from the Toner Room while the waves run on. The prologue already
  restarts the beat (`docs/decisions.md:1472`). This needs owner call C4.
- **Change.**
  - Add a WorldSystem after the stage, `boot/collect_call/q1_beat_retry.gd`. It watches `stage.deaths` the way
    `PrologueEncounter` does (`project/boot/prologue/prologue_encounter.gd:50`).
  - On a death in b4 or b5 it puts Rivet at the encounter's `retry_at`, a new optional key in
    `collect_call_stage.json` plus its schema. It restarts that encounter from its first wave and clears live
    hostiles. The tape bill stays.
  - If `WaveDirector` needs a `restart()`, that is one method in `features/combat/wave_director.gd`; tell area 03.
  - `collect_call_stage.gd` is untouched.
- **Acceptance.**
  - Back in control at Dock 9's entry within 90 ticks after the 1 s death beat. The before is the measured walk.
  - The wave counter is back at 1.
  - Two forced-death runs are identical.
  - With `respawn`, everything is byte-identical.
- **Tests.** `test_q1_beat_retry.gd` and a small forced-death scenario.
- **Risk.** It touches the busiest stage. Drop it first if the lane runs late.

### NQ-07 Mission framework core on `ArenaStage`

- **Lane, priority, size:** N3, P1, 12 h. Depends on nothing.
- **Why.** This closes G2. Every later mission becomes a row plus a package.
- **Change.**
  - `boot/missions/mission_session.gd` (`MissionSession`):
    - World plus `ArenaStage` on an authored floor from the row;
    - `GauntletCombat.install` plus the squad, as `SurvivalYard.create` does;
    - `QuestSystem` plus `MissionWorld`;
    - input tape and live input;
    - `checkpoint` and `resume`, like `Quest1Session`.
  - `boot/missions/mission_world.gd` (`MissionWorld extends QuestWorld`):
    - places (`gtai.questMarkers/1`) built from the row;
    - `start_encounter` and `encounter_cleared` dispatched to template hooks;
    - interact targets and named actors;
    - pay with the row's death bill.
  - `boot/missions/mission_host.gd` (`MissionHost`) does the view composition that `Quest1Game._begin` does:
    `CollectCallView`, rigs, `StageAudio` and cards. Its signal is `finished(outcome)`.
  - The `MissionStart` and `MissionOutcome` value types, so N2 never names N3's internals.
  - `features/missions/mission_table.gd`, `data/tables/missions.json` and `data/schemas/missions.schema.json`
    (`gtai.missions/1`). Props reuse the `arena_station` prop shape.
  - `features/missions/mission_hint.gd`: verb defaults plus per-beat overrides from the row. Quest 1 keeps
    `ObjectiveHint`.
  - `QuestWorld` gains a non-abstract `ally_tags()`, as decision line 89 did. `CollectCallView.bind` and `CastView`
    take `QuestWorld` (`project/boot/collect_call/view/collect_call_view.gd:55`,
    `project/boot/collect_call/view/cast_view.gd:39`).
  - The dev entry `project/dev/missions/mission_play.{gd,tscn}`. Its own `KNOWN_FLAGS` are `--mission`, `--bot`,
    `--seed` and `--result`, plus `RUN_TICKS`.
  - `project/dev/missions/mission_bot.gd`.
  - A fixture `project/tests/support/quests/mission_smoke/quest.json` with three beats: go_to, then fight, then
    sabotage.
  - Draft content rule: draft packages live in `project/dev/missions/quests/<id>/`, which is never exported. Rows with
    `status: draft` load only in debug builds.
- **Acceptance.**
  - The smoke package plays to SUCCEEDED headless twice, with an identical state hash and Events timeline.
  - The loader rejects a row with no encounter for a fight beat, naming the JSON path.
  - `node tools/dev/run.mjs mission_play --mission=mission_smoke --bot` prints
    `ok exit 0; SCRIPT ERROR 0; unknown arg 0`.
  - The pinned runs are unchanged.
- **Tests.** `test_mission_table.gd`, `test_mission_world.gd`, `test_mission_hint.gd`, and `scenario_mission_smoke.gd`
  with a planted fault: the encounter never starts.
- **Risk.** `ArenaStage` is shared with areas 02, 04 and 09; announce any change to its surface. Rollback: nothing
  ships it until NQ-05 is on.

### NQ-08 Encounter templates

- **Lane, priority, size:** N3, 13 h. Waves, push and interact are P1 (8 h). Target and boss are P2 (5 h). Depends on
  NQ-07.
- **Why.** The owner wants every quest fought differently. The templates are the reusable deliveries.
- **Change.** Add ArenaHooks under `features/missions/encounters/`, each driven by row data:
  - **waves:** a zone; waves of explicit rosters by `enemies.json` kind through `ArenaSquad.spawn_member`;
    `breather_s`; `max_alive` (default 16); optional `survive_s`.
  - **push:** ordered segments. Each spawns its roster on entry, and a gate prop blocks the next segment until this
    one is cleared. Gates sit mid-block, never on a zebra crossing unless the barricade closes the road.
  - **target:** a named fighter (`kind`, `hp_k`) with bodyguards. Below `flee_hp` it flees to an exit marker.
    Reaching the exit maps to `target_escapes`.
  - **interact:** grab, torch or plant at a point after the place's encounter is cleared. An `alarm` sets heat and
    starts a named encounter. A carried item slows Rivet by `carry_walk_k` until delivered.
  - **boss:** wraps `BossHook` and `BossFight` with a `bosses.json` id.

  Templates emit `wave_started` and `boss_engaged` through the arena, as today.
- **Acceptance.**
  - Each template has a planted fault that its tests catch:
    - a gate opens before its segment is cleared;
    - a wave starts during the breather;
    - the target never flees;
    - a grab is allowed before the encounter is cleared;
    - the boss's adds never spawn.
  - `scenario_mission_templates.gd` runs a five-row test mission twice, identically, in 60 s or less wall time
    headless.
- **Tests.** One `test_encounter_<template>.gd` per template, plus the scenario.
- **Risk.** Combat tuning from areas 03 and 04 moves outcomes. Scenarios assert order and completion, never
  absolute ticks across builds.

### NQ-09 Draft vertical-slice mission (dev only)

- **Lane, priority, size:** N3, P1, 12 h. Depends on NQ-08. Uses NQ-12 if it has merged.
- **Why.** It proves the framework and gives the owner a second mission to play and judge.
- **Change.** Working title "Dethrone I: Toll". The story is a placeholder until C1.
  - b1 `meet` at a Toner Room mini-floor, on the existing `basement_floor.png`. Brass hands over a temporary mission
    weapon; the proposal is the electro gun, a robot finisher.
  - b2 `fight` as a push through King's toll street: 3 segments of robot_thug, robot_gunner and shield_robot, dressed
    as King's gang if `GangPlan` applies cheaply.
  - b3 `assassinate` the toll collector, using the target template.
  - b4 `sabotage` as grabbing the tribute strongbox, which raises the alarm.
  - b5 `fight` as an alley hold of 3 waves.
  - b6 `evade` the heat, then answer the payphone.
  - 35-55 enemies in at most 6 waves.
  - At most 12 draft lines, written to STYLE.md, voice-linted with 0 hits, text only.
- **Acceptance.**
  - `scenario_mission_slice.gd`: the bot pays in at least 8 of 10 seeds. Two plays are identical. Two planted faults
    are caught.
  - Per-beat time, HP taken, deaths and kills by kind are recorded in the evidence file.
  - 0 lines of mission-specific GDScript outside `project/dev/missions/`, shown by a git diff stat in the report.
  - The builder plays it windowed, plus quest 1 and the gauntlet with `--pick-view`, and reports how it feels.
  - Three 32 px/m clips of 15-40 s: a gate opening under fire, the collector's flight and kill, and the alarm hold.
    Two 64 px/m stills. Raw `.avi` files are deleted after encoding.
- **Tests.** The scenario. Run `tools/mutate/mutate.mjs` on the push and interact templates and quote
  killed/(killed+survived).
- **Risk.** The placeholder story could be read as proposed canon, so the report and the page label it as a
  template test.

### NQ-10 Localisation pipeline: `Loc`, `en.po` extraction and drift check, po_lint

- **Lane, priority, size:** N4, P1, 8 h. NQ-10a lands on D1. Depends on nothing.
- **Why.** This closes G5. Every lane writes keys from D2 on, and the extractor keeps them honest.
- **Change.**
  - `project/core/loc/loc.gd` (`class_name Loc`):
    - `install()` registers `res://data/loc/en.po` once. It is called with one line from `Game._ready`.
    - `t(key, fallback)` applies the `@joke` overlay (LOC-06). The fallback remains only for dev drafts.
  - `QuestText.resolve` delegates to it, and `QuestText.title_key()` is added.
  - `tools/loc/extract.mjs` reads:
    - packages under `project/quests/*` (title, beat titles, lines, cast names);
    - `prologue_lines.json` row ids;
    - `payphone_router.json`;
    - `&"KEY", "English"` pairs in shipped GDScript.

    It rewrites a sorted generated block in `en.po` (with a DO NOT EDIT header and a hash) and keeps hand entries,
    such as `int-n36`'s 51. It never extracts `project/dev/**`. `--check` exits 1 on drift or on a used key with no
    entry.
  - Implement `tools/po_lint/`: a Plural-Forms whitelist, placeholder parity between a key and its `@joke`, and no
    `@joke` without a base.
  - Two lint checks in `tools/lint/lint.mjs`.
- **Acceptance.**
  - Lint `loc-extract` is green, and a planted unkeyed string fails.
  - `tr("QUEST__COLLECT_CALL__LINE__FAX_DOCK_BRIEF")` returns the package English (unit test).
  - The key count is reported: 44, plus the n36 hand keys, plus about 118 narrative and slice keys.
  - Quest and prologue scenarios are unchanged, because line timing reads the source text
    (`docs/decisions.md:65`).
  - The LOC-02 deviation at `docs/decisions.md:62` is re-checked with a decision line.
- **Tests.** `test_loc.gd`, `node --test "tools/loc/*.test.mjs" "tools/po_lint/*.test.mjs"`.
- **Risk.** Lanes adding keys conflict on `en.po`. Resolve by re-running the extractor, which is deterministic.

### NQ-11 Voice-bible lint over every line

- **Lane, priority, size:** N4, P2, 4 h. Depends on nothing.
- **Why.** The bibles carry machine-read "never says" rows. Gating them stops draft and council lines drifting
  off-voice. The baseline proves the lint bites.
- **Change.**
  - `tools/narrative/sync_voices.mjs --pof=<dir>` (run by hand) writes `tools/narrative/voice_rules.json`. Per
    speaker it records the "never says" literals, the profanity register, the bible path and sha256, and the PoF
    commit, under a DO NOT EDIT header.
  - `tools/narrative/voice_lint.mjs [--check]` scans packages, prologue lines, router lines, `dialog.json`,
    `barks.json` and dev draft packages. It takes an allowlist with reasons.
  - Lint check `voice-lint`.
- **Acceptance.**
  - It reports exactly the 4 known quest-1 hits, allowlisted with "owner-approved 2026-11-02; re-voice pending C3".
  - The prologue has 0 hits.
  - A planted draft Don line beginning "Kid," fails.
- **Tests.** `node --test "tools/narrative/*.test.mjs"`.

### NQ-12 Dialog staging (cutscene-lite)

- **Lane, priority, size:** N4, P2, 10 h. Depends on NQ-10. N3 needs its API by D4.
- **Why.** Missions need briefings that stage people and objects without code. This generalises quest 1's
  `line_hooks`: give Gloria, repair, whisper, cash under the phone.
- **Change.**
  - `data/tables/dialog.json` plus a schema, `gtai.dialog/1`. It holds `scenes` (id to steps) and non-package
    `lines` (id, speaker, key, text, draft).
  - `features/dialog/dialog_player.gd` runs steps on ticks:
    - `line`: a package or table line;
    - `wait_s`;
    - `focus`: a view-only camera request;
    - `walk`: an actor to a point;
    - `give`: a weapon into a temporary slot, returned at the contract's end;
    - `travel`: a fade plus a sim teleport on the step's tick;
    - `lock` and `unlock`.
  - `features/dialog/dialog_hook.gd` is an ArenaHook. It runs scenes on beat start, line start or arrival, and its
    state is in the replay hash.
  - Skip: interact during a mission scene line ends it, as the prologue's "Skip line [use]" does. The tape records it.
  - Quest 1's `line_hooks` stay as they are; porting them is later.
- **Acceptance.**
  - Unit tests per step.
  - The slice intro plays, and skips, identically on replay.
  - `travel` moves Rivet exactly once.
  - The validator rejects `lock` during an encounter.
- **Tests.** `test_dialog_player.gd`, `test_dialog_hook.gd`.

### NQ-13 Boss taunts and gang barks (text, view only)

- **Lane, priority, size:** N4, P3, 6 h.
- **Why.** The owner's dialog direction lives in the fight as much as in cutscenes. The King strip exists but has
  nothing to say.
- **Change.**
  - `data/tables/barks.json` plus a schema, `gtai.barks/1`. Sets per speaker kind (king, king_gang, contractor, cop).
    Each set has `on` (an event tag from the quest-rules vocabulary, a boss phase or a tell), lines (key, text,
    draft) and `cooldown_s`. A global budget allows 1 bark per 4 s.
  - `features/dialog/bark_feed.gd` listens to Events. It picks lines by `hash(tick, actor)`, with no RNG stream. It
    fills `BossTaunt.words` or a world strip.
- **Acceptance.**
  - Under `--boss=king`: one taunt at each phase change and each decree tell, at most 1 per 4 s and 2 rows, with
    King's "never says I" respected.
  - Slice gang barks never stack.
  - No digest moves.
- **Tests.** `test_bark_feed.gd`.

### NQ-14 Mission 2 package through the PoF council (director-run, stretch)

- **Lane, priority, size:** director plus N1, P2, 2 h of builder time.
- **Change.**
  1. After C1 and C3, run
     `node games/gtai/quest/council.mjs brief --act act1 --goal "<approved M2>" --constraints "<template, place, must-not-say>"`
     in the PoF repo.
  2. Then `run`, `assess` and `render`.
  3. The owner picks on the fuse page.
  4. The director composes the package, then runs `council.mjs check`.
  5. Copy it to `project/quests/<id>/`.
  6. N3 binds its places in `missions.json`.
- **Acceptance.** `QuestLoader` reports 0 errors against the slice stage. The voice lint reports 0 new hits. The
  slice row moves from the draft package to the approved one.

### NQ-15 Integration take and the week's verdict (director)

- **Priority:** P1.
- **Change.**
  1. On D6-D7, merge N4, then N3, then N2 onto the integration branch.
  2. Run `node tools/gate/run.mjs --rev=HEAD --reels`.
  3. Film two runs:
     - new game, prologue, the Toner Room (`toner`), quest 1, PAID, hub, slice, PAID (debug build, `--campaign=on`);
     - quest 1 `classic` for comparison.
  4. Publish the verdict page: each proposed flag flip with its bar, and the calls still open.
- **Acceptance.** The gate passes. Every flag's `off` reproduces the before (section 2.3).

## 4. Schedule

### 4.1 Lanes and write sets

One worktree per lane. Base: `main` after the n36 merge (`int-n36` touches `quest1_game.gd`, `launch_args.gd`,
`en.po` and prologue files). Lanes stage per path and never edit outside their own set.

| Lane | Items | Writes (owns) | Shared, sequenced |
|---|---|---|---|
| **N1 story** (docs only) | NQ-01, NQ-14 support | `docs/quests/**` | none |
| **N2 campaign** | NQ-02, 03, 04, 05, 06 | `project/features/campaign/**`, `project/boot/campaign/**`, `project/boot/quest1_game.gd` (net-zero after the split), `project/boot/q1_casts.gd`, `project/boot/new_game_path.gd`, `project/boot/collect_call/{quest1_session,quest1_autosave}.gd`, new `project/boot/collect_call/q1_*.gd`, `project/features/quest/{quest_runner,quest_call_hold,quest_package}.gd`, `project/features/save/checkpoint*.gd`, `project/core/save/save_migrations.gd`, `project/tests/saves/v2.sav`, `project/data/tables/campaign.json` plus its schema, tests `test_campaign_*`, `test_q1_*`, `scenario_campaign_*`, `scenario_q1_*` | `project/boot/launch_args.gd` (3 lines), `project/core/events/events.gd` plus `project/data/schemas/events.json` (`contract_failed`), `project/data/tables/collect_call_stage.json` (`retry_at`, NQ-06 only), `project/data/loc/en.po` (regenerate) |
| **N3 missions** | NQ-07, 08, 09 | `project/features/missions/**` (except `payphone_router.gd`), `project/boot/missions/**`, `project/dev/missions/**`, `project/data/tables/missions.json` plus its schema, `project/tests/support/quests/mission_smoke/`, tests `test_mission_*`, `test_encounter_*`, `scenario_mission_*` | `project/features/quest/quest_world.gd` (+1 method), `project/boot/collect_call/view/{collect_call_view,cast_view}.gd` (port type only), `project/data/tables/bosses.json` (append a row at most, tell area 03), `project/data/loc/en.po` (regenerate) |
| **N4 dialog** | NQ-10, 11, 12, 13 | `project/core/loc/**`, `project/features/dialog/**`, `project/features/quest/{quest_text,quest_line_player}.gd`, `project/data/tables/{dialog,barks}.json` plus schemas, `project/data/loc/en.po`, `tools/loc/**`, `tools/po_lint/**`, `tools/narrative/**`, tests `test_loc*`, `test_dialog_*`, `test_bark_*` | `project/boot/game.gd` (1 line), `tools/lint/lint.mjs` (2 checks) |

Never edited this week by this area:
- `project/boot/collect_call/collect_call_stage.gd`;
- `project/boot/quest1_card.gd` (area 06);
- `project/features/combat/**` and `project/features/arena/**`, except one announced `WaveDirector` method;
- `project/features/hud/**` (area 06);
- the prologue's files.

### 4.2 Day by day

| Day | N1 story | N2 campaign | N3 missions | N4 dialog | Director and owner |
|---|---|---|---|---|---|
| D1 Wed 12-02 | Drafts OUTLINE, STYLE, CANON and `q1-opening.md` | **NQ-02 lands:** the runner split, `start_at`, `--q1-opening=toner`, the scenario | NQ-07a: the `QuestWorld` widening (lands); `MissionWorld` and `MissionSession` play the smoke package headless | **NQ-10a lands:** extractor, `Loc`, `title_key`, `en.po` regenerated | Spawns the lanes. In the evening merges NQ-10a, the `QuestWorld` change and NQ-02 (flag off). |
| D2 Thu 12-03 | Finalises the docs, the Dent ghost-quest outline and the cyborg options memo; hands over the verdict-page content | NQ-03 cards; a take of the handover, classic against toner, for the page | NQ-07b: dev entry, bot, `MissionHint`, the `missions.json` schema; a `MissionHost`/`MissionStart`/`MissionOutcome` stub for N2 | NQ-10b po_lint and lint wiring; NQ-11 voice lint | **Publishes the owner verdict page, C1-C8, with stills.** |
| D3 Fri 12-04 | Per-mission council briefs, concept briefs for area 05 | NQ-04: campaign state, `campaign.json`, applying writes | NQ-08a: waves, push, interact | NQ-12a: `dialog.json`, `DialogPlayer` (line, wait, focus, give) | Records the owner's verdict. Flips `--q1-opening` if C2=A and the bars hold. Starts the NQ-14 council if C1 and C3 allow. |
| D4 Sat 12-05 | Reviews the council lines against the bibles and STYLE | NQ-04: v2 save, migration, fixtures; then NQ-06 if there is time | NQ-08b: target and boss; the slice floor data | NQ-12b: walk, travel, lock, skip, `DialogHook`; **merge** | Merges the dialog API. The owner picks on the fuse page, if a council ran. |
| D5 Sun 12-06 | `STORY-VARS.md` | NQ-05 flow against the `MissionHost` stub | NQ-09 slice: row, draft package, bot, scenario | NQ-13 taunts and barks | |
| D6 Mon 12-07 | The week's verdict content: what to play and what changed | NQ-05 with the real slice; `scenario_campaign_flow` | NQ-09: takes, numbers, feel, mutation | Dialog and barks in the slice; regenerates `en.po` after merges | Integration branch: N4, then N3, then N2; full gate |
| D7 Tue 12-08 | | Gate fixes, REPORT | Gate fixes, REPORT | Gate fixes, REPORT | `--reels` gate, films, the week's verdict page |

**Day 1 lands three small, verifiable things:**
- NQ-02, shown by a scenario plus the pilot numbers;
- NQ-10a, shown by the lint check plus a unit test;
- the `QuestWorld` widening, shown by unchanged quest-1 scenarios.

If capacity is short, drop items in this order: NQ-13, NQ-06, NQ-08's target and boss templates, NQ-12. NQ-09
then uses plain package lines.

## 5. Cross-area interfaces

| Area | 01 needs | 01 gives | Files both may touch, and the order |
|---|---|---|---|
| 02 core-loop-economy | What cash and unlocks mean (`weapon:*`, `safehouse:*`, `system:*` ids); the hub shop, later. `GauntletCombat.install` and `GauntletRun` stay stable. | `CampaignState.cash` and `unlocks` as the persisted values; the `MissionOutcome` reward fields; the v2 save envelope with an `economy` key for 02 to own | `project/features/economy/wallet.gd`, `project/core/save/*` (01 lands v2 on D4; 02 adds its key after), `features/gauntlet/gauntlet_combat.gd` (02's) |
| 03 combat-balance | Enemy rows and the King rows stay usable; the temporary mission weapon stays a strong counter against robots, as the n35 verdict asks (`docs/decisions.md:1866`); the electro gun or shotgun row is `enabled` for an explicit loadout | Mission rosters and act-1 enemy budgets (at most 60 enemies, 6 waves); the slice's per-beat HP-taken numbers as a balance probe | `project/data/tables/bosses.json` and `enemies.json` (01 appends a row at most), `project/features/combat/wave_director.gd` (one method, NQ-06) |
| 04 ai | `ArenaSquad.spawn_member`, `GuardRouteMap` and squad behaviour on authored mission floors; a fleeing named target | Authored floors and gates as new routing cases; the target template's flee behaviour | `project/features/combat/squad/*` (04's; 01 calls them, never edits) |
| 05 graphics-art | Dressing for mission floors (toll street, clinic, scrapyard, palace) and for King's gang on squad robots; act-1 concept rounds after C1 (an Opus director with Codex image_gen) | Concept briefs (NQ-01), new speakers for `portraits.json`, card layouts on the memo paper | `project/data/tables/portraits.json` (05 adds rows), `project/boot/collect_call/view/*` (01 changes a port type only, on D1) |
| 06 frontend-ux | The test-mode menu (`project/dev/test_menu/`, on branch `n36-testmenu`, not yet on `main`) gets a Missions row through `TestModeLaunch`; settings for subtitles and dialog later | `MissionHost` as a launchable mode; mission cards to restyle; Loc keys through the extractor | `project/boot/quest1_card.gd` and `project/features/hud/**` (06 only), `project/data/loc/en.po` (both; regenerate) |
| 07 vehicles-city | City places for act-1 areas (`project/data/tables/places.json`); a car leg or a travel answer before Dock 9 moves to its real place (`docs/decisions.md:1352`); parked cars for Dent's mission | The `travel` scene step (a fade plus a teleport) as an alternative to a drive; mission rows that can target a city place | `project/data/tables/places.json`, `collect_call_city.json` |
| 08 performance | Budgets for `max_alive` on mission floors | The slice as a profiling scene (`node tools/dev/run.mjs mission_play --mission=<id> --bot`) | none |
| 09 code-health | Room in `launch_args.gd` (flag retirement) and in `tools/lint/lint.mjs`; no restructuring of `boot/collect_call/`, `features/quest/` or `ArenaStage` this week | Shrinks: `quest_runner.gd` drops under 200 lines; `quest1_game.gd` and `quest1_session.gd` lose lines; new dev entries are named functionally (`project/dev/missions/`) | `project/boot/launch_args.gd`, `tools/lint/lint.mjs`, `tools/debt/baseline.json` (tighten after the splits) |
| 10 audio-feel | Stingers for PAID and SCRAPPED, mission music, boss music inside missions | `contract_started`, `contract_completed` and the new `contract_failed` Events; text-only barks for 10 to voice later | `project/data/schemas/events.json`, `project/core/events/events.gd` (01 adds one signal on D2) |

Every area appends to `docs/decisions.md`. The director keeps every line on add/add conflicts. `en.po` is always
resolved by running `node tools/loc/extract.mjs`.

## 6. Calls for the owner

All eight go on the D2 verdict page. Until the owner answers, only placeholder or draft work proceeds, and nothing
turns on by default.

- **C1. The act-1 outline: Don Fax's questline with "Operation Dethrone" against King.** Needed by D3.
  - A. Five missions (M1 Collect Call, M2 Dethrone I, M3 Juno's house call, M4 Kilohm's static unlocking Dent with
    Krump's first radio contact, M5 Dethrone II with King's fight). Optional: Brass's favour, Krump's first job,
    Dent's ghost quest. This confirms King as act 1's antagonist (protected canon) and the brainstorm's "all factions
    betray" as the plan for the late acts (the protected betrayer variable). **Recommended.** It uses only approved
    faces and an existing boss, and it matches the economy band.
  - B. A compact three missions: M1, M2, M5.
  - C. Five missions plus the pitch's act-1 side givers (Lady Cathode, Sister Suction).
- **C2. Quest 1's opening after the prologue.** Needed by D3.
  - A. Pick up at the Toner Room and skip b1-b2 (`--q1-opening=toner`). **Recommended.** It needs no new lines, and
    the double introduction and two off-voice lines are gone.
  - B. Rewrite b1-b2 and keep the dumpster and payphone lessons, with Don saying "we talked".
  - C. Keep the opening as it is.
- **C3. Who writes act-1 lines and the re-voice of quest 1's four off-voice lines plus its stale Rivet lines.**
  Needed by D3.
  - A. The PoF council drafts and the owner picks and edits on the fuse page, as for quest 1. **Recommended.**
  - B. The owner writes the key lines, as for the prologue, and the council fills in barks.
  - C. Builders draft against the bibles and the owner edits on a verdict page.
- **C4. What a death in a mission does.** Needed by D4.
  - A. Restart the beat at its entry with fresh waves; the tape bill still applies (the prologue's model, and
    `--q1-retry=checkpoint` for quest 1). **Recommended.**
  - B. Wake at the Toner Room with Juno's tape bill (quest 1 as approved).
  - C. A SCRAPPED card, then retry from the last checkpoint.
- **C5. How jobs reach Rivet.** Needed by D4.
  - A. Payphones (Don and Patch, with the heat rule) plus the prologue's communicator channel for Krump and Operation
    Dethrone. **Recommended.** It keeps quest 1's lesson and gives Krump his radio.
  - B. The channel replaces payphones after quest 1.
  - C. Payphones only.
- **C6. The robot scientist from the brainstorm against Kilohm in Don's crew.** Needed by D4.
  - A. Kilohm stays in Don's crew. Krump's payment for his first job is military money and equipment for her lab. She
    does not know what the army wants, and the later military betrayal steals her research. **Recommended.** No new
    character is needed, and the betrayal gets a face.
  - B. A new military robot scientist.
  - C. Kilohm openly joins the military side.
- **C7. Who "Nursie" is.** Needed before any act-1 Juno brief.
  - A. Juno Stitch: "Nursie" is a nickname, and her real name is revealed at the wedding. Her approved line promises
    exactly that. **Recommended.**
  - B. Nursie-9000, the pitch's gig-economy side boss.
  - C. A new character.
- **C8. The cyborg faction's tone and content-rating risk.** Needed before any cyborg design; nothing is built this
  month either way.
  - The brainstorm frames the cyborgs as a parody of a protected group and ends their arc in a city-wide
    extermination. That conflicts with LEG-08 (`STANDARDS.md:692`) and carries store-review, press and regional
    risk.
  - A. Keep the story function, re-framed:
    - an outsider faction made by a military-corporate "hybrid workforce" programme that both sides disown;
    - the other factions' bigotry is the joke, not the cyborgs;
    - their double-cross stays;
    - the revenge arc is a war on their militia and leadership, not the extermination of a people.

    **Recommended.**
  - B. Keep the brainstorm's framing, but only after a written LEG-08 deviation, counsel's review and the
    Mature-content survey are done.
  - C. Cut the faction or defer it until after launch.

## 7. Out of scope / later

- Any cyborg content, and the late-act betrayals and the wedding massacre. These become story-graph notes only, in
  `STORY-VARS.md`.
- Acts 2-4; ghost quests other than Dent's outline.
- The tension between "the ghosts leave before the final boss" and "every soul is used" in the finale.
- Porting quest 1's stage onto the mission framework. This is for week 2, once NQ-07 to NQ-09 pass their bars; until
  then quest 1 keeps its stage, its pinned runs and `ObjectiveHint`.
- Unifying `PrologueLines` with `DialogPlayer`.
- Skipping quest-1 lines. That needs an input bit and a call from areas 06 and 09.
- Voice: TTS spend is stopped (`docs/decisions.md:169`), and the PoF voice room comes later.
- The `@joke` profanity split (the LOC-06 re-check at Phase 3), pseudo-localisation (LOC-05) and other locales.
- A free-roam hub on the city between missions, and in-world payphone or channel offers.
- Making Dock 9 the default real place, which waits on area 07's travel answer.
- The Toner Room's interior art and replacing world labels (area 05).
- Mission select, replay and New Game+ (STANDARDS open question 10).
- Branching dialogue choices.

## 8. Builder briefs

### 8.0 Rules for every lane (paste with each brief)

```text
REPO LAW (binding: AGENTS.md, STANDARDS.md)
- Work only in your own worktree and branch, cut from the base the director names (main after the n36 merge).
  Stage per path; no git add -A / . / -u, no git stash, no reset --hard, no amend or rebase.
  Commit each task as it lands. Never skip the pre-commit hook (about 12 min); batch commits accordingly.
- A fresh worktree lacks the native DLLs: copy native/godot-cpp from an existing worktree and build with scons
  (`cd native && scons platform=windows arch=x86_64 target=template_debug`). Never copy old DLLs.
  Then run `--import` once through the tools.
- Godot runs only through the repo tools (tools/dev/run.mjs, tools/tests/*, tools/film/film.mjs, tools/gate/run.mjs).
  Windows open on the secondary screen (--position 0,1440). One Godot per lane. On `mem-budget: waiting`, wait and
  note the minutes.
- Tests write scratch only through TestTmp.dir("<sub>"); never touch the real user://profile.
  If the director gives the lane an APPDATA folder, export it before every Godot run.
- Debt: a .gd file over 200 lines must not grow. Split first, as a pure move, then add.
  Check with `node tools/debt/debt.mjs --check`.
  GDScript is fully typed, about 200 LOC per file (hard stop 300), functions of 40 lines or fewer,
  at most 5 parameters, Log not print, Loc keys not literals, no global RNG.
- Every behaviour change goes behind a flag whose =off is the before, and the pinned runs must stay identical with
  it off: quest-1 scenarios, scenario_prologue_handover, scenario_autosave_*, the 60 s replay cbeb734ff9b97c41,
  parity. If a change moves any of them with its flag off, stop and report.
- Draft content (lines, packages) never ships: it lives under project/dev/missions/, marked
  status "planned" / draft: true, and only debug builds load it.
- No franchise names (GTA, film titles) in prompts, assets or game text. Satire aims at institutions, never at
  protected groups. Rivet's collar is rigid hazard plating, never cloth.
- Takes: films and stills go to C:\Users\kazda\kiro\gtai-masters\w49\narrative\<lane>\.
  Delete raw .avi right after encoding.
- Owner cards are for gameplay, scope, balance numbers and design only. Colour, line weight and small FX values
  are the director's.
- Before you report: play res://boot/quest1.tscn, then res://dev/gauntlet/gauntlet.tscn -- --pick-view, then your
  own scene, and write how it FEELS.
- Need a file outside your write set? Write a NEED line in the report and continue with what you can.

GATES (run before every report, in this order)
  node tools/lint/lint.mjs
  node tools/tests/run_unit.mjs --changed        (then --select=<basenames>; --failed after a red run)
  node tools/tests/run_scenarios.mjs --only=<the scenarios you touched or added>
  node tools/debt/debt.mjs --check
  node tools/gate/run.mjs --rev=HEAD             (once per day at most, on a commit; about 30-40 min)
  node tools/mutate/mutate.mjs --file=<new rule file> --max=30
        (commit first; quote killed/(killed+survived))
  node tools/evidence/cites.mjs <your REPORT.md>  (0 MISSING)

REPORT.md (docs/week/2026-12-01/01-narrative-quests/<lane>/REPORT.md)
  Header: branch, base, commits, the gate line with its result.
  Then these sections:
  - What works: a table of item / evidence path / number.
  - Feel: what you played and how it felt.
  - What does not.
  - What blocked or slowed you (minutes).
  - Calls for the owner: gameplay and design only.
  - Merge notes: every shared file touched.
  - Next steps.

docs/decisions.md lines (append only, one per decision):
  - [YYYY-MM-DD] DECISION <area/topic>: what was chosen, why, what was rejected.
  - [YYYY-MM-DD] DEVIATION <RULE-ID>: what, why, re-check trigger, who.
```

### 8.1 Lane N1 story (docs only)

```text
GOAL: give the owner an act-1 story to approve on D2, and turn the approved parts into council and concept
briefs on D3-D4. You write Markdown only, under docs/quests/. No code, no data, no tests.

READ FIRST
- PoF/games/gtai/pitch.md (sections 2-6; :47 act 1, :54 betrayal, :73 Kilohm and the car ghost, :166 ghost order)
- PoF/games/gtai/voices/*.md (every "Never says" row)
- PoF/games/gtai/balance/quest-economy.json (act1 band)
- project/quests/collect-call/quest.json
- project/data/tables/prologue_lines.json (the owner's own lines)
- docs/day/2026-11-23/n25-path/REPORT.md (prologue vs quest 1 table)
- docs/bosses/king.md, docs/decisions.md:1470-1478 and :1517
- this PLAN's sections 1, 2, 6
The owner's 2026-11-20 brainstorm is quoted in your task message from the director.

WRITE SET: docs/quests/** only.

D1-D2 DELIVERABLES
1. docs/quests/act1/OUTLINE.md
   - A spine paragraph.
   - The mission table. Columns: id, title, giver, offer device, area, templates, combat delivery, specialised
     rule, beats, new mechanic/weapon, reward, hooks, car use, minutes, enemies/waves.
   - One page per mission.
   - Start from PLAN NQ-01's M1-M5 and give alternatives for M2-M4.
   - Every mission is combat-first, with a unique area and a delivery different from its neighbours.
   - No car chase or driving leg before M4.
   - Rewards and sizes fit act1: $500-2,500, at most 60 enemies, at most 6 waves, 6-14 min.
2. docs/quests/STYLE.md
   - The owner's dialog direction with no franchise names: introductions as stunts, invented crises, vulgar and
     irrational speakers pushed further by robot logic.
   - Joke targets per LEG-08.
   - Per-bible registers and "never says" rows.
   - At most 9 s per line on screen, 3-4 subtitle rows; barks short enough to shout.
3. docs/quests/act1/CANON.md: every conflict with its sources, mapped to calls C1-C8.
4. docs/quests/act1/q1-opening.md: variants A, B and C, with the exact lines shown or dropped, and slots for
   the four off-voice lines.
5. A Dent ghost-quest outline: one optional quest from his unlock, about his background and the bond,
   rewarding an ability upgrade.
6. A cyborg options memo: C8's three options with their risks. No characters, no lines.
7. A list of stills for the verdict page, by path, plus the takes lane N2 films on D2.
Hand items 1-7 to the director by D2 noon.

D3-D4 (after the owner's picks)
- docs/quests/act1/briefs/<mission>.md: the --goal and --constraints text for PoF's
  `council.mjs brief`, per approved mission.
- Concept briefs for area 05: who, role, silhouette constraints, scale near Rivet's.
- Review the council's lines against the bibles and STYLE.md.

D5-D6
- docs/quests/act1/STORY-VARS.md: act-1 q_ variables; protected canon (betrayer, what the voices are,
  CLEAN SWEEP, King's allegiance).
- The week's "what to play" note for the verdict page.

ACCEPTANCE
- 0 protected-canon breaks.
- Every row fits the act1 band.
- `node tools/evidence/cites.mjs docs/quests/act1/OUTLINE.md` reports 0 MISSING.
- No franchise name in any file.

GATES: cites only; `node tools/lint/lint.mjs` if the hook asks.
REPORT: the docs written, the calls each one feeds, open questions.
DECISIONS: none. The director records the owner's verdict as one line.
```

### 8.2 Lane N2 campaign

```text
GOAL, in order:
- NQ-02: quest 1 picks up at the Toner Room after the prologue.
- NQ-03: mission cards.
- NQ-04: campaign state and v2 save.
- NQ-05: campaign flow.
- NQ-06 (P3): retry from the beat.
Make quest 1 feel like a mission and let the game continue after it, all behind flags.

READ FIRST
- project/boot/quest1_game.gd, project/boot/new_game_path.gd
- project/boot/collect_call/quest1_session.gd, quest1_autosave.gd
- project/features/quest/quest_runner.gd, quest_package.gd
- project/features/save/checkpoint.gd, autosave_points.gd
- project/core/save/*
- project/tests/saves/README.md
- project/boot/quest1_card.gd (read only: it is area 06's)
- docs/decisions.md:84, :100, :1517, :1865 (the flag model)
- docs/day/2026-11-23/n25-path/REPORT.md

WRITE SET
- project/features/campaign/**, project/boot/campaign/**
- project/boot/quest1_game.gd (net-zero vs baseline after the split), project/boot/q1_casts.gd
- project/boot/new_game_path.gd
- project/boot/collect_call/quest1_session.gd, quest1_autosave.gd, and new project/boot/collect_call/q1_*.gd
- project/features/quest/quest_runner.gd, quest_package.gd, and new quest_call_hold.gd
- project/features/save/checkpoint.gd, checkpoint_slot.gd
- project/core/save/save_migrations.gd, project/tests/saves/v2.sav (new; never edit v1.sav)
- project/data/tables/campaign.json and project/data/schemas/campaign.schema.json
- project/boot/launch_args.gd: three KNOWN_FLAGS lines only
- project/core/events/events.gd and project/data/schemas/events.json: contract_failed only
- project/data/tables/collect_call_stage.json and its schema: retry_at only, for NQ-06
- tests: test_campaign_*, test_q1_*, test_mission_card*, test_mission_stats*, scenario_campaign_*, scenario_q1_*
- project/data/loc/en.po: regenerate only, with node tools/loc/extract.mjs
NOT YOURS: collect_call_stage.gd, quest1_card.gd, features/hud/**, features/combat/**, features/arena/**.

FLAGS (shipped; default first = the before)
  --q1-opening=classic|toner     --campaign=off|cards|on     --q1-retry=respawn|checkpoint

ITEMS AND ACCEPTANCE: PLAN section 3, NQ-02 to NQ-06. Key bars:
- NQ-02 (D1)
  - Split quest_runner.gd first (pure move to quest_call_hold.gd; under 200 lines), then add start_at.
  - Write Checkpoint.opening only when not classic.
  - Pilot `node tools/dev/run.mjs newgame_pilot --bot --seed=7`: lines between the prologue end card and b3
    go 7 -> 0, rivet-who-is-this 1 -> 0, off-voice lines before Dock 9 2 -> 0, Continue resumes at b3 on
    the same hash.
  - classic: every pinned run unchanged.
  - New scenario_q1_opening.gd, with a planted fault.
- NQ-03
  - Cards are view-only (the replay hash equals off's).
  - PAID stats equal the counters; 5 fail reasons.
  - Stills at 1920x1080 and 1280x800.
  - Move _dev_rigs/_casts/_bind_live into boot/q1_casts.gd before hooking _end.
- NQ-04
  - After quest 1: vars = 3 writes, 5 unlocks, cash = 1500 - tape bill x deaths.
  - Save and load are equal.
  - v1.sav migrates and resumes at b2 on the same hash.
  - SAV-09 and save-budget tests pass.
  - act_dent unlocks Dent.
  - The body has an `economy` key reserved for area 02.
- NQ-05
  - scenario_campaign_flow.gd: two identical runs, planted fault caught.
  - Draft missions are offered only in debug builds.
  - --campaign=off is today's behaviour exactly.
  - Integrate against N3's MissionHost/MissionStart/MissionOutcome (stub on D2, real on D6).
- NQ-06: back in control at Dock 9's entry within 90 ticks after the death beat; respawn byte-identical.
  Drop it first if late.

ORDER OF MERGES: NQ-02 on D1 evening; NQ-03 on D2-D3; NQ-04 on D4; NQ-05 on D6.
TAKES: the handover, classic vs toner, at 32 px/m (D2, for the verdict page). The three cards as stills. The
full path on D6 with --campaign=on.
DECISIONS:
- DECISION quest1/opening
- DECISION quest/start-at
- DECISION campaign/state (gtai.campaign-save/1, save_version 2)
- DECISION campaign/cards
- DECISION campaign/flow
- DECISION events (contract_failed, 19 of 40)
- DECISION quest1/retry (if built)
- the debt accept line for launch_args.gd, if area 09 has not freed room
REPORT: section 8.0's format. Include the pilot numbers, the before/after table per flag, and the feel of the
new-game path with toner against classic.
```

### 8.3 Lane N3 missions

```text
GOAL: let QuestSystem drive missions on the stage the prologue, gauntlet, survival and King's fight already use:
- NQ-07: MissionSession, MissionWorld, MissionHost, missions.json, dev entry, bot, hints.
- NQ-08: encounter templates.
- NQ-09: a draft vertical-slice mission made only of data, a draft package and its dev bot.

READ FIRST
- project/features/quest/README.md, quest_world.gd, quest_runner.gd, quest_objective.gd, quest_places.gd
- project/boot/collect_call/collect_call_world.gd and collect_call_stage.gd (read only; see what is quest-1-specific)
- project/boot/collect_call/view/collect_call_view.gd:55, cast_view.gd:39
- project/features/arena/README.md, arena_stage.gd, arena_session.gd, arena_hook.gd
- project/features/survival/survival_yard.gd (the model)
- project/features/gauntlet/gauntlet_combat.gd, project/features/combat/squad/arena_squad.gd:35
- project/features/bosses/boss_hook.gd
- project/boot/prologue/prologue_encounter.gd (death handling at :50)
- docs/data-contracts.md:18-20, docs/bosses/king.md

WRITE SET
- project/features/missions/** (except payphone_router.gd), project/boot/missions/**, project/dev/missions/**
- project/data/tables/missions.json and project/data/schemas/missions.schema.json
- project/tests/support/quests/mission_smoke/**
- tests: test_mission_*, test_encounter_*, scenario_mission_*
- project/features/quest/quest_world.gd: one non-abstract ally_tags()
- project/boot/collect_call/view/collect_call_view.gd, cast_view.gd: port type QuestWorld, on D1 only
- project/data/tables/bosses.json: append one row at most, and tell area 03
- project/data/loc/en.po: regenerate only
NOT YOURS: features/combat/**, features/arena/**, features/gauntlet/**, features/survival/**, collect_call_stage.gd.
You call their public API. If you need a change there, write a NEED.

DESIGN CONSTRAINTS
- The PoF contract stays gtai.quest/1. Delivery lives in missions.json, keyed by the package's place words, as
  gtai.questMarkers/1 already is.
- Verbs map to templates: fight -> waves or push; sabotage -> encounter then interact;
  assassinate/kill -> target; defend/survive -> waves with survive_s; deliver/go_to -> reach (carry for heists).
- Props reuse the arena_station prop shape.
- Push gates sit mid-block, never on a zebra crossing unless the barricade closes the road.
- max_alive defaults to 16.
- Draft packages go in project/dev/missions/quests/<id>/quest.json (status "planned", provenance "gtai-draft").
  Rows with status draft load in debug builds only.
- Freeze the N2 interface by D2:
    MissionHost.open(id: StringName, start: MissionStart, cp: Checkpoint = null) -> MissionHost
    signal finished(outcome: MissionOutcome)
  MissionStart: seed, cash, unlocks, acts_done, loadout.
  MissionOutcome: state, fail_reason, cash_delta, story_writes, unlocks, stats.
- Mission-specific GDScript outside project/dev/missions/ must be 0 lines for NQ-09. Prove it with the diff stat.

ITEMS AND ACCEPTANCE: PLAN section 3, NQ-07 to NQ-09. Key bars:
- NQ-07 (D1-D2)
  - The smoke package (go_to -> fight -> sabotage) reaches SUCCEEDED twice, identical in hash and Events timeline.
  - The loader rejects a fight beat with no encounter, naming the JSON path.
  - The dev entry verdict reads `ok exit 0; SCRIPT ERROR 0; unknown arg 0`.
  - Pinned runs unchanged.
- NQ-08 (D3-D4): one planted fault caught per template; scenario_mission_templates.gd twice identical in 60 s
  or less.
- NQ-09 (D5-D6)
  - "Dethrone I: Toll" (placeholder story): 6 beats, 35-55 enemies in at most 6 waves, at most 12 draft lines
    with voice-lint 0.
  - The bot pays in at least 8 of 10 seeds; two plays identical; 2 planted faults caught.
  - Per-beat numbers in the evidence.
  - Three 32 px/m clips of 15-40 s and two 64 px/m stills.
  - Mutation runs on the push and interact templates.
  - Play it windowed with quest 1 and the gauntlet --pick-view, and report the feel: pressure per beat, whether
    each template reads, what felt samey.

DECISIONS:
- DECISION missions/framework (ArenaStage + QuestSystem via MissionWorld; QuestWorld.ally_tags non-abstract)
- DECISION missions/table (gtai.missions/1)
- DECISION missions/templates (one line each)
- DECISION missions/draft-content (dev-only drafts)
- DECISION missions/slice (numbers)
REPORT: section 8.0's format, plus the diff stat, the per-template feel, and the slice's per-beat table.
```

### 8.4 Lane N4 dialog

```text
GOAL:
- NQ-10: Loc and the en.po pipeline.
- NQ-11: voice-bible lint.
- NQ-12: dialog staging.
- NQ-13 (P3): boss taunts and gang barks.
Narrative text gets keys, a lint and staging without code.

READ FIRST
- project/features/quest/quest_text.gd, quest_line.gd, quest_line_player.gd
- project/core/loc/README.md, project/data/loc/en.po (and int-n36's +51 keys)
- tools/po_lint/README.md
- project/boot/collect_call/stage_lines.gd, project/data/tables/collect_call_stage.json:32 (line_hooks)
- project/boot/prologue/prologue_lines.gd (its skip)
- project/features/bosses/boss_taunt.gd, project/features/hud/hud_dialogue.gd
- STANDARDS.md section 11 (LOC-01..08)
- docs/decisions.md:62, :65, :83, :93
- PoF/games/gtai/voices/*.md

WRITE SET
- project/core/loc/**, project/features/dialog/**
- project/features/quest/quest_text.gd, quest_line_player.gd
- project/data/tables/dialog.json, barks.json, and their schemas
- project/data/loc/en.po
- tools/loc/**, tools/po_lint/**, tools/narrative/**
- project/boot/game.gd: one line, Loc.install()
- tools/lint/lint.mjs: two checks, loc-extract and voice-lint
- tests: test_loc*, test_dialog_*, test_bark_*, and the node tests beside each tool

ITEMS AND ACCEPTANCE: PLAN section 3, NQ-10 to NQ-13. Key bars:
- NQ-10a (D1)
  - extract.mjs writes the generated block in en.po (sorted, DO NOT EDIT, hash) and keeps hand entries.
  - --check fails on drift or a used key with no entry. A planted unkeyed string fails lint.
  - tr("QUEST__COLLECT_CALL__LINE__FAX_DOCK_BRIEF") returns the package text.
  - Quest and prologue scenarios unchanged (timing reads source text).
  - QuestText.title_key() exists by D1 evening: N2 needs it.
  - Never extract project/dev/**.
- NQ-10b: po_lint (Plural-Forms whitelist, placeholder parity, @joke needs a base); a decision line re-checking
  DEVIATION LOC-02.
- NQ-11: voice_rules.json synced from PoF (paths and sha256 recorded); the lint reports exactly the 4 quest-1 hits
  (allowlisted with a reason), 0 in the prologue; a planted "Kid," Don line fails.
- NQ-12
  - Steps line, wait_s, focus (view-only), walk, give (a temporary slot, returned at the contract's end),
    travel (fade + sim teleport), lock/unlock; skip by interact during a mission scene line, recorded by the tape.
  - DialogHook is an ArenaHook whose state is in the hash.
  - The API is merged by D4 for N3.
  - Quest 1's line_hooks stay untouched.
- NQ-13: King taunts at phase changes and decree tells, at most 1 per 4 s; gang barks never stack; selection by
  hash, no RNG stream; view-only, no digest moves.

KEEP IN MIND
- Every other lane adds keys: re-run the extractor after each merge; en.po conflicts are resolved by re-running it.
- Draft lines carry draft: true and never reach en.po.
- Lines are text only this week (no TTS).

DECISIONS:
- DECISION loc/extract (en.po generated block; Loc entry point)
- a line re-checking DEVIATION LOC-02
- DECISION narrative/voice-lint (mirror + baseline 4)
- DECISION dialog/staging
- DECISION dialog/barks
REPORT: section 8.0's format. Include the key counts before and after, the lint baseline, and a still of a staged
scene and a King taunt.
```

### 8.5 Director checklist (not a builder lane)

- **D1.** Cut the four lanes from `main` after the n36 merge. In the evening, merge NQ-10a, the `QuestWorld` widening
  and NQ-02 (flag off). Clean `AppData\Local\Temp\gtai-gate-*` and `gtai-mutate-*` after merges.
- **D2.** Build the owner verdict page as an HTML artifact. It holds C1-C8 as selectable options with
  recommendations, and these stills:
  - N2's classic and toner handover take;
  - the approved busts from `project/features/hud/art/portraits/`;
  - `PoF/games/gtai/art-direction/targets-2026-11-05-bosses/img/boss_king.jpg`;
  - the outline table.

  The n23 and n25 stills are gone from `gtai-masters`; only n29 and later remain, so re-take rather than cite them.
- **D3.**
  - Record the owner's verdict as one `docs/decisions.md` line.
  - Flip `--q1-opening` to `toner` if C2=A and the NQ-02 bars hold.
  - If C1 and C3 allow, run the PoF council for M2 (NQ-14) with N1's brief.
- **D6-D7.**
  - Integrate N4, then N3, then N2.
  - Run `node tools/gate/run.mjs --rev=HEAD --reels`.
  - Film the full path and the classic comparison.
  - Publish the week's verdict page with each flag flip and its measured bar. Nothing turns on by default without the
    owner.

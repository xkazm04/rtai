# 08 performance: week plan, 2026-12-02 to 2026-12-08

> **Director note (2026-12-01, cross-area resolution; see `../README.md`).**
> - **PF-10 is the single texture lint** (check `textures`, `tools/lint/texture_policy.json`, lands Day 1). Area 05's
>   proposed `art-imports` lint is withdrawn. 05's GA-09 keeps the BC7 conversion, the PSNR gate and the DEVIATION lines,
>   and the conversion waits for owner call OC-2.
> - **The bulk BC7 `.import` conversion runs exactly once, in 05's lane A** (GA-09, with its PSNR gate), after OC-2 is
>   answered. Lane C here does not run its own conversion commit. It supplies the before/after texture-memory
>   measurement (PF-11) and the inventory (`tools/perf/textures.mjs`).
> - The perf window (OC-3) and the per-lane check (PF-05) are week-wide rules that every area's builder brief inherits.

Planner: Claude (Opus 5.5), 2026-12-01. Read-only analysis of main `28ab137b1`, plus `int-n36` (`502fba491`) where
noted. Nothing was measured for this plan: the machine was shared and busy. Every figure is quoted from committed
evidence and names its source, or was computed read-only from files (the texture imports, the shared hitch log).
Host ms are host ms. Nothing here is a Steam Deck figure unless it says "simulator".

Areas: 08 = performance (frame time, the city fight lag, whole-process stalls, memory/VRAM, handheld/Deck). The other
nine areas are planned in parallel. Section 5 lists what this area needs from them and gives them.

---

## 1. Summary

The owner feels performance as a fight that hitches or stutters, so this week targets the frames a player sees in
a fight. It does not chase average ms. These are the five outcomes, in order of value:

1. **A quiet, current measurement of every place the owner plays.** The last uncontended city-fight figure is four
   weeks old: p99 5.9-6.6 ms on the release build, 2026-11-04 (`docs/decisions.md:452`). The last fight gate (n12,
   2026-11-09) read p99 11.4-12.2 ms with 3-15 other cores busy, and nobody judged it against the 7 ms limit
   (`docs/night/2026-11-09/visual/REPORT.md:33`, `docs/night/2026-11-09/visual/JOURNAL.md:80-92`). About 5,100
   commits have landed since then. They added the gauntlet street, the survival yard, the shooting range, 12 enemy
   kinds, signature kills, typed sparks, robot wrecks and HUD overlays, and no perf instrument covers any of them:
   - `fight_gate` knows only `city` and `horde` (`tools/perf/fight_gate.mjs:34-41`);
   - `FightFrames` is attached only in the arena and a few one-off take scenes, not in
     `dev/gauntlet/gauntlet.gd:4-41` or `dev/survival/survival.gd:3-23`;
   - the bench left the merge path on 2026-11-05 (`docs/decisions.md:629`); `tools/gate/run.mjs:47` runs it only on
     request.

   Items PF-01, PF-03, PF-04 and PF-14 produce a nightly quiet-window baseline. It covers reel chapter 18, the horde,
   the street, survival, the range and quest 1's Dock 9 fight, all on the release build with an A/A floor, plus the
   WLD-08 bench.
2. **No first-use hitch in a fight.** Every deterministic worst frame found so far was a first-use texture load on
   the main thread: perf-city's held guns, then n12's Rivet strips and fx cells (`docs/decisions.md:1127`). New
   content brought the pattern back:
   - A signature kill's own drawn cells are fetched on the death frame by `StreetStrips.get_tex`
     (`features/combat/kills/kill_fall_cells.gd:31`). That call falls back to a synchronous `load()`
     (`features/characters/street_strips.gd:34`). An example is `cop_patrol_smg_stitch.png`: 3690x2410, lossless,
     34 MB RGBA.
   - The gib cells and char cells use a bare `load()` (`features/combat/kills/gib_card_pieces.gd:61`,
     `features/combat/kills/kill_char_cells.gd:100`).
   - Nothing warms these files.

   PF-06 counts the cold loads (a count does not depend on machine load) and warms them per wave roster. Its gate is
   0 texture uploads after warm-up.
3. **A named cause for the stall class.** n12 saw a 510-640 ms stall at tick 26, about 4 s after launch, in *every*
   city-fight run (`docs/night/2026-11-09/visual/JOURNAL.md:72`). It is the process-age frame perf-city measured at
   33-95 ms (`docs/decisions.md:457`), and it is the STANDARDS section 21 row 9 class that TEL-03 says must be
   root-caused on an idle machine (`STANDARDS.md:541`, `:746`).

   The hitch recorder cannot attribute it today. The shared `user://logs/hitches.jsonl` is 63.8 MB, never rotated,
   with 334,726 records and 1,773 torn lines. 91.5 % of the records say `unexplained`, because the rule sees only the
   World's sim loop (`core/log/hitch_recorder.gd:85-104`) while `process_ms` sits unused in each record.

   PF-02, PF-07 and PF-08 fix the attribution, bisect the stall and take a census on an idle machine.
4. **A cheap regression gate the other nine areas can run on a busy machine.** Under contention, wall clock cannot
   resolve 1 ms:
   - n32's street read p50 17.9-25.9 ms at 79-97 % CPU (`evidence/n32/ghost/09-frame-cost.md`);
   - in n31, other lanes' movie writers on the same GPU made every frame 270 ms, and the run ledger does not see that
     (`evidence/n31-melee/03-fatal/feed-cost.md:14-19`).

   Counts are load-independent: draw calls, nodes, texture uploads and pipeline compiles after warm-up, cold strip
   loads, texture MB. PF-05 ships `tools/perf/check.mjs` with a tighten-only baseline.
5. **A memory budget before the Deck.** BC7 went in on 2026-11-08 for 772 imports (`docs/decisions.md:1026`). New art
   still defaults to lossless (`project/project.godot:57`), and nothing enforces the policy. Today:
   - 1,373 of 2,241 textures are lossless, 499 of them under the approved `features/characters/art` folder. If all
     were resident, they would take 3.29 GB of RGBA.
   - 12 files break AST-05.
   - The strip cache never evicts (`features/characters/street_strips.gd:15`).

   PF-10 and PF-11 add a lint, a soak test and the owner's texture call (OC-2). PF-13 extends the Deck simulator to
   the new scenes and adds a clock-capped CPU model.

PF-12 (the steady city-fight frame) runs beside these. It uses the baseline to cut the largest per-frame GDScript
costs, each cut pixel-identical and behind a flag.

---

## 2. Current state

### 2.1 Latest figures against STANDARDS section 20

| Budget (`STANDARDS.md` line) | Limit (hard) | Latest figure | Build, scene, instrument, machine | Source | State |
|---|---|---|---|---|---|
| CPU frame, riot/drive bench (:710) | p99 <= 7 ms | p99 5.70 ms (6.40 ms in an earlier run); 1 % low 150 fps (127); worst frame 40.7 ms; >25 ms: 20, all `present`; >50 ms: 0 | n19 int head, exported `windows-bench`, heat 3; bench.lock held after a 20 min quiet wait, still 2-9 other runs | `docs/day/2026-11-18/gfx/REPORT.md:19` | inside the limit, contended, 2 weeks old |
| Same, quiet | | riot at combo p50 2.08 ms, p99 3.98 ms | n10 head 40e719fd, release, 8 pairs, 0 other Godot | `docs/perf/LEDGER.md:221-231` | the only quiet release riot, 2026-11-09 |
| City fight, reel ch 18 (no own row; the CPU frame row applies) | p99 <= 7 ms | p50 5.36 / 6.38 ms, p99 11.40 / 12.23 ms (base / A/A); settled worst 12.6 ms after the art warm | n12, `fight_gate` city, release, 1080p, combo, 32 px/m, 6 rounds; others 3-15 cores; A/A p50 CI [-0.67, +4.88] ms | `docs/night/2026-11-09/visual/JOURNAL.md:80-92`; `docs/decisions.md:1127` | **not judged**; the floor is too wide to judge |
| City fight, quiet | | p99 5.9-6.6 ms, 1 % low 111-125 fps | a1275c82, release, vsync off | `docs/decisions.md:452` | 4 weeks old |
| Horde (arena pit, Gatling) | | p50 5.5, p99 9.8-10.5 ms | n12, as the city fight | `docs/night/2026-11-09/visual/JOURNAL.md:87-88` | not judged |
| Gauntlet street (where the owner plays) | | kill feed on/off: p50 4.57 -> 6.14 ms, p99 9.56 -> 12.09 ms, draw calls 273 -> 918 | n31, rendered d3d12 under the bench lock, 2 rounds, chainsaw, seed 7 | `docs/day/2026-11-26/n31-melee/REPORT.md:47-49` | no standard instrument |
| Same, contended | | p50 17.9-25.9 ms, p99 35-52 ms | n32, machine 79-97 % busy | `evidence/n32/ghost/09-frame-cost.md` | void |
| Survival, range, quest 1 Dock 9 fight | | not measured | | | **unmeasured** |
| Rig cost (:719) | 1 ms (provisional) | riot rigs p99 1.305 ms/frame; n10 release rig p50 0.474 ms | n19 bench; LEDGER n10 | `docs/day/2026-11-18/gfx/REPORT.md:19`; `docs/perf/LEDGER.md:219` | p99 over 1 ms, contended; combo ungated (DEVIATION STD-20-RIG, `docs/decisions.md:1029`) |
| Worst frame in a swap window (:716) | 50 ms | 0 frames over 50 ms on the bench | n19 | as above | ok |
| Hitch log (:717, TEL-03) | every frame over 25 ms | 334,726 records, 91.5 % `unexplained`, no session or build id | shared `%APPDATA%/RTAI Uprising/logs/hitches.jsonl` (all lanes, all runs) | computed read-only for this plan | not usable for root cause |
| Whole-process stalls (:746) | root-cause on an idle box | 510-640 ms at about 4 s in every city-fight run; 921 `outside` frames of 165 ms or more in the shared log (contended dev runs) | n12; shared log | `docs/night/2026-11-09/visual/JOURNAL.md:72` | **open** |
| VRAM, world textures (:721) | 600 MB resident (placeholder) | riot video memory 883 MB lossless -> 554 MB BC7 (-37 %); now unmeasured | d9 L4, release; 2026-11-07 | `docs/perf/LEDGER.md:1073` | unmeasured since BC7 and the new art |
| One texture (:722) | 4096 px per side, 32 MB | 12 violations (largest: `swat_between_fall.png` and `swat_smg_stitch.png`, 4030x2410 lossless, 37 MB) | texture inventory, main `28ab137b1` | computed read-only | **fails** |
| RAM, process (:723) | 2 GB (provisional) | release riot working set about 692 / 760 MB (two modes); quest 1 1,035-1,068 MB (editor binary) | n10; d9 | `docs/perf/LEDGER.md:231`, `:819-823`, `:890` | unmeasured since November |
| Cold start to menu (:728) | 3 s target, 10 s hard | release boot to first bench frame, median 2.58 s | d9, contended | `docs/perf/LEDGER.md:874-876` | unmeasured since |
| Steam Deck (:729) | 40 fps target, 30 fps hard | simulator: `deck` row vsync-locked at 60 on the 2-CU iGPU, render GPU about 7.7 ms; main thread 0.53 host cores, estimated 0.55-0.92 of a Deck core | handheld n9/n10, simulator only | `docs/handheld/LEDGER.md:163`, `:401`, `:415-416` | **never on a device**; content has grown since |

### 2.2 What changed since the last perf lane (n10/n12, 2026-11-09)

| Measure | Then | Now | Source |
|---|---|---|---|
| GDScript files | about 810 (2026-11-04) | 2,710 | perf-city REPORT; int-n36 gate lint line |
| Unit tests | 1,966 | 5,358 | `docs/perf/LEDGER.md:158`; int-n36 gate |
| Texture imports | 1,214, all lossless (`docs/perf/LEDGER.md:1168`) | 2,241: 868 BC7, **1,373 lossless** | read-only inventory, main |
| Lossless textures over 8 MB on the GPU | about 40 fall grids (LEDGER F10) | 178, 2.94 GB if all resident | inventory |
| Imported `.ctex` on disk | 144 MB lossless -> 304 MB BC7 (LEDGER L4) | 844 MB | inventory |
| Director reel exit leaks (combo) | 604 ObjectDB / 91 resources | 1,012 / 152 | `docs/perf/LEDGER.md:173`; int-n36 gate `reels/3-combo.log` |
| Per-frame hooks in shipped code | | 98 files with `_process`, 111 with `_draw`, 117 `queue_redraw()` calls | grep, main |
| Costed per-frame features since | | spectral ghosts about 2 ms/frame each (accepted, `docs/decisions.md:1424`); kill feed +0.4 ms p50 of CPU (n31); HUD overlays (n36 hudfx: enemy bars, damage numbers, hit tone; `--hud-fx=off` is the before), typed sparks, wrecks and own pieces (unpriced) | |

### 2.3 Known hot paths

City fight, release, contended (n12 span means, ms a frame; `docs/night/2026-11-09/visual/JOURNAL.md:65-77`):
- The settled frame: `_process` 5.2-5.5 (the sim loop is 1.1-1.2 of that), flush (deferred calls and script `_draw`)
  1.9-2.0, draw (render CPU plus present) 1.6-1.7, render GPU 0.7-1.1. It is CPU script work, not GPU work.
- The spans:

  | Span | ms/frame |
  |---|---|
  | `world` (sim loop) | 0.80 |
  | `character_rigs` | 0.56 |
  | `prop_occlusion` | 0.53, plus 9-10 ms spikes at ticks 124 and 354 in one run |
  | `view_pitch_ease` | 0.29: re-dresses every card every frame at a constant mix |
  | draw `rig_cast_shadows` | 0.28 |
  | draw `fx_view` | 0.24 |
  | draw `ghost_form_hud` | 0.21: queues a redraw every frame |
  | `rig_depth_sort` | 0.21 |
  | `arena_rigs` | 0.19 |
  | `vehicle_stage_cards` | 0.19 |
  | `city_occlusion` | 0.19 |
  | draw `fx_ground_mark` | 0.18 |
- The deterministic spike: a kill at tick 1512-1513 took `_process` to 22.6-26.3 ms in both runs.

Riot, release, after n10 (`docs/perf/LEDGER.md:176-178`): the rig step is 0.57 ms p50 (72 % of `before_render`), render CPU
0.35 ms, blood 0.22 ms. `FxPool.step` for the ground is 65 us, `crowd.observe` 91 us. The n10 research loop
stopped there on two washes in a row.

Physics is near zero: there is no `_physics_process` in shipped code and no physics bodies. GDScript has no garbage
collector, so allocation cost is inside script time. RefCounted cycles show up as the exit leak count (604 -> 1,012)
and as object growth per wave, which PF-11 measures.

### 2.4 Open regressions and risks, ranked

| # | Risk | Evidence | Player impact | Item |
|---|---|---|---|---|
| R1 | First-use texture loads on kill frames, picks and new weapons | sync `load()` paths above; `RivetHeldView.warm()` runs only at the load (`features/player/rivet_held_view.gd:60-64`), so a gun granted by a gauntlet pick is cold; n32 saw spikes at "the press" and "the pick view" in both arms (`docs/day/2026-11-27/n32-ghost/REPORT.md:36-41`) | visible hitch on the frame that matters (the kill) | PF-06 |
| R2 | The deterministic stall at about 4 s, and present stalls | n12 JOURNAL:72; F-07 `present` trios (`docs/decisions.md:69`, `:76`) | half a second frozen; on a Deck or after a fast test-menu start it can land in play | PF-07, PF-08 |
| R3 | No measurement where the owner plays, and a broken protocol | no FightFrames in the street, survival or range; contended numbers reported as results; the bench is off the merge path | regressions land unseen | PF-01, 03, 04, 05, 14, 15 |
| R4 | Texture policy drift and an unbounded strip cache | 1,373 lossless; `street_strips.gd:15`; a 37 MB upload pins a 64 MB staging buffer per transfer worker (LEDGER L9, `docs/perf/LEDGER.md:1067`) | RAM and VRAM growth over a long run; the Deck tier | PF-10, PF-11, OC-2 |
| R5 | The hitch recorder cannot attribute and grows forever | 91.5 % `unexplained`; one 63.8 MB file appended by every process | no field data to diagnose; disk use on a player's machine | PF-02 |
| R6 | Deck CPU headroom | main thread about 0.53 host cores at 60 Hz in November, an estimated 0.55-0.92 of one Deck core (`docs/handheld/LEDGER.md:16-21`, `:415-416`), before 3 weeks of content | 60 fps on the Deck is doubtful; 40/30 unknown | PF-12, PF-13, OC-1, OC-8 |
| R7 | Leak and soak | exit leaks 604 -> 1,012 | memory and cost growth across 20+ waves | PF-11 |
| R8 | Cold shader cache | WLD-07's shader baker is not set in any preset (`project/export_presets.cfg`); 4,489 `pipeline` hitches in the shared log (mean 92.5 ms, 3,036 in the first 120 frames) | the first run of a fresh install or a Deck | PF-09 |

### 2.5 Unmeasured today

- Any frame time of the street, survival, range or quest 1 fight on a quiet machine.
- VRAM and RAM over a long run (texture MB per wave, staging buffers, private bytes).
- Boot and load time since November.
- The pick-view open spike.
- The cost of the n36 HUD overlays.
- The Deck rows on the new scenes.
- A first launch with a cold shader cache.
- Function-level script cost below `NodeSpans`' per-node spans.
- GPU contention during any run.

### 2.6 Reel chapter 18: was the lag bisected or fixed?

Explained and partly fixed, never closed:
- **perf-city (2026-11-04).** Most of the watched "lag" was dead time: 3.5 s of still frames in 15 s between pit
  waves. Rivet's speed-up removed most of it (`docs/decisions.md:451`). Five pixel-identical fixes cut scripts plus
  draws from 5.1 to 2.8 ms on the release build. Hitches over 33 ms sat in the present phase and tracked machine
  load (`docs/day/2026-11-04/perf-city/REPORT.md:18-48`).
- **r19 figure.** The 8.79 ms / 424 ms figure of r19 was the city-bench aggregate under contention, not the fight's
  own log (n12 correction, `docs/night/2026-11-09/visual/JOURNAL.md:221`). The bisect over
  rounds 16-19 was never run, and it is moot.
- **n12 (2026-11-09).** The art warm removed the deterministic first-use spikes: settled worst frame 19.7 -> 12.6 ms
  (`docs/decisions.md:1127`). n12 also built `fight_gate`. The fight was never measured quietly again, and the
  4 s stall stayed open.

This week closes it with PF-01 (a quiet figure), PF-06 and PF-07 (the spikes) and a real-time capture of chapter 18
and a street wave on the final head (lane B, D7).

---

## 3. Work items

Every timing claim follows protocol M (section 4.3). Every change that moves behaviour or pixels ships behind a
launch flag whose `=off` is the before, and proves pixel identity: 0 frames that differ beyond what an A/A pair also
shows. Lane letters refer to section 4.

### PF-01 Nightly quiet baseline where the owner plays (lane A)
- **Why.** No quiet fight figure exists since 2026-11-04. Section 20 is judged only on the riot and drive bench.
  The owner plays the street and survival, which nothing measures.
- **What.** In each perf window, on the merged integration head:
  1. Export the release builds (`windows-showcase`, later `windows-perf`, plus `windows-bench`).
  2. Run `node tools/perf/fight_gate.mjs` with the base arm and its A/A twin over 6 rounds, `--quiet=1.5
     --quiet-wait=900`. Scenes: `city` and `horde` from D1; `street`, `survival`, `range` and `quest1` from D3
     (PF-03).
  3. Run `node tools/bench/run.mjs --runs=1 --wait=0` inside the reservation.
  4. Boot timing: `tools/perf/boot.sh 5`, plus quest 1 Start -> first play frame.

  Per scene, report:
  - p50, p99, p99.9, worst and frames over 25 ms on settled frames, and the PF-04 min-of-k p50/p99/max;
  - the per-frame split from FightFrames: process, flush, draw, pump, physics, render CPU, render GPU;
  - draw calls, texture and video MB at the end, pipeline compiles and uploads after warm-up;
  - CPU seconds, others' cores, GPU busy.
- **Output.** A new top section in `docs/perf/LEDGER.md`, "Week 2026-12-02 (n37)", with one table per night and a
  section 20 verdict line per budget. Raw data goes to `build/perf/nightly/<date>/` (git-ignored); the summary JSON
  goes to `evidence/perf/n37/nightly/<date>.json`.
- **Acceptance.**
  - The night's A/A floor half-width is at most 0.25 ms p50 and 1.0 ms p99 on `city`. Otherwise the night is VOID,
    and the LEDGER says why: the load column, GPU busy, the Godot count.
  - 0 SCRIPT ERROR.
  - Every row names the build sha, the scene and flags, the machine state and the command.
- **Size.** 5 h to set up, plus about 1 h of attended running per night (lane A).
- **Depends on.** PF-14 for the window. PF-03 and PF-04 for the new scenes.
- **Risk and rollback.** The window never goes quiet. The night is then VOID, and counts (PF-05) and min-of-k carry
  the day. Nothing in the game changes.

### PF-02 Hitch recorder v2: attribution, sessions, rotation (lane A, lands D1)
- **Why.** TEL-03 is a MUST in every build. The shared log shows the recorder cannot attribute:
  - 91.5 % of records are `unexplained`;
  - in 37.1 % of those, `process_ms` holds at least half the wall time (script outside the World loop that the rule
    ignores);
  - in 62.9 %, the time sits in phases the record does not time (flush, pump, physics);
  - 1,773 torn lines show concurrent appends into one file (`core/log/hitch_recorder.gd:135`).
- **Change.**
  1. Port FightFrames' phase marks into the recorder (a first-priority and a last-priority node, plus
     `frame_pre_draw` and `frame_post_draw`; `dev/bench/fight_frames.gd:26-33`). Add `script_ms`, `flush_ms`,
     `pump_ms` and `physics_ms`, and the causes `script`, `flush` and `pump` beside the existing ones. `unexplained`
     is left only when no phase holds half the wall time.
  2. Write a session header line once per run: Godot version, exe or editor (`OS.has_feature("editor")`), the main
     scene, the device row, the rendering driver, the vsync mode, the window size and screen, a hash of the user
     arguments, the UTC start time and the pid. Each record carries the session id.
  3. One file per session, `user://logs/hitches/<utc>-<pid>.jsonl`, keeping the newest 20 or 8 MB. Leave the old
     single `hitches.jsonl` alone: older branches' builds still append to it. No shipped build ever wrote it.
  4. `--hitch-log=<abs path>` makes a tool's run write its own file.
  5. `tools/perf/hitches.mjs <file|dir>` summarises per session by cause and phase, with the top 10 frames by wall
     time and their ticks.
- **Acceptance.**
  - Unit tests: every cause is reachable; one header per session; rotation keeps at most N files; two processes
    write two files.
  - On a windowed arena city run and a quest 1 boot, at least 90 % of frames over 25 ms carry a named cause. The
    shared log names 8.5 % today.
  - The recorder's per-frame work stays at 20 us or less, timed in a microbench, because it ships in every build.
- **Tests and gates.** Extend `test_hitch_recorder.gd`; lint; `run_unit --changed`; mutate
  `core/log/hitch_recorder.gd` and reach at least 80 %.
- **Size.** 6 h. **Depends on.** nothing.
- **Risk and rollback.** It runs in shipped builds, so it must not allocate per frame below the threshold.
  `attribute_v1` stays for the tests. No pixel can move.

### PF-03 Perf scenes where the owner plays, and a release entry for them (lane A, lands D2)
- **Why.** The street, survival, range and quest 1 have no frame log. `fight_gate` and the handheld simulator know
  only the arena (`tools/perf/fight_gate.mjs:34-41`, `tools/handheld/sim.mjs` SCENES). Release templates refuse a
  scene argument (`docs/decisions.md:75`).
- **Change.**
  1. Call `FightFrames.attach(self, args, session.world)` in `dev/gauntlet/gauntlet.gd`, `dev/survival/survival.gd`
     and `dev/range/range.gd`, and add `--frames`, `--frames-ticks`, `--spans` and `--perf-hud` to each file's
     KNOWN_FLAGS. Quest 1 runs through `dev/bench/quest1_frames.gd` with `--from=<Dock 9 tick>`. Verify that tick:
     the script's own note says about 13000.
  2. FightFrames samples texture MB and video MB every frame and gets a `mark_play()` warm-up mark. Its summary adds:
     - `uploads_after_warm`: frames where texture MB rose by more than 0.25 MB after the mark;
     - `pipelines_after_warm`;
     - nodes and objects (max and end), and orphans at the end.
  3. Add a `windows-perf` export preset: feature `perf`, `run/main_scene.perf="res://dev/perf/perf_entry.tscn"`, the
     showcase filters. Add `dev/perf/perf_entry.gd`, which takes `--open=<arena|street|survival|range|quest1>` and
     hands the scene its flags through the existing `TestModeLaunch` handoff (int-n36
     `dev/test_menu/test_mode_launch.gd`). Record a DEVIATION EXP-04 line, as `windows-bench` has
     (`docs/decisions.md:55`).
  4. Deterministic presets in `fight_gate`:

     | Preset | Flags |
     |---|---|
     | street | `--seed=7 --bot=average --pick=greedy --controls=wheel --pick-view --waves=3` |
     | survival | `--seed=1`, the same bot, `--waves=3` |
     | range | `--demo` (RangeDemo, int-n36) |
     | quest1 | the scripted pad to Dock 9 |
- **Acceptance.**
  - `node tools/perf/fight_gate.mjs --scenes=street,survival,range,quest1 --rounds=1` exits 0 with four frame logs
    and 0 SCRIPT ERROR.
  - Two runs per scene give the same tick at the same frame index; the tool reports the alignment rate that PF-04
    needs.
  - Draw-call series agree within 1 %.
  - The `launch-flags` and `flag-routes` lints pass.
- **Tests.** The scene table in `tools/perf/fight_gate.test.mjs`; a unit test for perf_entry's handoff.
- **Size.** 8 h. **Depends on.** n36 merged (`dev/range/range.gd`).
- **Risk and rollback.** The three dev entries are hot files for areas 02, 03 and 06, which add flags to them every
  day. Land a 2-4 line change per file on D2 morning and announce it to the director. The attach does nothing without
  `--frames`.

### PF-04 fight_gate v2: readings that survive a busy machine (lane A, D3)
- **Why.** Under load the A/A CI was [-0.67, +4.88] ms p50 (`docs/night/2026-11-09/visual/JOURNAL.md:90`). GPU
  contention is invisible to the ledger. Lanes keep reporting numbers the instrument cannot resolve.
- **Change.**
  1. **Min-of-k.** Per arm, align frames across rounds by (tick, index within the tick). The per-frame minimum
     estimates the frame without contention, because contention only adds time. Report min-of-k p50, p99 and max,
     and a list of repeatable spikes: frames whose minimum over all rounds is over 16.6 ms or over twice the
     min-series median. Each spike carries its tick and, when `--spans` ran, the top span labels (`NodeSpans`
     `worst_frames`).
  2. **GPU column.** Sample `nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits` every 500 ms
     during each run, plus the count of other processes using the GPU (`--query-compute-apps`). Report mean and max.
  3. **VOID.** A scene's verdict is VOID, and the tool exits 3, when the A/A floor half-width is over `--floor-max`
     (0.3 ms p50) or the median of others' cores is over `--load-max` (2.0).
  4. **Arms.** An arm can come from another export (`name@<export dir>:flags`, like ab.mjs's `@exe-<dir>`) and can
     set environment variables (`name:flags^ENV=VALUE`).
  5. **Rounds.** The default round count comes from the first quiet A/A: the re-check that
     `docs/decisions.md:1126` asked for.
- **Acceptance.**
  - Node tests: a fixture with injected spikes in one run gives a min-series equal to the clean run; the VOID rule;
    the arm parsing.
  - On a quiet night, the min-of-k p99 of the base arm and the A/A arm agree within 0.2 ms.
  - On a busy afternoon the tool prints VOID, not a verdict.
- **Size.** 6 h. **Depends on.** PF-03.
- **Risk and rollback.** Chunk streaming is sliced by wall clock (LEDGER F5), so a few frames do not align. The tool
  prints the alignment rate per scene and falls back to medians below 90 %.

### PF-05 Perf counters check: the per-lane regression gate (lane A, D4-D5)
- **Why.** The other nine areas add per-frame cost every day, and the machine is busy. Counts do not care.
- **Change.** `node tools/perf/check.mjs [--scenes=city,street,range] [--update] [--accept-regression="<why>"]`.
  - **How it runs.** The editor binary, windowed on screen 0 at 1280x800, `--fixed-fps 60 --disable-vsync`, using
    the PF-03 presets cut short: city 2,100 ticks, street 3 waves, range demo.
  - **Baseline file.** `tools/perf/baseline.json`, per scene:
    - draw calls p50, p99 and max;
    - nodes max and end, objects at the end, orphans at the end;
    - texture MB and video MB at the end;
    - uploads and pipeline compiles after warm-up, cold strip loads (PF-06);
    - the four native fast paths live: `scan_dead_flips`, `fill_feed_rows`, `scan_crowd_in_rect` and
      `step_blood_drops`. Their GDScript fallbacks switch on silently when a DLL lacks the method
      (`docs/day/2026-11-09/perf/REPORT.md`, merge note).
  - **Tolerances.**

    | Metric | A regression is |
    |---|---|
    | draw calls | +8 % or +30 |
    | nodes | +10 % |
    | texture MB | +32 MB |
    | uploads, pipeline compiles and cold loads after warm-up | any rise |
    | orphans | any rise |
    | native paths | anything below 4/4 |
  - **Updating.** `--update` only tightens, like `tools/debt`. A rise needs `--accept-regression`, which records the
    lane and the reason. Output is one line per scene plus an advisory CPU-seconds figure.
- **Acceptance.**
  - On main, three runs in a row PASS with identical counts; draw calls within 1 %.
  - Four planted faults each FAIL and name the metric:
    - a bare `load()` of a strip on a kill;
    - a CanvasItem per enemy that is never freed;
    - a 20-node leak per wave;
    - a scratch DLL build that lacks one native method.
  - The three scenes run in 10 min or less.
- **Tests.** Node tests for compare, tighten and accept. The planted faults go into the REPORT as killed/planted.
- **Integration.** An AGENTS.md command row. A proposal to 09 for `tools/gate/run.mjs --perf`, and later a
  `perf-counters` evidence kind.
- **Size.** 12 h. **Depends on.** PF-03, and PF-06a's counter.
- **Risk and rollback.** Counts can be noisy. The reel's draw calls varied 523-528 between runs
  (`docs/perf/LEDGER.md:892`), so tolerances come from 5 runs. The check can run in advisory mode if it flakes.

### PF-06 No first-use hitch in a fight (lane B)
- **Why.** See R1. On a fast desktop these hitches are the most visible lag left.
- **Change.**
  - **a) Count (D1).**
    - A cold-miss counter in `StreetStrips`: path, ms and tick for each `get_tex` that falls to `load()` with no
      earlier request (`features/characters/street_strips.gd:25-36`).
    - A "late warm" counter for `load_threaded_get` calls that block on a request still in flight. WLD-07 forbids
      that wait (`STANDARDS.md:237`).
    - Route `gib_card_pieces.gd:61` and `kill_char_cells.gd:100` through the same cache.
    - Write a table per scene: cold misses, ms and first tick. Use the arena city and horde scenes on D1, and the
      street, survival and range from D3.
  - **b) Warm (D2-D3).** Add a `FightWarm` in `features/combat/kills/`. From data only (`signature_kills.json` rows,
    the session roster's `enemies.json` kinds and Rivet's carried weapons), it calls `StreetStrips.prefetch` for
    every strip a kill can show:
    - death cells, fall and between-fall grids;
    - gib, char and collapse cells, and own pieces (n36);
    - typed sparks;
    - robot death and wreck strips.

    It runs at the load, and at every pick or breather for the next roster. `RivetHeldView` warms a gun's strips
    when the carried slots change; today it warms only at the load. Flag: `--warm-kills=off` is the before.
  - **c) Wave edges (D3).** Find the pick-view and wave-transition spikes with `NodeSpans` `worst_frames` on the
    street (n32's "the press" and "the pick view"). Warm what they load: card art, and font glyphs at the card text
    sizes.
  - **d) VRAM side effect.** Report texture MB with the warm on and off. A per-roster warm bounds it, and OC-2
    decides the format.
- **Acceptance.**
  - Counts, on any machine state, in city ch 18 (2,100 ticks), street and survival (10 waves, seeds 7 and 1) and the
    range demo: 0 cold strip loads, 0 late warms, 0 uploads and 0 pipeline compiles after warm-up.
  - Repeatable spikes over 16.6 ms after the first second: 0 by PF-04 min-of-k (perf window).
  - Pixels: 1,200 fixed-fps frames byte-identical with `--warm-kills` on and off, with an A/A pair beside them.
    Only the moment of each load moves.
  - Load time: pick open -> cards shown, and boot -> first frame, rise by 0.5 s or less.
- **Tests.**
  - `test_street_strips`: the counters.
  - `test_fight_warm`: the warm list covers every `signature_kills.json` row times every roster kind. A new row
    whose art is not reachable fails.
  - Mutate `fight_warm.gd`, at least 80 %.
- **Size.** 12 h. **Depends on.** PF-03 for the street and survival counts. D1 starts on the arena.
- **Risk and rollback.** Over-warming costs VRAM; `--warm-kills=off`.

### PF-07 The stall about 4 s after launch (lane C, D1-D3)
- **Why.** It is deterministic and large: 510-640 ms at tick 26 in every n12 run, previously 33-95 ms at engine time
  3,934-4,161 ms (`docs/decisions.md:457`). FightFrames put it in "pump": after post-draw, before the next frame's
  first `_process`. That covers the OS event pump, input dispatch, timers, deferred calls flushed after physics,
  and the physics frame. In the shipped boot it falls in title or loading. A test-menu start, or a slower machine,
  moves it into play.
- **Investigation.** A 500 ms event is far above any noise, so steps 1-4 can run at any machine state.
  1. **Reproduce.** 10 release runs of `fight_gate city` and 10 quest 1 boots; also the editor binary, and headless.
     Record which frame is over 100 ms and its engine time.
  2. **Split "pump".** Add marks on SceneTree's `physics_frame` and `process_frame` signals and an early `_input`
     mark (scratch or in FightFrames). This tells the OS pump from input dispatch, timers, deferred calls and the
     physics frame.
  3. **Bisect by engine arguments and environment.** One export, PF-04 env arms, 5 runs per arm, about 15 s each:
     - `--audio-driver Dummy`;
     - SDL joystick backends off: `SDL_JOYSTICK_WGI=0`, `SDL_JOYSTICK_RAWINPUT=0`, `SDL_JOYSTICK_HIDAPI=0`,
       `SDL_XINPUT_ENABLED=0`. SDL reads hints from the environment; confirm they reach Godot 4.7's SDL3 input;
     - no `--resolution`, `--screen 1`, `--fullscreen`, `--maximized` (a window move or DPI change can trigger a
       swap-chain resize inside the message pump);
     - `--rendering-driver vulkan --gpu-index 0`;
     - the crowd bake skipped (CrowdBaker: 25 synchronous readbacks), through a scratch hook as n9 did; never
       commit the hook.
  4. **Thread view, no admin.** Poll `Win32_Thread` (ThreadState, ThreadWaitReason) for the game's threads every
     50 ms from 3.0 to 5.5 s, and run `tools/perf/thread_cpu.ps1` over the same span. This shows whether the main
     thread is busy or waiting, and on what.
  5. **Elevated trace.** Only if steps 1-4 do not name it: an elevated WPR trace of 3 launches (OC-4).
     `wpr.exe` and `wpa.exe` are installed under `Windows Kits\10\Windows Performance Toolkit`. `cdb` is not on disk
     any more (the n9 copy left with `gtai-n9`).
- **Fix or containment.** If the cause is ours, fix it. If it is the engine, the OS or the driver, move its trigger
  behind the loading screen (for example, warm the device, audio or joypad path early), with `=off` as the before.
  Either way, write a decision line with a re-check trigger.
- **Acceptance.**
  - The cause is named with evidence: the bisect table plus thread states or WPR stacks.
  - Counts: 0 frames over 100 ms after the first presented frame in 20 release city runs and 20 quest 1 boots. Today
    it happens in every run.
- **Size.** 8 h, plus 2 h if WPR is needed. **Depends on.** PF-04's env arms, or by hand.
- **Risk.** No workaround exists. Then document it and keep it behind the loading screen.

### PF-08 Idle-machine stall census, and WPR if needed (lane C, perf window D4)
- **Why.** STANDARDS section 21 row 9 (`STANDARDS.md:746`) and TEL-03 ("until root-caused with WPR or PIX on an idle
  machine", `:541`). The shared log's 921 `outside` frames of 165 ms or more come from contended dev runs, so they
  prove nothing about an idle machine.
- **What.** With the reservation held and others' cores below 1:
  - 30 min of scripted play: street 10 waves, quest 1 Dock 9, survival 10 waves;
  - the release build, both vsync on as shipped (mailbox) and vsync off;
  - per-session hitch logs (PF-02), counted by cause.

  If any `outside` or `pump` frame over 50 ms appears, repeat it under WPR (OC-4) and read the main thread's CPU
  usage (precise) and its wait chains around that frame with WPA or `wpaexporter`.
- **Acceptance.** One of two:
  - 0 `outside` frames over 50 ms in 30 idle minutes. A decision line closes the standing risk on this host, with the
    census attached and a re-check on a Deck;
  - a named cause with its stack, and a follow-up item.
- **Size.** 4 h plus the owner's 20 min if elevation is used. **Depends on.** PF-02, PF-14.

### PF-09 Shader baker and the first launch with a cold cache (lane C; prewarm part in lane B; D3-D5)
- **Why.** WLD-07 says to export with the shader baker (`STANDARDS.md:238`), and no preset does. First-use compiles
  were 25-89 ms (`docs/decisions.md:69`). A Deck's first run starts with an empty cache
  (`docs/handheld/LEDGER.md:444`). `ViewPrewarm` covers only CityView's draw lists and FX
  (`features/city/view/view_prewarm.gd:1-12`). The fights' own shaders are not in it: `kill_char.gdshader`, the ink
  hit, sparks, overlays.
- **What.**
  - **a) Baker A/B (lane C).** The baker on and off in `windows-perf`. Verify the 4.7.2 preset key; expected
    `shader_baker/enabled=true`.
    - Cold run: move aside the export's Godot shader and pipeline cache under `%APPDATA%/RTAI Uprising/`. Every export
      shares that folder, so do it only inside the reservation. Leave the NVIDIA driver cache alone.
    - Measure boot -> first frame, pipeline compiles after the loading screen, and hitches in the first 60 s of the
      street and quest 1.
  - **b) Prewarm (lane B).** A fight prewarm for the scenes that do not go through `CityView.prewarm`. It draws each
    fight shader once behind the load.
- **Acceptance.**
  - On a cold launch with the baker: 0 pipeline compiles after the loading screen in the street and quest 1 (30 s
    each).
  - Boot and export-size deltas are recorded.
  - The baker is kept only if the boot does not regress by more than 0.5 s.
- **Size.** 6 h (4 h in C, 2 h in B). **Depends on.** PF-03 (`windows-perf`).
- **Rollback.** The preset key, and `--warm-kills=off` for the prewarm.

### PF-10 Texture policy lint and inventory (lane C, lands D1)
- **Why.** See R4. No lint checks textures. `tools/handheld/bc7_arm.mjs:11` names the folders the owner put under
  BC7, but new imports there default to lossless.
- **Change.**
  - **The lint.** `tools/lint/textures.mjs` adds a lint check `textures`, registered with one line in
    `tools/lint/lint.mjs`. It reads a policy table, `tools/lint/texture_policy.json`:
    - BC7 is required under the approved folders (`docs/decisions.md:1026`). Lossless is required for HUD, UI and
      soft-alpha FX (AST format table, `STANDARDS.md:301-318`).
    - AST-05: at most 4096 px per side and 32 MB on the GPU, unless the file is in an exceptions list that names a
      decision line.
    - AST-03: mipmaps only where a mip filter applies, where that can be known.
    - `detect_3d/compress_to=0`.

    Today's violations go into a frozen baseline that only shrinks, like the `tools/lint/layers.mjs` allowlists. The
    check applies to new or changed `.import` files.
  - **The inventory.** `tools/perf/textures.mjs` prints the GPU MB each folder and format would take if resident, the
    30 largest files, and `.ctex` bytes on disk. This plan's figures came from a scratch version of it.
- **Acceptance.**
  - Lint passes on main with the baseline.
  - A fixture lossless import under `features/characters/art` fails, naming the file and the rule. A 5000 px fixture
    fails.
  - Node tests pass.
- **Size.** 6 h. **Depends on.** nothing.
- **Risk.** It blocks other lanes' art commits. It checks only new or changed files, and the 05 graphics-art lane
  hears about it on D1.

### PF-11 Memory soak and the texture budget (lane C; the cache cap in lane B; D4-D6)
- **Why.** The strip cache keeps every strip for the whole process. Lossless strips are 20-37 MB each, and each pins
  a next-power-of-two staging buffer per transfer worker (LEDGER L9: 208-224 MB on the riot). The exit leak grew to
  1,012 ObjectDB instances.
- **What.**
  - **Soak.** `tools/perf/soak.mjs` runs the street and survival for 20 waves: release, windowed, the bot. Per wave it
    samples:
    - texture MB and video MB (Godot monitors);
    - working set, private bytes, GPU dedicated and shared memory (`tools/handheld/sample.ps1` counters);
    - objects, nodes, orphans, StreetStrips entries, peak concurrent enemies.

    It runs once on the desktop row and once on the `deck` row (iGPU).
  - **The OC-2 study package.** Built on a scratch worktree and never committed:
    - (a) BC7 for the 499 files (`bc7_arm.mjs`);
    - (b) a 2x texel-density cut of the 30 largest strips (Lanczos).

    For each arm: stills at 32, 48 and 64 px/m with the print pass on, PSNR, GPU MB and pck MB.
  - **The cap (lane B), only if the curve breaks the OC-7 budget.** An LRU cap on `StreetStrips`: it evicts the
    least recently drawn strip outside the roster's warm set and reloads on a worker. `--strip-cap=off` is the before.
- **Acceptance.**
  - The per-wave curve for both scenes and both rows.
  - At wave 20, objects and nodes are within 5 % of wave 2, or the leak is named.
  - The OC-2 package is on the director's artifact page by D4.
  - After the owner's verdict, texture MB at wave 20 is inside the budget.
- **Size.** 10 h (lane C), plus 4 h for the cap (lane B, only if needed). **Depends on.** PF-03, PF-10.

### PF-12 The city fight's steady frame (lane B, D4-D6)
- **Why.**
  - Section 20 caps the CPU frame at p99 7 ms (`STANDARDS.md:710`), and the city fight read 11.4-12.2 ms
    contended.
  - On the Deck the main thread at 60 Hz was already estimated at 0.55-0.92 of one Deck core in November
    (`docs/handheld/LEDGER.md:415-416`).
- **What.**
  1. Run `NodeSpans` on the release city fight and the street: quiet window, 3 runs.
  2. Rank the mean spans and the repeatable worst spans.
  3. Cut the top steady costs. Every cut is pixel-identical, behind one flag for the family (`--fight-cuts=off` is
     the before), and committed separately.

  Candidates already named:
  - `GhostFormHud` queues a redraw every frame (0.21 ms);
  - `ViewPitchEase` re-dresses every card at a constant mix (0.29 ms);
  - `prop_occlusion` (0.53 ms, plus the 9-10 ms spikes);
  - `rig_cast_shadows` (0.28 ms) and `rig_depth_sort` (0.21 ms);
  - the n36 overlays (EnemyBars, DamageNumbers, HitTone): price them first with `--hud-fx=off`, then cut with the
    06 frontend-ux area;
  - the kill pieces that took draw calls from 273 to 918: with the 03 combat-balance area.

  Proven patterns: retained draw (FxGround, `docs/decisions.md:456`), skip when unchanged, cull off-screen
  (ArenaFloorView). C++ only for dense loops, and only with a parity test (n10's four kept moves).
- **Acceptance.**
  - Release, quiet window: city fight p99 at or under 7.0 ms; p50 at least 0.4 ms lower than PF-01's baseline, with
    the CI95 clear of the A/A floor; street p99 at or under 7.0 ms.
  - Every kept cut is pixel-identical over 1,200 fixed-fps frames (no frame differs beyond the A/A pair), and its
    `=off` restores the before.
  - If the PF-01 baseline p99 is over 8.5 ms, the week's bar becomes -1.5 ms plus a costed list of the remaining
    excess, sent to the owner.
- **Size.** 14 h. **Depends on.** PF-01, PF-04.
- **Risk.** It touches files that the 03, 05 and 06 areas own. Land small commits with flags, and roll back with the
  flag.

### PF-13 The Deck tier without a Deck (lane C, D5-D7)
- **Why.** Section 20 sets 40 fps at 1280x800 as the target and 30 fps as the hard limit (`STANDARDS.md:729`). The
  game has never run on a device, and the simulator covers only the arena.
- **What.**
  - **Scenes.** `tools/handheld/sim.mjs` gets the PF-03 scenes from a shared preset list.
  - **CPU model.** 8 pinned threads plus a clock cap inside the perf window. Lower the power plan's maximum processor
    state (`powercfg /setacvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMAX <pct>`, then `powercfg
    /setactive SCHEME_CURRENT`). Pick the percentage with a single-thread microbench so one host thread is about one
    Zen 2 Deck thread: a ratio of 0.54 (`docs/handheld/LEDGER.md:16-21`). Restore it in a `finally`, and check it at
    every tool start (OC-5). The old job-object rate cap modelled throughput, not latency, and froze the game
    (`docs/handheld/LEDGER.md:530-540`).
  - **GPU.** The 2-CU iGPU, a pessimistic proxy for the Deck's 8 CUs.
  - **Rows.** `deck`, `deck40`, `deck30`, `deck_ds85`.
  - **Memory per row.** Texture MB, GPU shared memory, private bytes.
- **Acceptance.**
  - A table for city ch 18, street 3 waves and survival 3 waves on each row. Each cell gives:
    - p50, p99 and worst;
    - settled frames over 25 ms and over 33 ms;
    - main-thread cores (`thread_cpu.ps1`);
    - memory.
  - A statement "holds 40 / holds 30 / fails" against section 20, on the simulator.
  - The list of what only a Deck can prove.
  - This feeds OC-8.
- **Size.** 10 h. **Depends on.** PF-03, PF-14.
- **Risk.** A machine-wide clock cap. Only inside the reservation; the restore check is the rollback.

### PF-14 Perf window and reservation (lane A, D1-D2)
- **Why.** Measurements have waited for hours in queues and still run contended:
  - the n35 armedrun re-take was queued from 01:20 to 09:03 (`docs/day/2026-12-01/n35-armedrun/REPORT.md:3-4`);
  - n19: "the machine never went quiet tonight" (`docs/day/2026-11-18/gfx/REPORT.md:19`).
- **Change.**
  - `node tools/perf/reserve.mjs --minutes=<n> --reason=<text>` writes `reservation.json` in the run-ledger folder
    (`tools/lib/run_ledger.mjs`): pid, until, reason.
  - `runGodot` (`tools/lib/godot.mjs`) of any kind except perf waits while a live reservation exists. It prints an
    ETA and never waits past the reservation's end. `GTAI_IGNORE_RESERVATION=1` is the director's escape.
  - A dead holder or a past `until` is ignored.
  - `fight_gate`, the bench, `check.mjs` and `sim.mjs` honour it.
  - `tools/perf/nightly.mjs` runs PF-01's set inside one reservation and writes the LEDGER-ready summary.
- **Acceptance.**
  - Node tests: a reservation makes a stub `runGodot` wait, then releases on time or when the holder dies; a dead
    holder never blocks anyone.
  - The tool tests pass.
  - One real window on D1 night.
- **Size.** 6 h. **Depends on.** OC-3 (the policy).
- **Risk.** It stalls other lanes. Hard cap: 60 min, once a day unless the director asks. Rollback: delete the file.

### PF-15 WLD-08 back on the merge path (lane A, D5)
- **Why.** WLD-08 runs the bench per milestone and on every change under `native/`, `features/city` or
  `features/crowd` (`STANDARDS.md:241`). DEVIATION 2026-11-05 (`docs/decisions.md:629`) took it off the merge path,
  pending an idle-machine bench that never came.
- **Change.** `nightly.mjs` runs `node tools/bench/run.mjs --runs=1` when the integration head touched those paths
  since the last night. The result line goes into the merge note. The director is asked to hold such merges for the
  night's bench. Close or renew the DEVIATION with the data.
- **Acceptance.** One bench PASS, or a named miss, on the week's last integration head inside the window, plus the
  decision line.
- **Size.** 3 h. **Depends on.** PF-14.

**Size total:** about 120 builder-hours, plus the 4 h cap if PF-11 needs it.

| Lane | Items | Hours |
|---|---|---|
| A | PF-01, 02, 03, 04, 05, 14, 15 | 46, plus about 7 h of nightly runs |
| B | PF-06, 09b, 12, 11-cap | 32 |
| C | PF-07, 08, 09a, 10, 11, 13 | 42 |

If the director gives this area only two lanes, the order is:
- A: PF-02, PF-14, PF-03, PF-04, PF-05, PF-01;
- B: PF-06, PF-12;
- C's PF-10 and PF-07 move to A on D1.

---

## 4. Schedule

### 4.1 Lanes and write sets (suggested branch names)

| Lane | Branch | May write | Must not write (owner) |
|---|---|---|---|
| A, gate | `n37-perf-gate` | `tools/perf/**` (except lane C's new `textures.mjs` and `soak.mjs`), `tools/bench/run.mjs`, `tools/lib/run_ledger.mjs` and `tools/lib/godot.mjs` (the reservation only), `project/core/log/hitch_recorder.gd` (+ new `hitch_session.gd`), `project/dev/bench/fight_frames.gd`, `node_spans.gd`, `quest1_frames*.gd`, `project/dev/perf/**`, the attach lines in `project/dev/{gauntlet/gauntlet,survival/survival,range/range}.gd`, a new preset block in `project/export_presets.cfg`, one `run/main_scene.perf` line in `project/project.godot`, the matching tests, an AGENTS.md row, `docs/perf/LEDGER.md` (the week section), `docs/decisions.md` (append) | `features/**` (B and C), `tools/lint/**` (C), `tools/handheld/**` (C) |
| B, fight | `n37-perf-fight` | `project/features/characters/street_strips.gd`, `rivet_strip_warm.gd`, new `project/features/combat/kills/fight_warm.gd`, the load lines in `features/combat/kills/{kill_fall_cells,kill_loose_art,kill_card_fall,gib_card_pieces,kill_char_cells}.gd`, `features/combat/weapons/art/weapon_fx_warm.gd`, `features/player/rivet_held_view.gd`, the PF-12 cuts in `features/souls/ghost_form_hud.gd`, `features/view_pitch/view_pitch_ease.gd`, `features/arena/prop_occlusion.gd`, `features/characters/{rig_cast_shadows,rig_depth_sort,character_rigs}.gd`, the HUD overlays only after agreeing with 06; one `FightWarm.attach` line per dev entry (after A's D2 commit); flags in `boot/launch_args.gd` KNOWN_FLAGS; the tests; LEDGER rows; decisions | `tools/**` beyond the scratch tools in `build/` |
| C, memory, stalls and handheld | `n37-perf-mem` | `tools/lint/textures.mjs` (+ test, policy json, baseline), one registration line in `tools/lint/lint.mjs`, `tools/perf/textures.mjs`, `tools/perf/soak.mjs`, `tools/handheld/**` (sim scenes, a new `cpu_clock.ps1`), the baker key in `export_presets.cfg` (after A's D2 preset commit), the PF-07 fix where it lands (decided with the director), the `.png.import` files under the OC-2 verdict (one scripted commit right after an integration merge, D6), `docs/handheld/LEDGER.md`, LEDGER rows, decisions | `features/**` code (B owns `street_strips.gd`) |

Collision points between the perf lanes are sequenced:
- `export_presets.cfg`: A adds the preset on D2, then C flips the baker on D3.
- The dev entries: A attaches on D2, then B adds its warm line on D3.
- `street_strips.gd`: B only.

### 4.2 Perf windows

One window of up to 60 min a day (OC-3), right after the director's integration merge, before the next dispatch.
During it:
- lane A's builder holds the PF-14 reservation;
- the director dispatches no other Godot work;
- every other `runGodot` waits.

Windows before PF-14 lands (D1) run by announcement plus `--quiet`.

Planned use:

| Window | Used for (lane) |
|---|---|
| W1 (D1 night) | PF-01 set 1 on post-n36 main: `fight_gate` city and horde, base and A/A, 6 rounds; `bench --runs=1` (A) |
| W2 (D2) | repeat W1 if W1 was VOID; else PF-07 confirmation runs (C) |
| W3 (D3) | full PF-01 baseline with street, survival, range and quest 1 (A); PF-09a cold-cache A/B (C) |
| W4 (D4) | PF-08 idle census, plus WPR if OC-4 allows (C); PF-06 timing A/B, warm on/off with min-of-k (B) |
| W5 (D5) | PF-13 clock-capped Deck runs, if OC-5 allows (C); A's nightly |
| W6 (D6) | PF-12 A/B and spans (B); A's nightly |
| W7 (D7) | final nightly on the merged head; real-time captures of ch 18 and a street wave (B) |

### 4.3 Protocol M: how each measurement stays honest

These rules bind all three lanes and any other area quoting perf.

- **M1, counts.** Counts may be taken at any machine state, on the editor binary: draw calls, nodes, objects,
  orphans, texture and video MB, uploads and pipeline compiles after warm-up, cold and late loads, native paths.
  They may be compared with a stored baseline.
- **M2, timings.** Timings only inside a perf window. The rules:
  - the release export, `--fixed-fps 60 --disable-vsync`;
  - 1920x1080 desktop, or the device row's window;
  - `--screen 0`;
  - interleaved arms with the A/A twin; at least 6 rounds, or the count the first quiet A/A sets;
  - a paired CI95 plus a sign test;
  - the load column: others' cores, GPU busy, other GPU processes.

  A timing is VOID when the A/A floor half-width is over 0.3 ms p50, or the median of others' cores is over 2.
  Never compare a wall-clock figure with a stored run.
- **M3, min-of-k.** Use min-of-k for repeatable spikes, and as a cross-check on p99. It needs frames aligned by
  tick, and the alignment rate is printed. It helps with sporadic load, not with a saturated machine.
- **M4, pixel identity.**
  - Film 1,200 fixed-fps frames per arm at 32 px/m, plus 40-48 px/m when the Deck view is touched. Use Movie Maker.
  - Compare with ffmpeg psnr and mse per frame, with an A/A pair beside the A/B. Chunk pop-in frames differ run to
    run (LEDGER F5 and n10), so look at the A/B-only frames.
  - Encode, then **delete the raw `.avi`**. Check that C: has more than 20 GB free before filming.
  - Masters go to `C:\Users\kazda\kiro\gtai-masters\n37\perf\` with a `frames.json`.
- **M5, the LEDGER row.** Every row names the build sha, the scene and flags, the machine state (others' cores median
  and max, GPU busy, Godot count, free RAM), the instrument and its command, the rounds and the A/A floor.
- **M6, one Godot.** One Godot process per lane at a time outside a window. Inside a window, only the holder's
  sequence runs.
- **M7, screen.** Windows go on the secondary screen: `--screen 0` (`fight_gate` and the bench pin it) or `--position
  0,1440`. A window on the other screen cost 10 ms or more a frame in present (`docs/perf/LEDGER.md:848-856`). Never
  write `project/override.cfg` with a resolution: it rode into a gate snapshot once and moved every golden
  (`docs/day/2026-11-27/n32-ghost/REPORT.md`).
- **M8, CPU frequency.** Never change the CPU frequency or power settings outside the reservation (lane C only,
  OC-5).

### 4.4 Day by day

Dates: D1 Wed 12-02, D2 Thu 12-03, D3 Fri 12-04, D4 Sat 12-05, D5 Sun 12-06, D6 Mon 12-07, D7 Tue 12-08.

| Day | Lane A (gate) | Lane B (fight) | Lane C (memory, stalls, handheld) | Window and director |
|---|---|---|---|---|
| D1 | **Lands:** PF-02 hitch recorder v2 (tests, a quest 1 boot with header and named causes). Starts PF-14. | **Lands:** PF-06a cold and late load counters, the two bare loads routed through the cache; count table for arena city and horde. | **Lands:** PF-10 inventory and `textures` lint with its baseline (passes on main, fixture fails). PF-07 step 1, reproduction counts. | W1: PF-01 set 1 on post-n36 main (int-n36 head if not merged). The director tells 05 about the lint. |
| D2 | PF-03 scene attach and `windows-perf` preset (lands early; announced to 02, 03, 06); PF-14 done. | PF-06b FightWarm (kill strips, own pieces, sparks, wrecks, carry change), `--warm-kills=off`. | PF-07 steps 2-4: pump split, env and argument bisect, thread states. | W2 |
| D3 | PF-04 min-of-k, GPU column, VOID, env and export arms. | PF-06c pick-view and wave-edge spikes; PF-06 counts on street, survival and range. | PF-07 fix or decision; PF-09a baker A/B (cold cache, in W3). | W3: full baseline. The director drafts the owner page (OC-1 to OC-7). |
| D4 | PF-05 `check.mjs` and `baseline.json`. | PF-12 spans ranking (W4 or W6); first cuts. PF-09b fight prewarm. | PF-11 soak (20 waves, both rows) and the OC-2 study package; PF-08 census in W4. | W4. Owner verdicts expected D4-D5. |
| D5 | PF-05 planted faults, AGENTS.md row, hand-off to all areas (section 5); PF-15 in the nightly. | PF-12 cuts with pixel films. | PF-13 sim scenes, CPU-clock model (W5 if OC-5 allows). | W5. From D5 every area runs `check.mjs` (section 5). |
| D6 | nightly; triage of the first `check.mjs` FAILs from other areas. | PF-12 A/B in W6; StreetStrips cap if PF-11 needs it. | Apply the OC-2 verdict: one scripted `.import` commit right after the integration merge, re-import, goldens check; PF-13 table; OC-8 data. | W6. OC-8 goes to the owner. |
| D7 | Final nightly on the merged head; LEDGER week section; REPORT. | Real-time captures (ch 18, a street wave; release, vsync on as shipped, ddagrab on the client rect, as `evidence/perf/film_rt.sh`); REPORT. | Deck table final; `docs/handheld/LEDGER.md` section; REPORT. | W7. Director's week page with before/after and the calls. |

---

## 5. Cross-area interfaces

### 5.1 The cheap per-lane perf check other areas run

- **From D5, after PF-05 lands.** A lane whose diff touches `project/features/**`, `project/boot/**`,
  `project/core/render/**`, `native/**`, a `*.gdshader`, or adds or changes a `*.png.import` runs `node
  tools/perf/check.mjs`. It takes about 8-10 min at any machine state and needs no lock. The lane pastes the one-line
  verdict per scene into its REPORT. A FAIL is either fixed or accepted with `--accept-regression="<reason>"`, which
  records the lane name in `tools/perf/baseline.json` for the director to review at the merge.
- **D1-D4 (interim).** The `textures` lint (PF-10, from D1) blocks new lossless art in the BC7 folders and oversized
  textures. Each REPORT carries a **perf note**:
  - nodes or canvas items added per actor;
  - any per-frame `_process` or `queue_redraw` added;
  - new textures with size and format;
  - new shaders, for the prewarm list.

  Lanes quote no ms from a busy machine.
- **Never.** No lane outside 08 quotes a contended wall-clock ms as a result. If a timing matters, it asks for an A/B
  slot in the next perf window, and lane A runs it.

### 5.2 Per area

| Area | 08 needs from it | 08 gives it |
|---|---|---|
| 01 narrative-quests | A scripted path to quest 1's Dock 9 fight (the tick, the pad tape); new dialog and cutscene scenes listed for warm (portraits, fonts) | the `quest1` perf scene; first-use warm of dialog art |
| 02 core-loop-economy | The next wave's roster, or the composer's tier pool, readable before the wave spawns (FightWarm); notice of changes to pick-view timing; peak concurrent enemies when timeouts stack | the street and survival perf scenes and the 20-wave soak; pick-view spike fixes |
| 03 combat-balance | New kill styles, enemy kinds and weapons registered in tables (`signature_kills.json`, `enemies.json`, `weapons.json`) and never built from strings outside them, so FightWarm finds every strip; `check.mjs` on every such lane | zero cold loads on kills; the cost of the kill pieces (draws 273 -> 918) with a fix proposal |
| 04 ai | Native sim changes run parity and wait for the night's bench (WLD-08); squad GDScript cost shows in FightFrames' `loop_ms` | the bench back on the merge path; the sim loop's share per scene |
| 05 graphics-art | Art follows the `textures` lint from D1; the bulk `.import` rewrite (D6) lands at an agreed moment; new shaders added to the prewarm list; FX through FxPool or MultiMesh (WLD-04) | the texture inventory; the OC-2 study (BC7 and texel density stills); the prewarm list |
| 06 frontend-ux | HUD overlay costs priced with `--hud-fx=off` and cut together; the test menu running in `MenuIdle`-style low-processor mode while it is a still menu (the title card went 0.033 -> 0.004 cores, LEDGER L13); a `--open=<mode>` in the test menu, which `perf_entry` can replace or reuse; Deck settings rows (frame cap, draw scale) once OC-8 is decided | overlay costs; font and glyph warm; the Deck row table |
| 07 vehicles-city | Chunk streaming and city-gen changes wait for the night's bench; the traffic sheets (4032x4480 and 2240x4480, over 4096 px) get an AST-05 exception line or a split | the bench (drive, drive48, riot) every night |
| 09 code-health | Review and merge the reservation in `tools/lib/{run_ledger,godot}.mjs`; one line in `tools/lint/lint.mjs`; `tools/gate/run.mjs --perf` and later a `perf-counters` evidence kind; flag retirement that keeps the perf before arms | the perf flag list: **keep** `--strip-prefetch`, `--frame-cap`, `--menu-idle`, `--hud-fx`, `--kill-feed`, `--warm-kills`, `--fight-cuts`, `--strip-cap`; **may retire** `--crowd-readback` (its async arm never became default, `docs/decisions.md:1066`) and `--delta-smooth` (a wash, `docs/decisions.md:1068`), each with a LEDGER note. `boot/launch_args.gd` is at 268 of 300 lines, so 08 adds at most five flags this week: `--hitch-log`, `--warm-kills`, `--fight-cuts`, and `--strip-cap` plus a PF-07 flag only if needed |
| 10 audio-feel | Hit-stop changes alter frames per tick, so report CPU per frame, not per run (n12 B2); new cues go through `SoundBank.prewarm`; haptics cost nothing on the frame | min-of-k alignment that handles hit-stop frames; audio-driver evidence from PF-07 (if the stall is audio) |

### 5.3 Files several areas touch

| File | Perf use (lane) | Other areas | Rule |
|---|---|---|---|
| `project/dev/gauntlet/gauntlet.gd`, `dev/survival/survival.gd`, `dev/range/range.gd` | FightFrames attach and 4 flags (A, D2); FightWarm line (B, D3) | 02, 03, 06 add flags daily | 2-4 lines, early in the day, announced |
| `project/boot/launch_args.gd` | `--hitch-log`, `--warm-kills`, `--fight-cuts`; `--strip-cap` and a PF-07 flag only if needed | all | 268/300 lines; at most 5 flags, one line each |
| `project/export_presets.cfg`, `project/project.godot` | `windows-perf` preset, `run/main_scene.perf`, baker key | 06 (a test preset?), 09 | append only; DEVIATION EXP-04 line |
| `tools/lib/run_ledger.mjs`, `tools/lib/godot.mjs` | reservation | 09 | small, tested, reviewed by 09 |
| `tools/lint/lint.mjs` | `textures` registration | 09 | one line |
| `AGENTS.md` | rows for `check.mjs`, `reserve.mjs`, `hitches.mjs`; `fight_gate` row updated | all | append |
| `features/characters/street_strips.gd` | counters, warm, cap (B) | 05, 03 | B only |
| `features/combat/kills/*.gd` (load lines) | cached loads (B) | 03, 05 | load lines only |
| `features/player/rivet_held_view.gd` | warm on carry change (B) | 03, 10 | one function |
| `features/souls/ghost_form_hud.gd`, `features/view_pitch/view_pitch_ease.gd`, `features/arena/prop_occlusion.gd`, `features/characters/rig_*.gd` | PF-12 cuts (B) | 03, 04, 05 | flag per family; pixel-identical |
| HUD overlays (n36 hudfx) | price and cut (B) | 06 | only with 06's agreement |
| `**/*.png.import` | OC-2 policy (C, D6) | 05, 03 | one scripted commit after a merge |
| `docs/decisions.md`, `docs/perf/LEDGER.md`, `docs/handheld/LEDGER.md` | append | all | append only |

---

## 6. Calls for the owner

The director collects these on the artifact page with selectable options. OC-2's numbers are estimates from this
plan's read-only inventory; PF-11 re-measures them before the verdict.

**OC-1 Steam Deck: priority and hardware.** Section 20 targets 40 fps at 1280x800 (30 fps hard) and says only a real
Deck can settle it. In November the main thread at 60 Hz was estimated at 0.55-0.92 of one Deck core, and three
weeks of content have been added since.
- A: keep the 40 fps Deck target for 1.0 and get a Deck in December: borrow one for a 2-day measuring sprint, or buy
  a used LCD 256 GB. PF-13's protocol runs on it unchanged.
- B: same target; simulator only until the game is finished. This is the stance in `docs/handheld/LEDGER.md:3-6`.
- C: lower the 1.0 goal to Deck "Playable" at 30 fps; simulator only.
- D: desktop only for 1.0.
- **Recommendation: A.** Zen 2 at 4-15 W, the first-run shader cache and Vulkan on RADV cannot be simulated
  (`docs/handheld/LEDGER.md:444`), and December is the cheap moment before a Next Fest decision (STANDARDS Q4).

**OC-2 Texture memory for the street cast.** 499 lossless strips sit in a folder you put under BC7. If all were
resident, they would take 3.29 GB on the GPU.
- A: apply the standing BC7 decision (`docs/decisions.md:1026`) to every file in
  `features/{characters,city,vehicles}/art`, held by the new lint.
  - GPU, worst case: 3.29 -> 0.82 GB.
  - Disk: about +0.58 GB, because BC7 blocks are not compressed in the pck (LEDGER L4). Textures reach about
    1.4 GB on disk, so the EXP-02 pck split becomes due.
  - Pixels move like the n9 switch did, mostly on ink edges.
- B: keep the strips lossless on desktop; BC7 only in a handheld build step (`bc7_arm.mjs` on the export copy, as the
  handheld lane designed it). Desktop stays pixel-exact; there are two texture sets to test.
- C: texel density (AST-06 / Q9). A standing figure is 192 px in the strip (`street_walker_fall.gd:85`) and draws at
  about 54 px at 32 px/m. A 2x cut in the art pipeline gives:
  - GPU 3.29 -> 0.82 GB lossless (0.21 GB with BC7);
  - a smaller pck;
  - pixels that move most at 64 px/m.

  This is art-pipeline work for 05.
- D: stay lossless and cap the strip cache (LRU). No pixel moves; an evicted strip reloads on a worker.
- **Recommendation: A now**, because it restores your own n9 policy and the lint holds it; **C as a study** for a
  later look call, with stills from PF-11.

**OC-3 A daily perf window.**
- A: up to 60 min a day after each integration merge. The director dispatches nothing else, and the reservation
  holds other lanes' Godot runs.
- B: 2 h on D3 and D7 only.
- C: no window. Counts and min-of-k only; no absolute timing claims this week.
- **Recommendation: A.** One hour a day buys every timing claim of the week. Without it the week repeats n12, n31
  and n32: figures that cannot resolve 1 ms.

**OC-4 Elevated tracing for the stall root cause (TEL-03).**
- A: you run one 20-minute elevated session with a prepared script: `wpr` start and stop around 3 launches, on D4.
- B: you create two scheduled tasks with highest privileges and fixed command lines (`gtai-wpr-start`,
  `gtai-wpr-stop`) that builders can trigger with `schtasks /run`. No other elevation.
- C: add your account to Performance Log Users. That allows PresentMon-style present tracing, but not kernel CPU
  sampling.
- D: no elevation. In-engine attribution and thread wait states only.
- **Recommendation: B.** It repeats without you at the keyboard, and the fixed command lines bound the risk. Pick A
  if you prefer no standing elevation.

**OC-5 The Deck CPU model: lower this PC's clock inside the perf window.**
- A: allowed. The power plan's maximum processor state drops for about 20 min inside the reservation; the tool
  restores it and checks it at every start.
- B: not allowed. The Deck CPU stays a model: host ms times 1.84-2.2.
- **Recommendation: A.** The machine is reserved anyway during the window.

**OC-6 Authority of the per-lane perf check.**
- A: from D5, a count regression blocks the merge unless it is fixed or accepted with a reason the director signs.
  Timings stay advisory.
- B: advisory this week, blocking from next week.
- C: perf lanes only.
- **Recommendation: A.** Counts are deterministic, so a FAIL is a real change, and `--accept-regression` keeps
  deliberate costs moving.

**OC-7 Provisional section 20 rows.** The proposed rows:
1. the fight frame (city ch 18, street, survival; release, this host): p99 at most 7 ms, worst settled frame at most
   16.6 ms;
2. first-use work after the loading screen: 0 texture uploads, 0 pipeline compiles;
3. texture memory at the end of a 10-wave street or survival run: at most 1.0 GB on the desktop row and 600 MB on the
   `deck` row (this replaces the "world textures" placeholder for the Deck);
4. no growth: objects and nodes at wave 20 within 5 % of wave 2.

The options:
- A: adopt all four as provisional, with a re-check on a Deck.
- B: adopt rows 1 and 2 only.
- C: leave section 20 as it is.
- **Recommendation: A.**

**OC-8 (arrives D6 with PF-13's table) The Deck's default frame cap.**
- A: keep 60, the auto-picked `deck` row.
- B: default `deck40`. It judders 1:2 until the views draw between ticks (E21, 2-3 days of work).
- C: default `deck30`: an even cadence, 2 ticks a frame.
- **Recommendation:** decide on the table. Keep A if settled frames over 16.7 ms stay under 1 % on the simulated
  `deck` row; else C over B.

---

## 7. Out of scope, or later

- More native ports, such as the rig pose step in C++: only if PF-12 shows the rig step dominates after the cuts. It
  is parity work, and the n10 loop already stopped on two washes in a row.
- Engine-level levers already measured and dropped:
  - the render thread `separate` (L6: WASH, +16 % CPU);
  - Mobile or Compatibility renderers (L1);
  - a custom MSVC template (L7: about 10 % slower per frame);
  - the transfer-worker trim (L9: needs an engine patch; an upstream candidate).
- The D3D12 fence freeze (F19) upstream report. Mailbox stays.
- Drawing views between ticks for a judder-free 40 Hz: after OC-8.
- The spectral ghosts' 2 ms a frame. You rejected a cost pass on 2026-11-20 (`docs/decisions.md:1424`); it comes
  back only if PF-13 shows the Deck row needs it. A retained draw of the 44 circles would then be the pixel-identical
  first step.
- Texel density implementation (05), and the pck split (EXP-02, release and 09).
- What only a real Deck can prove: Vulkan on RADV, Proton, battery hours, thermals, Steam's shader pre-caching,
  suspend on SteamOS, the 90 Hz OLED.
- Switch-class work.
- A Godot debugger-protocol client that would give per-function call counts as a load-independent work metric. A
  good tool, but a 1-2 day build.
- Crash reporting (TEL-04): not a perf item.

---

## 8. Builder briefs

Each block is a paste-ready prompt. The director fills in `<base>` (the integration head the lane is cut from) and
the worktree path.

### 8.1 Lane A brief: `n37-perf-gate`

```text
You are the builder of lane A (perf gate) of the 08 performance week for RTAI: Uprising (repo
C:\Users\kazda\kiro\gtai, internal id gtai, Godot 4.7.2, GDScript + the CitySim C++ GDExtension).
Worktree: <path>, branch n37-perf-gate, cut from <base>.

READ FIRST
- AGENTS.md (binding operational rules) and STANDARDS.md sections 8 (WLD-07, WLD-08), 16 (TEL-03), 17 (EXP-04),
  20 and 21 (rows 9, 16, 17).
- docs/week/2026-12-01/08-performance/PLAN.md: sections 3 (PF-01, 02, 03, 04, 05, 14, 15), 4.3 (protocol M), 5.
- docs/perf/LEDGER.md "Method" and the n10 sections (paired runs, the A/A control, CPU seconds), and
  docs/night/2026-11-09/visual/JOURNAL.md lines 60-140 (fight_gate's birth and its contended baseline).
- tools/perf/fight_gate.mjs, stats.mjs, paired.mjs, ab.mjs; tools/bench/run.mjs; tools/lib/run_ledger.mjs,
  godot.mjs; project/core/log/hitch_recorder.gd; project/dev/bench/fight_frames.gd, node_spans.gd.

SETUP
- node tools/dev/wt_init.mjs (import cache, baked city). If native/godot-cpp is empty, copy it from
  C:\Users\kazda\kiro\gtai\native\godot-cpp. Build both DLLs yourself; never copy old DLLs:
  cd native && scons platform=windows arch=x86_64 target=template_debug, then target=template_release.
  Then one --import.

GOAL (in this order; commit each item as it lands)
1. D1 PF-02: hitch recorder v2. Phase marks (script, flush, pump, physics), the causes script/flush/pump, a session
   header, one file per session with rotation (newest 20 or 8 MB), --hitch-log=<path>, tools/perf/hitches.mjs.
   Acceptance as PF-02. It ships in every build: no per-frame allocation below the 25 ms threshold.
2. D1-D2 PF-14: tools/perf/reserve.mjs, plus the reservation honoured by runGodot (non-perf kinds wait; ETA line;
   max wait = the reservation's end; a dead holder or past `until` is ignored; GTAI_IGNORE_RESERVATION=1).
   tools/perf/nightly.mjs. Node tests. Hard cap 60 min.
3. D1 night W1: PF-01 set 1 on the integration head:
   node tools/perf/fight_gate.mjs --rounds=6 --quiet=1.5 --quiet-wait=900, then
   node tools/bench/run.mjs --runs=1 --wait=0 inside the reservation. LEDGER table (protocol M5).
4. D2 PF-03: FightFrames.attach + --frames/--frames-ticks/--spans/--perf-hud in dev/gauntlet/gauntlet.gd,
   dev/survival/survival.gd and dev/range/range.gd (2-4 lines each; land before noon, tell the director). Quest 1
   via dev/bench/quest1_frames.gd --from=<Dock 9 tick>: verify the tick. FightFrames per-frame texture and video MB
   and mark_play(); summary fields uploads_after_warm, pipelines_after_warm, nodes, objects, orphans.
   windows-perf preset + dev/perf/perf_entry.gd (--open=<arena|street|survival|range|quest1> via the
   TestModeLaunch handoff); DEVIATION EXP-04 line. fight_gate presets street, survival, range, quest1.
5. D3 PF-04: min-of-k, GPU column (nvidia-smi), VOID (--floor-max 0.3 ms p50, --load-max 2.0 cores), arms from
   another export (name@<dir>:flags) and env arms (name:flags^ENV=V), alignment rate, default rounds from a quiet
   A/A. Node tests with fixtures.
6. D3 W3: full PF-01 baseline (city, horde, street, survival, range, quest1 + bench + boot timing).
7. D4-D5 PF-05: tools/perf/check.mjs + tools/perf/baseline.json (tighten-only --update, --accept-regression).
   Prove it with 4 planted faults (cold load on a kill, a never-freed CanvasItem per enemy, a 20-node leak per wave,
   a DLL missing one native method): each must FAIL naming its metric. Report killed/planted. AGENTS.md row.
8. D5 PF-15: nightly.mjs runs the bench when the head touched native/, features/city or features/crowd; close or
   renew DEVIATION 2026-11-05 (docs/decisions.md:629) with data.
9. D6-D7: nightly in each window; triage other areas' first check.mjs FAILs (point them at the metric, never fix
   their code); final LEDGER week section.

WRITE SET: see PLAN.md 4.1, lane A. Do not edit features/**, tools/lint/**, tools/handheld/**.
Shared files (dev entries, export_presets.cfg, project.godot, tools/lib/*.mjs, AGENTS.md): small, append-style
changes only, each announced in your JOURNAL and to the director.

RULES
- AGENTS.md top rules: stage per path (no git add -A/./-u, no stash, no reset --hard), typed GDScript, files about
  200 LOC (300 hard), functions 40 lines or fewer, Log not print, data JSON with schemas.
- A flag for any behaviour change, registered in boot/launch_args.gd KNOWN_FLAGS (268/300 lines: budget at most
  one new flag, --hitch-log) and in each scene's KNOWN_FLAGS.
- Protocol M (PLAN.md 4.3) for every number. Counts any time; ms only in a perf window; VOID when the floor is too
  wide.
- Godot windows on the secondary screen (--screen 0 or --position 0,1440). Never write a resolution into
  project/override.cfg. One Godot at a time outside the window. Delete raw .avi after encoding.

GATES (before each commit, as applicable, and all before the REPORT)
- node tools/lint/lint.mjs
- node tools/tests/run_unit.mjs --changed (add tests for every new function)
- node --test "tools/perf/*.test.mjs" "tools/lib/*.test.mjs" "tools/bench/*.test.mjs"
- node tools/tests/run_scenarios.mjs when FightFrames or the dev entries change
- node tools/mutate/mutate.mjs --file=core/log/hitch_recorder.gd --max=20 (commit first; quote killed/(killed+survived))
- node tools/gate/run.mjs --rev=HEAD at the end (snapshot gate; quote gate.json's lines)
- Play check before the REPORT, on your head, windowed on the secondary screen:
  node tools/dev/run.mjs res://boot/quest1.tscn --windowed --autostart (dev/bench/quest1_frames.gd
  --from=<Dock 9 tick> reaches the fight), and
  node tools/dev/run.mjs gauntlet --windowed --pick-view --seed=7 --bot=average --waves=3 --frames=<abs json>.
  List every frame over 25 ms with its tick and cause from the new hitch log.

DELIVERABLES
- REPORT.md (the director gives the path, today docs/day/<date>/<lane>/REPORT.md), in the repo's REPORT style:
  - summary;
  - per item: what changed (commits), acceptance figures with sources;
  - the nightly tables (or VOID reasons);
  - the planted-fault table;
  - "what does not work", "what blocked you" (minutes lost), owner calls (none expected), next steps.
- docs/perf/LEDGER.md: a new top section "Week 2026-12-02 (n37)" with the nightly tables (protocol M5).
- docs/decisions.md lines, appended:
  - DECISION perf/hitch-recorder-v2;
  - DECISION perf/reservation;
  - DEVIATION EXP-04 windows-perf;
  - DECISION perf/check-counters;
  - DECISION perf/fight-gate-v2 (min-of-k, VOID).

  Each says what was chosen, why, what was rejected, and a re-check trigger.
- evidence/perf/n37/gate/: small JSON and MD summaries; raw logs stay in build/.
```

### 8.2 Lane B brief: `n37-perf-fight`

```text
You are the builder of lane B (fight frame) of the 08 performance week for RTAI: Uprising (repo
C:\Users\kazda\kiro\gtai, Godot 4.7.2). Worktree: <path>, branch n37-perf-fight, cut from <base>.

READ FIRST
- AGENTS.md and STANDARDS.md sections 8 (WLD-04, WLD-07), 20.
- docs/week/2026-12-01/08-performance/PLAN.md: sections 2.3-2.4, 3 (PF-06, PF-09b, PF-11 cap, PF-12), 4.3, 5.
- docs/perf/LEDGER.md L3 (strip prefetch), the n10 items (how a lever is kept: paired A/B with an A/A, pixel films)
  and docs/decisions.md:1127 (combat-art warm), :456 (FxGround retained draw).
- project/features/characters/street_strips.gd, rivet_strip_warm.gd, features/player/rivet_held_view.gd,
  features/combat/kills/{kill_fall_cells,kill_loose_art,kill_card_fall,gib_card_pieces,kill_char_cells}.gd,
  data/tables/signature_kills.json, enemies.json.

SETUP: as lane A (wt_init, godot-cpp copy, build both DLLs with scons, one --import).

GOAL (commit each item as it lands)
1. D1 PF-06a. Cold-miss counters in StreetStrips (path, ms, tick of a get_tex that falls to load() with no earlier
   request) and a late-warm counter (load_threaded_get blocking on an in-flight request). Route
   gib_card_pieces.gd:61 and kill_char_cells.gd:100 through StreetStrips. Count table for the arena city scene
   (fight_gate's city args) and horde, editor binary windowed: counts are valid on a busy machine.
2. D2-D3 PF-06b. features/combat/kills/fight_warm.gd (FightWarm). From data only (signature_kills.json x the
   roster's enemies.json kinds x Rivet's carried weapons), prefetch every strip a kill can show:
   - death cells, fall and between-fall grids;
   - gib, char and collapse cells, own pieces;
   - typed sparks, robot death and wreck strips.
   At the load, and at each pick or breather for the next roster (ask area 02 how to read the next roster; until
   then, the composer's pool for the next tier). RivetHeldView warms a gun's strips when the carried slots change.
   Flag --warm-kills=off = the before (one flag for the whole family). One FightWarm.attach line in each dev entry,
   after lane A's D2 commit.
3. D3 PF-06c. NodeSpans worst_frames on the street: the pick-view open and wave-edge spikes; warm their card art
   and font glyphs. PF-06 acceptance counts on street and survival (10 waves, seeds 7 and 1) and the range demo:
   0 cold, 0 late, 0 uploads and 0 pipeline compiles after warm-up. Pixel films, warm on/off: identical.
4. D4 PF-09b. A fight prewarm for scenes outside CityView.prewarm (kill_char.gdshader, ink hit, sparks,
   overlays), under the same flag.
5. D4-D6 PF-12. Spans ranking (quiet window), then cuts, each pixel-identical, flag --fight-cuts=off = the before,
   one commit per cut:
   - GhostFormHud's per-frame redraw;
   - ViewPitchEase's constant-mix re-dress;
   - prop_occlusion and its spikes;
   - rig_cast_shadows, rig_depth_sort;
   - the n36 overlays: price with --hud-fx=off first; change only with area 06's agreement;
   - the kill pieces: with area 03.
   Keep a cut only if: pixel-identical (1,200 fixed-fps frames vs an A/A pair), and it lowers p50 or the
   repeatable worst beyond the A/A floor in a window A/B (fight_gate --arms=off:--fight-cuts=off,on:).
   A wash is reverted and recorded (LEDGER), as n10 did.
6. D6 (only if PF-11 asks): an LRU cap in StreetStrips, --strip-cap=off = the before.
7. D7: real-time captures, release, vsync on as shipped, ddagrab on the window's client rect
   (evidence/perf/film_rt.sh), with the frame-time graph under each:
   - reel chapter 18 (the fight_gate city scene);
   - a street wave with the pick view.
   Head vs PF-01's baseline export. Masters in gtai-masters/n37/perf/ with frames.json. Delete raw .avi.

WRITE SET: PLAN.md 4.1, lane B. You own street_strips.gd. Do not edit tools/** (scratch tools go in build/ and are
never committed), the dev entries beyond your one line, or another area's files beyond the lines named in PLAN.md
5.3.

RULES
- AGENTS.md top rules.
- Every lever behind its flag, registered in boot/launch_args.gd KNOWN_FLAGS (at most two new flags:
  --warm-kills, --fight-cuts; --strip-cap only if needed) and the entries' KNOWN_FLAGS.
- Protocol M. Ask lane A for window slots; never quote contended ms.
- Secondary screen, one Godot at a time, delete .avi after encoding, at least 20 GB free before filming.

GATES
- node tools/lint/lint.mjs
- node tools/tests/run_unit.mjs --changed
- node tools/tests/run_scenarios.mjs (rigs, kills and views are in scenarios)
- node tools/tests/run_parity.mjs if anything under native/ or the sim changes (it should not)
- node tools/mutate/mutate.mjs --file=features/combat/kills/fight_warm.gd --max=20 (and each cut's file); quote
  killed/(killed+survived)
- node tools/perf/check.mjs once PF-05 lands (D5+): PASS, or an explained --accept-regression
- node tools/gate/run.mjs --rev=HEAD --reels at the end
- Play check: quest1 and the gauntlet --pick-view (as lane A's brief) on your head, warm on; list the frames over
  25 ms by tick and say whether any falls on a kill or a pick.

DELIVERABLES
- REPORT.md:
  - summary in player terms ("a kill no longer hitches");
  - the count tables before/after;
  - the window A/B tables with A/A floors;
  - pixel-identity results;
  - VRAM with warm on/off;
  - kept and reverted cuts;
  - owner calls (the VRAM cost of warming, if large), next steps.
- LEDGER rows in the week section (protocol M5).
- docs/decisions.md lines, one per kept lever and one per revert (DECISION perf/fight-warm, perf/<cut>), each with
  its flag and a re-check trigger.
- evidence/perf/n37/fight/.
```

### 8.3 Lane C brief: `n37-perf-mem`

```text
You are the builder of lane C (memory, stalls, handheld) of the 08 performance week for RTAI: Uprising (repo
C:\Users\kazda\kiro\gtai, Godot 4.7.2). Worktree: <path>, branch n37-perf-mem, cut from <base>.

READ FIRST
- AGENTS.md; STANDARDS.md sections 9 (AST-01..06), 8 (WLD-07), 16 (TEL-03), 17 (EXP-02, EXP-08), 20, 21 (rows 9,
  16, 17).
- docs/week/2026-12-01/08-performance/PLAN.md: sections 2, 3 (PF-07, 08, 09a, 10, 11, 13), 4.3, 5, 6 (OC-2, OC-4,
  OC-5, OC-8).
- docs/perf/LEDGER.md L4/L4b (BC7), L9 + F13 (where memory sits), F19 (the freeze method: cdb, thread states);
  docs/handheld/LEDGER.md sections 3, 4, 7 (the simulator and its caveats); docs/decisions.md:68-71, :457, :1026.
- tools/handheld/{sim.mjs,sample.ps1,bc7_arm.mjs,cpu_cap.ps1}, tools/perf/thread_cpu.ps1, tools/lint/lint.mjs.

SETUP: as lane A.

GOAL (commit each item as it lands)
1. D1 PF-10:
   - tools/perf/textures.mjs (inventory);
   - tools/lint/textures.mjs (lint check `textures`, one registration line in tools/lint/lint.mjs);
   - tools/lint/texture_policy.json: BC7 folders per docs/decisions.md:1026; lossless for HUD, UI, soft FX;
     AST-05 4096 px / 32 MB with an exceptions list naming decision lines; AST-03 mip pairing;
     detect_3d/compress_to=0;
   - a frozen baseline of today's violations that only shrinks, checking new or changed .import files only;
   - node tests with fixtures.
   Tell the director so area 05 knows the same day.
2. D1-D3 PF-07, the about-4 s stall:
   - reproduce (counts, 10 + 10 runs);
   - split "pump" (SceneTree physics_frame / process_frame marks, an early _input mark);
   - bisect with env and argument arms: audio Dummy; SDL_JOYSTICK_WGI/RAWINPUT/HIDAPI=0, SDL_XINPUT_ENABLED=0;
     no --resolution, --screen 1, --fullscreen, --maximized; vulkan --gpu-index 0; crowd bake skipped (a
     scratch hook, never committed);
   - Win32_Thread wait-state polling every 50 ms from 3.0 to 5.5 s, plus thread_cpu.ps1.
   Then a fix behind a flag (=off the before), or containment behind the loading screen, plus a decision line.
   WPR only through OC-4's route. wpr.exe and wpa.exe are in "C:\Program Files (x86)\Windows Kits\10\Windows
   Performance Toolkit"; cdb is not installed.
3. D3 W3 PF-09a, the shader baker A/B in windows-perf (after lane A's D2 preset):
   - verify the 4.7.2 key (expected shader_baker/enabled);
   - cold = the export's Godot shader and pipeline cache under %APPDATA%/RTAI Uprising moved aside, inside the
     reservation only; restore it after; never touch the NVIDIA cache;
   - measure boot, pipeline compiles after the loading screen, and first-60-s hitches in street and quest1.
4. D4 W4 PF-08: the idle census, 30 min scripted, with per-session hitch logs (lane A's PF-02), by cause. If
   an outside or pump frame is over 50 ms, WPR via OC-4.
5. D4-D5 PF-11:
   - tools/perf/soak.mjs: street and survival, 20 waves, desktop row and deck row; per wave texture/video MB,
     working set, private bytes, GPU dedicated/shared, objects, nodes, orphans, StreetStrips entries, peak
     concurrent enemies;
   - the OC-2 study package on a scratch worktree, never committed: BC7 for the 499 files, and a 2x texel-density
     cut of the 30 largest strips; stills at 32/48/64 px/m with print on, PSNR, GPU MB, pck MB.
   Deliver it to the director for the owner page by D4 evening.
6. D5-D7 PF-13:
   - sim.mjs gains street, survival, range and quest1 (shared preset list with fight_gate);
   - tools/handheld/cpu_clock.ps1: sets PROCTHROTTLEMAX inside the reservation only, with the percentage from a
     single-thread microbench (target: host thread = 0.54 of now), restores it in finally, and is checked at every
     tool start; only if OC-5 = A;
   - rows deck, deck40, deck30, deck_ds85; the table per PF-13.
   Feed OC-8 on D6.
7. D6: apply the OC-2 verdict. One scripted commit of the .import files right after an integration merge (agree
   the time with the director and area 05), --import, selftest goldens checked (re-bless only with the director;
   BC7 moved the ink edges at n9).

WRITE SET: PLAN.md 4.1, lane C. Not features/** code (lane B owns street_strips.gd: send it the cap request with
your soak numbers).

RULES
- AGENTS.md top rules.
- Protocol M; counts any time; ms only in the window.
- Power settings only inside the reservation, always restored.
- Secondary screen; one Godot at a time; delete .avi after encoding.
- Every simulator figure is labelled "simulator", never a device claim.

GATES
- node tools/lint/lint.mjs (your new check must pass on main with its baseline)
- node --test "tools/lint/*.test.mjs" "tools/perf/*.test.mjs" "tools/handheld/*.test.mjs"
- node tools/tests/run_unit.mjs --changed for any GDScript change (the PF-07 fix)
- node tools/tests/run_scenarios.mjs if the fix touches boot or the World
- node tools/evidence/run.mjs --no-bench after the OC-2 import change (selftest goldens)
- node tools/gate/run.mjs --rev=HEAD at the end
- Play check: quest1 and the gauntlet --pick-view (as lane A's brief); also the deck row
  (--device=deck40) through sim.mjs on the street scene; list frames over 33 ms by tick.

DELIVERABLES
- REPORT.md:
  - the stall's cause and evidence, before/after counts;
  - the baker result;
  - the census;
  - the soak curves;
  - the texture policy state and the OC-2 numbers measured;
  - the Deck table with "what only a Deck can prove";
  - owner calls OC-2, OC-4, OC-5 (if still open), OC-8, with stills and numbers;
  - next steps.
- LEDGER rows (protocol M5); a new section in docs/handheld/LEDGER.md for PF-13.
- docs/decisions.md lines:
  - DECISION perf/stall-4s (cause, fix, re-check);
  - DECISION perf/texture-lint;
  - DECISION perf/shader-baker;
  - DECISION perf/soak-budget;
  - the OC-2 verdict applied;
  - an AST-05 exception line per file kept over 4096 px or 32 MB (e.g. the traffic sheets), naming the reason.
- evidence/perf/n37/mem/ and evidence/sim/n37/.
```

---

*Read-only sources computed for this plan (scratch scripts, not committed):*
- *the texture inventory over `project/**/*.png.import` on main `28ab137b1`: 2,241 imports, 1,373 lossless, 12 over
  AST-05;*
- *the shared hitch log `%APPDATA%/RTAI Uprising/logs/hitches.jsonl`: 63.8 MB, 334,726 records, 1,773 unparsable,
  about 2,914 runs by frame-counter resets; causes unexplained 306,288, present 17,440, outside 4,710, pipeline
  4,489, render 1,091, game 708.*

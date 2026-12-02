# 08 performance: week REPORT (builder, branch `wk-08-performance`)

Base: `int-week` `046385f62`, merged again at `828367e71` (09 CH-05a lint plug-ins, CH-01a flag registry) and
`768e88fca` (CH-06 debt ledger v2, CH-04 guard). One builder runs the plan's lanes in its two-lane order (PLAN 3).
The machine is shared by 8 builders; the governor's `status.json` read cpu 70-100 % all session. Every figure below is
a COUNT unless it says otherwise. No timing claim is made: no perf window was possible (the director's rule: timings
only when `status.json` cpu < 40). From the director's resource rule on, every Godot/tool run went through
`gtai-cap/gov/env.sh`, one heavy job at a time.

## Items

| Item | State | Commits | Bar | Measured |
|---|---|---|---|---|
| PF-10 texture lint + inventory | DONE | `0f217587f` | lint passes with the baseline; a lossless fixture under a BC7 folder and a 5000 px fixture fail | `node --test tools/lint/textures.test.mjs` 7/7; the plug-in runs inside `lint.mjs` through 09's `tools/lint/checks/` loader |
| PF-02 hitch recorder v2 | DONE; mutation 11/14 killed (79 %, bar 80 %; 6 timeouts on the busy machine) | `8bd041694`, `2a2d7df42`, `489db574d`, `5346122cf` | >= 90 % of frames over 25 ms named (arena city + quest 1 boot); <= 20 us a frame below the threshold | 98.6 % named (71/72), was 8.5 % in the shared log; 1.02 us a frame (GUT microbench, busy machine) |
| PF-14 reservation + nightly | DONE (code + node tests); no real window held | `f12ca80b1` | a reservation makes runGodot wait, releases on time or on holder death; a dead holder never blocks | `tools/lib/reservation.test.mjs` 6/6, `tools/perf/nightly.test.mjs` 4/4, `tools/lib/godot.test.mjs` 18/18 |
| PF-06a cold/late strip counters | DONE | `b2d334d9a` | counts per scene | tables below |
| PF-06b FightWarm | PARTIAL, flag default OFF | `489db574d`, `10476587c`, `5346122cf`, `f2e2972be` | 0 cold, 0 late after warm-up; pixel films on/off identical | every kill-frame decode gone; with 02's next-wave kinds the street drops 27 -> 5 cold (Rivet's load strips and three gun drops left); texture MB +46 to +767; films not taken |
| PF-03 perf scenes + release export | DONE except a quest 1 release preset | `10476587c`, `0cb9518dd`, `c3c52c9e0`, `266f5e397` | frame logs from street/survival/range/quest1 on the release build | FightFrames (+ FightWarm) attach in gauntlet, survival, range; `windows-perf` preset + `dev/perf/perf_entry.gd` (`--open`); fight_gate street/survival/range presets; `FightFrameCounts` (per-frame texture/video/static MB, nodes, objects, uploads after warm-up, `mark_play()`); the release export opened the street and wrote its frame log. Quest 1: `--autostart` is debug-only by design, so no release preset |
| PF-04 fight_gate v2 | DONE (code + node tests); never run in a window | `0cb9518dd`, `c3c52c9e0` | node tests: injected spikes in one run leave the min-series equal to the clean run; VOID; arm parsing | `tools/perf/min_of_k.test.mjs` 5/5, `fight_gate.test.mjs` 6/6; engine-argument arms (`+--audio-driver +Dummy`) for PF-07 |
| PF-05 perf counters check | DONE except the DLL plant and the 10 min bar | `0cb9518dd`, `0d535daaa`, `48c7dc158` | 3 runs identical; 4 planted faults FAIL naming their metric; 3 scenes in <= 10 min | 3 runs identical except the city's orphans 12 -> 13 after the int-week `59e1fb588` merge (accepted, recorded); 3 of 3 built plants FAIL naming their metric (the DLL plant is not built); 11-13 min a run here with governor waits, not timeable quietly yet |
| PF-07 / PF-08 tooling | CODE DONE, measurement owed | `c3c52c9e0`, `c743321fd` | | `tools/perf/stalls.mjs` (frames over 100 ms with tick, engine time and phases; runs with a stall per arm), `tools/perf/census.mjs` (release street + survival, vsync on/off, hitch logs, outside/pump over 50 ms) |
| PF-11 soak | CODE DONE, not run | `c743321fd`, `5346122cf` | objects and nodes at wave 20 within 5 % of wave 2 | `tools/perf/soak.mjs` (per-wave texture/video/static MB, nodes, objects, cold decodes) |
| PF-13 Deck simulator scenes | CODE DONE | `c743321fd` | | `tools/handheld/sim.mjs` gains `fight18`, `street`, `survival`, `range` (the check.mjs presets; the course `city` keeps its own) |
| Quiet-window script | DONE (dry run) | `c3c52c9e0`, `c743321fd` | | `node tools/perf/window_plan.mjs` (section below) |
| OC-4 / OC-5 scripts | PREPARED, not run | `0cb9518dd` | | `tools/perf/wpr_tasks.ps1`, `tools/handheld/cpu_clock.ps1` (`-Check` read 100 %) |
| PF-01, 09, 12, 15 | NOT STARTED: the quiet window (`window_plan.mjs` carries PF-01 and PF-15's bench); PF-09's baker key and PF-12's cuts need the window's numbers first | | | |

### PF-10 Texture policy lint and inventory

- `tools/perf/textures.mjs`: the inventory. On `046385f62`: 2,255 imports, 4,722 MB GPU if all resident, 872 MB
  `.ctex` on disk; lossless 1,387 files 4,345 MB, BC7 840 files 371 MB, DXT 28 files 5 MB.
  `features/characters/art` lossless alone: 502 files, 3,302 MB.
- `tools/lint/textures.mjs` (rules), `tools/lint/checks/textures.mjs` (the CH-05 plug-in),
  `tools/lint/texture_policy.json`, `tools/lint/texture_baseline.json` (635 files frozen: bc7 602, no-mips 19,
  compress-to 9, ast05-mb 7, ast05-side 5). A baseline entry that no longer breaks prints `tighten:`; `--prune`
  drops it. AST-03 is an advisory count (713 imports generate mipmaps).

### PF-02 Hitch recorder v2

- `project/core/log/hitch_phases.gd` (first/last-priority marks, pre/post draw, physics),
  `project/core/log/hitch_session.gd` (session id `<utc>-<pid>`, header line, rotation: newest 20 files, 8 MB in
  all, 2 MB per session), `project/core/log/hitch_recorder.gd` (causes `script`, `flush`, `pump` after the v1
  causes; `attribute_v1` kept; `--hitch-log=<path>`), one line in `project/boot/world.gd` (the World hosts the marks).
- `tools/perf/hitches.mjs <file|dir>`: per session by cause and phase, top frames with ticks; reads the old shared
  log too (`legacy#n` by frame-counter resets).
- Evidence: `evidence/week/08-performance/pf02/named-causes.json`, `city-session.jsonl`, `quest1-session.jsonl`
  (editor binary, windowed 1280x720 on the secondary screen, `--fixed-fps 60`, contended).
- City fight, frames over 25 ms by cause (counts): `script` 58, `flush` 7, `game` 2, `pipeline` 1 (frame 1), `pump` 1
  (frame 9: a start-up pump frame seen in every run, city and quest 1), `unexplained` 1. The flush spikes at frames
  337, 601 and 895 repeat in both runs (deterministic; a PF-12 lead).

- Mutation (`evidence/week/08-performance/pf02/mutate.txt`; 20 of 104 mutants; tests test_hitch_recorder and
  test_hitch_session): the first pass killed 10/20. Five new tests followed (threshold edge, frame count, rounding,
  no-host phases, half-wall phases). Second pass: 11 killed, 3 survived (`:71`, `:74`: rounding of process and render
  CPU ms, which a headless run reads as 0; `:122`: the flush boundary), 6 timed out at 90 s on the busy machine (the
  first pass killed those in 35-60 s). killed/(killed+survived) = 11/14 = 79 %, bar 80 %.

### PF-14 Reservation and nightly

- `tools/lib/reservation.mjs`: `reservation.lock` in the run-ledger folder (`.lock`: the ledger reads every `*.json`
  there as a run entry), `{pid, token, until, reason}`, hard cap 60 min; a dead holder, a past `until` or a torn file
  is reaped. `runGodot` waits for non-perf kinds (one call in `tools/lib/godot.mjs`), an ETA line a minute, never
  past `until`. The holder's children carry `GTAI_RESERVATION=<token>`; `GTAI_IGNORE_RESERVATION=1` escapes.
- `tools/perf/reserve.mjs --minutes=<n> --reason=<text> -- <command>` / `--hold` / `--status` / `--release`.
- `tools/perf/nightly.mjs`: the PF-01 set inside one reservation (fight_gate `--quiet=1.5 --quiet-wait=900` with
  its A/A twin; the WLD-08 bench when the head touched native/, features/city or features/crowd since the last
  night: PF-15), VOID per protocol M2, LEDGER rows to `build/perf/nightly/<date>/summary.md`.

### PF-06 First-use strip decodes in a fight (counts)

Editor binary, windowed on the secondary screen, `--fixed-fps 60`. Counts do not depend on machine load.

| Scene (args) | warm off: cold / late | warm on: cold / late | texture MB at the end, off -> on |
|---|---|---|---|
| city (fight_gate city, 2,100 ticks) | 17 / 1 | 9 / 1 | 930 -> 976 |
| horde (fight_gate horde, 1,800 ticks) | 11 / 0 | 6 / 0 | 547 -> 618 |
| street (gauntlet seed 7, average bot, greedy picks, wheel, pick view, 3 waves) | 27 / 0 | 10 / 0 | 667 -> 1,175 |

- Gone with `--warm-kills=on`: every strip decoded on a kill frame (patrol pistol snap and headgear tumble at tick
  389, SMG stitch at 723, contractor pistol snap at 1037 / 3102, cast fall, fall, SWAT snap at 3491, rocket trooper
  fall), plus contractor attack, cast hit, flinch hit, Rivet's strike, walk8 and run8.
- Left: each foe kind's walk/run sheet on its FIRST appearance (street wave 3 at tick 2931: four sheets in one 74 ms
  frame), Rivet's guard and frames strips, three `<gun>/held.png` drops (weapon art).
- The cost: the street's texture memory at the end rose 508 MB with the warm on (every kill variant of every kind
  that stood, lossless). That is why the flag stays OFF; see "For the owner".
- Evidence: `evidence/week/08-performance/pf06/counts-before.json`, `counts-warm-on.json`; street logs in
  `build/perf/pf03/`.
- Found on the way: a static lambda in `StreetStrips.tick_source` outliving FightFrames crashed the gauntlet at exit
  (0xC0000005); FightFrames now clears it when it writes (`10476587c`).

#### Next-wave warm (02's `BossIntel.next_kinds`, `f2e2972be`)

FightWarm asks `BossIntel.next_kinds(waves)` every 120 frames in a street or yard entry and warms the next wave's
kinds (one kind a scan) before they spawn. It finds BossIntel by class name, so it compiles and stays idle on a tree
without wk 02's commit. That commit (`43400fac0`) is on `wk-02-core` only: int-week did not have it at `9c0805190`,
and merging it here conflicts in `data/loc/en.po` (a generated file) and `launch_flags.json`, so I did not merge it.
The count with it used a TEMPORARY `BossIntel` (the same `compose(next wave)` call through GauntletWaves' composer),
created for one run and deleted, never committed.

Counts on `f2e2972be` (editor binary, windowed, `--fixed-fps 60`):

| Scene | warm off: cold / late | warm on: cold / late | warm on + next wave: cold / late | texture MB at the end: off / on / + next wave |
|---|---|---|---|---|
| city | 17 / 1 | 8 / 1 | - (no waves) | 930 / 976 / - |
| horde | 11 / 0 | 6 / 0 | - (no waves) | 547 / 618 / - |
| street (3 waves) | 27 / 0 | 10 / 0 | 5 / 0 | 667 / 1,175 / 1,434 |

- With the next wave warmed, the street's first-appearance sheets (four in one frame at ticks 2931-2932) are gone.
  Left: `rivet_frames` at tick 1 (the load), `rivet_guard` (tick 340), three `<gun>/held.png` drops (ticks
  3367-3502, weapon art loaded by the drop).
- City and horde have no waves; their leftovers are the roster on screen at the load (ticks -1..9) and the first
  contractor and SWAT walks of a reel with no wave plan (ticks 98, 276).
- The cost grows with it: +767 MB of texture memory on three street waves, lossless. That is OC-2's question.
- Evidence: `evidence/week/08-performance/pf06/counts-next-wave-base.json`, `counts-next-wave-probe.json`.

### PF-04 fight_gate v2

`tools/perf/min_of_k.mjs` (+ tests) and `tools/perf/fight_gate.mjs`: per arm the min-of-k series (frames aligned by
tick and index within the tick, settled frames), p50/p99/max, alignment rate (below 90 % it says to read the
medians), repeatable spikes; GPU busy mean/max and other GPU apps per run (nvidia-smi every 500 ms, checked present);
VOID with exit 3 (`--floor-max` 0.3 ms, `--load-max` 2.0); arms `name@<export dir>:flags` and `name:flags^ENV=V`
(PF-07's env bisect arms). Default rounds from a quiet A/A: not set (no quiet A/A yet).

### PF-05 Perf counters check

`tools/perf/check.mjs` (+ tests), `tools/perf/baseline.json`: city, street, range; draw calls p50/p99/max, nodes
max/end, objects end, orphans end, texture MB end, pipelines after the first 60 sim ticks, cold and late decodes.

| Scene | draws p50 / p99 / max | nodes max / end | objects end | orphans | tex MB | pipelines after warm | cold / late |
|---|---|---|---|---|---|---|---|
| city | 676 / 1075 / 1092 | 3438 / 3276 | 10609 | 12 | 931.8 | 4 | 17 / 1 |
| street | 422 / 596 / - | 1868 / 1865 | 7434 | 0 | 668.7 | 8 | 27 / 0 |
| range (demo, 1,800 ticks) | 279 / 478 / 480 | 1791 / 1741 | 7644 | 0 | 837 | 10 | 29 / 0 |

- Two runs gave identical counts in all three scenes once warm-up was cut by sim ticks (by wall time, range's
  pipelines read 5 then 6: a compile near the edge of a load-stretched second). Late warms race a worker, so they
  get +2 instead of "any rise". Evidence: `evidence/week/08-performance/pf05/run1.txt`, `run2.txt`.
- Third run on the merged head (`evidence/week/08-performance/pf05/run3.txt`): street and range PASS; city FAIL on
  orphans 12 -> 13. The extra orphan arrived with the int-week `59e1fb588` merge (other areas' code) and repeats; the
  baseline accepts it with that reason (its `accepted` list). Uploads after warm-up joined the baseline then.
- Tolerances after three runs: nodes max/end +20 (node and object counts were identical run to run), objects +2 % or
  +50, uploads after warm-up +2 (one run so far), late warms +2.
- Planted faults (`evidence/week/08-performance/pf05/planted.txt`; applied in the tree, run, reverted, never
  committed):

  | Plant | Where | Scene | Metric that FAILED |
  |---|---|---|---|
  | a strip loaded and kept on a kill | `CombatArena.damage`, kill branch | city, street | `tex_mb_end` +35.4 MB |
  | a CanvasItem per enemy, never freed | `ArenaSquad.spawn_member` | city, street | `orphans_end` 13 -> 27, 0 -> 39 |
  | 20 nodes leaked per wave block | `GauntletWaves`, wave line | street | `nodes_max`, `nodes_end` +62 |
  | a native DLL missing one method | not built (scons on the busy machine; check.mjs has no native-path count yet) | | - |

  3 of 3 built plants caught (4 asked). A bare `load()` whose texture is dropped at once leaves no count behind
  (tried first; nothing failed): only a kept texture shows.
- Not yet: the DLL plant with a native fast-path count, and the 10-minute bar (it needs a quiet machine to time).

### PF-03 Release export for the fight scenes

- `windows-perf` preset (feature `perf`, the showcase filters with dev/bots kept for the seeded bots),
  `run/main_scene.perf="res://dev/perf/perf_entry.tscn"`, `project/dev/perf/perf_entry.gd`
  (`--open=<arena|street|survival|range|quest1>`, a registry row: the gauntlet refused it as perf_entry's own flag).
  fight_gate exports `windows-perf` and opens `--open=arena` for city and horde (the before was `windows-showcase`,
  whose main scene was the arena itself).
- Release check (`evidence/week/08-performance/pf03/release-street.txt`): the export opened the street, the bot played
  wave 1, the frame log was written, exit 0. For the window: on this busy machine every third frame waited about
  250 ms in `draw` (the swap), the F-07 present pattern; no timing is claimed from it.
- `project/dev/bench/fight_frame_counts.gd` (split out of FightFrames): per-frame texture, video and static MB,
  nodes, objects; `uploads_after_warm` = frames whose texture MB rose over 0.25 MB after 60 sim ticks.
- FightWarm now works out every enemies.json kind's strip list behind the load: with three new kinds on street
  wave 3 the lists were built in one frame, a 187 ms frame (warm on, tick 2939).

### Quiet-window script (for the director)

`node tools/perf/window_plan.mjs [--dry-run] [--only=<step,...>] [--skip=<step,...>] [--rounds=6]` runs everything
08 owes from a quiet window. Each step holds its own reservation (60 min cap) after waiting up to 15 min for the
governor's `status.json` cpu under 40 %. Dry run: `evidence/week/08-performance/window-plan-dry-run.txt`.

| Step | ~min | What |
|---|---|---|
| pf01-arena | 45 | PF-01 baseline + PF-04 quiet A/A: fight_gate city, horde; exports windows-perf |
| pf01-street | 45 | PF-01: fight_gate street, survival, range |
| bench | 15 | PF-01 / PF-15: the WLD-08 bench, one run |
| boot | 3 | PF-01: boot to first frame (`tools/perf/boot.sh 5`) |
| pf06-ab | 50 | PF-06: `--warm-kills` off/on on city and street, with the A/A |
| pf06-films | 30 | PF-06 / M4: `tools/perf/pixel_ab.mjs` city and street, 1,200 frames off, off, on |
| pf08-census | 50 | PF-08: `tools/perf/census.mjs`, release street + survival, vsync on and off |
| pf07-repro | 15 | PF-07: 10 release city runs, `tools/perf/stalls.mjs` |
| pf07-bisect | 45 | PF-07: arms audio Dummy, SDL joystick backends off, vulkan |

About 5 h in all. It writes `build/perf/window/<stamp>/plan.json` and `ledger.md` (LEDGER rows, protocol M5).

## Flags added (registry rows, area 08)

| Flag | Kind | Default | Before | Sim | Retire |
|---|---|---|---|---|---|
| `--warm-kills` | experiment | off | off | false | keep: perf A/B arm (09 FP-3) |
| `--hitch-log` | capture | - | - | false | keep: a tool run names its own hitch log |
| `--frames`, `--frames-ticks`, `--spans` | capture | - | - | false | keep: the fight frame log / per-node cost |
| `--open` | dev | - | - | false | keep: the windows-perf export picks its fight |

## Decision lines

- [2026-12-02] DECISION perf/texture-lint: lint check `textures` (a 09 CH-05 plug-in, `tools/lint/checks/textures.mjs`) holds every `*.png.import` to `tools/lint/texture_policy.json`: BC7 under `features/{characters,city,vehicles}/art` (the n9 owner call), lossless and no mips for HUD/menus/pad glyphs, lossless for `features/fx/art`, AST-05 4096 px and 32 MB, AST-04 `detect_3d/compress_to=0`; the 635 files that break it on `046385f62` sit in a shrink-only `tools/lint/texture_baseline.json`. Why: new art defaulted to lossless in BC7 folders and nothing held the policy. Rejected: checking only staged `.import` files (the plug-in contract has no staged list; a frozen baseline gives the same result on every tree), and failing on a stale baseline entry (another area's fix would break its lint; it prints `tighten:` instead). Re-check: the OC-2 verdict (05 GA-09 rewrites the 602 `bc7` entries) and the first AST-05 exception line.
- [2026-12-02] DECISION perf/hitch-recorder-v2: the TEL-03 recorder splits each frame over 25 ms into script, flush, draw, pump and physics (HitchPhases marks hosted by the World) and names `script`, `flush`, `pump` after the v1 causes (`script` also when the pass and its flush hold half together); each process writes its own `user://logs/hitches/<utc>-<pid>.jsonl` opened by a session header (Godot version, exe/editor, scene, device row, driver, vsync, window, args hash, pid), rotated to the newest 20 files and 8 MB; `tools/perf/hitches.mjs` summarises. Named share 8.5 % -> 98.6 % on an arena city run and a quest 1 boot. Flag --hitch-log (capture, sim false; retire: keep: a tool run names its own hitch log). Rejected: keeping the shared `hitches.jsonl` (334,726 records, 1,773 torn lines from concurrent appends; left in place for older builds), and a held-open file (open-append-close per record: only frames over 25 ms write). Re-check: a shipped build's first field log, and when `unexplained` passes 5 % of a session.
- [2026-12-02] DECISION perf/reservation: a perf window is a `reservation.lock` in the run-ledger folder (pid, token, until, reason; hard cap 60 min) that makes every non-perf `runGodot` wait with an ETA, never past `until`; a dead holder or a past `until` is ignored, the holder's children carry the token, `GTAI_IGNORE_RESERVATION=1` escapes. `tools/perf/nightly.mjs` holds one for the PF-01 set and runs the WLD-08 bench only when the head touched native/, features/city or features/crowd. Rejected: `reservation.json` (the ledger reads every *.json there as a run entry), and making fight_gate/bench wait (they are the window's own runs). Re-check: the first real window (owner call OC-3) and 09's review of the `godot.mjs` hunk.
- [2026-12-02] DECISION perf/fight-warm: FightWarm (features/combat/kills, attached from FightFrames.attach in every fight entry) asks a worker, through StreetStrips, for every strip a foe kind can show (signature_kills.json rows for that victim, cast_cards.json sheets, its sheets by file name) when the kind first stands in the fight, and for Rivet's strike and gait strips at the load. Counts: cold decodes city 17 -> 9, horde 11 -> 6, street 27 -> 10; every kill-frame decode gone; texture MB at the end +46 / +71 / +508. Flag --warm-kills (experiment, before off, sim false; retire: keep: perf A/B arm). It also warms the next wave's kinds through 02's BossIntel.next_kinds (found by class name; street cold 27 -> 5 with it, texture +767 MB). Default stays OFF: the pixel films are not taken and the memory waits on OC-2. Rejected: a warm list recorded from runs (misses a kill not yet seen), and warming every kind's whole file prefix (about 900 MB for the city roster). Re-check: the PF-06 films, 02's roster hook, the OC-2 verdict.
- [2026-12-02] DECISION perf/fight-scenes: FightFrames attaches in the gauntlet, survival and range (one line each) and `--frames`, `--frames-ticks`, `--spans` are registry rows (capture, sim false; retire: keep), so every fight entry writes the same frame log with strip and node counts. A `windows-perf` export (feature perf, main scene `dev/perf/perf_entry.tscn`) opens the fight `--open` (dev row) names, and fight_gate exports it. Rejected: copying the flags into each entry's KNOWN_FLAGS (09 FP-1), and a scene argument to the release template (refused). Re-check: a quest 1 release preset (it needs a release start path).
- [2026-12-02] DEVIATION EXP-04 windows-perf: a dev-content export preset (`windows-perf`, feature `perf`, dev/ kept except cheats and overlays) beside `windows-bench`/`windows-showcase`, so the fight scenes can be timed on the release template; never shipped. Re-check: when a shipped build carries a perf start path.
- [2026-12-02] DECISION perf/fight-gate-v2: fight_gate reports a min-of-k series per arm (aligned by tick and index within the tick), its repeatable spikes and alignment rate, the GPU busy % and other GPU apps (nvidia-smi), takes arms from another export (`name@dir:flags`) and with env (`name:flags^ENV=V`), and calls a scene VOID (exit 3) when the A/A p50 half-width is over 0.3 ms or others' cores over 2. Rejected: judging p99 under load without a floor (n12's CI [-0.67, +4.88] ms). Re-check: the first quiet A/A sets the default rounds.
- [2026-12-02] DECISION perf/check-counters: `tools/perf/check.mjs` is the per-lane perf gate on counts only (draw calls, nodes, objects, orphans, texture MB, pipelines after the first 60 sim ticks, cold and late strip decodes) against a tighten-only `tools/perf/baseline.json`; a rise needs `--accept-regression`, recorded with lane and reason. Warm-up is cut by sim ticks, not wall time (a busy machine moved a compile across a wall-clock edge), and late warms get +2. Rejected: any wall-clock figure (cannot resolve 1 ms on this machine), and a wall-time warm-up. Re-check: three clean runs and the four planted faults, then owner call OC-6.

## Needs

- 02 / director: wk 02's `BossIntel.next_kinds` (`43400fac0`) on int-week. FightWarm is wired to it (`f2e2972be`)
  and idle until it lands; the count with it is above.
- 05, 07: AST-05 exception lines or splits (the 4030 px strips, the traffic sheets); the policy's `exceptions` list
  takes them with the decision they name.
- 09: review of the `runGodot` reservation hunk (`tools/lib/godot.mjs`, `tools/lib/reservation.mjs`).
- Director: run `node tools/perf/window_plan.mjs` in a quiet window (cpu < 40).
- Director / all lanes: the `textures` lint threw in the pre-commit snapshot (a copy with no `.git`, so
  `git ls-files` failed). Fixed in `c3c52c9e0` (a filesystem walk); until that reaches int-week, any lane's commit
  that lints a snapshot fails `textures`.
- Whoever owns the int-week `59e1fb588` content: the city fight now ends with one more orphan node (12 -> 13).

## For the owner

- OC-2 just got sharper: warming the kill strips and the next wave (no first-use decode on a kill or a spawn: street
  cold decodes 27 -> 5) costs +767 MB of texture memory on three street waves while the strips are lossless. BC7 (option A) would cut that about 4x. The warm stays off until
  you answer OC-2.
- OC-4 (elevated tracing), option B is ready: run `tools/perf/wpr_tasks.ps1` once in an elevated PowerShell; it
  creates `gtai-wpr-start` / `gtai-wpr-stop` with fixed command lines (`-Remove` deletes them).
- OC-5 (clock cap), option A is ready: `tools/handheld/cpu_clock.ps1 -Percent <n> -- <command>` lowers the maximum
  processor state for one command and restores it in `finally`; `-Check` verifies 100 %. Not run.

## Notes

- `tools/debt/accepted.jsonl` carries the dev-folder growth (FightFrames past its soft cap, at 276 lines; its split is
  the next PF-03 step); `baseline.json` was rewritten once before CH-06 landed (`b2d334d9a`, `10476587c`) and taken
  from int-week at the `768e88fca` merge.
- Gate: see the final message (`node tools/evidence/run.mjs --no-bench`).

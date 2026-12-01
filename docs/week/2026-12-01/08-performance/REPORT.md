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
| PF-02 hitch recorder v2 | DONE (mutate not run) | `8bd041694`, `2a2d7df42`, `489db574d` | >= 90 % of frames over 25 ms named (arena city + quest 1 boot); <= 20 us a frame below the threshold | 98.6 % named (71/72), was 8.5 % in the shared log; 1.02 us a frame (GUT microbench, busy machine) |
| PF-14 reservation + nightly | DONE (code + node tests); no real window held | `f12ca80b1` | a reservation makes runGodot wait, releases on time or on holder death; a dead holder never blocks | `tools/lib/reservation.test.mjs` 6/6, `tools/perf/nightly.test.mjs` 4/4, `tools/lib/godot.test.mjs` 18/18 |
| PF-06a cold/late strip counters | DONE | `b2d334d9a` | counts per scene | tables below |
| PF-06b FightWarm | PARTIAL, flag default OFF | `489db574d`, `10476587c` | 0 cold, 0 late after warm-up; pixel films on/off identical | every kill-frame decode gone in city, horde and street; first-appearance walk sheets left; texture MB +46 to +508; films not taken |
| PF-03 perf scenes | PARTIAL | `10476587c`, `0cb9518dd` | four frame logs from fight_gate street/survival/range/quest1 | FightFrames (+ FightWarm) attach in gauntlet, survival, range (one line each), `--frames`, `--frames-ticks`, `--spans` registry rows; FightFrames writes strip counts and end node/object/orphan counts. NOT done: `windows-perf` preset + `perf_entry.gd`, fight_gate presets, per-frame texture MB / `mark_play()` |
| PF-04 fight_gate v2 | DONE (code + node tests); never run in a window | `0cb9518dd` | node tests: injected spikes in one run leave the min-series equal to the clean run; VOID; arm parsing | `tools/perf/min_of_k.test.mjs` 5/5, `fight_gate.test.mjs` 5/5 |
| PF-05 perf counters check | PARTIAL | `0cb9518dd`, `0d535daaa` | 3 runs identical; 4 planted faults FAIL naming their metric; 3 scenes in <= 10 min | 2 runs identical on every count in all 3 scenes; planted faults only as node tests (cold, node leak), not as real plants; about 11-13 min a run on the busy machine (with governor waits) |
| OC-4 / OC-5 scripts | PREPARED, not run | `0cb9518dd` | | `tools/perf/wpr_tasks.ps1`, `tools/handheld/cpu_clock.ps1` (`-Check` read 100 %) |
| PF-01, 07, 08, 09, 11, 12, 13, 15 | NOT STARTED (they need a quiet window or exports; PF-15's rule is in `nightly.mjs`) | | | |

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
- Not yet: the third run, the four real planted faults (node tests cover the cold-load and node-leak rules), the
  native fast-path count, and the 10-minute bar (11-13 min a run here, governor waits included).

## Flags added (registry rows, area 08)

| Flag | Kind | Default | Before | Sim | Retire |
|---|---|---|---|---|---|
| `--warm-kills` | experiment | off | off | false | keep: perf A/B arm (09 FP-3) |
| `--hitch-log` | capture | - | - | false | keep: a tool run names its own hitch log |
| `--frames`, `--frames-ticks`, `--spans` | capture | - | - | false | keep: the fight frame log / per-node cost |

## Decision lines

- [2026-12-02] DECISION perf/texture-lint: lint check `textures` (a 09 CH-05 plug-in, `tools/lint/checks/textures.mjs`) holds every `*.png.import` to `tools/lint/texture_policy.json`: BC7 under `features/{characters,city,vehicles}/art` (the n9 owner call), lossless and no mips for HUD/menus/pad glyphs, lossless for `features/fx/art`, AST-05 4096 px and 32 MB, AST-04 `detect_3d/compress_to=0`; the 635 files that break it on `046385f62` sit in a shrink-only `tools/lint/texture_baseline.json`. Why: new art defaulted to lossless in BC7 folders and nothing held the policy. Rejected: checking only staged `.import` files (the plug-in contract has no staged list; a frozen baseline gives the same result on every tree), and failing on a stale baseline entry (another area's fix would break its lint; it prints `tighten:` instead). Re-check: the OC-2 verdict (05 GA-09 rewrites the 602 `bc7` entries) and the first AST-05 exception line.
- [2026-12-02] DECISION perf/hitch-recorder-v2: the TEL-03 recorder splits each frame over 25 ms into script, flush, draw, pump and physics (HitchPhases marks hosted by the World) and names `script`, `flush`, `pump` after the v1 causes (`script` also when the pass and its flush hold half together); each process writes its own `user://logs/hitches/<utc>-<pid>.jsonl` opened by a session header (Godot version, exe/editor, scene, device row, driver, vsync, window, args hash, pid), rotated to the newest 20 files and 8 MB; `tools/perf/hitches.mjs` summarises. Named share 8.5 % -> 98.6 % on an arena city run and a quest 1 boot. Flag --hitch-log (capture, sim false; retire: keep: a tool run names its own hitch log). Rejected: keeping the shared `hitches.jsonl` (334,726 records, 1,773 torn lines from concurrent appends; left in place for older builds), and a held-open file (open-append-close per record: only frames over 25 ms write). Re-check: a shipped build's first field log, and when `unexplained` passes 5 % of a session.
- [2026-12-02] DECISION perf/reservation: a perf window is a `reservation.lock` in the run-ledger folder (pid, token, until, reason; hard cap 60 min) that makes every non-perf `runGodot` wait with an ETA, never past `until`; a dead holder or a past `until` is ignored, the holder's children carry the token, `GTAI_IGNORE_RESERVATION=1` escapes. `tools/perf/nightly.mjs` holds one for the PF-01 set and runs the WLD-08 bench only when the head touched native/, features/city or features/crowd. Rejected: `reservation.json` (the ledger reads every *.json there as a run entry), and making fight_gate/bench wait (they are the window's own runs). Re-check: the first real window (owner call OC-3) and 09's review of the `godot.mjs` hunk.
- [2026-12-02] DECISION perf/fight-warm: FightWarm (features/combat/kills, attached from FightFrames.attach in every fight entry) asks a worker, through StreetStrips, for every strip a foe kind can show (signature_kills.json rows for that victim, cast_cards.json sheets, its sheets by file name) when the kind first stands in the fight, and for Rivet's strike and gait strips at the load. Counts: cold decodes city 17 -> 9, horde 11 -> 6, street 27 -> 10; every kill-frame decode gone; texture MB at the end +46 / +71 / +508. Flag --warm-kills (experiment, before off, sim false; retire: keep: perf A/B arm). Default stays OFF: the pixel films are not taken, the first-appearance walks need 02's next roster, and the street's +508 MB waits on OC-2. Rejected: a warm list recorded from runs (misses a kill not yet seen), and warming every kind's whole file prefix (about 900 MB for the city roster). Re-check: the PF-06 films, 02's roster hook, the OC-2 verdict.
- [2026-12-02] DECISION perf/fight-scenes: FightFrames attaches in the gauntlet, survival and range (one line each) and `--frames`, `--frames-ticks`, `--spans` are registry rows (capture, sim false; retire: keep), so every fight entry writes the same frame log with strip and node counts. Rejected: copying the flags into each entry's KNOWN_FLAGS (09 FP-1). Re-check: the `windows-perf` preset (PF-03's remainder).
- [2026-12-02] DECISION perf/fight-gate-v2: fight_gate reports a min-of-k series per arm (aligned by tick and index within the tick), its repeatable spikes and alignment rate, the GPU busy % and other GPU apps (nvidia-smi), takes arms from another export (`name@dir:flags`) and with env (`name:flags^ENV=V`), and calls a scene VOID (exit 3) when the A/A p50 half-width is over 0.3 ms or others' cores over 2. Rejected: judging p99 under load without a floor (n12's CI [-0.67, +4.88] ms). Re-check: the first quiet A/A sets the default rounds.
- [2026-12-02] DECISION perf/check-counters: `tools/perf/check.mjs` is the per-lane perf gate on counts only (draw calls, nodes, objects, orphans, texture MB, pipelines after the first 60 sim ticks, cold and late strip decodes) against a tighten-only `tools/perf/baseline.json`; a rise needs `--accept-regression`, recorded with lane and reason. Warm-up is cut by sim ticks, not wall time (a busy machine moved a compile across a wall-clock edge), and late warms get +2. Rejected: any wall-clock figure (cannot resolve 1 ms on this machine), and a wall-time warm-up. Re-check: three clean runs and the four planted faults, then owner call OC-6.

## Needs

- 02: the next wave's roster (kinds) readable before it spawns, so FightWarm can warm the first-appearance walk and run
  sheets (the 6-10 cold decodes left per scene; street wave 3 decodes four at once in one frame).
- 05, 07: AST-05 exception lines or splits (the 4030 px strips, the traffic sheets); the policy's `exceptions` list
  takes them with the decision they name.
- 09: review of the `runGodot` reservation hunk (`tools/lib/godot.mjs`, `tools/lib/reservation.mjs`).
- Director: a perf window (cpu < 40) for PF-01's baseline, PF-04's quiet A/A, PF-06's films and PF-07.

## For the owner

- OC-2 just got sharper: warming the kill strips (no first-use hitch on a kill) costs +508 MB of texture memory on
  three street waves while the strips are lossless. BC7 (option A) would cut that about 4x. The warm stays off until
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

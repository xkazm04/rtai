# 08 performance: week REPORT (builder, branch `wk-08-performance`)

Base: `int-week` `046385f62`, merged again at `828367e71` (09 CH-05a lint plug-ins, CH-01a flag registry). One builder
runs all three lanes in the plan's two-lane order (PLAN 3). The machine is shared by 8 builders and sat at
cpu 100 % in the governor's `status.json` all evening: every figure below is a COUNT unless it says otherwise. No
timing claim is made; no perf window was possible (the director's rule: timings only when `status.json` cpu < 40).
From the director's resource rule on, every Godot/tool run goes through `gtai-cap/gov/env.sh`.

## Items

| Item | State | Commits | Bar | Measured |
|---|---|---|---|---|
| PF-10 texture lint + inventory | DONE | `0f217587f` | lint passes with the baseline; lossless fixture under a BC7 folder and a 5000 px fixture fail | `node --test tools/lint/textures.test.mjs` 7/7; the plug-in loads through 09's `tools/lint/checks/` loader since the `828367e71` merge |
| PF-02 hitch recorder v2 | DONE (mutate not run yet) | `8bd041694`, `2a2d7df42`, `489db574d` (`--hitch-log`) | >= 90 % of frames over 25 ms named on an arena city run and a quest 1 boot; <= 20 us per frame below the threshold | 98.6 % named (71 of 72 frames: city 69/70, quest 1 2/2), was 8.5 % in the shared log; 1.02 us a frame below the threshold (GUT microbench, busy machine) |
| PF-14 reservation + nightly | DONE (code + tests); no real window held yet | `f12ca80b1` | node tests: a reservation makes runGodot wait, releases on time or on holder death; a dead holder never blocks | `node --test tools/lib/reservation.test.mjs` 6/6, `tools/perf/nightly.test.mjs` 4/4, `tools/lib/godot.test.mjs` 18/18 |
| PF-06a cold/late strip counters | DONE | `b2d334d9a` | counts per scene, any machine state | table below |
| PF-06b FightWarm | PARTIAL: flag default OFF; bar not met | `489db574d` | 0 cold, 0 late after warm-up; 1,200 frames pixel-identical on/off | city 17 -> 9 cold, horde 11 -> 6; every kill-frame miss gone; the rest are first-appearance walk sheets (see Needs 02). Pixel films not taken (machine at 100 %) |
| PF-01, 03, 04, 05, 07, 08, 09, 11, 12, 13, 15 | NOT STARTED (PF-15's rule is in `nightly.mjs`) | | | |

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
- What the new causes say about the city fight (counts): frames over 25 ms are `script` 58, `flush` 7, `game` 2,
  `pipeline` 1 (frame 1), `pump` 1 (frame 9, 41-64 ms: the start-up pump stall), `unexplained` 1. The flush spikes
  at frames 337, 601 and 895 repeat in both runs (deterministic).
- The rule "script + flush >= half the wall is `script`" was added after the first run left 4 frames split about
  evenly between the process pass and its flush (11.5 + 10 ms of 25).

### PF-14 Reservation and nightly

- `tools/lib/reservation.mjs`: `reservation.lock` in the run-ledger folder (`.lock`, because the ledger reads every
  `*.json` there as a run entry), `{pid, token, until, reason}`, hard cap 60 min; a dead holder, a past `until` or a
  torn file is reaped. `runGodot` waits for non-perf kinds (`tools/lib/godot.mjs`, one call), prints an ETA a
  minute, never past `until`. Children of the holder carry `GTAI_RESERVATION=<token>`;
  `GTAI_IGNORE_RESERVATION=1` is the director's escape.
- `tools/perf/reserve.mjs --minutes=<n> --reason=<text> -- <command>` / `--hold` / `--status` / `--release`.
- `tools/perf/nightly.mjs`: the PF-01 set inside one reservation (fight_gate with `--quiet=1.5 --quiet-wait=900`,
  A/A twin), the WLD-08 bench when the head touched native/, features/city or features/crowd since the last night
  (PF-15), VOID per protocol M2 (A/A p50 > 0.25 ms or p99 > 1.0 ms, other cores > 2), LEDGER rows in
  `build/perf/nightly/<date>/summary.md`, summary JSON to evidence/week/08-performance/nightly/ (created by the first night).

### PF-06 First-use strip decodes in a fight (counts)

Editor binary, windowed 1280x720 on the secondary screen, `--fixed-fps 60`, fight_gate's city (reel ch 18, 2,100
ticks) and horde (1,800 ticks) args. Counts do not depend on machine load; the ms beside them are contended.

| Scene | warm off: cold / late | warm on: cold / late | texture MB at end, off -> on |
|---|---|---|---|
| city | 17 / 1 | 9 / 1 | 930 -> 976 |
| horde | 11 / 0 | 6 / 0 | 547 -> 618 |

- Gone with `--warm-kills=on`: the contractor pistol snap (tick 1037, the deterministic kill hitch), fall, cast
  fall, attack, cast hit, flinch hit, run; Rivet's strike (tick 321-325) and walk8/run8. The contractor gib grid
  joined the sheets after these runs (not re-run yet).
- Left: each kind's walk/run sheet on its first appearance (ticks -1..9 at the load; contractor at tick 98, SWAT run
  at 276), one late warm (`ped_hat_walk`, at the load), `pistol/held.png` (weapon art, 0.01 ms).
- The first-appearance walks need the next roster before it spawns (PLAN 5.2 asks 02 for it).
- Evidence: `evidence/week/08-performance/pf06/counts-before.json`, `counts-warm-on.json`.

## Flags added (registry rows, area 08)

| Flag | Kind | Default | Before | Sim | Retire |
|---|---|---|---|---|---|
| `--warm-kills` | experiment | off | off | false | keep: perf A/B arm (09 FP-3) |
| `--hitch-log` | capture | - | - | false | keep: a tool run names its own hitch log |

## Decision lines

- [2026-12-02] DECISION perf/texture-lint: lint check `textures` (a 09 CH-05 plug-in, `tools/lint/checks/textures.mjs`) holds every `*.png.import` to `tools/lint/texture_policy.json`: BC7 under `features/{characters,city,vehicles}/art` (the n9 owner call), lossless and no mips for HUD/menus/pad glyphs, lossless for `features/fx/art`, AST-05 4096 px and 32 MB, AST-04 `detect_3d/compress_to=0`; the 635 files that break it on `046385f62` sit in a shrink-only `tools/lint/texture_baseline.json`. Why: new art defaulted to lossless in BC7 folders and nothing held the policy. Rejected: checking only staged `.import` files (the plug-in contract has no staged list; a frozen baseline gives the same result on every tree), and failing on a stale baseline entry (another area's fix would break its lint; it prints `tighten:` instead). Re-check: the OC-2 verdict (05 GA-09 rewrites the 602 `bc7` entries) and the first AST-05 exception line.
- [2026-12-02] DECISION perf/hitch-recorder-v2: the TEL-03 recorder splits each frame over 25 ms into script, flush, draw, pump and physics (HitchPhases marks hosted by the World) and names `script`, `flush`, `pump` after the v1 causes (`script` also when the pass and its flush hold half together); each process writes its own `user://logs/hitches/<utc>-<pid>.jsonl` opened by a session header (Godot version, exe/editor, scene, device row, driver, vsync, window, args hash, pid), rotated to the newest 20 files and 8 MB; `tools/perf/hitches.mjs` summarises. Named share 8.5 % -> 98.6 % on an arena city run and a quest 1 boot. Flag --hitch-log (capture, sim false; retire: keep: a tool run names its own hitch log). Rejected: keeping the shared `hitches.jsonl` (334,726 records, 1,773 torn lines from concurrent appends; it is left in place for older builds), and a held-open file (open-append-close per record: only frames over 25 ms write). Re-check: a shipped build's first field log, and when `unexplained` passes 5 % of a session.
- [2026-12-02] DECISION perf/reservation: a perf window is a `reservation.lock` in the run-ledger folder (pid, token, until, reason; hard cap 60 min) that makes every non-perf `runGodot` wait with an ETA, never past `until`; a dead holder or a past `until` is ignored, the holder's children carry the token, `GTAI_IGNORE_RESERVATION=1` escapes. `tools/perf/nightly.mjs` holds one for the PF-01 set and runs the WLD-08 bench only when the head touched native/, features/city or features/crowd. Rejected: `reservation.json` (the ledger reads every *.json there as a run entry), and making fight_gate/bench wait (they are the window's own runs). Re-check: the first real window (owner call OC-3) and 09's review of the `godot.mjs` hunk.
- [2026-12-02] DECISION perf/fight-warm: FightWarm (features/combat/kills, attached from FightFrames.attach in every fight entry) asks a worker, through StreetStrips, for every strip a foe kind can show (signature_kills.json rows for that victim, cast_cards.json sheets, its sheets by file name) when the kind first stands in the fight, and for Rivet's strike and gait strips at the load. Counts: city cold decodes 17 -> 9, horde 11 -> 6; every kill-frame decode gone; texture MB at the end +46 / +71. Flag --warm-kills (experiment, before off, sim false; retire: keep: perf A/B arm). Default stays off until the pixel films (1,200 frames on/off with an A/A pair) and the first-appearance walks (needs 02's next roster) are done. Rejected: a recorded warm list from runs (misses a kill not yet seen), and warming every kind's whole file prefix (about 900 MB for the city roster). Re-check: the PF-06 films, and 02's roster hook.

## Needs

- 02: the next wave's roster (kinds) readable before it spawns, so FightWarm can warm the first-appearance walk and run
  sheets (the 6-9 cold decodes left per scene).
- 05, 07: AST-05 exception lines or splits (the 4030 px strips, the traffic sheets); the policy's `exceptions` list
  takes them with the decision they name.
- 09: review of the `runGodot` reservation hunk (`tools/lib/godot.mjs`, `tools/lib/reservation.mjs`).

## For the owner

- Nothing to look at yet. OC-4 (elevated tracing) and OC-5 (clock lowering): no script prepared yet.

## Notes

- The governor's `status.json` read cpu 100 % from 21:58 on; no timing was attempted after the rule arrived.
- `tools/debt/baseline.json` was updated once with `--accept-regression` (PF-06a, FightFrames past its soft cap);
  PF-06b nets to no growth.

# d40 gfx: JOURNAL (day run 2026-12-14, branch `d40-gfx` from main `b347063fa`)

## Design note

- Read on main (code, before any run): the n39 look in the boss arena (`dev/arena/arena.tscn`) adds
  (a) `ContactHatch` on the rig shadows (one node, one material) and on every card's own
  `CardContactShadow` (a material per card, drawn behind its card: a batch break per card),
  (b) `PropShadowInk` strokes in the arena floor's held drawing, rebuilt in GDScript every time the
  floor redraws, and the floor redraws on every `ViewMode.revision` bump, i.e. every frame of the
  combined view's pitch ease (`--view=combo`, the view the King measurement uses),
  (c) the street wear pass and its light arrays, (d) the muzzle/clash ground lights.
- The n40 quiet-machine number to beat: King duel p99 10.9 (look off) -> 24.9 ms (look on), draws
  645 -> 720, render CPU 0.47 -> 0.86 ms.
- Worst things, in order: the arena p99 under the default look (verdict shared call 1); the n39 dusk's
  grey fog discs on the kerb (gfx call 2: the fans exist only under `--look-n40`).
- Chosen: (1) a place rule in `LookN39` (`set_place_off`): the arena draws without the look unless
  `--look-n39=on` names it (umbrellas do not bring it there); mounted first by the arena scene
  (`ArenaLookPlace`), lifted when the arena leaves the tree. (2) Measure which part of the look
  makes the hitch before touching it (suspects a/b above), fix the cause if it is cheap, and only
  then decide whether the arena gets the look back. (3) The shop fan becomes the only shop light of
  the dusk/rain street (no flag); the round-2 `shop_window` disc row is removed.
- Machine: at 09:10-09:25 the governor read cpu 100 % (ram 33-63 %); every Godot launch waits.

## Cycles

### 09:07 start
- Read common.md, the gfx lane brief, VERDICT.md, n40-gfx REPORT.
- Baseline ab run (king, look on | off) started, then stopped before it launched (governor wait):
  it would have run on my edits. Measuring instead with explicit arms after the change
  (`--look-n39=on` = main's default in the arena; `RoofLift` is the only `asked()` reader and it
  draws nothing in the arena).
- Code: `LookN39.set_place_off` / `named_on`, `features/arena/arena_look_place.gd`, one hook line in
  `dev/arena/arena_game.gd` (doc lines folded to stay at 299 lines), `test_look_n39_place.gd`.
- Code: shop fans ungated in `StreetLampPools.block_lights`; `shop_window` row removed from
  `lights.json`; `test_sky_n39` asserts the fan with `LookN40.forced = 0`.

### 09:26-09:45 item 1 measured; item 2's cause found
- `ab.mjs --scenes=king --arms="main:--look-n39=on,arena:" --pairs=2` (`build/d40gfx/king1`; machine
  busy: governor cpu 47-100 %, so the p50s drift 11.8-13.6 ms between runs):
  main look p99 46.1 ms (both pairs 46.0/46.1), arena default (look off) p99 23.2 / 20.4 ms;
  draws 719 -> 638; render CPU 1.54 -> 0.92 ms.
- The cause, read off the frame log's own split (`hitch.mjs` in my scratch: worst frames with
  process / flush / draw columns): with the look, frames at ticks ~20-75 each spend ~35 ms in
  **flush** (the deferred `_draw` callbacks), against ~8 ms without it. Ticks 20-75 are the combined
  view's pitch ease into the boss pitch (`ViewPitchEase` -> `ViewMode.set_pitch` -> `revision`),
  and `ArenaFloorView._held` redraws the held floor on every revision bump. Under the look each
  redraw rebuilt `PropShadowInk.strokes` for every prop in GDScript (row clip by
  `Geometry2D.intersect_polyline_with_polygon` + a `draw_line` per stroke): ease-window flush avg
  28.2 ms (look) vs 8.4 ms (off), 56 frames. Outside the ease (tick > 100) p99 22.0 (look) vs
  23.2 ms (off): no difference. So it is not the ContactHatch batch break (that is the +80 draws,
  which do not show in the p99).
- Fix: `PropShadowInk.inked()` keeps each box's [hull, strokes] (keyed by corners+throw; cast_dir and
  cast_k do not move with the pitch), and the strokes go out as one `draw_multiline` instead of a
  `draw_line` each. Lint all 23 pass at 09:45 (before the cache edit was linted for sure).

### 09:50-10:05 the stroke keep, measured
- `ab.mjs --scenes=king --arms="look:--look-n39=on,off:" --pairs=3` (`build/d40gfx/king2`, busy
  machine; per-run p50 8.6-14.4 ms). Per run (`build/d40gfx/split.cjs`):
  | run | steady p50 | steady p99 | ease-window flush avg | ease-window wall avg |
  |---|---|---|---|---|
  | main look (king1) r0 / r1 | 12.3 / 11.8 | 22.0 / 22.8 | **28.2 / 24.9** | 40.2 / 35.9 |
  | look + keep r0 / r1 / r2 | 8.7 / 14.3 / 12.1 | 17.4 / 23.2 / 23.8 | 6.0 / 12.7 / 8.9 | 14.1 / 28.5 / 21.9 |
  | off r0 / r1 / r2 | 13.1 / 9.8 / 9.3 | 20.3 / 18.2 / 18.5 | 6.8 / 8.7 / 7.0 | 15.3 / 19.5 / 16.3 |
- The ease hitch is gone (flush 28 -> 6-13 ms, as off). Whole-run p99 (ab's): look 17.4 / 27.1 / 23.8
  vs off 20.3 / 19.5 / 18.6: medians 23.8 vs 19.5. The look runs that lost were the ones whose p50
  also rose (the machine), but p99 - p50 is still look 8.7 / 12.7 / 11.6 vs off 7.3 / 9.5 / 9.1, and
  the look keeps +82 draws and render CPU 1.40 vs 0.71 ms. Not "within about 1 ms" on this machine:
  **the look stays off in the arena** (item 1 stands). The ease cause is fixed for every place that
  draws prop strokes (the gauntlet's street floor uses the same `PropShadowInk`).

### 10:05-10:12 item 3: the shop fans with the n39 dusk
- Before | after by swapping main's `street_lamp_pools.gd` + `lights.json` in and out of the tree
  (copies in my scratch), same seed and ticks. Frame logs (`build/d40gfx/gframes.mjs`, gauntlet,
  `--sky-n39=dusk`, 1800 ticks; order A B B A): after-0 p50 8.44 / p99 19.4, before-0 15.4 / 26.4,
  before-1 14.6 / 28.1, after-1 11.5 / 23.9. The machine swung between runs (process ms moved as much
  as wall), so the honest read is "no cost shows"; render GPU 1.30 / 2.28 (before) vs 0.94 / 1.01.
- Looked at: tick ~550, block 1 (retail): the four grey 6 m fog discs over road and pavement are
  gone; each shopfront lays its fan across its own pavement and a few metres into the road. The
  lamp post on the left still lays a grey `lamp_pool` disc on the road (next worst thing).
- Takes: `gtai-masters/d40/gfx/dusk_shops_before.mp4`, `dusk_shops_after.mp4` (12 s each),
  `pair_dusk_shop_fans_n39.jpg` (top before, bottom after).

### 10:12-10:35 where the look's +82 arena draws come from
- Probe (TEMP env switches in `ContactHatch.material()` and `StreetWear.mount`, never committed):
  `ab.mjs --arms="look:--look-n39=on,nohatch:...^^D40_NO_HATCH=1,nowear:...^^D40_NO_WEAR=1,off:"`
  (`build/d40gfx/king3`): draws 723 / 723 / 720 / 637. So **not** the ContactHatch material (the
  verdict's first suspect: no draw moves without it) and not the wear pass (-3).
- What is left under the look in the arena is the floor's prop shadows: per prop one tint polygon
  plus one stroke command, each its own draw call (~40 props -> ~80 draws).
- Fix: `PropShadowInk.sweep_all` / `batch`: all of a floor's tints as one triangle array
  (`canvas_item_add_triangle_array`, each convex hull a fan) and all strokes as one `draw_multiline`.
  `ArenaFloorView._casts` and `GauntletPropShadows.draw` collect their boxes and call it once. The
  per-box `sweep` is gone (no caller left). Visual difference: a tint never lies over another box's
  strokes now (all tints first); tints still double where two shadows overlap, as before.

### 10:20-10:40 batched shadows measured; the look goes back on in the arena
- `ab.mjs --arms="look:--look-n39=on,off:"` with the batch (the arena place rule still in):
  - `build/d40gfx/king4` (2 pairs): look p99 12.94 / 12.97, off 23.37 (a busy run, p50 12.4) / 12.30.
    Quiet pair r1: look p50 6.66 p99 12.97 vs off p50 6.37 p99 12.30 (+0.67 ms).
  - `build/d40gfx/king5` (3 pairs, probes removed): look p99 16.53 / 13.15 / 13.55, off 14.08 /
    19.83 / 12.61 (pair diffs +2.45 / -6.68 / +0.94); medians 13.55 vs 14.08 (ab: WASH).
  - Draws: look 562-563, off 639-644 (the look now draws FEWER: the off path still issues one
    flat polygon per prop). Render CPU look 0.83-0.91 vs off 0.57-0.81 ms (the wear pass).
  - Ease window (ticks 15-70) flush avg: look 4.4-4.8 ms, off 4.9-6.3 ms.
- The median pair difference over the five pairs is +0.67 ms: "within about 1 ms". So the brief's
  condition holds and **the look is back on in the arena**: the place rule (`LookN39.set_place_off`,
  `ArenaLookPlace`, its test, the arena_game hook) is removed again; the flag row's note says why.
- Looked at: arena still at tick 400 (`--look-n39=on`), main's per-box shadow code swapped in vs the
  batch: 155 px of 1 024 000 differ by > 24, all on the King's moving car edge; the floor shadows
  are the same. Gauntlet dusk take, the same tick 6 s in, old per-box vs batch: 0 px differ.
- 10:45 slip: `500e69b72` went in with a parse error in `arena_floor_view.gd` (a `float(Variant)`
  cast added while trimming the file under the 200-line soft cap; the commit ran in the same shell
  line as the unit run and did not wait for it). Fixed in the next commit with a typed local;
  `test_prop_shadow_ink,test_survival,test_street_wear,test_sky_n39`: 46 passed. From here the
  commit waits for a green unit run.

### 10:40-10:52 item 4: gauntlet dusk hitches checked; the lamp pool moved to its post
- Gauntlet dusk frame logs with the look on | off (`build/d40gfx/fans/lookon-0`, `lookoff-0`): the
  same five hitches (flush 20-30 ms at ticks 399, 409, 733, 863, 1284) with the look OFF too, so
  they are the street's own redraw (the frames lane's "ground effects redraw"), not the look. Look
  on vs off at dusk: p50 7.03 vs 6.34 ms, render CPU 0.71 vs 0.43 ms, draws 440 vs 424.
- Night on (`--n40=on --sky-n39=dusk`) at wave 1: fans, parked cars and the fight read; nothing new
  to fix there.
- Worst dusk read left (night off): the lamp post's pool, a grey disc floating in the road 3.5 m
  from its post (`INSET_M` 2.0, posts at y -6.5, kerb at -5). Moved to 0.3 m inside the kerb:
  the pool now hugs the kerb under the lamp head; the road in front of it stays dark ground.
  Same-frame pair `gtai-masters/d40/gfx/pair_dusk_lamp_kerb.jpg` (left before, right after).

### 10:55 tooling: `ab.mjs` takes the run ledger's bench.lock
- n40 gfx's "still weak": `tools/perf/ab.mjs` waited 10 minutes on `gtai-n5/bench.lock` (that folder is
  gone, so the exclusive create always failed). It now takes `run_ledger.mjs takeBenchLock()` (the
  machine-wide lock `tools/bench/run.mjs` holds, under `%LOCALAPPDATA%/gtai/runs`) and releases it
  the same way. Checked: take -> holder shows this worktree -> release -> free. All my runs today
  used `--no-lock`.

### 10:55-11:20 gates early, the other arenas, what the look still costs
- `run_unit --changed=main`: 517 passed, 0 failed (LEAK 3 allowlisted). `run_scenarios --changed=main`:
  37 passed, no digest moved.
- The look now ships in every boss arena, so two more bosses, one frame log each (`build/d40gfx/aframes.mjs`,
  seed 2, the boss bot, combined view, 1500 ticks): Kronk look on p99 9.27 vs off 10.50, draws 393 vs
  473. Torque, 3 runs a side alternating: p99 on 10.85 / 8.57 / 7.60 vs off 6.77 / 6.89 / 11.78;
  draws 357 vs 437; render CPU on 0.70-0.87 vs off 0.28-0.47 ms.
- What the remaining ~0.3-0.4 ms of render CPU is (TEMP env probes again, removed after): without the
  wear pass 0.60-0.62 ms CPU, GPU 0.24-0.28; without the contact hatch 0.59-0.63, GPU 0.31-0.37; the
  full look 0.70, GPU 0.42-0.44. So about 0.1 ms CPU each for the wear pass and the hatch and the rest
  spread out; no single cause worth a change today.
- City riot `--sky-n39=dusk`, ab 2 pairs (`build/d40gfx/riot_dusk`, the new bench lock taken and
  released): GPU 0.36 vs 0.27 ms look on/off, p50 3.74 vs 3.43 (WASH), draws equal. (city_bench drew
  no dusk lights in my still: the bench may not apply the sky, so this is the look by day.)
- Take: `gtai-masters/d40/gfx/king_arena_look.mp4`, the King duel's first 14 s with the look.

### 11:20-11:30 one more King pair set on a quieter machine (governor cpu 13 %, no foreign Godot)
- `build/d40gfx/king7` (default = look vs `--look-n39=off`, 3 pairs, the new bench lock): p99 look
  10.38 / 17.53 / 18.79 vs off 12.56 / 12.19 / 14.96; draws 557-564 vs 637-645; render CPU 0.86 vs 0.44.
- The look runs that lost had their whole frame slower in the ease window (process 11.2-11.7 ms vs 6.2
  in the look run that won, the same code), so I read the machine, not the look; the off runs swing the
  same way in `king5` (process 10.8 in off r1). Over all 8 look/off pairs since the batch (king4, 5, 7):
  p99 differences -10.4, -6.7, -2.2, +0.7, +0.9, +2.5, +3.8, +5.3 ms: median +0.8, mean -0.8. Inside
  the noise and inside the 1 ms bar by the median: the look stays on in the arena.
- Smoke (`tools/night/smoke.mjs --only=gauntlet,arena:*,survival --arms=off,on --no-dev`, headless):
  14 runs ok; the one error line (`part_library.gd:34`, a null texture under the dummy renderer in
  `arena:king@on`) is printed by the base too.

### 11:27-11:40 the King opening chart; a long gauntlet run, look on vs off
- `gtai-masters/d40/gfx/king_opening_frames.png`: frame time per frame over ticks 0-110 of the King duel,
  main's look (king1 r1) vs d40's look (king4 r1): 30-50 ms a frame through the ease (ticks ~3-62) on
  main, about 10 ms now. Main's run was on a busier machine; the mechanism is in its flush column.
- Gauntlet, 8000 ticks (to wave ~5), seed 7, look on vs off, two runs a side in the order on, off,
  off, on (`build/d40gfx/g8000*.json`, `win.cjs`): whole-run wall 12.9 / 8.9 ms (on) vs 9.6 / 12.0
  (off); every long slow window (ticks 349-424, 2043-2163, 5904-6609, 6944-7201) flips sides between
  the two sets with the machine. What stays the same in both sets: render CPU +0.2-0.4 ms with the
  look. Nothing else look-shaped; nothing to fix.
- Rain with the n40 look (`--sky-n39=rain --look-n40=on`, tick ~590): the lamp's disc now sits at the
  kerb and its ripple streak runs down from it across the wet road: reads as the lamp's reflection.

### 11:45-11:55 the arena floor during the pitch ease (look independent)
- TEMP probe around `ArenaFloorView._held`'s redraw (removed): each ease frame redraws the held floor
  for ~1.9 ms of GDScript, look on or off (look on 1.8-2.5 ms, off 1.8-1.9 ms); of that the props
  are 1.7-1.9 ms and the dock tiles ~0.2 ms. The props lift with the pitch, so they must redraw; a
  split of tiles from props would win ~0.2 ms a frame: not worth a change today. The floor's first
  draw at load is ~180-205 ms either way (look on or off): loading, not the look.
- Night-on still (`--n40=on`, street take at tick 7000, wave 7, the night's dusk place):
  `gtai-masters/d40/gfx/dusk_n40_wave7.png`.

### 11:48-11:52 a fourth King set (governor cpu 23 % at start)
- `build/d40gfx/king8` (default = look vs off, 3 pairs): p99 14.48 / 11.32 / 15.54 vs 18.69 / 10.37 / 9.77;
  p50 6.96 / 6.81 / 7.20 vs 8.12 / 5.96 / 6.00; render CPU 0.82 vs 0.45; ease-window wall 13.5-15.7 vs
  12.3-13.7 ms.
- All 11 pairs since the batch: p99 look - off = -10.4, -6.7, -4.2, -2.2, +0.7, +0.9, +1.0, +2.5, +3.8,
  +5.3, +5.8 ms: median +0.9, mean -0.3. Borderline on the 1 ms bar by the median, inside the noise.
- What the quiet pairs do show: the look's steady cost, p50 +0.6 to +1.2 ms in the quietest pairs
  (king7 r1/r2, king8 r1/r2), render CPU +0.4. That is the look's price per frame in an arena on this
  machine, not a hitch. Kept on; named in the report as the owner's call to overrule.

### 11:53-12:00 the whole unit suite
- `run_unit.mjs` (all): 7665 passed, 0 failed, 3 skipped; FLAKY 1 (`test_king_warm.gd`, not mine).
- The look's steady price in an arena, per component (king7/king8 steady means, tick > 100): `draw`
  (the render step) 1.43-1.62 ms look vs 0.94-1.09 off, render CPU 0.76-0.95 vs 0.42-0.59; process and
  flush move with the machine. ~0.5 ms a frame, spread over the wear pass, the hatch and the rest.

### 12:00-12:10 tooling: arena and dusk presets in `ab.mjs`
- `tools/perf/ab.mjs` gains `kronk`, `krump`, `servo`, `torque` (the King duel's args with that boss) and
  `gdusk` (the gauntlet's first 1800 ticks under `--sky-n39=dusk`), so the next look change can be A/B'd
  in every arena and at dusk without a hand-made runner. Tried (`build/d40gfx/presets`, 1 pair):
  gdusk look p50 6.59 / p99 11.1 vs off 5.95 / 10.1, render CPU 0.64 vs 0.35; torque look p50 4.40 /
  p99 10.1 (one 93 ms frame at tick 1444: a pipeline compile, `pipelines=1`, render CPU 84.5 ms) vs
  off 4.05 / 6.6 (the same compile at the same tick cost 6 ms there). Run again (`presets2`): the same
  compile at tick 1444 cost 7 ms with the look and the run's p99 was 5.31: a first-compile in the perf
  appdata's fresh cache, not a repeatable look cost.

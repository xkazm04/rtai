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

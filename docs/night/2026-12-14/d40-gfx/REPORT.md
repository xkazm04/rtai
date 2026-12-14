# d40 gfx: REPORT (day run 2026-12-14, branch `d40-gfx` from main `b347063fa`)

Nobody played this by hand. Everything below comes from frame logs measured on the same seed (paired runs,
order alternated), filmed takes and stills I looked at. The machine was shared with two other builders all
morning (governor cpu 15-100 %), so single p99 numbers swing; I give every run.

## Design note in three lines

- Main: the n39 look doubled the King duel's worst frames; the n39 dusk laid a grey 6 m fog disc on the kerb
  at every lit shop, and the lamp post's pool floated in the road 3.5 m from its post.
- Measured first. The cause was not the ContactHatch material (no draw moved without it) but the floor's
  prop pen shadows: rebuilt in GDScript on every frame of the boss pitch ease (~20 ms a frame), and one draw
  call per prop tint and stroke run (+82 draws).
- Chosen: turn the look off in the arena at once (the verdict), fix the cause, and then, inside 1 ms, give the
  arena its look back; ship the shop fans with the n39 dusk; pull the lamp pool to its post.

## What landed

| commit | what the player gets |
|---|---|
| `eb70d5be2` | (superseded the same morning) the boss arena drew without the n39 look by default: King duel p99 46.1 -> 23.2 ms on the busy machine. |
| `fbf8663f6` | The arena's pen shadows are built once, not on every frame of the boss pitch ease: the opening hitch is gone. |
| `c4b4cdc39` | At dusk and in the rain each shop fans its light over its own pavement: no grey fog discs on the kerb (no flag). |
| `500e69b72` + `efaa6967f` | The boss arena keeps the n39 look: a floor's pen shadows go out in two draw calls (arena and gauntlet), and the place rule of `eb70d5be2` is removed again. `efaa6967f` fixes a parse error `500e69b72` shipped with (see "Slips"). |
| `7929142b0` | At dusk a lamp post lights the kerb under its head instead of a grey disc floating in the road. |
| `a69988899` | (tooling) `tools/perf/ab.mjs` takes the machine-wide bench lock (`run_ledger.mjs`) instead of waiting 10 minutes on a lock in a deleted folder. |
| `409649627` | (tooling) `ab.mjs` presets `kronk`, `krump`, `servo`, `torque`, `gdusk` (the gauntlet at the n39 dusk). |
| journal / report | the `d40(gfx): journal ...` and `report ...` commits |

**Reverted / superseded:** the arena place rule (`LookN39.set_place_off`, `ArenaLookPlace`, its test, the
arena_game hook) from `eb70d5be2`, removed in `500e69b72` once the cause was fixed and measured.

**Slips:** `500e69b72` was committed in the same shell line as its unit run and did not wait for it; it held a
`float(Variant)` parse error in `features/arena/arena_floor_view.gd`. Fixed a minute later in `efaa6967f`;
every commit after that waited for a green run. Do not cherry-pick `500e69b72` without `efaa6967f`.

## Flags, and one command

- No new flag. `--look-n39` (arm, default on) keeps its row; its note says the arena keeps it (d40).
- The fans and the lamp at the kerb ship with the n39 dusk, no flag. To see the dusk:
  `node tools/dev/run.mjs res://dev/gauntlet/gauntlet.tscn --windowed -- --bot=average --seed=7 --sky-n39=dusk`
  (the night's own dusk falls at block 5 under `--n39=on` / `--n40=on`).
- The arena with the look: `node tools/dev/run.mjs res://dev/arena/arena.tscn --windowed -- --boss=king --bot=boss --seed=2 --rigs --view=combo`
  (`--look-n39=off` is the before).

## Numbers (baseline -> final)

King duel (`tools/perf/ab.mjs --scenes=king`: seed 2, the boss bot, combined view, fixed 60, 1920x1080, d3d12).
- Main, look on vs off (`build/d40gfx/king1`, 2 pairs, busy): p99 **46.0 / 46.1** vs 23.2 / 20.4 ms; draws
  719 vs 638; render CPU 1.54 vs 0.92 ms. The worst frames sat at ticks ~3-62 (the pitch ease into the boss
  view) with ~35 ms in `flush` (the deferred `_draw` calls): ease-window flush avg 28.2 / 24.9 ms (look) vs
  8.4 / 8.2 (off). Outside the ease p99 22.0 vs 23.2: equal.
- After the stroke keep (`king2`, 3 pairs): ease-window flush 6.0 / 12.7 / 8.9 (look) vs 6.8 / 8.7 / 7.0 (off).
- After the batch (`king4` 2 pairs + `king5` 3 pairs): p99 look 12.94 / 12.97 / 16.53 / 13.15 / 13.55 vs off
  23.37 (busy) / 12.30 / 14.08 / 19.83 / 12.61: median pair difference +0.67 ms (the 1 ms bar). Draws
  **563 (look) vs 640 (off)** (main's look: 719). Render CPU 0.83-0.91 vs 0.57-0.81 ms.
- Final default (`king6`, the arena's default = look, vs `--look-n39=off`, 2 pairs, busy): p99 16.2 / 25.1
  (a run whose p50 rose to 16.7 with the machine) vs 19.5 / 15.1; draws 556-560 vs 640.
- Quieter machine (`king7`, governor cpu 13 %, no other Godot, 3 pairs): p99 10.38 / 17.53 / 18.79 (look) vs
  12.56 / 12.19 / 14.96 (off); the two look runs that lost were slower everywhere (script `process` 11.2-11.7
  vs 6.2 ms in the look run that won, the same code). **All 8 pairs since the batch: p99 look - off = -10.4,
  -6.7, -2.2, +0.7, +0.9, +2.5, +3.8, +5.3 ms; median +0.8, mean -0.8.** Noise is about +-5 ms a pair on
  this machine; nothing look-shaped is left in the worst frames.
- A fourth set (`king8`, 3 pairs, cpu 23 % at start): p99 14.48 / 11.32 / 15.54 vs 18.69 / 10.37 / 9.77. **All 11
  pairs: median +0.9 ms, mean -0.3 ms**: on the 1 ms bar by the median. The quietest pairs show the look's
  steady price instead: **p50 +0.6 to +1.2 ms, render CPU +0.4 ms** in an arena (no hitch).
- Kronk (1 run a side): p99 9.27 (look) vs 10.50; draws 393 vs 473. Torque (3 a side): p99 10.85 / 8.57 /
  7.60 vs 6.77 / 6.89 / 11.78; draws 357 vs 437; render CPU 0.70 vs 0.28-0.47 ms.
- What the look still costs in an arena: about 0.1 ms render CPU for the wear pass and 0.1 ms for the contact
  hatch (env probes, removed), GPU +0.1-0.2 ms. Not a hitch.

Gauntlet at dusk (`--sky-n39=dusk`, seed 7, 1800 ticks, fixed 60, 1920x1080; order A B B A):
- Fans: p50 8.4 / 11.5 (after) vs 15.4 / 14.6 (before); render GPU 0.94 / 1.01 vs 1.30 / 2.28 ms. The machine
  moved between runs (process ms moved as much as wall): no cost shows. Same light count.
- Look on vs off at dusk: p50 7.03 vs 6.34, render CPU 0.71 vs 0.43 ms, draws 440 vs 424. The five 20-50 ms
  hitches of that run (flush at ticks 399, 409, 733, 863, 1284) are there with the look off too: the
  street's own redraw, the frames lane's item, not the look.

City riot (`riotc`, `--sky-n39=dusk`, 2 pairs, `build/d40gfx/riot_dusk`): GPU 0.36 vs 0.27 ms, p50 3.74 vs 3.43
(WASH), draws equal. city_bench drew no dusk lights in my still, so read this as the look by day.

Pixels: the arena floor at tick 400 with main's per-box shadows vs the batch: 155 of 1 024 000 px differ by
more than 24, all on the King's moving car; the gauntlet dusk frame 6 s in: 0 px differ.

## Shared edits

| file | lines | why |
|---|---|---|
| `features/gauntlet/gauntlet_prop_shadows.gd` | ~12 | collects a block's boxes and calls `PropShadowInk.sweep_all` once (was one `sweep` per box) |
| `tools/perf/ab.mjs` | ~30 | the run ledger's bench lock; the arena and dusk presets |
| `dev/arena/arena_game.gd` | 0 net | a hook added in `eb70d5be2`, removed again in `500e69b72` (the file is main's) |

All else is in my row: `core/render/prop_shadow_ink.gd` (`inked`, `batch`, `sweep_all`, `corners_of`; `sweep`
removed), `core/render/look_n39.gd` (back to main), `features/arena/arena_floor_view.gd` (`_casts`),
`features/city/view/street_lamp_pools.gd`, `lights.json` (`shop_window` row removed, two docs),
`launch_flags.json` (the `look_n39` note), `tests/unit/test_prop_shadow_ink.gd`, `test_sky_n39.gd`.

## Digests, lint, unit, scenarios

- `node tools/lint/lint.mjs` (11:43, after the last code commit `a69988899`): **all 23 checks pass** over 3729
  GDScript files.
- `node tools/tests/run_unit.mjs --changed=main` (10:55, after the last GDScript change `7929142b0`):
  **517 passed, 0 failed, 0 skipped** (LEAK 3 allowlisted).
- `node tools/tests/run_unit.mjs` (the whole suite, 11:53-12:00): **7665 passed, 0 failed, 3 skipped**
  (FLAKY 1: `test_king_warm.gd test_his_art_is_listed_with_the_bust_sheets_first`, passed on its re-run; not a
  file of mine; LEAK 77 allowlisted).
- `node tools/tests/run_scenarios.mjs --changed=main` (10:55-11:05): **37 passed, no digest moved.** Every change
  is render only; the only sim-adjacent file touched (`arena_floor_view.gd`) draws, it does not step.
- Smoke (`tools/night/smoke.mjs --only=gauntlet,arena:king,arena:kronk,arena:krump,arena:servo,arena:torque,survival
  --arms=off,on --no-dev`, headless): 14 runs ok; one error line in `arena:king@on`
  (`features/characters/part_library.gd:34`, a null texture under the dummy renderer) that the base prints too.
- Not run: `tools/selftest/run.mjs` (the city look goldens): no city drawing changed (`PropShadowInk` and
  `StreetLampPools` are arena / gauntlet only; the removed `shop_window` row had no city reader).

## Takes worth the owner's two minutes (`gtai-masters/d40/gfx/`, `frames.json` best first)

1. `pair_dusk_shop_fans_n39.jpg`: the n39 dusk, wave 1, same frame: main (top) with four grey fog discs, d40
   (bottom) with the shop fans. `dusk_shops_before.mp4` | `dusk_shops_after.mp4` (12 s each).
2. `king_opening_frames.png`: frame time per frame over the King duel's opening, main vs d40, both with the
   look (30-50 ms a frame through the ease on main, about 10 ms now). `king_arena_look.mp4`: those 14 s filmed.
3. `pair_dusk_lamp_kerb.jpg`: a lamp post at dusk, before (left) | after (right); `dusk_lamp_after.mp4`.
4. `dusk_n40_wave7.png`: night on (`--n40=on`), wave 7 at the night's dusk place with the fans and the lamp at
   the kerb.

## Calls for the owner

1. **The look is back on in the boss arena** (the verdict let gfx do this if the cause was fixed inside
   1 ms: the hitch is gone; p99 over 11 pairs is +0.9 ms by the median, inside this machine's noise; the
   look's steady price is about +0.6 to +1.2 ms p50 a frame in an arena). Recommend: keep it; play one King
   duel and say if the arena reads worse with the pen shadows and the wear than without (`--look-n39=off`
   is the before). If you would rather spend that millisecond on the fight, the off switch for the arena
   is a few lines (it was `eb70d5be2`).
2. **Lamp pools at the kerb.** Recommend keeping them; if a lamp now reads as too small a light, the next step
   is the pool's radius (one row), not moving it back into the road.

## Still weak

- The look costs ~0.3-0.4 ms render CPU and ~0.15 ms GPU in an arena (wear pass, contact hatch, the rest
  spread out). Not measured on the Deck, where the two per-pixel light loops are the number to get.
- With `--look-n39=off` the arena floor still issues one flat shadow polygon per prop (~80 draws); nobody
  runs that by default, so I left it.
- The gauntlet's 20-50 ms street-redraw hitches (look on or off) are the frames lane's.
- The arena floor's FIRST draw at load is 180-205 ms of GDScript (look on or off; prop textures and cards
  loading): it is inside the duel's first, 124-136 ms frame. A warm-up item for the frames lane.
- During the boss pitch ease the held arena floor redraws every frame (~1.9 ms: props 1.7, tiles 0.2), look
  on or off; the props lift with the pitch, so only a cheaper prop draw would help.
- The p99 numbers today come from a shared machine; a quiet-machine pair of the King duel (look on / off on
  this branch) is still worth one run before the next look change.
- The n40 night's own weak points are untouched (rain never stops, small splashes, a damp-only pavement).

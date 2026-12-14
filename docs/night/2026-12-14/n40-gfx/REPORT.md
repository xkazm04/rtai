# n40 gfx: REPORT (flag `--look-n40`, on under `--n40=on`)

Nobody has played this by hand. Everything below comes from filmed takes and stills I looked at, at the
same seed (gauntlet, `--bot=average --seed=7`, 1280x800, fixed 60), flag off against on.

## Design note in three lines, and how it looks now against main

- Main under `--n40=on`: day reads well. At dusk every lit shop put a 6 m grey **fog disc** on the kerb (over
  the road, the pavement and the roof). Rain existed only as a whole-run `--sky-n39=rain`: sparse strokes,
  dark puddle blobs, and no reflection anywhere.
- Chosen: rain as a **place** in `sky_places.json` that falls like the dusk does (grade, water and rain fade
  in on the sim tick), with the wet street drawn into the existing wear print (one uniform gates it all), and
  the shop light reshaped as a **fan out of the shopfront**.
- Now, under `--n40=on`: from block 8 (wave 8) it starts to rain over 8 s. The road soaks dark. Each shop's
  light fans over its own pavement, and each lamp, shop and siren lays a ripple-broken streak down the wet
  road. Puddles hold only a light's core, and running feet leave small splash crowns. At dusk (blocks 5-7)
  the fog discs are gone: the shops light their own pavements, and the road stays a clean dark ground for the
  fight.

## What landed

| commit | what the player gets |
|---|---|
| `db66d215c` | Rain as a place: from block 8 the street soaks under falling rain, with lamp and shop streaks on the wet road and puddles that catch the light. Also the `--look-n40` switch, the `rain` grade and the late-tick take tool. |
| `89c992dae` | The rain street's puddles hold only a light's core and lift less, so the soaked road stays dark under a fight. |
| `f33bbbebe` | At dusk and in the rain a shop's light fans out of its front across the pavement, instead of a grey fog disc on the kerb. |
| `cccddf8b0` | Feet splash on the wet street (a crown and a wet spot behind every running fighter). Shop fans reach 3 m into the road. |
| `8ee9f3e8b` | The street's drop rings run on the sim clock, so a filmed or replayed rain is the same twice. |
| `3c8e9153e` | In the rain a lamp is mirrored in the water as a broken ripple column, its pool almost gone into the wet road. |
| `ae9a438b0` | (dev) The street take films any scene by drawn frame; the city chase in the rain was checked. |
| journal / decision commits | `0a68bb1d1`, `eaf4c8859`, and the decision lines |

**Tried and reverted**
- Wet blotches on the pavement. They hardly showed on the narrow pavement strips, and they printed a
  camouflage pattern over every roof. Filmed, then reverted.
- The first two splash prints were too small to read: a 0.6 px ring the size of a rain-drop ring, laid under
  the body. Rebuilt once, then kept.

## Flags, and one command

- `--look-n40` (experiment, default off, `sim: false`; on under `--n40=on`; an explicit `--look-n40=off`
  wins). Render only.
- `--street-take` (capture, dev): `dev/n40_gfx/street_take.tscn` only.
- See it (the rain place at wave 8, fast-forwarded to the moment):
  `node tools/dev/run.mjs project/dev/n40_gfx/street_take.tscn --windowed --fixed-fps=60 --bot=average --seed=7 --n40=on --street-take=9960,11160,2,<abs dir>`
  The play line `--n40=on` reaches it at wave 8. The rain everywhere from the first wave:
  `--n40=on --sky-n39=rain`.

## Numbers (baseline -> final)

- **Frame time** (`tools/perf/ab.mjs --scenes=riotc`, 2 ABBA pairs, the city riot under `--sky-n39=rain`,
  `--look-n40=off -> on`, `build/evidence/perf/n40gfx_rain`; machine busy, cpu 75-80 %, 3 of 4 runs CONTENDED):
  - GPU: 0.44 -> 0.45 ms (WASH).
  - p50: 4.43 -> 4.51 ms (WASH, +-0.48).
  - p99: 10.52 -> 9.22 ms (noise).

  Not measured: the gauntlet's own frame time with its shop fans, and the Deck.
- **Rain place timing** (seed 7, the average bot, headless): wave 8 opens on tick 9978; the log reads
  `block 8: rain falls over 480 ticks`.
- **Lights on screen at dusk** (retail block): 4 radial 6 m discs -> 4 fans of 6.5 m. The road area they cover
  is much smaller (stills; I did not count pixels).
- **Replay determinism of the rain print**: two runs, seed 7, tick 3000, rain -> 0 px differ. The drop rings
  are on the sim clock now.

## Shared edits

| file | lines | why |
|---|---|---|
| `features/gauntlet/gauntlet_view.gd` | 2 | `FootSplash.attach` (null unless `--look-n40`) |

All other files are in my row:
- `core/render/*`, `assets/shaders/street_wear|grade_ink|ground_light`;
- `features/city/view/street_sky|street_lamp_pools|foot_splash`;
- `lights.json`, `sky_places.json` and its schema;
- `dev/n40_gfx/`, `launch_flags.json` (two rows), `tools/debt/accepted.jsonl` (dev growth, three lines);
- my tests: `test_rain_place`, `test_foot_splash`.

## Digests, lint, unit, scenarios at the end

(Run at 03:05-03:20, after the last code change of cycle 7.)
- `node tools/tests/run_unit.mjs --changed=int-n40`: **7463 passed, 0 failed, 3 skipped** (LEAK 73 allowlisted).
  `core/render` sits under everything, so this is in effect the full suite.
- `node tools/tests/run_scenarios.mjs --changed=int-n40`: **37 passed, no digest moved.** All the work is render
  only (`sim: false`). With `--look-n40` off, every new term is multiplied by 0 or skipped.
- `node tools/lint/lint.mjs`: all 23 checks pass (the commit hook's full run on `ae9a438b0`, and on each later
  commit).

## Takes worth the owner's two minutes (`gtai-masters/n40/gfx/`, `frames.json` best first)

1. `rain_place_after.mp4` (20 s) beside `rain_place_before_dusk.mp4`: wave 8, the rain sets in on the play line.
2. `pair_rain_place_11000.jpg`: the same frame, off | on.
3. `rain_streaks_2x.png`: one shop in the rain, 2x (fan, ripple streak, strokes).
4. `pair_dusk_shop_fans_7000.jpg`, and `dusk_fall_after.mp4` | `dusk_fall_before.mp4`: dusk without the fog discs.
5. `rain_pick_view_tilt.png` (your tilt view), `city_chase_rain_n40.png`, `streak_ladder_vs_ripple_2x.png`.

## Calls for the owner

1. **Where the rain lives.** From block 8 (wave 8) to the end of the run, three blocks after the dusk. My
   recommendation: keep it, so the late run is its own act (day, then dusk, then rain). The other answer is to
   let it pass at a later block; that is one data row.
2. **How dark the rain is.** The `rain` grade (paper 0.64) sits between dusk (0.74) and night (0.58). On film
   the fight reads: Rivet, the cops, blood and tracers all stay clear. Recommend keeping it; the dial is one row.
3. **Rain in the city.** Only the gauntlet has a rain place. The city takes rain fine under
   `--sky-n39=rain` (checked on the chase). Recommend a city rain place (a chase or a free-roam night), once
   you have played the gauntlet's.
4. **The shop fans for the n39 dusk too.** They exist only under `--look-n40`. Recommend shipping them with it:
   the n39 dusk's fog discs are the worst frame of that place.

## Still weak (what a player would still notice), and what I would do next

- Dusk lamp posts (alley, underpass) still lay a 3.6 m grey disc on the road. A lamp over the road is a disc,
  but it reads as haze. Next: a brighter core and a harder edge for `lamp_pool` under the n40 look.
- On a narrow pavement a south shop's fan reaches about 4 m into the road (a north one about 3 m).
- The pavement does not read wet; only the road does. My one try printed camouflage on the roofs (reverted).
  Next: a pavement mask from the street's own data, not from tone.
- The foot splashes are small at 32 px/m and I have only seen them in stills. Next: look at them in motion and
  at 48 px/m.
- The rain never stops once it starts, and it has no sound (audio is not this lane's).
- Not measured: the gauntlet's frame time with the fans, the Deck, and the quiet-machine CPU pairs for the
  look default. The governor read 57-80 % cpu all night and never went under 30 %, so that n39 debt is still
  owed.

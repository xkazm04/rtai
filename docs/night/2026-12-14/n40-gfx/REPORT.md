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
  fight. In a chase at dusk, the headlights throw a short beam that fades out, instead of two wide flat grey
  wedges.

## What landed

| commit | what the player gets |
|---|---|
| `db66d215c` | Rain as a place: from block 8 the street soaks under falling rain, with lamp and shop streaks on the wet road and puddles that catch the light. Also the `--look-n40` switch, the `rain` grade and the late-tick take tool. |
| `89c992dae` | The rain street's puddles hold only a light's core and lift less, so the soaked road stays dark under a fight. |
| `f33bbbebe` | At dusk and in the rain a shop's light fans out of its front across the pavement, instead of a grey fog disc on the kerb. |
| `cccddf8b0` | Feet splash on the wet street (a crown and a wet spot behind every running fighter). Shop fans reach 3 m into the road. |
| `8ee9f3e8b` | The street's drop rings run on the sim clock, so a filmed or replayed rain is the same twice. |
| `3c8e9153e` | In the rain a lamp is mirrored in the water as a broken ripple column, its pool almost gone into the wet road. |
| `79bbf624a` | A north shop's fan starts behind its own glass, so on a narrow pavement it lights the window, not half the road. |
| `7f74ee19c` | A lamp post at dusk lays a crisp two-band disc of light instead of soft haze. |
| `8ecdcf0e2` | The rain's streaks cost a GPU wash again: cheap rejects beside each streak and on the pale print. |
| `b8218ee22` | In the rain the pavement by the road soaks in dark blotches; the roofs stay dry. |
| `c6a060d3a` | At dusk a car's headlights throw a shorter, softer beam instead of two big flat grey wedges (asked by the vehicles lane: every chase falls to dusk under `--n40=on`). |
| `ae9a438b0` | (dev) The street take films any scene by drawn frame; the city chase in the rain was checked. |
| journal / decision / report | `0a68bb1d1`, `eaf4c8859`, `8dfdb2194`, `291ec5e20`, `eeb0ef40b` |

**Tried and reverted**
- Wet blotches on the pavement, chosen by tone. They hardly showed on the narrow pavement strips and printed
  a camouflage pattern over every roof. Filmed, then reverted. The second try (`b8218ee22`) only wets pale
  pixels within 1.6 m of the road's charcoal.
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

- **Frame time, the city riot** (`tools/perf/ab.mjs --scenes=riotc`, 2 ABBA pairs, `--sky-n39=rain`,
  `--look-n40=off -> on`, `build/evidence/perf/n40gfx_rain`; machine busy, cpu 75-80 %, 3 of 4 runs CONTENDED):
  - GPU: 0.44 -> 0.45 ms (WASH).
  - p50: 4.43 -> 4.51 ms (WASH).
- **Frame time, the gauntlet in the rain** (its own frame log, `--frames-ticks=2400`, `--n40=on --sky-n39=rain`;
  `build/n40gfx/ff`):
  - First build, 3 ABBA pairs, render GPU p50: **+0.14 to +0.80 ms**. On was higher in every pair.
  - After two cheap rejects in the streak loop (`8ecdcf0e2`), 2 ABBA pairs: **-0.13 / +0.13 ms, a wash**.
  - Frame p50 stayed at 8-9 ms either way (CPU-bound).
  - Not measured on the Deck.
- **The quiet-machine reading for the n39 look default** (owed since n39). Governor cpu 5-21 %, 0 of 12 runs
  CONTENDED. `ab.mjs --scenes=riotc,king --arms="base:--look-n39=off,look:" --pairs=3`,
  `build/evidence/perf/n40gfx_quiet`:
  - City riot: p50 3.34 -> 3.36 ms (WASH), p99 8.37 -> 7.82 (WASH), render GPU 0.27 -> 0.36 ms.
  - **Arena, King: p50 5.94 -> 6.43 ms (LOSS), p99 10.92 -> 24.89 ms (LOSS in every pair), draws 645 -> 720,
    render CPU 0.47 -> 0.86 ms.**

  The default-on n39 look costs a p99 hitch in the boss arena. The busy-machine runs of n39 hid it. See
  Calls, item 5.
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

The headlight change touches no call site: the vehicles lane's `vehicle_lamps.gd` keeps asking for
`headlight`, and under `--look-n40` that name maps to the `headlight_soft` row (`LookN40.swap_kinds`).

All other files are in my row:
- `core/render/*`, `assets/shaders/street_wear|grade_ink|ground_light`;
- `features/city/view/street_sky|street_lamp_pools|foot_splash`;
- `lights.json`, `sky_places.json` and its schema;
- `dev/n40_gfx/`, `launch_flags.json` (two rows), `tools/debt/accepted.jsonl` (dev growth, three lines);
- my tests: `test_rain_place`, `test_foot_splash`.

## Digests, lint, unit, scenarios at the end

Final run at 04:16-04:28, after the last code change (`c6a060d3a`):
- `node tools/tests/run_unit.mjs --changed=int-n40`: **7465 passed, 0 failed, 3 skipped** (LEAK 73 allowlisted).
  `core/render` sits under everything, so this is in effect the full suite.
- `node tools/tests/run_scenarios.mjs --changed=int-n40`: **37 passed, no digest moved.** All the work is render
  only (`sim: false`). With `--look-n40` off, every new term is multiplied by 0 or skipped, and every new kind
  row is unused.
- `node tools/lint/lint.mjs`: **all 23 checks pass.**

## Takes worth the owner's two minutes (`gtai-masters/n40/gfx/`, `frames.json` best first)

1. `rain_place_after.mp4` (20 s) beside `rain_place_before_dusk.mp4`: wave 8, the rain sets in on the play line.
2. `pair_rain_place_11000.jpg`: the same frame, off | on.
3. `rain_streaks_2x.png`: one shop in the rain, 2x (fan, ripple streak, strokes).
4. `pair_dusk_shop_fans_7000.jpg`, and `dusk_fall_after.mp4` | `dusk_fall_before.mp4`: dusk without the fog discs.
   These were filmed before the last two small changes (the north fans set back, the lamp disc).
5. `boss_wave_in_rain.png`: wave 10 played in the rain; the fight reads. `wet_pavement_2x.png`: the kerb side
   of the pavement soaked.
6. `pair_headlight_soft_2x.png`: the chase's headlights at dusk, off | on.
7. `rain_pick_view_tilt.png` (your tilt view), `city_chase_rain_n40.png`, `streak_ladder_vs_ripple_2x.png`,
   `pair_lamp_disc_2x.png`.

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
5. **The n39 look default in the boss arena** (measured tonight on a quiet machine): p99 doubles in the King
   duel (10.9 -> 24.9 ms; +75 draws, +0.4 ms render CPU). The city does not move. My recommendation: keep the
   look on in the city and the gauntlet, but turn it off in the arena (`--look-n39=off` there) until the
   arena's extra draws are found and cut. One gfx cycle next night. I have not profiled it. The first suspect
   is the `ContactHatch` material on every actor's contact shadow (a material per item can break the canvas
   batch: +75 draws). The second is the street print's light arrays, rewritten on every tick that a muzzle
   light changes.

## Still weak (what a player would still notice), and what I would do next

- Dusk lamp posts are now a crisp 3 m two-band disc (`lamp_disc`). That is a small gain: on the dark road it
  can still read as a pale coin more than as light.
- On a narrow pavement a south shop's fan reaches about 4 m into the road (a north one about 3 m).
- The pavement reads only a little damp (blotches near the kerb). On the wide plaza pavements the far side
  stays dry.
- The foot splashes are small at 32 px/m and I have only seen them in stills. Next: look at them in motion and
  at 48 px/m.
- The rain never stops once it starts, and it has no sound (audio is not this lane's).
- The n39 look default hitches in the boss arena (p99 10.9 -> 24.9 ms; see Numbers). It was found at 04:44
  and is not fixed. The Deck is not measured.
- Tooling: `ab.mjs` waits 10 minutes for `gtai-n5/bench.lock` because that folder no longer exists.

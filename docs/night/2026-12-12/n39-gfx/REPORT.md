# n39 gfx: REPORT (round 1, written from the journal at the start of round 2)

Round 1's session was cut off before this file was written; every line below is taken from
`JOURNAL.md` and the commits, nothing was re-measured for it. Round 2 rewrites this into one report
for the whole night.

The city's look moved toward the poster behind `--look-n39=on` (also on under `--n39=on`; an
explicit `--look-n39=off` wins): the street is drawn (cracks, patches, tyre arcs, oil, puddles),
every actor stands on a hatched ink shadow leaning down-right, the pavement's joints carry dirt up
close. An opt-in sky, `--sky-n39=day|dusk|rain` (NOT under `--n39`), gives a dusk grade, rain
strokes, a wet street and lamp pools printed as drawn discs of light.

## Design note in three lines

- Base, beside `docs/readme/poster-city-look.jpg`: the road is one empty flat grey field, actors
  stand on airbrushed grey blobs while props throw hatched ink shadows, and nothing says "a street
  at a time of day". Paper tooth, riso dots and the world's ink outline were already at the target.
- Chosen: one print overlay that reads the printed frame, finds the flat charcoal by tone and a
  flatness test and draws world-anchored wear in ink and paper only: every scene gains at once, it
  lies under the actors, and neutral inks cannot break the colour law.
- Rejected: generated asphalt textures (reach only the baked city, not the gauntlet / arena floors)
  and a world-canvas layer (gauntlet and arena draw ground and props in one canvas item).

Against the base: the gauntlet and the arena gain most (their floors were empty); quest 1's baked
asphalt already carried cracks, so the city gains the shadows and the dirty joints, little on the
road itself.

## What landed

| commit | what the player gets |
|---|---|
| `567e1577b` | the road is drawn: cracks, patches, tyre arcs, oil and puddles on the flat charcoal |
| `7a8492aa3` | rigs, Rivet and card foes stand on hatched ink shadows; the opt-in dusk and rain sky with lamp pools |
| `002d99fc0` | calmer wear under a fight: paler cracks, fewer and quieter puddles, lighter patches |
| `dd7fddda4` | the city crowd (MultiMesh) stands on the same hatched shadow |
| `1fbf7d403` | lamp pools print as drawn discs of light (new light kind `lamp_pool`, 3 bands, 2 m inside the kerb) |
| `bc44df59c` | the pavement's joints, cracks and the foot of every prop carry dirt |
| `d4ec8cd50` | the render and shader READMEs name the look, its flags and dials |
| `42b7e7987` | pavement dirt never sits against blood, vermilion or teal on the ground (only neutral ink gathers it) |
| `c2b382043` | the pavement dirt is zoom-gated (none up to 36 px/m, all from 46) and the flag reads are cached |

Tried and reverted: hatching the flat prop shadows in the same screen pass. On the city block the
props and their cast shadows draw on the actor canvas above every print layer, so the pass never
sees them; in the arena and gauntlet there is no such tint to find (96-996 stray pixels a frame).

## Flags, and one command

- `--look-n39=on` (render only, `sim: false`), on under `--n39=on`.
- `--sky-n39=day|dusk|rain` (render only), opt-in, never switched by `--n39`.
- `node tools/dev/run.mjs` lists the entries; the filmed ones were the gauntlet
  (`dev/gauntlet/gauntlet.tscn --bot=average --seed=7 --look-n39=on [--sky-n39=rain]`), the gauntlet
  stills (`dev/gauntlet/gauntlet_stills.tscn`), `film.mjs quest1` and `film.mjs arena`.

## Numbers

Frame time, `tools/perf/ab.mjs`, 1920x1080, d3d12, fixed 60, vsync off. Every run of the night was
contended by nine other builders except the last two rows.

| scene | arm | p50 ms | gpu ms | render cpu ms | draws | when |
|---|---|---|---|---|---|---|
| king (arena boss fight) | base | 9.68 +-0.91 | 0.40 | 0.63 | 641.5 | 23:44, contended |
| king | look | 10.52 +-1.52 | 0.67 | 0.70 | 642.7 | |
| king | look + rain | 7.38 +-0.40 | 0.68 | 0.51 | 641.2 | |
| riotc (city riot, 400 actors, 32 px/m) | base | 4.08 +-0.22 | 0.32 | 0.64 | 654.6 | 23:44, contended |
| riotc | look | 4.68 +-0.15 | 0.41 | 0.73 | 655.5 | |
| riotc | look + rain | 5.00 +-0.24 | 0.44 | 0.76 | 656.5 | |
| riotc, final look with ungated dirt | base -> look | 3.58 / 4.34 -> 4.80 / 5.11 | +0.17 | +0.17 | | 00:45, quiet: **+25 %** |
| riotc, final look, dirt zoom-gated | base -> look | 4.67 / 4.81 / 4.11 -> 4.35 / 4.48 / 4.43 | 0.30 -> 0.39 | 0.73 -> 0.71 | | 00:55, 3 pairs: inside the spread |

Not measured: the pavement dirt's cost above 46 px/m (quest 1, the arena, the city block), where
its eight screen taps per paper pixel are actually on.

Colour law, PaletteTokens gates counted on PNG stills before -> after (city block, quest 1, arena,
both gauntlet frames, final look): blood, vermilion, teal **+0 px**; cop blue -2 / -12 px (a stroke
crossing a boot edge).

Flag proof (arena film, same seed): flag off vs the still from the start of the night 0 px;
`--n39=on` vs `--look-n39=on` 0 px; `--n39=on --look-n39=off` vs base 0 px.

## Shared edits

- `project/core/render/print_stage.gd`, `project/features/city/view/city_view.gd`: both print hosts
  build their overlays through `LookOverlay.mount_all(look)` (three lines less each).
- `project/features/characters/rig_cast_shadows.gd`, `card_contact_shadow.gd`,
  `project/features/city/view/city_crowd_contact.gd`: the contact hatch material and its slide
  (null when the flag is off). `rig_cast_shadows.gd` crossed 200 lines (202), accepted in the ledger.
- `project/features/gauntlet/gauntlet_view.gd`: three lines, the lamp pools under a dusk / rain sky.
- `project/core/render/light_layer.gd`: six lines, lamps lit on the dusk grade.
- `project/dev/frames/quest1_clip.gd`: reads the flag table itself; `film.mjs quest1` could not
  compile before (an -s script named the `LaunchArgs` autoload). Dev only.

## Status at the end of round 1

- `run_unit.mjs --changed=main`: 2058 passed, 0 failed, 2 skipped.
- `run_scenarios.mjs --changed=main`: 46 passed, no digest moved (flag off).
- Lint: green in the commit hook on every commit; a final full lint is not recorded in the journal.
- Images: 0 of 8 used.

## Takes (`C:\Users\kazda\kiro\gtai-masters\n39\gfx\`, best first)

`poster_vs_game.png`, `fight_gauntlet_look_n39.mp4` (20 s), `fight_before_after_split.mp4`,
`pair_gauntlet_street.png`, `pair_city_block.png`, `pair_quest1_pavement.png`, `pair_arena.png`,
`pair_fight_f700.png`, `fight_gauntlet_rain_sky.mp4` (opt-in sky), `dusk_quest1_toner_room.png`.

## Known gaps handed to round 2

- At 32 px/m (the gauntlet) the pavement is clean again (the zoom gate).
- Quest 1 under dusk is just a dimmer street: no lamp post stands in the filmed frames.
- The poster still differs on: flat grey wall / crate / dumpster shadows where the poster hatches
  them; flat poster figures against painted game figures (other lanes' sheets).
- The lamp pools exist on the gauntlet only as synthetic spots; nothing in the fight (muzzle,
  blast) lights the ground.
- Beside a long straight joint the dirt can echo the line at the tap distance.
- Nobody has played any of this by hand.

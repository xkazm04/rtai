# n39 gfx JOURNAL (the city's look)

## Design note (22:05)

Filmed the base at e363c5b36: quest 1 (`film.mjs quest1`, t4000 payphone street, t13700 Dock 9), the gauntlet
street (`dev/gauntlet/gauntlet_stills.tscn`, 1920x1080, 32 px/m, every segment) and the arena (`film.mjs arena`).
Put the gauntlet crosswalk frame beside `docs/readme/poster-city-look.jpg`. Five differences a stranger sees,
biggest first:

1. **Ground detail on the street.** The poster's asphalt is drawn: cracks, tyre arcs, oil blots, patches, a
   manhole. The game's road (where every gauntlet and arena fight happens) is one empty flat grey field.
   Measured tone is the same (game 78,69,70 / poster 82,75,67); the difference is drawing, not value.
2. **Shadow shape and direction.** The poster's figures and props throw short hatched ink shadows, all down-right.
   In the game props and cars do (hatched, down-right) but every actor stands on a soft airbrushed grey blob.
3. **Flat fills on the actors.** Poster people are flat fills in a heavy outline; game characters are painterly
   with soft gradients (the sheets belong to the rivet / foes / bossart lanes; only the item print is mine).
4. **Colour temperature.** Poster paper is yellower (247,220,175 vs 239,221,189) and its charcoal warm; the
   game's asphalt leans purple (blue above green).
5. **Light.** Neither has any by day, but the game has nothing that says "street at a time of day": no lamp
   pools, no window glow, no muzzle light on a wall. (The poster does not either; the brief wants it.)

What is already at the target: paper tooth, riso dots, ink outline on the world, pavement cracks and stains
(look_d5 riso layer), hatched prop shadows. So I will not re-tune the print.

Approaches weighed for 1: (a) generated asphalt textures through the texture pipeline (only reaches the baked
city, not the gauntlet / arena floors, which draw their own flat ground); (b) a world-canvas layer between the
ground and prop bands (the gauntlet and arena draw ground and props in ONE canvas item, so no band to sit in);
(c) a print overlay that reads the printed frame, finds the flat charcoal field by tone + a flatness test and
draws world-anchored wear in ink and paper only. Chosen (c): one pass, every scene gains at once, under the
actors (readability cannot drop), neutral inks only (colour law safe by construction). Flag `--look-n39`
(render only, `sim: false`), also on under `--n39=on`.

Order: 1 ground wear, 2 actor contact shadows inked and directional, 5 light pools / a night profile if the
base holds; 3 and 4 only if time is left (4 is a two-number tone change inside the same pass).

Tooling found broken on the way: `film.mjs quest1` died with "Identifier not found: LaunchArgs"
(`dev/frames/quest1_clip.gd` named an autoload in an -s main script since wk 09 CH-01b). Fixed by reading the
flag table directly (shared edit, dev only).

## Cycle 1 (22:05-22:30): street wear

- Built `StreetWear` + `street_wear.gdshader`, `LookN39` (the flag rule), the row `--look-n39`. Hosts: both
  print hosts (PrintStage, CityView) now build their overlays through `LookOverlay.mount_all(look)`, which also
  mounts the wear when the flag is on; each host lost three lines.
- Trap: a Control built in `_ready` under the print CanvasLayer drew nothing (identical frames, 0 px differ);
  built before it enters the tree, like `LookOverlay.create`, it draws. Cause not chased.
- First frame (gauntlet crosswalk, 32 px/m): the road is no longer an empty field. Oil blots were too many and
  too even (a leopard skin, and they competed with the dark oil a robot kill leaves): cut to rare and pale.
  Patches and tyre arcs were too faint: raised. Second frame: cracks, three patches, two puddles with a paper
  rim on the lit side, a tyre arc; Rivet and the kiosks untouched (the flatness test stops the wear short of
  every edge). The arena floor gets cracks only (its slabs are small), fighters read exactly as before.
- Quest 1 city street (48 px/m): little changes, the baked asphalt texture already carries cracks and its
  noise fails the flatness test in places. Honest: the gain is the gauntlet and the arena, not the city.
- Tests: `test_street_wear.gd` 8 pass (flag rule, mount off / on, the fragment -> world lock, px per metre).

## Perf, street wear (22:28-22:44)

`node tools/perf/ab.mjs --scenes=king,riotc --arms=base:,look:--look-n39=on --pairs=2` (1920x1080, d3d12, fixed
fps 60, vsync off, ABBA order; nine other builders on the machine, so p50 is contended):

| scene | arm | p50 ms | p99 ms | gpu ms | draws |
|---|---|---|---|---|---|
| king (arena boss fight, combo) | base | 11.19 +-0.48 | 18.54 | 0.65 | 638.6 |
| king | look | 9.54 +-0.67 | 18.94 | 0.70 | 639.2 |
| riotc (city riot, 400 actors) | base | 4.21 +-0.02 | 10.28 | 0.34 | 654.6 |
| riotc | look | 4.40 +-0.46 | 10.52 | 0.37 | 655.6 |

The wear costs one draw and 0.03-0.05 ms of GPU; frame time moves inside the run-to-run noise (king even reads
faster under the look, which is contention, not a gain). `ab.mjs` waited 10 minutes for a lock whose folder
(`gtai-n5`) no longer exists before it ran: tooling friction, noted for the report.

## Cycle 2 (22:44-22:50): actors stand on pen work

- Cause checked in the code: every actor contact shadow is `ContactInk.RINGS`, eight nested soft ellipses
  (n31), drawn by `RigCastShadows` (rigs, Rivet) and `CardContactShadow` (card foes). The owner's n11 note
  ("no long cast shadows") stands, so the shape stays; only the ink changes.
- `ContactHatch` + `contact_hatch.gdshader`: one shared material on those two nodes turns each ring's soft alpha
  into pressure on world-locked 45-degree strokes (the prop / car shadow family), and the contact slides 2.5x
  further down-light so it sits beside the feet like the poster's. Null material when the flag is off.
- Arena t600, flag on: every cop, SWAT and Rivet stands on a short hatched shadow leaning down-right, the same
  hand as the car and crate shadows. This is the frame that moved closest to the poster so far. The city
  crowd's MultiMesh blobs are NOT converted (their mesh has no per-instance world position in the shader).

## Cycle 3 (22:50-23:00): dusk and rain (`--sky-n39=dusk|rain`, opt-in, not under `--n39`)

- The light model was all there (grades, lamp props, headlights, combat lights) but no game mode ever left
  `day`. Added a `dusk` grade row (paper 0.74, gamma 1.22, accents keep 0.9), lamps and headlights lit on it,
  `SkyN39` (the flag), `RainLayer` + `rain_ink.gdshader` (two families of slanted strokes, paper on the
  charcoal and ink on the pavement, time = sim tick), `StreetWear.wet` 0.55 in the rain plus drop rings, and
  `StreetLampPools` (the gauntlet has no lamp props: a pool every 14 m along both kerbs, staggered).
- First rain frame: the drop rings were one per cell all at once (bubble wrap). Now a cell is struck one beat
  in three (two in three on water) and the ring fades quadratically.
- Rain frame, gauntlet after wave 1: reads as a wet evening street; blood stays the only red and the brightest
  thing on the page; Rivet is clear. Honest: the lamp pools print as flat grey discs with a hatched rim, more
  fog than light, and they lift the kerb strip harder than the road.

## Cycle 4 (23:05-23:25): a fight under the look, and what it cost

- Filmed gauntlet wave 1 (`dev/gauntlet/gauntlet.tscn --bot=average --seed=7`, 1280x720, fixed 60) with the
  flag off and on; same sim, same frames. Looked at frames 420 / 700 / 960 / 1260 side by side.
- Honest read at frame 700 (eight cops, two bodies, tracers): the cops, the tracers and the blood read the
  same; the hatched shadows pin every pair of feet to the ground, which helps count bodies in a clump. The
  cost was on the ground: a puddle's paper rim and two tyre arcs sat exactly under the clump and a dropped
  rifle (a small dark shape) sat beside a crack of the same ink.
- So the wear got quieter where it competes: cracks 0.9 -> 0.72 ink (a dropped gun stays the darkest small
  shape), puddles rarer (cut 0.76 -> 0.80) with a weaker rim (0.5 -> 0.3) and glints, patches lighter
  (0.76 -> 0.84), tyre arcs 0.85 -> 0.7. Re-filmed: the ground still reads as drawn, the clump reads as before.
- Colour law, PNG stills, PaletteTokens gates counted before -> after: blood, vermilion, teal +0 px on the
  city block, quest 1, arena and both gauntlet frames; cop blue -2 / -12 px (a stroke crossing a boot edge).
- Quest 1 payphone street (48 px/m, rigs): the pedestrians, Rivet, the hydrant and the bin now all stand on the
  same hatched shadow. The city crowd MultiMesh takes the same material (`CityCrowdContact`).
- Poster | game (city block t300): close now. What a stranger still sees: (1) the game's wall, crate and
  dumpster shadows are flat grey tints where the poster hatches them; (2) the poster's tile joints carry dirt;
  (3) flat poster figures against painted game figures. Taking (1) next, in the same pass.

## Tried and reverted (23:30-23:40): hatching flat prop shadows in the wear pass

- Idea: the same screen pass finds flat shadow tints on the paper (density 0.38-0.54, still warm) and hatches
  them, so a wall's or a dumpster's flat grey shadow becomes pen work like the poster's.
- Cause check after the first frame showed no change: on the city block the arena's props and their cast
  shadows (`ArenaFloorView._cast` -> `RigCastShadows.sweep`) draw on the ACTOR canvas (collect_call_view
  `_ready_on_city`), above every print layer, so a print overlay never sees them. In the arena and gauntlet
  (world canvas) there is no such tint to find: the branch moved 96-996 stray pixels per frame.
- Reverted. The honest fix is a material on its own shadow item in `ArenaFloorView` (a shared file, and the
  floor and props share one canvas item today): left for the owner call list, not forced tonight.
- Scenarios: `run_scenarios.mjs --changed=main` 46 passed, no digest moved (flag off).
- Flag proof (arena film, 1280x800, same seed): flag off now vs the still taken at the start of the night:
  0 px differ at t300 and t600. `--n39=on` vs `--look-n39=on`: 0 px. `--n39=on --look-n39=off` vs base: 0 px.

## Cycle 5 (23:36-23:48): the rain fight, lamp pools as drawn light

- Filmed gauntlet wave 1 under `--look-n39=on --sky-n39=rain`. Frame 700: the page is darker, the cops keep
  their blue (accent_keep 0.9), tracers and blood are the brightest things, rain strokes cross the frame without
  hiding anyone. The lamp pools were the weak part: `street_lamp` (0.38, 4.5 m, two bands) printed as fog.
- New light kind `lamp_pool` (0.5, 3.6 m, three bands) for `StreetLampPools`, set 2 m inside the kerb so the
  disc lies on the road and not on the pale pavement. Frame 1260: three clear bands with a hatched fringe, a
  drawn disc of light; a cop inside one reads better than one outside. `street_lamp` (city lamp props) untouched.
- Tests: lamp spots stagger across both kerbs; nothing held by day, seven at dusk on a 42 m road, none again
  by day; no pools object under a day sky.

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

## Perf, the whole look and the rain sky (23:44-23:57)

`node tools/perf/ab.mjs --scenes=king,riotc,reel --arms="base:,look:--look-n39=on,rain:--look-n39=on --sky-n39=rain"
--pairs=2 --no-lock` (1920x1080, d3d12, fixed 60, vsync off; every run stamped CONTENDED(2): other lanes' Godots):

| scene | arm | p50 ms | p99 ms | gpu ms | render cpu ms | draws |
|---|---|---|---|---|---|---|
| king (arena boss fight) | base | 9.68 +-0.91 | 19.38 | 0.40 | 0.63 | 641.5 |
| king | look | 10.52 +-1.52 | 20.07 | 0.67 | 0.70 | 642.7 |
| king | rain | 7.38 +-0.40 | 14.21 | 0.68 | 0.51 | 641.2 |
| riotc (city riot, 400 actors) | base | 4.08 +-0.22 | 13.36 | 0.32 | 0.64 | 654.6 |
| riotc | look | 4.68 +-0.15 | 12.30 | 0.41 | 0.73 | 655.5 |
| riotc | rain | 5.00 +-0.24 | 10.14 | 0.44 | 0.76 | 656.5 |
| reel (arena showcase, tilt70) | base | 8.40 +-0.67 | 27.01 | 0.68 | 0.62 | 582.7 |
| reel | look | 9.15 +-0.34 | 23.39 | 0.49 | 0.61 | 581.8 |
| reel | rain | 9.63 +-0.66 | 19.36 | 0.69 | 0.64 | 584.1 |

Read honestly: p50 on this machine tonight swings +-1 ms between runs of the SAME arm (king rain reads 2.3 ms
faster than king base), so p50 cannot carry a "few percent" claim. The stable columns say the look costs about
+0.1 ms GPU and +0.1 ms render CPU on the densest scene (riotc), one or two draws; that is 4 % of a 4.1 ms
frame and 1 % of a 16.7 ms one. The riot's p50 does read +0.6 ms (15 %) under the look in this run and +0.2 ms
(wash) in the first; a quiet-machine re-run is on the owner list before the look becomes the default.

## Cycle 6 (23:57-00:12): dirty joints on the pavement

- Poster | game still differed on the pavement: the poster's tile joints and cracks carry dirt, the game's
  tiles are clean with a few scattered blots.
- Same pass, a paper branch: two rings of four taps ask whether ink is within reach of a paper pixel; where
  it is, a world-anchored blotch lattice lays a hard-edged grey-brown wash (multiply 0.77, 0.74, 0.70).
- Try 1 (soft band, only real ink counted): invisible; the joints are pale grey lines, not ink. Try 2 (pale
  lines count, tone 0.70): clearly the poster's dirty tiles, but heavy. Kept the middle (tone 0.77, cut 0.46).
- Frame (city block, 48 px/m): joints, cracks and the foot of every wall and crate carry dirt; tile centres
  stay clean; the fighters read as before (their outlines are ink, the dirt is a light wash). On the gauntlet
  at 32 px/m the pavement strip and the roofs get a little busier; roofs are scenery, accepted.
- Known weakness, written down: with no blur pass "near a line" is eight discrete taps, so beside a long
  straight joint the dirt can echo the line at the tap distance before the lattice breaks it up.

## 00:14-00:30: masters, a guard, and a perf run I stopped

- Masters rebuilt from the final look (`gtai-masters/n39/gfx`, 12 entries in `frames.json`): poster | game,
  three places before | after at the same frame, the 20 s fight, the same fight split off | on, the rain clip.
- Accent recount on the final PNG stills: blood, vermilion, teal +0 px everywhere.
- Guard added to the pavement dirt: only NEUTRAL ink counts as a line that gathers dirt (`inkd()`: density x
  a chroma gate), so no grey wash can sit against a blood pool, a vermilion cue or a teal soul printed on the
  world canvas. On the city block frame it changes 0 px (no accent lies on the world canvas there).
- Second perf A/B (with the dirt, 3 pairs) started 00:14. The machine went to 100 % CPU (status.json), the
  governor held my launches for minutes at a time and the one run that got through read p99 256 ms, worst
  812 ms. Stopped it at 00:26: numbers taken under that are not measurements, and my runs only added load
  above the owner's cap. So the frame-time table in the report is the 23:44 run (wear + hatch + rain), and
  the pavement dirt's cost (eight screen taps on paper pixels) is NOT measured. Said so in the report.

## 00:30-01:05: the close found a real cost, and cut it

- `run_unit.mjs --changed=main`: 2058 passed, 0 failed, 2 skipped. `run_scenarios.mjs --changed=main` at the
  final sim-relevant state: 46 passed (no digest moved).
- Quest 1 under `--sky-n39=dusk`: the city page is re-inked darker and reads fine; no lamp post stands in the
  filmed frames, so it is honestly just a dimmer street there (still in the masters, said in the report).
- The machine went quiet for ten minutes (cpu 33 %), so I measured the final look: **riotc 3.58 / 4.34 ->
  4.80 / 5.11 ms p50, about +1.0 ms (+25 %)**; GPU +0.17, render CPU +0.17. Not "a few percent".
- Causes read from the code: (1) the pavement dirt branch does eight screen taps on every paper pixel, and at
  the riot's 32 px/m the paper is most of the screen while the dirt is too fine to see; (2) `LookN39.on()`
  went to the flag registry for every rig's shadow, every frame (`ContactHatch.slide_k()` in the draw loop).
- Fix: the dirt is zoom-gated (`StreetWear.grime_at`: 0 up to 36 px/m, 1 from 46; the shader skips the whole
  branch at 0), and both flag reads are cached. Re-measured, 3 pairs: base 4.67 / 4.81 / 4.11 vs look
  4.35 / 4.48 / 4.43 ms; GPU 0.30 -> 0.39; render CPU 0.73 -> 0.71. Inside the spread.
- Consequence for the picture: at 32 px/m (the gauntlet stills, the fight clip) the pavement is clean again,
  at 48 px/m (quest 1, arena, city block) it is dirty as filmed. Gauntlet stills and all three clips re-shot.

# Round 2

## 01:25: round 1 REPORT.md written from the journal

Round 1 was cut before its report; `REPORT.md` now holds it (from the journal and the commits, nothing re-measured).

## R2 cycle 1 (01:27-01:55): every mode under `--n39=on`, and where the look flattened the fighters

Filmed with all ten lanes on: the mixed foe lab (pouncer, winch, lobber and cops against the bot, 48 px/m,
`foe_lab_take.mjs`, look off | on at the same sim), a King duel (`arena --bot=boss --bot-human --bot-style=duel`,
bossart's poses, the impact ring and star), the vehicles lane's chase reel (`car_reel --car-reel=chase`, brake
lamps, two cruisers) and the souls' take (Kerf's teal chain through eight cops). Nothing broke; no script error.

What I saw, worst first:
1. **The look moved the road INTO the fighters' colour.** Measured, not guessed: CIELAB distance between a body's
   mean colour and the ground ring around it, same frame, look off -> on: Rivet 13.9 -> 12.2, pouncer 17.1 -> 16.3,
   winch 8.7 -> 7.5, lobber 10.7 -> 8.9. Cause in the code: round 1's `warm` multiply (1.035, 1, 0.945), there to
   match the poster's charcoal, raised the road's b* from +1.3 to +3.3; Rivet and all three machines are
   orange-brown to olive (hue 21-42 deg). The poster match cost readability.
2. The foes' sheets are olive-brown by themselves (means 85,79,65 / 66,55,43 / 82,73,55 against a road of
   80,70,70): the print look does NOT shift them (frame = sheet within 3 %). That part is the foes lane's cards.
3. Day puddles were body-sized dark blobs (x 0.82) exactly where the winch stood.
4. The repair patches' broken outline printed as dashed rectangles on the arena floor: a painted zone, on a
   floor where the doctrine wants no zones.
5. The three new machines stood on the foes lane's own soft grey disc while everything else stands on hatching.

Built:
- `StreetWear.ROAD_TINT` (0.97, 1, 1.05): a slightly cool charcoal, the complement of the warm bodies. Same
  frame, look off -> on now: Rivet 13.9 -> 15.7, pouncer 17.1 -> 18.3, winch 8.7 -> 9.8, lobber 10.7 -> 12.3
  (+7 to +15 % over the base instead of -5 to -17 %). Cops lose a little hue distance on paper (computed
  22.3 -> 19.9 from their sheet mean) and stay the most separate thing on the road. The cream pavement beside a
  cool road reads warmer, which the frame likes.
- Day puddles: the sheet is x 0.93 (the wet street keeps 0.82); what stays is the drawn rim and the glints.
- Patch seams are inked on the two sides away from the light with a wandering pressure, never a closed
  rectangle.
- `NewFoeCard`'s ground disc takes `ContactHatch.material()` (one hook line, null with the flag off).
- Considered and NOT built: a paper keyline round every body on dark ground (mocked offline: it does lift Rivet
  and the winch). The owner halved the sticker rim on 2026-11-03 (decisions.md 175); a new rim on every enemy
  re-opens that verdict, so it goes to the call list with the mock, not into the build.
- Between the kinds nothing of mine changes: winch-lobber 8.8, Rivet-lobber 9.4 (both below every body-to-ground
  distance). That is the cards' own palette; the look pass leaves the bodies alone by construction.

## R2 cycle 2a (02:00-02:12): the poster again, and the cover's shadows

Poster beside the gauntlet under `--n39=on` (1920x1080, 32 px/m, wave 1 frame 700 and wave 2) and quest 1's
payphone street (48 px/m). The five differences a stranger still sees after round 1, biggest first:

1. **Props throw no shadow on the fight street.** Every poster prop stands on a short hatched shadow thrown
   down-right. The gauntlet's kiosks, dumpsters, barrels and benches had none at all (`GauntletFloor` never
   draws one; a dark dumpster on the dark road was a hole in it), and the arena's were flat grey slabs
   (`RigCastShadows.sweep`). The city's parked cars and props already have them.
2. **Light does nothing.** The poster's muzzle flashes are paper stars cut out of the page; in the game a shot is
   a small amber blob and nothing around it changes. By day no window, awning or sun patch says where light is.
3. **The pavement at the gameplay zoom.** At 32 px/m the tiles are clean (round 1's zoom gate) and the joints
   are thin pale lines; the poster's joints are confident ink with dirt gathered in them.
4. **Outline and fill weight.** Poster props and people share one bold outline and flat fills; the game's actors
   have it, its facades and roofs are dense engraving (the heaviest tone on the page is scenery, not the fight).
5. **Painted figures against flat ones** (the sheets of the rivet, foes and bossart lanes; not mine).
Round 1's number 4 (colour temperature) is now a decided deviation: the road is cool on purpose (cycle 1).

Built for 1: `PropShadowInk` (core/render): a prop's shadow drawn as plain geometry into the floor's own static
canvas item: a light ink tint, then world-locked 45-degree strokes clipped to the swept outline, each shortened
and broken by a hash of its row. No material, no extra canvas item, nothing per frame (the floor redraws only
when the street rolls on). Hooks: `GauntletFloor._ground` calls `GauntletPropShadows.draw` between ground and
furniture (cover_low 0.36 m, cover_high 0.6 m, the city's cast distances; walls and viaduct piers none);
`ArenaFloorView._cast` asks `PropShadowInk.sweep` first and keeps its flat sweep when the look is off.
Frames: the kiosk, the bench and the arena's crate stacks now sit on the same pen shadow as the fighters and
the city's cars. It is a small thing per prop and the frame reads less pasted for it.

## R2 cycle 3 (02:14-02:42): light lies on the ground

- Filmed the gauntlet under `--n39=on --sky-n39=dusk` first. What round 1 called "a cop inside a pool reads
  better" is wrong on the frame: `LightLayer`'s quads are ADDITIVE over the whole page, actors included, so a
  cop in a lamp pool printed pale and washed out. The light flattened the bodies it should have shown.
- Checked what a shot lights today (temporary log lines, removed): `ArenaCombatLights` does start the
  `muzzle_flash` fan, but `FlashBudget.spend_light` allows one light a second (photosensitivity, WCAG 2.3.1), it
  lasts 3 stepped ticks, and in a wave the enemies' rounds take it: 5 lights in 700 frames, all the cops'.
  That budget is a safety rule and stays exactly as it is.
- Built `GroundLight` (core/render): under the look every light of the 2D model (same pool, same budget, same
  ticks and flicker) is handed to the street wear pass, which prints it into the world frame in metres, under
  the actors: bands and a world-locked hatched fringe as `light_ink.gdshader`, mixed toward the light's ink. The
  additive quads hide while a wear layer is live (`LightLayer.step`, three lines); with the look off nothing
  changes. Accents on the ground keep their ink (no pink blood in a lamp pool). Under a tilted view the pool is
  a ground ellipse, which the screen-space quad never was.
  Frame (dusk, wave 1): the cops inside the light are now the crispest figures on the page, full ink on a lit
  road. This is the first frame of the night where light helps the player read the fight.
- The street's own lights (`StreetLampPools`, rewritten): round 1 laid a synthetic lamp every 14 m. The art has
  three lamp posts in eight block kinds. Now a block with shop windows (`retail`, `arcade`, `glass`, `office`)
  spills a `shop_window` pool from each lot's kerb on both sides (new lights.json kind: 6 m, three bands, 0.6);
  a `lamp_post` fixture holds a `lamp_pool` over the road; a warehouse block stays dark. First try (pool on
  the facade's foot, 0.4) was invisible on the road; moved to the kerb and strengthened. Dusk now has lit and
  unlit blocks; in the dark ones the accents (`accent_keep` 0.9) and the muzzle pools carry the fight.
- `RivetMuzzlePool` (features/combat/weapons, new file + 6 hook lines in `ArenaCombatLights`): under the look
  an enemy round yields the budgeted light for 90 ticks after a round of Rivet's, and Rivet's pool is its own
  kind (2.2 m, 6 ticks instead of 1.6 m, 4). Still at most one light a second. One pool is at most 13,500 px2 at
  48 px/m on a 1280 px frame, under the 21,800 px2 general-flash area.
- Honest: by day a muzzle pool is a small pale fan for a tenth of a second, once a second. It is right and it
  is not much. The gain of this cycle is dusk.

## R2 cycle 4 (02:42-02:55): a pool is the day page showing through the dusk; the driven car has lamps

- Chase reel and quest 1 at dusk with the ground lights: the cruisers' sirens are blue pools on the road and
  their headlights hatched cones (good), but a lamp post on the cream pavement lit nothing you could see (paper
  mixed toward paper), and the car Rivet drives had no lamps at all (`CityHeadlights` reads the sim snapshot;
  a taken car is a `VehicleBody` outside it; the vehicles lane's report names the gap).
- The grade lifts inside the lights: `grade_ink.gdshader` includes the same light rows
  (`ground_light.gdshaderinc`, shared with the wear pass; `StreetWear` writes the rows and its per-frame world
  lock to both materials) and lets `light_relief` 0.85 of the grade go inside each pool. So a pool is drawn on
  the ground by the wear pass AND is the day page showing through: the pavement under a lamp is day-bright,
  and a body in the light keeps its day values and full ink. With no lights (`light_n` 0) the grade is as it was.
- `CarLamps` (features/city/view, new; one hook line in `boot/city_vehicle_world.gd`): the driven body holds
  two `headlight` cones at the table's lamp offsets on a lit grade, released when he gets out or it wrecks.
- Frame (chase at dusk, the junction): the sedan throws two printed cones across the zebra, the stripes inside
  them day-bright; the roadblock's cruisers sit in blue hatched pools. Gauntlet at dusk: the shop blocks' kerbs
  glow and the cops in them are the crispest figures on the page.
- Not built: brake lamps lighting the ground. A vermilion pool on the road breaks the accent recount (+0) and
  a dull red one reads as blood, which is the one thing red may mean. The lamps themselves (the vehicles
  lane's) stay the only red on the car.
- Bug caught by the take, not by the tests: `set_lights` with zero lights assigned an untyped `[]` to a typed
  array (script error on the first frame of a scene with no light yet). Fixed, and a test now steps a layer
  down to zero lights.

## R2 cycle 5 (02:55-03:05): the rain as a profile

The base held up (strokes, drop rings, standing water, and now the ground lights), so three more pieces, all in
the wear pass or fed to it:
- **Reflections as printed shapes.** On wet ground (`sheen`: the rain's road, more inside a puddle) the
  strongest light on a pixel also breaks into short flat dashes of its own ink in world-anchored rows
  (`glint_rows` 4 per metre). A lamp pool, a headlight cone or a siren's blue reads as light ON water; nothing
  is glossy or blurred.
- **Wet paper.** Every paper pixel of the world prints x (0.86, 0.87, 0.9) at `wet` 1 (the rain's 0.55 gives
  about -7 %): the pavement and the roofs read soaked instead of dry under falling strokes. The paper branch is
  now entered at every zoom; its eight dirt taps still only run above the zoom gate.
- **The ground's answer to a car.** `CarWake` (features/city/view, one hook line in `boot/city_vehicle_world.gd`)
  keeps the last 12 points of the driven car's two rear tyres (a point every 0.7 m above 3 m/s, 110 frames of
  life, ages count drawn frames) and the wear pass prints them as two dry-brushed pale lines that fade.
  Frame (the chase's junction in the rain): the sedan's two curved tracks cross the zebra behind it, its
  cones glint on the road, the roadblock sits in blue.
- Not built: mirrored bodies in the puddles. The wear pass sees the world canvas, not the actors, and a
  mirrored prop needs its base line; a ghost copy at a fixed offset looked like a printing error in my head
  and I did not spend the hour.

## 03:05-03:12: Rivet's muzzle pool, looked at frame by frame

- Six consecutive frames of a pistol round by day (foe lab, 48 px/m): the first build printed a half-disc a
  tick's flight AHEAD of the gun (the light is started at the round's position when it is first seen), flat
  side toward Rivet: a shape lying on the road beside the flash, not under it.
- `RivetMuzzlePool`: the pool's origin is the round's position minus one tick of flight (under the muzzle), a
  100-degree half-angle fan, 2.4 m, three bands. Same six frames: two bands with hatched fringes open under and
  round the muzzle star and close in a tenth of a second. It reads as the flash touching the ground.

## 03:12-03:20: an earned contact lights the floor

- `ClashGroundLight` (features/combat/weapons, new; one hook line in `ArenaCombatLights.attach`): listens to
  the impact lane's own signal (`ClashWatch.clashed`: parry, perfect parry, slip, riposte, stance break,
  finisher), found lazily in the tree so their files are untouched, and starts a `clash_pool` (paper disc,
  3 m, three bands, 10 ticks) at the contact, through the combat lights' budget (a contact inside a second of
  a muzzle light stays dark; reduced motion: none).
- Torque duel, `--defence-pays=on --n39=on`, parrying bot, 2400 frames: 2 pools (frames 763 and 1974). Six
  frames of the first: a pale disc opens on the floor under both bodies as the impact lane's ring and star
  land, and is gone in a sixth of a second. Small on that arena's wide camera; it is there.

## 03:20-03:35: light by day is shade; the close checks so far

- `run_scenarios.mjs --changed=main` at `798a1fdad`: 63 passed, no digest moved.
- By day the street's light is now told by its shade: every north facade of the gauntlet shades the pavement
  at its foot (0.7 m; 1.2 m under a shopfront's awning) and the kerb rails throw a thin line, drawn by the
  same `PropShadowInk` into the static floor. First frame had a hatched line straight across a road: the
  underpass block's viaduct deck lies over two of its lots. The fronts now stop at the deck's rails (test).
  Frame: the shop row stands on the pavement; before it lay beside it.
- Sun patches on the road were weighed and not built (two ground values under a fight).
- Correction to earlier entries: my gauntlet takes are 1280x800 (the project's viewport), not 1080p.
- Pairs for the morning page, `--n39=off | --n39=on`, same seed and frame: the empty street (frame 200) and
  wave 1 (frame 700; the fights differ, other lanes change the sim).

## 03:35-03:45: flag proof, the accent recount, the prologue

- **Flag off is the base.** Quest 1's scripted stills (`film.mjs quest1 --stills=4000,13700`, PNG) at HEAD
  against the round's base `d71fe9fec` (`--rev`): 0 px differ on both.
- **Accent recount** (`PaletteTokens.classify` gates on PNG stills, same sim, `--look-n39` off -> on):

  | still | blood | vermilion | teal | cop blue |
  |---|---|---|---|---|
  | arena reel t300 / t600 / t900 | +0 / +0 / +0 | +0 / +0 / +0 | +0 / +0 / +0 | +19 / +17 / +6 |
  | city street fight t300 / t600 / t900 | +0 / +0 / +0 | +0 / +0 / +0 | +0 / +0 / +0 | +2 / +7 / +6 |
  | quest 1 payphone t4000 | +0 | +0 | +0 | +0 |
  | quest 1 Dock 9 t13700 | +3 | -3 | +14 (15 gained, 1 lost, of 699) | +0 |

  The Dock 9 line is not +0 and I looked at every pixel of it: the teal ones are Tonnage's translucent body
  over the road, each changed by one level in one channel (131 -> 132) and tipped over the gate because the
  road under it is cooler now; the three blood ones are vermilion pixels under a hatched shadow stroke
  (167,33,33 -> 161,27,27). No pass of mine prints an accent ink; the cool road does make a translucent teal
  body over it one level more teal. Round 1's warm road had this line at +0.
- The prologue under `--n39=on` against off (frame 500): its warm yard floor is outside the charcoal band, so
  nothing of the wear lands; cops and Rivet stand on hatched shadows; its own amber pools look the same.

## 03:42-03:50: frame time, round 2 (not a quiet machine)

`node tools/perf/ab.mjs --scenes=riotc,drive70 --arms="base:,look:--look-n39=on,dusk:--look-n39=on --sky-n39=dusk"
--pairs=3 --no-lock` at `db787e127` (1920x1080 window, d3d12, fixed 60, vsync off, ABBA order). The machine was
NOT quiet: `status.json` sampled every 10 s over the run read cpu 33 / 59 / 80 % (min / median / max), every
run is stamped CONTENDED(4), and the governor held two launches for RAM. It was the quietest it got.

| scene | arm | p50 ms, the three runs | p50 median | p99 | gpu ms | render cpu ms | draws |
|---|---|---|---|---|---|---|---|
| riotc (city riot, 400 actors, 32 px/m) | base | 4.19 / 5.31 / 5.10 | 5.10 | 11.26 | 0.28 +-0.01 | 0.81 | 654.4 |
| riotc | look | 4.41 / 4.27 / 3.81 | 4.27 | 11.09 | 0.36 +-0.01 | 0.67 | 654.6 |
| riotc | look + dusk | 4.24 / 5.01 / 4.13 | 4.24 | 10.27 | 0.36 +-0.02 | 0.64 | 654.5 |
| drive70 (dense city drive, 48 px/m) | base | 2.28 / 2.26 / 2.30 | 2.28 | 4.21 | 0.21 +-0.00 | 0.27 | 272.1 |
| drive70 | look | 2.63 / 2.35 / 2.39 | 2.39 | 4.38 | 0.27 +-0.01 | 0.28 | 273.1 |
| drive70 | look + dusk | 2.79 / 2.65 / 2.54 | 2.65 | 4.80 | 0.35 +-0.01 | 0.29 | 273.1 |

Read honestly:
- At 32 px/m the base alone swings 4.19 to 5.31 ms between its own runs, so its p50 cannot carry a claim
  either way (the look reads FASTER, which is contention). The stable column: GPU +0.08 ms, one draw.
- At 48 px/m the base repeats within 0.04 ms, so this row can be read: the look costs **+0.11 ms p50 (+5 %)**
  and +0.06 ms GPU. This is the first measurement with the pavement dirt's eight taps ON (round 1 never
  measured above 46 px/m). Dusk with its ground lights and the grade pass: **+0.37 ms (+16 %)**, +0.14 ms GPU.
- Against a 16.7 ms frame that is 0.7 % (look) and 2.2 % (look + dusk) on this GPU (RTX 4090). The Deck is not
  measured and the two light loops are per-pixel work: that is the number to get before a default.

## 03:50-04:00: no water by day; the poster again

- Looking at wave 1 under `--n39=on` for the next worst thing: the day puddles. Cycle 1 had taken their dark
  sheet away, and what was left was a pale rim: an unexplained loop on the road under the fight, which a player
  reads as a zone. By day there is now no standing water at all (`puddle_day` 0; the wear's puddles come with
  `wet`). Frame 700 again: cracks, arcs, patch seams, shadows; nothing pale on the road that is not a marking.
- Poster | game for the final list: the chase's junction by day at 32 px/m (`r2/poster_vs_game_final.png`).
  What still differs is in the report's table; the two a stranger sees first are the poster's warm paper and
  confident dirty joints against our cooler page and thin joints at this zoom.
- Tried a neutral-cool road (76,72,74) against the violet lean of (78,70,74), computed against the bodies'
  means: Rivet the same, the three machines 0.5 to 1.4 dE worse, cops 1.3 better. Kept the round's tint: the
  machines were the director's ask.

## 04:00-04:12: the pavement at the gameplay zoom (the poster's difference 5)

- A mixed wave of the new machines at 32 px/m (foe lab `--lab=wave`, day and dusk): the kiosk plaza block puts
  the whole fight on a cream square, the poster's own composition, and its tiles were clean (round 1's gate).
- Why the gate existed: round 1's quiet run read +1.0 ms on the city riot with the dirt ungated, but that
  build also read the flag registry once per rig per frame (400 rigs), fixed in the same commit; which of the
  two cost the millisecond was never separated. Ran it apart now: dirt on at 32 px/m (gate lowered), riotc,
  3 pairs, busy machine (cpu about 60 %): GPU 0.30 +-0.08 -> 0.34 +-0.07 ms, p50 runs 6.14 / 5.78 / 4.81
  against 4.93 / 3.63 / 5.69. Nothing the noise does not cover; the flag read was the cost.
- So the dirt is on at the gameplay zoom at about 0.6 of its strength (`GRIME_FROM_PPM` 16, `GRIME_FULL_PPM`
  44; none far out). Frame pair (the plaza under wave 2): joints, cracks and the foot of the planters carry
  dirt; the cops and the blood read as before (blue and red on cream are the strongest pairs on the page).
- The wave at dusk on the same block: four shop pools lift the square's edges, the lamp post of the next
  block cuts its own disc, the fight in the middle sits in the dimmer part and still reads. Kept as a master.

## 04:12-04:25: a fire lights the ground by day

- `VehicleFire` held its `fire` light off the day grade only: an additive halo over a daylight page washes out.
  Printed into the ground it does not, so while a wear layer is live a burning wreck lights by day too (two
  lines in `features/vehicles/vehicle_fire.gd`, the vehicles lane's file; test in `test_ground_light.gd`).
- Crash reel by day (`car_reel --car-reel=crash --n39=on`): the wreck burns on the pavement and the tiles
  round it take the amber on the table's 2.5 Hz beat (amber, then paper). On cream paving it is a faint warm
  ring; on the road it would be a clear pool. The blast did not come inside the 25 s I filmed.
- `run_unit.mjs --changed` at this point reaches 7053 tests (core/render is under everything): 7053 passed,
  0 failed, 2 skipped. That is in effect the full suite, so I will not repeat it at the 09:00 close.

## 04:25-04:50: masters, and the city's lamp posts at dusk

- Final takes filmed with the right aspect (my earlier clips were 1280x800 squeezed to 720p): the gauntlet off,
  on, dusk (look off and on), rain; the chase by day, dusk, rain. Two side-by-side clips built with ffmpeg:
  `--n39=off | on` by day, and dusk with the lights added over the page against printed into the ground.
  `frames.json` rewritten, 29 entries, best first.
- Quest 1 at dusk at six moments: the city's lamp posts held the table's `street_lamp` (two bands, 0.38, tuned
  as an additive glow), which printed into the ground is a faint ring. Under the look a lamp post now holds
  the three-band `lamp_pool` (`CityPropLights.pool_kind`). Chase at dusk again: each post on the avenue sits in
  a day-bright disc of pavement; the sedan and the cruiser throw their cones along the road between them.
- Honest about quest 1 at dusk: the Toner Room street has no lamp post and no car light, and its line-drawn
  NPC ghosts are faint on the dark road. Dusk is a sky for places with light in them; that scene is not one.

# Round 3 (Opus, finish)

## 13:03: what was left

- The round-2 list by the journal: 1 (every mode under `--n39=on`), 2 (the poster again), 3 (light as play),
  4 (the rain profile) are done; 5 has the frame-time table, but from a busy machine, and the accent recount.
- The cut-off session left one unfinished step: `CityWindowLights` (new, with its test) and a 4-line hook in
  `city_view.gd`. It is the report's own "next": the baked city had light only at its lamp-post props and cars,
  so quest 1's Toner Room street at dusk was a dim street with nothing lit. Finishing it, not reverting.
- Two changes to the predecessor's step: the `window_spill` pool was built in code by copying `shop_window` and
  overriding radius and intensity (rule 6: balance is data), now a `lights.json` row (4.5 m, 0.5, three bands);
  and the hook pushed `city_view.gd` 261 -> 262 against the debt baseline, so the windows hang off
  `CityPropLights` (my file, `windows`, updated beside the lamps) and `city_view.gd` takes one setup line.

## 13:10-14:10: lit windows in the baked city (finished)

- First film (quest 1, `--n39=on --sky-n39=dusk`, stills 2000/4000/7000/10000, HEAD `--rev` against the tree):
  the payphone street changed, the Toner Room (t7000), the reason for the step, not at all.
- A probe line said why: the six held pools lay 12-15 m from the focus, off screen. A wall had one candidate
  at its middle, so a long front had one pool or none. Walls are now cut into windows about 6 m wide
  (`SEG_M`), each lit one in two by its own hash: a long front has lit and dark windows (test).
- Still nothing at the Toner Room, and the probe's rectangles show why: two 8.4 m building tiles south of
  the spot, both fronts dark by the hash, and any pool there would lie under the dialog box. Not tuning the
  hash to one still; that street stays a dark street (the report's call 5 already says dark blocks are fine).
- Twelve quest-1 moments at dusk, before | after: windows show in 6 (the payphone street t1000-5000, Dock 9
  t13700 and t14500). Dock 9 pair: the pavement under the bonded-storage front lifts to the day page and the
  three pedestrians on it go from dim grey to full ink; Rivet, the car and the crates are unchanged.
  Masters: `r3/pair_dock9_dusk_windows.png`, `r3/pair_payphone_dusk_windows.png`.
- Budget: lamps 8 + cars up to 18 + windows 6 = 32 held of `max_lights` 40, eight left for timed lights.

## 13:30-13:45: frame time again, round 3 (still not a quiet machine)

Same command as round 2 at `300a0385b` (now with the window pools in the dusk arm), `--out=build/evidence/perf/n39r3`.
The machine was busier than in round 2: the other round-3 lanes ran scenarios and movie takes beside it,
the governor read cpu 92-99 % for most of it, RAM sat at the 75 % gate (launches waited), one run
(drive70 look, round 0) timed out loading textures and one dusk riot run stalled 554 ms.

| scene | arm | p50 ms, the runs | p50 median | p99 median | gpu ms, the runs | gpu median |
|---|---|---|---|---|---|---|
| riotc (32 px/m) | base | 4.18 / 4.00 / 3.92 | 4.00 | 10.37 | 0.29 / 0.33 / 0.30 | 0.30 |
| riotc | look | 4.14 / 4.42 / 3.48 | 4.14 | 9.88 | 0.38 / 0.36 / 0.34 | 0.36 |
| riotc | look + dusk | 3.60 / 5.60 / 4.86 | 4.86 | 15.59 | 0.34 / 0.46 / 1.07 | 0.46 |
| drive70 (48 px/m) | base | 2.24 / 2.22 / 2.31 | 2.24 | 4.24 | 0.21 / 0.22 / 0.21 | 0.21 |
| drive70 | look | 2.75 / 2.09 (one timed out) | 2.42 | 4.95 | 0.27 / 0.27 | 0.27 |
| drive70 | look + dusk | 2.50 / 3.01 / 2.50 | 2.50 | 4.33 | 0.35 / 0.37 / 0.37 | 0.37 |

Read: the GPU column is the one that holds under CPU contention, and it repeats round 2 at 48 px/m: look
+0.06 ms (round 2 +0.06), look + dusk +0.16 ms (round 2 +0.14): the window pools cost at most 0.02 ms, inside
the noise. p50 at 48 px/m: dusk +0.26 ms against round 2's +0.37; the look's two runs straddle the base.
The riot's p50 carries no claim (its dusk arm has the stall). A quiet machine did not happen in either round;
that number, and the Deck, are still owed before a default.

## 13:50-14:15: the close

- `run_scenarios.mjs --changed=main`: 63 passed, no digest moved. `run_unit.mjs --changed=main`: 7061 passed,
  0 failed, 2 skipped. Lint: 22 of 22 (the five snapshot tool tests fail only with the governor's
  `GTAI_SNAPSHOT_KEEP_MIN=15` in the environment; unset, they pass).
- Removed my own idle `--rev` film snapshot (`gtai-film-021a8b63de18`, 5.8 GB, no live lease) with the
  snapshot module's `removeSnapshot`; nothing of mine is running.
- REPORT.md rewritten for the whole night; `frames.json` has the two round-3 pairs near the top (31 entries).
- The round-2 list is done as far as it can be: items 1-4 in round 2, the window step and the second
  frame-time table in round 3. Still owed and not mine to make happen tonight: a quiet machine, and the Deck.

# Round 4 (verdict)

Owner approved every recommended call. Mine, in order: (1) look default by day after a frame-time run (GPU first, CPU pairs when cpu < 30; Deck not possible here); (2) dusk per place in data (a gauntlet block row, the city chase) behind the flag, day the default; (3) one-pixel paper keyline on actor cards only, keep if it lifts Rivet and the dark machines in film; (4) keep the cool road and dark warehouse blocks. Then: facade/roof weight, Toner Room street at dusk.

## R4 18:10-18:45: first frame-time pairs, the place sky and the keyline built

- `ab.mjs --scenes=riotc,drive70 --arms="base:,look:--look-n39=on" --pairs=3 --no-lock --out=build/evidence/perf/n39r4a`.
  **Half of it is void**: I edited `core/render` in the same tree while it ran, so drive70 base r1, both r2
  runs of both scenes and drive70 look r2 loaded half-written scripts (27-37 k script errors, draws 343/800
  instead of 272/654). The clean runs (errors 0): riotc base 0.280 / 0.286 ms GPU, look 0.358 / 0.333; drive70
  base 0.219, look 0.276 / 0.263. Look +0.05-0.07 ms GPU, as in rounds 2 and 3. To be re-run with the tree
  frozen. Lesson: no project edits while a bench reads the tree.
- Place sky: `sky_places.json` (`gauntlet_late`: dusk from block index 5, a 4 s fall; `city_chase`: dusk),
  `SkyN39.places_on()` (`--sky-n39=place`, or `--n39=on` with no `--sky-n39`; an explicit day|dusk|rain
  wins), `SkyN39.enter/leave` for a place that starts in its sky (the car reel's chase takes call it before
  the world mounts), `GradeFade` + `LightLayer.fade_grade` (lamps answer at once, the page falls over the
  ticks), `StreetSky` (the gauntlet hook: falls once when the street reaches the block; re-lays the lamp pools).
- Keyline: `card_keyline.gdshader` (8 taps one screen pixel out, `fwidth(UV)`, branchless), `CardKeyline`
  (`--keyline-n39`, on under `--n39=on`), handed out by `CastFarCard.tint_of(false)`, so every card view that
  swaps to the hit flash and back gets it; Rivet's figure card (RigHeadCard creation, RivetRecoilDraw's rest).
  It is its own flag, not under the look, so the look's default flip does not carry it.
- Tests: `test_card_keyline.gd`, `test_sky_places.gd`; with `test_sky_n39`, `test_street_wear`: 40 passed.

## R4 18:45-19:00: the frame-time run with the tree frozen, and the flip

`ab.mjs ... --out=build/evidence/perf/n39r4b`, 3 ABBA pairs, errors 0 in every run; the governor read cpu
31-87 %, 10 of 12 runs CONTENDED.

| scene | arm | gpu ms (3 runs) | gpu median | p50 ms (3 runs) |
|---|---|---|---|---|
| riotc (32 px/m) | base | 0.302 / 0.337 / 0.342 | 0.337 | 4.57 / 5.05 / 5.45 |
| riotc | look | 0.395 / 0.383 / 0.359 | 0.383 | 5.58 / 5.31 / 3.69 |
| drive70 (48 px/m) | base | 0.202 / 0.217 / 0.220 | 0.217 | 1.81 / 2.28 / 1.78 |
| drive70 | look | 0.273 / 0.264 / 0.271 | 0.271 | 2.31 / 2.87 / 2.06 |

GPU: +0.046 / +0.054 ms, the third time the same. The p50 at 48 px/m reads +0.3 to +0.6 ms in every pair,
but every other CPU system in those runs moved with it (rig script +26 %, blood +18 %, stream spawn +20 %:
nothing the look touches), so the pairs carry the machine. Read against the rig script's ms as a control,
frame/rig look:base = 0.96 / 1.02 (median of 3 pairs at 32 / 48 px/m). A few percent at most: flipped.
`look_n39` is an arm, default on, before off; `LookN39.asked()` (named or umbrella) gates round-4 additions.
Quiet-machine CPU pairs: cpu never went under 30 in this hour (31 lowest); still watching. The Deck: not here.
Unit, the 80 test scripts that reach the print stage, city view, light layer, shadows and cards: 546 passed.
- Selftest after the flip: look goldens 5/11 and block 0/5 within mean 4 (worst 11.7); with the look pinned off (a local, reverted arg in look_golden.gd) 11/11 pass, so the flip moved them. Re-blessed both sites with the look on (16 PNG, LFS) and re-ran: both pass (worst 0.00003). The selftest's other finding, "NEW off-doctrine: 64 px/m vermilion on vehicles: 4 px", is a flicker-class audit row of the cars, beside the known 8 px debts; not a look ink.

## R4 19:00-19:30: the gauntlet's later blocks fall to dusk (filmed)

- The bot (average, seed 7, the owner's play line `--n39=on --stance=on --warm-kills=on`) enters block 5 at
  wave 5, tick 5174 (headless log). First take from tick 5050: the fall works (paper 220 -> 181 over about
  3 s, the dusk row's level), but the lamp and shop pools came on at the first tick of the fall, so for a
  second grey discs lay on a day road. Fixed: the lamps answer half-way down (`LightLayer.grade_changed`,
  `GradeFade.LAMPS_AT` 0.5), StreetSky re-lays the pools on that signal. Test: no lamp grade at 20 of 60
  ticks, dusk at 31, one signal.
- Second take (same seed and tick): 0.3 s and 1.5 s into wave 5 a plain day street; at 2.8 s the shop
  windows and lamps are on and the page is darkening; by 4 s the boss wave plays under the street lights,
  the warehouse block to the east stays dark. Masters `r4/gauntlet_dusk_falls.mp4` (24 s) and
  `r4/gauntlet_dusk_falls_3frames.jpg`.
- Honest: the dusk grade is mild (the round-2 row); the fall is the event, not a night.

## R4 19:30-19:55: the keyline, filmed (one bug, then kept)

- Gauntlet, seed 7, the play line, ticks 1500-1884, 1920x1080, `--keyline-n39=off|on`, same frames.
- First on-arm: no line at all, and every card darker and more saturated. Cause: in a Godot 4 canvas
  fragment `COLOR` already carries the texture sample; I multiplied the texture in again (texture squared,
  and the keyline's alpha times a transparent texel = 0). Fixed with the vertex colour in a varying.
- Second on-arm, against the same off frames: Rivet's figure has a thin paper edge round the body, legs
  and arm where it was rust on charcoal; the cops' navy reads as figures, not holes in the road; the
  pouncer and the snapper (pale) get a line they do not need but it does not hurt. Card colours equal the
  off arm. Kept (`--keyline-n39`, on under `--n39=on`). The olive winch and lobber were not in this
  window; the darkest bodies on the street in it were Rivet and the cops.
- Masters: `r4/pair_keyline_rivet_cops_2x.png`, `r4/pair_keyline_pouncer_snapper_2x.png` (2x crops),
  `r4/pair_keyline_full_frame.jpg` (normal size, off over on).

## R4 19:55-20:20: the chase at dusk by place, and the roof lift

- Car reel chase with only `--n39=on`: the place sky makes it dusk from the first frame (headlight fans,
  lamp-post discs, lit and dark fronts). `r4/chase_place_dusk.mp4` (15 s), `r4/chase_place_dusk_4frames.jpg`.
- Roof lift (`RoofLift`, `roof_lift.gdshader`, behind `LookN39.asked()`). First try in the gauntlet (roofs
  toward white by 0.6, fronts x 1.12) moved the east block 79 -> 84 and the fronts 64 -> 68: still darker
  than the road (70). Second: roofs 1.15, fronts 1.35: 79 -> 93, 64 -> 75, roof 86 -> 104, road 70 -> 70.
  Kept. City (car reel, same sim flags, day): the facade strip 83 -> 99, line work kept, dark shop glass
  still dark. Quest 1's two stills and the city fight shot have no roof in frame (48 px/m, plazas).
  Masters `r4/pair_gauntlet_roof_lift.jpg`, `r4/pair_city_facade_lift.jpg`.
- My first car-reel pair was void: its base arm had `--cars-n39=on` and the lift arm not (a different sim).

## R4 20:20-21:15: the close

- Lint 23/23. `run_unit --changed=int-n39`: 7372 passed, 0 failed, 2 skipped. `run_scenarios --changed=int-n39`:
  41 passed, no digest moved.
- A quiet CPU pair: the governor read 21.7 % once (19:52), during my own scenario close; a 10-minute
  wait afterwards found 53-74 %. Not taken; the flip stands on the GPU column and the rig-normalised pairs.
- Toner Room at dusk: not tuned (quest 1 is not a dusk place under the approved plan; its fronts are south
  of the spot, under the dialog). In the report.
- REPORT.md `## Round 4` written; `frames.json` has the nine round-4 entries at the top. Images 0 of 8.

# n40 gfx: JOURNAL (flag `--look-n40`, on under `--n40=on`)

## Design note (00:38-00:50)

- **Filmed main under `--n40=on`** (gauntlet, `--bot=average --seed=7`, 1280x800, fixed 60; new dev take
  `dev/n40_gfx/street_take.tscn` hurries the sim to a late tick, then saves frames). Ticks 3000-7800: day
  waves 2-4, dusk falling at block 5 (tick ~6500), wave 6 under dusk. Then the same ticks under an explicit
  `--sky-n39=rain`.
- **Day** reads well: drawn cool road, hatched shadows, light roofs. Nothing on the day street is worse than
  the dusk and rain problems below.
- **Worst 1, dusk light reads as fog.** A `shop_window` pool (6 m) on the road is a flat mid-grey disc with a
  hatched fringe: charcoal mixed toward paper at a share of 0.3-0.4 is grey, not light. The dusk page is
  only a little darker than day, so the disc has nothing to cut out of.
- **Worst 2, rain is not a place and does not shine.** Rain exists only as a whole-run `--sky-n39=rain`.
  On film it is sparse slanted strokes, drop rings and DARK puddle blobs with a paper rim (they read as
  stains). A wet street at night is about reflections: there are none (only short glint dashes inside a
  light's own disc). No lamp streaks, no puddle that catches light.
- **Weighed:** (a) a whole new rain pass/layer; (b) a rain place in `sky_places.json` that falls like the
  dusk does (grade + water + rain fading in over seconds), with the reflections added to the existing wear
  print, gated by a uniform; (c) a rain grade darker than dusk so lights have a page to cut out of.
- **Chose (b)+(c):** `gauntlet_rain` from block 8 (wave 8, after the dusk falls at block 5; the average bot
  gets to wave 14), the rain and the water ramp in over 8 s (`RainFall`, sim-tick driven), a `rain` grade
  row, and in the wear print under `--look-n40`: a darker wet road, puddles that mirror the sky (lighter,
  with level reflection lines) and catch light, and each lamp, shop window and siren laying a broken
  vertical streak down the wet road. Then the dusk fog disc (worst 1) as the day/dusk item.

## Cycle 1 (00:50-01:15): rain as a place, with its own wet street

- **Built.** `sky_places.json` row `gauntlet_rain` (from block 8, fade 8 s, `needs: look_n40`); `SkyN39.applies`
  (a `needs` row applies under `--look-n40` unless the run names its own sky); `StreetSky` follows both places
  and starts `LightLayer.start_rain` when its sky is rain; `RainFall` ramps the rain layer's amount, the print's
  drop rings and the street's wetness (the water lags the rain, pow 1.6) on the sim tick. A `rain` grade row in
  `lights.json` (paper 0.64, gamma 1.34: between dusk 0.74 and night 0.58), and the lamps answer it.
- **The wet street (wear print, `n40` uniform; ground_light include):** the soaked road prints x0.8 darker; a
  puddle mirrors the sky (its sheet lifts toward paper) with a soft edge; a puddle inside a light holds it;
  every radial light lays a broken vertical streak down the wet road (toward the viewer), narrowing and breaking
  into level ripple dashes; on the soaked road a pool keeps 0.15 of its diffuse light (water mirrors instead of
  scattering). The grade lifts inside the same streak shape (on dark print only), else the dusk grade turned
  the streak grey.
- **Film 1 (block 8, tick 9900-11100):** the log says `block 8: rain falls over 480 ticks`; the page darkens and
  the strokes fade in. But the light pools were still 6 m grey fog discs and the streaks faint grey dashes.
- **Iterations (explicit `--sky-n39=rain` under `--n40=on`, tick 3000, same frame):** (1) pools x0.4 on the wet
  road, rain denser (0.22 -> 0.3) and bolder (paper 0.5 -> 0.62): the road reads wet, streaks show but grey;
  (2) streaks into the grade's relief: they keep paper; (3) pools x0.15, streaks wider (0.12 -> 0.14 R) and
  stronger, puddle rims at 0.4: the shop windows on the north kerb each lay a clear rippled column across the
  road, the hatch ring of each pool is much quieter, the puddles stop reading as a contour map.

## Cycle 1b (01:15-01:28): the take, and the puddles toned down

- Lint after the build: a test line past 100 columns and `light_layer.gd` at 209 lines (past the soft cap).
  RainFall is now stepped by the rain layer it ramps (`RainLayer.fall`), LightLayer only asks
  `RainFall.begin`; its header doc condensed: 200 lines. Dev growth accepted in `tools/debt/accepted.jsonl`.
- Take, block 8, ticks 9960-11160 every 2 ticks (30 fps, 20 s), `--n40=on` against `--look-n40=off`, same seed:
  before, the boss-free wave 8 goes on under dusk with four 6 m grey discs on the road; after, 0.3 s in the
  page is still dusk, by 7 s it rains: the road soaked dark, the strokes in front, a rippled column under each
  north shop window, the south windows' pools gone into the water. Weak: the puddles in the south windows' light
  turned into big pale-grey clouds across the lower half of the road (sky lift 0.2 plus the full light inside).
- Tuned (same frame, explicit rain at tick 3000): sky lift 0.2 -> 0.1, a puddle holds only the light's core
  (share squared, 0.6), rims back to 0.55 of n39's: the road stays dark, the water reads as water, the cops and
  the dead read as before, the streaks stay.

## Cycle 2 (01:28-01:39): the dusk's fog discs become light leaving the shops

- Worst thing at dusk (cause checked in `StreetLampPools.block_lights`): every lit shopfront put a 6 m radial
  `shop_window` pool centred on the kerb line, so half of it fell back over the pavement, the frontage and the
  roof, and the rest lay on the road as a flat grey disc (four per screen on a retail block).
- Under `--look-n40` a window is now `shop_spill`: a fan (cone half-angle 72 deg, 8 m, three bands, 0.7) from
  the shopfront line (kerb + the block's `sidewalk_m`), aimed across the pavement into the road; nothing
  behind the glass. A wide fan (cone > 1 rad) also lays a streak in the rain; a headlight still does not.
- Filmed `--sky-n39=dusk`, tick 3000, `--look-n40=off | on` (`build/n40gfx/pair_dusk.jpg`): off, four grey
  discs over road, pavement and the car; on, each north shop throws a bright wedge onto its own pavement that
  thins into the road, the south lane is dark but for the edge of the south shops' fans: the street reads as
  lit BY the shops, and the fight in the middle of the road is on a clean dark ground. In the rain the same
  fans lie on the pavement and their streaks run down the soaked road.
- First try at 7 m barely reached the far kerb from a 2.7 m pavement; 8 m reaches it.

## Cycle 3 (01:39-01:56): feet in the rain, and the dusk fans shortened

- Take v2 of the rain place (with the fans) showed the fans at dusk on the glass block (2 m pavement): 8 m fans
  from both kerbs met in the middle of the road as two stage-spotlight half-discs. Fan radius 8 -> 6.5 m: about
  3 m of light into the road from a shop on a 2-3 m pavement.
- **FootSplash** (`features/city/view/foot_splash.gd`, hook in `GauntletView._ready`): on a wet street every
  living fighter that has moved 0.9 m lays a splash half-way back along its stride (not under its body); the wear
  print draws a bold paper crown ring with four thrown drops and a dark wet spot inside that dries over 40
  frames; on the wet pavement the same as a dark ring. A fighter standing still leaves none.
- First two tries did not read: a 0.6 px ring the size of a rain drop ring was lost among them, and it was laid
  under the body. A debug log showed 16 splashes live every second, so it was the print. Third try (crown 1.4 px,
  drops, wet spot, behind the body): beside the same frame without it, each walking cop has a small paper crown at
  his heels. Small at 32 px/m; visible, not loud. Kept.

## Takes (01:56-02:10)

- Final rain place take (the 6.5 m fans, splashes, tuned puddles), block 8, ticks 9960-11160, 30 fps 20 s:
  `gtai-masters/n40/gfx/rain_place_after.mp4`, against `rain_place_before_dusk.mp4` (`--look-n40=off`, same
  seed, same frames). Pairs at 10300 and 11000, and a 2x crop of one shop in the rain (`rain_streaks_2x.png`):
  the fan from the shopfront, the streak breaking into ripple dashes down the soaked road, strokes in front.
- The dusk place itself (block 5, tick 7000, off | on): `pair_dusk_shop_fans_7000.jpg`. Off: a grey disc on
  every kerb; on: north and south shops each light their own pavement, the road between them stays clean.

## City check (02:08-02:12)

- The take tool can film another scene now (a fifth field, counting drawn frames). Car reel chase under
  `--sky-n39=rain --n40=on`, frame 600 (`gtai-masters/n40/gfx/city_chase_rain_n40.png`): the city takes the
  rain grade, the soaked road, the car's headlight fan and its tyre wake; the lamp posts' pools sit on the
  pavement. Nothing broke. The shop fans are the gauntlet's only (its frontage data); the city's windows keep
  their radial `window_spill`.

## Cycle 4 (02:12-02:35): what it costs, and a rain that films the same twice

- Dusk blocks 6-7 under `--n40=on` (ticks 7800-9900): the office block's shops throw fans, the warehouse blocks
  stay dark, the two lamp posts lay 3.6 m discs on the road (a lamp over the road is a disc: left). Nothing
  worse than what was fixed. (A warm, pink cast over one frame at Rivet 64/110 hp is not mine: no grade moved.)
- Frame-time A/B (`tools/perf/ab.mjs --scenes=riotc`, 2 ABBA pairs, the city riot under `--sky-n39=rain`,
  `--look-n40=off` against `on`; `build/evidence/perf/n40gfx_rain`): GPU 0.44 -> 0.45 ms (WASH), p50 4.43 ->
  4.51 (WASH, +-0.48), p99 10.52 -> 9.22 (noise). The machine was busy (cpu ~75-80 %, 3 of 4 runs CONTENDED).
  The streak loop is one more pass over the lights per wet road pixel; it does not show at this light count.
- The print's drop rings ran on the shader's wall clock (`TIME`), so two films of one seed differed. Under the
  n40 look they now run on the rain layer's sim-tick clock (`rain_t`, `StreetWear.set_rain_clock`). Two runs,
  seed 7, tick 3000, rain: 0 px differ.

## Cycle 5 (02:35-02:45): the owner's view, and one idea reverted

- The owner plays the gauntlet with `--pick-view` (the tilt70 view). Filmed rain there (`--n40=on
  --sky-n39=rain`, tick 3000; `gtai-masters/n40/gfx/rain_pick_view_tilt.png`): the soaked road, the strokes,
  a lamp's pool with its streak, the depot block dark; the print stays locked under the tilt. Holds.
- **Tried and reverted: wet blotches on the pavement** (standing-water patches x0.8 on paper while wet, so the
  pavement does not read dry beside the soaked road). On film they hardly showed on the narrow pavement strips
  and printed a camouflage pattern over every roof (the pass cannot tell a roof from a pavement by tone).

## Cycle 6 (02:45-02:55): a lamp mirrored in water, not a ladder

- Under the tilt a lamp's pool on the soaked road still read as a grey haze disc around its streak, and the
  streak itself as a ladder (equal bars, equal gaps). Pool on the soaked road 0.15 -> 0.05 of its light (the
  streak and the puddles carry it); each ripple row now has its own width (0.5-1.5x) and its own sideways slip
  (0.09 R): the column breaks like water. Same frame, 2x, before | after:
  `gtai-masters/n40/gfx/streak_ladder_vs_ripple_2x.png`.
- Re-filmed the rain place take with every change so far (`rain_place_after.mp4`, pairs and the 2x crop
  replaced in the masters). Decision lines for the rain place, the wet street, the shop fans and the feet.

## Cycle 7 (02:52-03:05): the dusk fall filmed, and the fans kept off the middle of the road

- Dusk fall take, block 5, ticks 6500-7700, `--look-n40=off | on` (`dusk_fall_before.mp4`, `dusk_fall_after.mp4`,
  `dusk_fall_off_on_3frames.jpg`): off, grey discs come on over every kerb as the page darkens; on, the shops
  come on as fans over their own pavements and the warehouse block stays dark.
- On a block with a 2 m pavement the north fans still reached 4 m into the road (two half-discs meeting in the
  middle like stage lights). A north fan's source now sits at least 2.8 m behind the kerb: the shop's own glass
  lights up and the fan reaches about 3 m into the road. The south fronts show the camera their roofs, so their
  fans still start at the front line (a first try with both sides set back printed a lit wedge on the south
  roofs). `pair_fan_back_north.jpg`: first try (top) against the kept one (bottom).

## Close tests early, then the lamp posts (03:05-03:30)

- Ran the close gates after cycle 7: `run_unit --changed=int-n40` 7463 passed, 0 failed, 3 skipped;
  `run_scenarios --changed=int-n40` 37 passed, no digest moved. Report drafted.
- Dusk lamp posts: `lamp_pool` (3.6 m, three bands, 0.5) printed as soft concentric haze. Under the n40 look a
  lamp post now lays `lamp_disc` (3 m, two bands, 0.75): a pale disc with a hatched rim and a bright core.
  Same frame, tick 8400, 2x (`pair_lamp_disc_2x.png`): reads as a drawn pool of light, not fog. A small gain.

## A boss wave in the rain (03:25-03:33)

- Gameplay check: wave 10 (the second boss wave) under `--n40=on`, ticks 13700-14900, so it plays in the rain.
  The aim lines (vermilion dashes), the rocket, the riot shield, the gunner robot and Rivet all read on the
  soaked road; the darkest machines lean on the n39 keyline. `gtai-masters/n40/gfx/boss_wave_in_rain.png`.
  No change made.

## The gauntlet's own frame time in the rain, and two cheap rejects (03:46-04:00)

- Close gates after `7f74ee19c`: unit `--changed=int-n40` 7464 passed, 0 failed, 3 skipped; scenarios 37
  passed, no digest moved; lint 23/23.
- No perf scene covers the gauntlet, so its own frame log: `gauntlet --frames=<json> --frames-ticks=2400`,
  `--n40=on --sky-n39=rain`, `--look-n40=off | on`, three ABBA pairs (`build/n40gfx/ff`). Render GPU p50:
  off 1.046 / 0.581 / 0.600 against on 1.435 / 1.380 / 0.736: **+0.14 to +0.80 ms** (noisy, the GPU shared
  with other lanes, but on was higher in every pair). Frame p50 did not move (CPU-bound, 8-9 ms).
- Cause: the streak loop runs over every light for every wet road pixel in two passes. Two rejects: a light's
  streak returns before any hash when the pixel is beside it (`|dx| > 1.5 w + 0.09 R`, the widest a row can
  reach with its slip), and the grade skips the loop on the pale print (pavement, roofs). Re-measured, two
  ABBA pairs: off 0.978 / 0.585 against on 0.852 / 0.716: **-0.13 and +0.13 ms, a wash**. The tilt frame shows
  the streak rows unclipped.

## The pavement soaks too, second try (04:00-04:08)

- The reverted try darkened every pale pixel by tone and printed camouflage on the roofs. This one only lets a
  pale pixel hold water when one of four taps 1.6 m away finds the road's charcoal (so: the kerb side of the
  pavement, never a roof). Darker blotches (x0.8) from a world-locked lattice. Same frame, 2x
  (`wet_pavement_2x.png`): the pavement between the shop fans now reads damp; the roofs are unchanged. Subtle;
  kept. Four extra taps per pale pixel, only while wet.

## The chase's headlights, asked by the vehicles lane (04:08-04:22)

- Close gates again after the wet pavement: unit `--changed=int-n40` 7464 passed, 0 failed, 3 skipped;
  scenarios 37 passed, no digest moved; lint 23/23.
- Asked through the director: chases now fall to `city_chase` dusk under `--n40=on`, and the `headlight` cone
  (9 m, half-angle 34 deg, three bands) prints as two big flat grey wedges per car. Under `--look-n40` a light
  kind row may stand in for another (`n40_of`, `LookN40.swap_kinds`, one line in LightLayer):
  `headlight_soft` (6.5 m, 24 deg, four bands, 0.5). The call sites (mine and the vehicles lane's
  `vehicle_lamps.gd`) are untouched.
- Car reel chase, frame 480, `--n40=on`, `--look-n40=off | on` (`pair_headlight_soft_2x.png`): off, one wide
  flat wedge across half the crossing; on, a narrower beam that is brightest at the bumper and fades in four
  steps before the far kerb. Reads as light thrown ahead. Kept.

## Close (04:16-04:30)

- Gates after the last code change (`c6a060d3a`): unit `--changed=int-n40` 7465 passed, 0 failed, 3 skipped;
  scenarios `--changed=int-n40` 37 passed, no digest moved; lint 23/23. REPORT.md final.

## The quiet-machine reading, owed since n39 (04:29-04:44)

- At 04:28 the governor read cpu 21 % (later 5-17 %). Ran `tools/perf/ab.mjs --scenes=riotc,king
  --arms="base:--look-n39=off,look:" --pairs=3` (`build/evidence/perf/n40gfx_quiet`, 0 of 12 runs CONTENDED).
  It first waited 10 minutes for `C:/Users/kazda/kiro/gtai-n5/bench.lock`: that folder no longer exists, so
  the lock can never be taken (a tooling note).
- City riot (riotc): p50 3.34 -> 3.36 ms WASH, p99 8.37 -> 7.82 WASH, render GPU 0.27 -> 0.36 ms (+0.09).
- **Arena, King (the boss duel): p50 5.94 -> 6.43 ms (LOSS, +0.49), p99 10.92 -> 24.89 ms (LOSS, every pair:
  9.97/27.14, 12.09/24.89, 10.92/24.35), draws 645 -> 720, render CPU 0.47 -> 0.86 ms, GPU 0.61 -> 0.77.**
  The n39 look default costs a p99 hitch in the boss arena that the busy-machine runs of n39 hid. Not touched
  tonight (05:00); it goes to the owner as a call with the numbers.

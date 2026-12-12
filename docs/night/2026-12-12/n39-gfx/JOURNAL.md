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

# 3D boss workshop

Open **3D boss workshop** in the RTAI test menu or run `node tools/dev/boss3d.mjs`.
The first button cycles opponents. Choose a style below it to start. Servo opens in
[Express Blue](express_blue.md), the reference for future fights. Kiln opens in Night Dispatch.
Pause to retry or change style. This experiment runs in developer builds and leaves campaign
progress, saves and the shipped 2D fights untouched.

Consult the [visual style library](styles/README.md) for all ten original studies, four playable
styles and the decisions behind their camera, palette and motion.

## Start with a playable draft

Use a short, unique lowercase ID. Run from the checkout root with the usual Godot and native prerequisites.

```powershell
node tools/dev/boss3d.mjs new anvil express --dry-run
node tools/dev/boss3d.mjs new anvil express
node tools/dev/boss3d.mjs check
node tools/dev/boss3d.mjs play
node tools/dev/boss3d.mjs review
node tools/dev/boss3d.mjs film anvil edition
```

The dry run prints the proposed row. The second command adds one entry to
[the tuning table](../../project/data/tables/boss3d.json) and a block of English keys in
[en.po](../../project/data/loc/en.po). It refuses duplicate IDs. It reuses Kiln's motion and art.
Pass a fourth argument such as `servo` after the style to start with the parcel fight instead.
The new opponent appears on the next launch. Change its name, hints, opening and phase names before review.

The review runs a deterministic pilot for every boss and style. Open `build/boss3d/review/index.html`
to compare equivalent moments. It checks the opening catch, phase change, victory, remaining health
and event timing across the styles. It draws selected frames and skips the rest. Use an ordinary
interactive run for frame pacing. A red pilot can also mean the bot needs to learn a new mechanic.

## Record any pairing

Run `node tools/dev/boss3d.mjs film servo` for the Express Blue reference, or pass a style
after the boss ID, for example `node tools/dev/boss3d.mjs film kiln edition`. The command runs
both phases at 60 Hz and holds the result for five seconds. It writes the movie with sound to
`build/boss3d/<boss>-<style>.avi`. With FFmpeg and ffprobe on PATH it also encodes a web-friendly
MP4 beside it. Repeating the same pairing replaces its previous recording. The same pilot,
rig and stage run here and in the still review. Recording stops with an error on defeat or
after three minutes without a result.

## Check frame pacing

Run `node tools/dev/boss3d.mjs bench` on a quiet machine. The live pilot measures the first
660 combat ticks after the reveal for every boss and look, or until victory or defeat if earlier.
It caps rendering at 60 fps, with the normal physics clock. The table shows wall time between
rendered frames. FPS comes from elapsed time, the percentiles use nearest rank, and `over_25`
includes intervals of exactly 25 ms. Inspect `build/boss3d/pacing.json` for the summary or
`build/boss3d/intervals.json` for the raw microseconds. Compare the same machine and resolution.
This sample excludes startup, the orbit and later phases. Use a longer play session to judge those.

## What to author

| Change | Edit | What stays shared |
| --- | --- | --- |
| Balance or attack order | One boss row and its two routes | Rivet movement, guard, dodge, charge, stagger, jump, slam, hit-stop, camera and hit tests |
| Original boss | One `DuelRig3D` adapter, its art and an entry in `DuelCatalog3D.RIGS` | All four styles, controls, pilot, effects, HUD, pause, 2D transition and review |
| New visual language | One `DuelStyle3D` adapter, shaders and scenery, plus entries in `STYLES`, `TITLES` and `NUMBERS` | Each boss's pose, attacks and contact windows |
| Entirely new attack | Extend the small simulation, timing prediction, telegraph and pilot together | Existing attacks and all unrelated render work |

Keep the corresponding rig and style enums in [the schema](../../project/data/schemas/boss3d.schema.json)
in sync with [the catalog](../../project/dev/boss3d/duel_catalog_3d.gd). JSON selects a registered
ID. Only source code may bind a script. Commit new Godot UIDs and import sidecars with their sources.

### From the 2D fight to a 3D rig

1. Choose the silhouette, attack points and a readable pose at the end of the camera orbit.
   Study [Servo](../../project/dev/servo3d/delivery_hub.gd) for assembled Blender parts or
   [Kiln](../../project/dev/boss3d/examples/kiln.gd) for a procedural example. Kiln has its own
   [overhead drawing](../../project/dev/boss3d/examples/kiln_opener.gd), piston motion and pressure
   gauges. No second arena or input code is needed.
2. Extend [DuelRig3D](../../project/dev/boss3d/duel_rig_3d.gd). In `setup`, assign `body`,
   two `feet` at ground contact and the local `eye_offset`. Register fists in `impacts`,
   break points in `vents` and only supply `rotors`, `rotor_links`, `drones` or `projectile` when present.
   Use the shared material slots 0 for Rivet, 1 for the boss and 2 for auxiliaries. The shaders
   read vertex colours. Match the palette and vertex colour conventions in [Express Blue](express_blue.md).
3. In `animate`, read the fixed-step state and move the rig. Positions are metres in XZ with Y up.
   Local +Z faces the player. `DuelKit3D.at` projects the simulation plane, and `link` spans two
   joints. Never write combat state from a pose or style. A new mesh still needs authored joints,
   timing, hit reactions, silhouette checks and a defeat animation.
4. Implement `draw_overhead` with the original sprites or a drawing. It receives a projected centre,
   pixels per metre and facing angle. Override `draw_token` for a custom opening projectile. The
   150-frame opening is separate from the 3D clock. On tick 47 the meshes replace the sprites.
   Camera and controls rotate together from tick 43 to 156. The first combat tell starts at 165.
5. Check every style and both phases. The three attack families are a locked point (`drop`),
   a moving charge (`rush`) and an expanding ring (`pulse`). The opener has its own radius and
   always offers a safe counter. Routes list move IDs in order, including repeats. Keep at least
   31 ticks of wind-up and 19 of recovery after phase reductions. The drop requires a rig
   that depicts the projectile and return. The stock pilot assumes these attack families.

### Reuse an art style

[The stage](../../project/dev/boss3d/duel_stage_3d.gd) attaches the chosen rig, Rivet, deck,
effects, HUD and camera to one scene. The style receives typed references to its own rig, hero
and lens. Set up the environment and local passes once. Handle each presentation update from the
shared clock. Return a `DuelPrint3D` from `make_lettering` for custom HUD borders and contact words.
Last Edition uses the optional `portrait_eye` offset to frame the rig's opening panel. Guard optional sockets, preserve the gameplay camera after the reveal and release
viewport overrides when switching scenes. Inspect a still, the moving camera and the attack marks
before approving a new treatment. [Servo capture commands](servo3d.md) reproduce the full fight.

```powershell
node --test tools/dev/boss3d.test.mjs
node tools/tests/run_unit.mjs --select=test_boss3d,test_delivery_duel,test_delivery_timing
node tools/dev/servo3d.mjs express
python tools/art/check_express.py
```

# 3D boss workshop

Open **3D boss workshop** in the RTAI test menu or run `node tools/dev/boss3d.mjs`.
The first button cycles opponents. Choose a style below it to start. Servo opens in
[Express Blue](express_blue.md), the reference for future fights. Kiln opens in Night Dispatch.
Pause to retry or change style. This experiment runs in developer builds and leaves campaign
progress, saves and the shipped 2D fights untouched.

Consult the [visual style library](styles/README.md) for all ten original studies, four playable
styles and the decisions behind their camera, palette and motion. See the
[combat guide](combat3d.md) for attack design, adaptation, animations and measured
responses. [The campaign proposal](campaign_modes.md) explores ten additional genres.

## Practice and review

Pause with Esc, P or Start. **Training settings** has two independent switches.
**Impact areas** adds projected marks to the opening lesson and the attacks.
**Timing prompts** names the action and response window. Both default to off.
The local settings store remembers the choice between fights. The active shock
front, thrown cargo and the actual moving machinery always remain visible.

For repeatable drills, choose **Practice an attack** on the pause screen.
Choose a move or **All attacks in rotation**. Every attempt starts Rivet
within reach, using the current phase's timing and the live combat rules.
Sorting lines alternate between two directions. Read the pose before moving.
The top strip names the move and scores your response after the danger passes.
Try building a clean streak with both training switches off.

To stop, pause and select **Return to your fight**. This returns to the
suspended encounter, including its position, health and attack history. A
drill owns a separate combat state. Only the two display preferences carry
across. Choosing another drill starts a new streak.

Run `node tools/dev/boss3d.mjs review` for the default and
`node tools/dev/boss3d.mjs training` for the same pilot with both aids.
The second command leaves the local profile alone. Run `node tools/dev/field.mjs page`
to compare attacks in the [side mission gallery](side_missions.md). It checks
the event ticks, health, counters and outcome across both sets of captures.
Refresh movies after the review to include them in the study.

Open **Read the move** in the gallery or append `#read` to its URL. The
seven silent questions play in shuffled order and stop at the exact lock
pose. Choose a prediction to play the release and see a response. After
the round you can replay missed moves. Scores stay in the open page.
The exercise tests recognition at the commitment pose. A player still
needs to test the timing of the response during a live fight.

For moving questions, capture `film servo express` and `film kiln night`
with the boss tool after the reviews and run the side mission page command.
It uses FFmpeg to cut each clip before the first active frame. Without
movies or FFmpeg the exercise uses the recorded poses.

## Start with a playable draft

Use a short, unique lowercase ID. Run from the checkout root with the usual Godot and native prerequisites.

```powershell
node tools/dev/boss3d.mjs new anvil express --dry-run
node tools/dev/boss3d.mjs new anvil express
node tools/dev/boss3d.mjs check
node tools/dev/boss3d.mjs play
node tools/dev/boss3d.mjs review
node tools/dev/boss3d.mjs film anvil edition
node tools/dev/boss3d.mjs study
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

## Compare player behaviour

Run `node tools/dev/boss3d.mjs study` to simulate six input policies per registered
boss headlessly. Open `build/boss3d/index.html`. Use **AI replay** to inspect motion,
locks, outcomes and the sequence of moves. The page also picks up available key frames
and matching-length MP4s on this machine with ffprobe. Rerun study after new captures.
[Read the experiment and limitations](combat3d.md#inspect-the-evidence).

## Record any pairing

Run `node tools/dev/boss3d.mjs film servo` for the Express Blue reference, or pass a style
after the boss ID, for example `node tools/dev/boss3d.mjs film kiln edition`. The command runs
both phases at 60 Hz and holds the result for five seconds. It writes the movie with sound to
`build/boss3d/<boss>-<style>.avi`. With FFmpeg and ffprobe on PATH it also encodes a web-friendly
MP4 beside it. Repeating the same pairing replaces its previous recording. The same pilot,
rig and stage run here and in the still review. Recording stops with an error on defeat or
after three minutes without a result.

## Check frame pacing

Run `node tools/dev/boss3d.mjs bench` on a quiet machine. The live pilot measures from
the first combat tell through the finish for every boss and look. An unfinished run fails.
It caps rendering at 60 fps, with the normal physics clock. The table shows wall time between
rendered frames. FPS comes from elapsed time, the percentiles use nearest rank, and `over_25`
includes intervals of exactly 25 ms. Inspect `build/boss3d/pacing.json` for the summary or
`build/boss3d/intervals.json` for the raw microseconds. Compare the same machine and resolution.
The sample excludes startup, the camera orbit and the result card. Check those by hand.

The 2026-12-16 movement pass at 1280 × 800 on the RTX Spark N1X (Windows,
D3D12) covered 16,197 combat intervals over all eight fights. Mean rates ran
from 59.996 to 60.011 fps. The highest 95th percentile was 19.524 ms and the
longest frame took 24.085 ms. These figures describe a single machine and
run. The pilot also finished with identical timing and health across the
normal and training reviews.

## What to author

| Change | Edit | What stays shared |
| --- | --- | --- |
| Balance or move preference | One boss row, weights and two phase pools | Rivet movement, guard, dodge, charge, stagger, jump, slam, hit-stop, camera and hit tests |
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
5. Give each phase a pool of unique move IDs. The first entry in phase one opens combat.
   After that, [the brain](../../project/dev/boss3d/duel_brain_3d.gd) chooses based on
   completed movement and attack history. Preserve target lock and the last contact
   after phase reductions. [Each signature](combat3d.md#two-different-jobs) has its own bounds.
6. A draft inherits its source rig's moves. For a fresh mechanic, register the geometry in
   `DuelPattern3D` and `DuelThreat3D`, the ID in the schema and the responsible rig in
   `DuelScore3D.ACTIONS` and `tools/dev/boss3d.mjs`. Pose the moving parts against those
   coordinates. Add the warning, HUD text, sound, pilot response, review milestone,
   study drawing and counterplay tests together. Inspect the move from both sides.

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
node tools/tests/run_unit.mjs --select=test_boss3d,test_duel_brain,test_delivery_duel,test_delivery_timing
node tools/dev/boss3d.mjs review
python tools/art/check_express.py --review
```

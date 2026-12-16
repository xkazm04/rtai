# 09 · Express Blue

[Style library](README.md) · `express` · [Live adapter](../../../project/dev/servo3d/express/style.gd) · [Airport sources](../../../art_src/servo3d_express.manifest.json)

**Use Express Blue to decide whether the boss works in motion.** The clean sky, crisp
shadows and simple ground leave a moving joint nowhere to hide. Start here for a new
opponent. For the approved Servo measurements, lighting values, mesh counts and Blender
commands use the [full Express Blue reference](../express_blue.md).

## Stage the entrance

Follow Rivet's red collar up to a single bright eye. Servo's two racks cut dark shapes
into deep blue above a pale runway. White clouds climb on the left. Cranes and tower
sit at the edges. Read the shadows from left to right across the floor.

For a new boss, pick two masses that can separate in silhouette. In the Kiln reveal,
the gap below each shoulder tells you where its press can travel. A new lifting machine
could open a pair of articulated forks against the same sky. Leave daylight between the
tips and the legs even at full extension. Test from above before detailing the joints.

The first Servo view left more empty runway, a smaller boss and a collar too close to
centre. The later reveal gives the silhouette more of the frame. `_reveal` blends from
the fresh gameplay camera towards a low, offset eye and a 34.05° vertical field of view.
The blend weakens outside the intended separation and skips menu previews. **Check the
turn while moving.** The view has to open again in time to show the floor warning.

## Keep the colours separate

| Role | Starting sRGB swatches |
| --- | --- |
| Enamel, recess and collar | `#ffb12d` · `#201b28` · `#fa431c` |
| Gantry, terminal and glass | `#ffbd20` · `#fff3d4` · `#1561a3` |
| Visor and Rivet's charge | `#ffff86` · `#45ffeb` |

- [Enamel](../../../project/dev/servo3d/express/enamel.gdshader) bands the key light
  and lifts upward faces with cool fill. Use narrow bevels for glints and deep recesses
  for structure. Keep the [shared outline](../../../project/dev/servo3d/outline.gdshader).
  Green at or above 0.93 in linear space triggers strong emission. Check the paint if a
  pale panel blows out at the same time as the eye.
- [Airport shading](../../../project/dev/servo3d/express/airport.gdshader) fades distant
  machinery. Keep yellow tools distinct from yellow cranes with dark casings, space and
  distance. The [airport generator](../../../tools/art/servo3d_express.py) names five
  batches. Preserve those names on export. `Gantry` uses a height and colour mask to
  move the hook with its lower cable ends. `Tram` and `Skyway` need matching Y scale.
- [Summer](../../../project/dev/servo3d/express/summer.gdshader) wraps one painted sky
  six times and crossfades the seam. Inspect it during a full orbit. On the
  [runway](../../../project/dev/servo3d/express/runway.gdshader), check the slab joins and
  the offset extension below the arena. `_contact` assumes two soles and samples the
  boss at local `(0, 0, 0.13)` m. The dark contact should lift away with the foot.

## Put motion at the edges

`_surge` drives [corner strokes](../../../project/dev/servo3d/express/speed.gdshader)
during the dive, dodge and burst. Keep the centre clear. `_wind` adds a 3.42 m square
[wind plane](../../../project/dev/servo3d/express/rotor.gdshader) 0.319 m above each
rotor. Retune it for a different radius. It disappears on break and collapse so the
individual blades become visible. Inspect overlapping transparent planes, shadows and
extra material passes if [live pacing](README.md#reproduce-and-critique) deteriorates.

## Use the Servo checker within its limits

```powershell
node tools/dev/boss3d.mjs review
python tools/art/check_express.py --review --json
```

Run the [checker](../../../tools/art/check_express.py) immediately after the Servo
review. The event-based set covers thirteen poses, including both new attacks. With Pillow it measures
areas of the central 16:10 crop at 640×400. Its rectangles, including the collar, visor,
racks and shadows around frame 0310, describe **the Servo rig in Express Blue**. The numbered checks without `--review` apply to archived takes at `49ba465dd`.

A change to the camera, pilot or encounter can move an action to a different image.
Locate the corresponding pose first. Compare it with the approved take before proposing
new bounds. For a different rig, use the [workshop review](../boss3d.md) and define
separate landmarks for its eye, tools, feet and warning. Keep the Servo check for shared
changes.

# 02 · Night Dispatch

[Style library](README.md) · `night` · [Live adapter](../../../project/dev/servo3d/night/style.gd) · [Storm panorama source](../../../art_src/servo3d_night.manifest.json)

**Choose Night when contact with the floor matters.** A heavy tool should interrupt a
reflection. Rivet's boots should leave spray behind through a turn. This is the hardest
place to keep an orange warning legible, so test the boss here early.

## Place the light

At the reveal, the upper corners carry the bright banks of lamps. A cool freight bridge
crosses the middle distance. Leave dark blue air around the warm eye and both moving
tools. Check Kiln's round aperture and Servo's thin slit side by side. Both should draw
the eye before the puddles do.

| Light | Starting sRGB swatches | Look for |
| --- | --- | --- |
| Moon, ambient and fog | `#a9cbef` · `#9ab7e4` · `#354c70` | A blue edge on upward steel and separation from distant structures |
| Floods and warm rim | `#ffaf5e` · `#ffc477` | Four outer pools, with long broken highlights at a low angle |
| Eye and Rivet | `#ff930b` · `#43fcea` | Two small, distinct sources that move with the action |

[Weather](../../../project/dev/servo3d/night/weather.gd) sets filmic exposure, glow,
volumetric fog, ambient occlusion and screen-space reflections. The style removes the
usual outline pass. [Wet armour](../../../project/dev/servo3d/night/armor.gdshader)
uses a narrow bevel, clearcoat, worn metal and a grazing reflection to define edges.
Leave some broad, quiet faces. As the model recedes, fine droplets should resolve into
roughness. Inspect at a shallow angle before brightening the whole material.

## Keep the floor readable

1. **Anchor the sources.** `_visor` attaches a small lamp just forward of `rig.eye_offset`.
   Check its spill when the body bends. `_ground` samples the two foot pivots with a local
   offset of `(0, 0.01, 0.16)` m on the boss. Recheck contact under a wider foot.
2. **Protect the attack.** `_mark` sends a segment and radius to
   [the deck shader](../../../project/dev/servo3d/night/deck.gdshader). Its `mark` function
   finds the warning edge. The shader roughens the surface there and dims reflections.
   Compare the actual [combat mark](../../../project/dev/boss3d/duel_fx_3d.gd) with this
   band for a locked point, moving lane or expanding ring. A new shape needs matching
   coverage. Keep the shared combat code authoritative.
3. **Keep the lamps aligned.** The deck's `flood` projects off-screen lamps while
   screen-space reflections pick up visible fighters. If a lamp moves, update `_lights`,
   [the gantries](../../../project/dev/servo3d/night/gantries.gd), `flood` and the warm cones
   in [rain](../../../project/dev/servo3d/night/rain.gdshader) together. Orbit past the edge
   of the screen and watch for a bright patch with no source.

## Give water a clock

[DispatchWash](../../../project/dev/servo3d/night/wash.gd) leaves a short spray at the last
footfall. Rotor wash stays upright under the spinning axes. Drone lights point down.
The weather uses duel time so hit-stop catches the drops. Fit zero or two rotors for
the existing ground reflections. A single fan needs explicit handling in `_ground`.
Kiln shows how the look works with just boots, contact shadows and working lights.

The first version had strong lamp glare over the playable floor. The narrower cones,
lower specular response and local warning mask in `12dfbe94e` keep the rain dramatic
while leaving the player a readable edge. If a warning disappears, inspect the mask
before making the warning brighter.

**Review** a wet warning, a counter and a change of direction in motion. Profile fog,
reflections, shadowed lights and the 26,000 instanced rain quads separately. One batch
can still shade the same pixels many times. Switch away and back to verify `_exit_tree`
restores the previous viewport antialiasing. Use the [live benchmark](README.md#reproduce-and-critique)
after adjusting density or lighting.

```powershell
node tools/dev/boss3d.mjs film kiln night
```

# 10 · Last Edition

[Style library](README.md) · `edition` · [Live adapter](../../../project/dev/servo3d/edition/style.gd) · [City and kit sources](../../../art_src/servo3d_kit.manifest.json)

**Choose Last Edition for an entrance with character.** The player should recognise
the opponent in a cropped portrait, a tiny overhead drawing and a looming silhouette.
The page stays warm. The machinery carries the black. A small touch of mint tells the
player where Rivet is about to strike.

## Return to the woodcut

The first playable version had the ink but left both figures small against open paper.
The second added strong portrait panels and tried a bright sun, blue shadows, pink
accents and dots. Those colours and regular dots took the image away from the dry,
hand-cut quality of [concept 10](../../../art_src/servo3d.manifest.json). Keep the
panels. For the approved direction, use the lower view, etched sky, dark bridge and
hand lettering introduced in `6fb484481`.

[EditionAccents](../../../project/dev/servo3d/edition/accents.gd) gives useful sRGB targets.
Use ink `#211a16` and cream `#ffe7c6` for most of the picture. Keep selective gold
`#ffb32c` on working plates, safety orange `#ff610d` for heat and the scan, and mint
`#5efde2` for Rivet. Paint meshes with the [shared kit inputs](README.md#port-a-new-boss).
The shader maps them into these families. Check warm and cool lamps after conversion.

## Compose a page in three dimensions

1. **Open on two faces.** [The panels](../../../project/dev/servo3d/edition/panels.gd)
   duplicate the helmet and boss body with their children into two 640×400 viewports.
   Each renders once. Set `portrait_eye` to frame the new face. This is the portrait
   camera position. `eye_offset` locates the actual emitter on the moving body. Kiln's
   iris shows why a child mesh must survive the duplication.
2. **Bring the boss close.** [EditionReveal](../../../project/dev/servo3d/edition/reveal.gd)
   puts Rivet low on the left and aims near the midpoint between the fighters. The long
   view compresses the bridge behind them. Leave a strip of sky above the tallest part
   and a clear foot line. `_focus` adjusts for narrow views. The shot eases away near the
   wall or outside the intended separation. Check both the braced pose and a moving start.
3. **Leave space behind the tools.** Separate the [distant printed smoke](../../../project/dev/servo3d/edition/factory.gdshader)
   from the [physical viaduct](../../../project/dev/servo3d/edition/viaduct.gd).
   Step the mills down behind Rivet. Shift a chimney or lamp if it appears to grow out
   of a head. The moving tram and foreground rails should cross at different speeds.

## Put each mark on the right surface

| Mark | How to keep it stable |
| --- | --- |
| Steel | [Etch](../../../project/dev/servo3d/edition/etch.gdshader) follows local surfaces with cuts and chipped highlights. Let `gouge` fade fine detail with `fwidth`. The extra visor glow assumes local Z above 0.99 m and Y near 0.49 m. Realign it for a different face. |
| Silhouette | [Print](../../../project/dev/servo3d/edition/print.gdshader) expands a front-culled hull in view space. Inspect stretched pistons edge-on and watch for doubled lines. |
| Floor | [Dock](../../../project/dev/servo3d/edition/dock.gdshader) puts grain, seams and contact in world space. Keep the shadow dense enough to ground the feet. |
| Paper | [Press](../../../project/dev/servo3d/edition/press.gdshader) fixes fibres to screen pixels below the HUD. If the image crawls, check surface frequency and the screen pass separately. |

**Check optional sockets before borrowing Servo's pose.** `_stretch` moves paired rotors
and links, with additional offsets for paired vents and drones. A carried parcel moves
with the first drone. Retune those local offsets if the new rig has matching arrays
but different anatomy. [EditionFans](../../../project/dev/servo3d/edition/fans.gd)
adds [etched rotating sectors](../../../project/dev/servo3d/edition/disc.gdshader) and
small propellers. Leave those sockets empty on a press. For a point attack, check that
`_aim` brings the low scan up to the live eye and that both marks meet at the target.

## Make the hit legible

Keep words at a margin and the impact visible in the centre. [The sheet](../../../project/dev/servo3d/edition/sheet.gd)
traces pairs of digits in a six-by-nine box. A slash lifts the pen. Unknown glyphs use
translated type. [EditionLettering](../../../project/dev/servo3d/edition/lettering.gd)
prepares one double-size sheet during the opener, then draws a single animated region per hit.
Rebuilding round joins during combat caused frame spikes. `49ba465dd` moved that work
out of the hit. Keep new words and cue keys in sync with the cached rows.

```powershell
node tools/dev/boss3d.mjs film kiln edition
```

[Review both rigs live](README.md#reproduce-and-critique). Inspect a counter, break,
phase change, slam and finish where available. Check the first hit for a hitch, the
release of the portrait viewports and the cost of the full-screen paper pass at the
target resolution.

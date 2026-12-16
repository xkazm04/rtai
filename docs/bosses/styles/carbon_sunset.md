# 01 · Carbon Sunset

[Style library](README.md) · `carbon` · [Live adapter](../../../project/dev/servo3d/carbon/style.gd) · [Sky and kit sources](../../../art_src/servo3d_kit.manifest.json)

**Choose Carbon for weight and wear.** A low peach sun catches the edge of a moving part.
A long violet shadow reaches across old concrete. A scrap of paper lifts off the deck.
This is the best of the four for showing a machine that has worked here for years.

## Compose the yard

At Servo's reveal, look for a drone against the sun on the left and a dark space between
the legs on the right. Kiln replaces that high silhouette with a horizontal row of shoulders.
Its central eye has to win against a similarly coloured sky. Keep a dark casing around
the eye and stage its hottest surface against the cooler band of distant buildings.

- **Far.** [The horizon shader](../../../project/dev/servo3d/horizon.gdshader) folds the
  `sunset.png` panorama across the view. Its sun lives in the texture. Align the lighting
  and ground glint to that picture, then orbit far enough to inspect the wrap.
- **Middle.** [CarbonRoof.build](../../../project/dev/servo3d/carbon/roof.gd) places cargo,
  lamps, drooping cables and three offset lifts in one box MultiMesh. Move a mast or skip
  a span if a cable runs through the face. Keep the low rail visible between structures.
- **Near.** [The deck](../../../project/dev/servo3d/deck.gdshader) uses world XZ for slab
  seams, chipped stripes, drag marks and worn patches. Keep the clearest area between the
  fighters. The diagonal shadow should cross the arena without hiding the next step.

## Paint the machine

| Role | Starting sRGB swatches |
| --- | --- |
| Roof iron, worn steel and rubbed edges | `#372939` · `#675060` · `#bd8863` |
| Freight paint and lamp faces | `#f8992b` · `#ffffa1` |
| Sun and environment tint in `setup` | `#ffdab0` · `#ac8ba2` |

Use the [shared kit](README.md#port-a-new-boss) for the fighters. [Ink](../../../project/dev/servo3d/ink.gdshader)
adds two hard lighting transitions, a dark grazing edge and small local chips.
[The inverted hull](../../../project/dev/servo3d/outline.gdshader) grows with viewing distance,
clamped to 4–26 mm. The roof gets a copy of the material with its outline removed.
Preserve that difference in line weight when adding foreground machinery.

**Check the eye on a new rig.** `_prepare` duplicates the boss material for `rig.body`.
The extra `scanner` flare uses body-local Z above 1 m and Y near 0.49 m. A round eye on
a child mesh can sit elsewhere. Give the eye its own lamp vertices and inspect the chest
for a stray stripe. If the flare must move, parameterise its local anchor. Keep the
duplicate's `flash` in sync with the shared material.

## Make the movement read

[Travelling glints](../../../project/dev/servo3d/carbon/vanes.gdshader) group fast blades
into broad arcs. A rotor socket adds a 2.07 m square plane at local Y 0.284 m. Inspect
it edge-on and during the break as opacity falls. Keep the [receipts](../../../project/dev/servo3d/carbon/receipt.gdshader)
small and irregular. One batch of 48 strips bends and tumbles from the combat clock,
shrinking near the camera and through the centre.

The cycle-one deck used a bright fixed diagonal. It looked like a painted streak as the
view turned. `12dfbe94e` made the glint follow the viewing direction, reduced the finest
grain with distance and added the lifts and rotor arcs. Preserve those fixes when
changing the yard. A larger uniform highlight brings the streak back.

**Review** the reveal, the first warning in shadow and a jump into sunlight. Look for
a detached dark patch under Rivet or sliding grit on the slabs. Check `grit_at` and
the real foot positions before adding detail. If the yard gets expensive, inspect
shadow casters and material passes before splitting the roof into separate meshes.

```powershell
node tools/dev/boss3d.mjs film servo carbon
```

The older [Servo capture runner](../servo3d.md) calls this treatment `duel`. The workshop
uses `carbon`. Follow the [shared live checks](README.md#reproduce-and-critique) for pacing.

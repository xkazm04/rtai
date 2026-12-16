# RTAI 3D boss style library

**Start a new rig in [09 Express Blue](express_blue.md).** The pale apron exposes sliding feet,
the sky exposes gaps in a silhouette and the hard light makes a bad bevel obvious. Then pick
the look that best explains the boss's job. Keep the rig playable in all four.
See the [combat guide](../combat3d.md) for designing a different opponent and the
[campaign studies](../campaign_modes.md) for applying Express Blue to other genres.

| Choose | When the player should notice | First thing to test |
| --- | --- | --- |
| [09 Express Blue](express_blue.md) · `express` | An airborne tool, a change of stance or a clean opening between parts | Can you see sky between the moving tool and the leg? |
| [01 Carbon Sunset](carbon_sunset.md) · `carbon` | Heavy machinery grinding through a working freight yard | Can you trace the incoming attack across the cast shadow? |
| [02 Night Dispatch](night_dispatch.md) · `night` | Mass, heat and contact with a wet surface | Can you tell a real warning from reflected light while circling? |
| [10 Last Edition](last_edition.md) · `edition` | A character entrance and impacts that read like panels on a printed page | Can you recognise both fighters in two shades of ink? |

Use the [workshop guide](../boss3d.md) for scaffolding and the [fight guide](../servo3d.md)
for controls. The [Express Blue reference](../express_blue.md) also documents the source
meshes, Blender export and measurements of a prior approved Servo pose.

## What happened to the ten concepts

The [concept manifest](../../../art_src/servo3d.manifest.json) preserves the briefs, image names,
hashes and initial feasibility estimates. Its assessments predate playtesting. Keep the numbers
even when the menu order changes. The [catalog](../../../project/dev/boss3d/duel_catalog_3d.gd)
maps the four active numbers to runtime IDs.

| ID | Pitch | Status | What to keep in mind |
| --- | --- | --- | --- |
| 01 | Carbon Sunset | Playable | Apricot skyline, worn paint, dark plum machinery and long shadows. |
| 02 | Night Dispatch | Playable | Rain and floodlights make a good test of how well the warning survives glare. |
| 03 | Paper Strike | Pitch only | Folded kraft miniatures would need torn edges, fasteners and a convincing way to show damage. |
| 04 | Whiteout | Pitch only | Snow and pale silos simplify distance. Rivet's cream armour needs a dark separating edge. |
| 05 | Signal Lost | Playable in cycle one, retired | Green antenna yard with stepped pixels and scan lines. A revival should test thin cues after downsampling. |
| 06 | Bloom Shift | Pitch only | Keep the flowering rooftop at the edges. Moving plants in the ring could hide contacts. |
| 07 | Ghost Circuit | Pitch only | Try the spectral workers as a brief transition first. Layered transparency can obscure the fighters. |
| 08 | Kiln | Pitch only | Molten foundry lighting would compete with orange danger marks. The playable `kiln` ID selects a [twin-press rig](../../../project/dev/boss3d/examples/kiln.gd). |
| 09 | Express Blue | Playable, reference | White concrete, summer clouds and a short low-angle reveal. |
| 10 | Last Edition | Playable | Warm stock, carved dark shapes, orange scan and mint counter. |

For the five cycle-one builds see `7169eca2b`. Signal Lost left the roster in
`6668c2216`. Its original pixel treatment is preserved in
`git show 7169eca2b:project/dev/servo3d/signal_lost/broadcast.gdshader`.
`12dfbe94e` refined the surviving four. `bc491b798` split bosses from treatments.
`6fb484481` restored the woodcut direction and `49ba465dd` cached the lettering.
Use `git show <commit> -- <path>` to inspect an earlier choice without checking it out.

## Port a new boss

To see a proposed boss row without writing files, run
`node tools/dev/boss3d.mjs new anvil express --dry-run`. The default template borrows
Kiln's rig. Add `servo` before `--dry-run` to study a projectile carrier instead. For a
new silhouette, register your rig ID in both the [catalog](../../../project/dev/boss3d/duel_catalog_3d.gd)
and [schema](../../../project/data/schemas/boss3d.schema.json). Reuse the existing style ID.

1. **Find a shape that survives the camera turn.** Draw the overhead silhouette, then pose
   the same object from Rivet's shoulder. Keep one identifying detail visible from both
   directions. Servo has twin racks and Kiln has its paired presses. Give a new boss its own
   moving mass, a quiet area around the eye and an unmistakable change when it opens up.
2. **Build one [rig](../../../project/dev/boss3d/duel_rig_3d.gd).** Put pivots at hinges in
   metres, Y up, XZ ground, local +Z forward. Set `body`, a local `eye_offset` and two `feet`
   with origins at sole level. Check `eye()` against the lit point while turning.
   Implement `draw_overhead` and adapt `draw_token` where needed. Look at
   [Servo](../../../project/dev/servo3d/delivery_hub.gd) for assembled parts and
   [Kiln](../../../project/dev/boss3d/examples/kiln.gd) for a procedural casting.
3. **Expose the right parts.** Use `impacts` for striking tools and `vents` for break effects.
   Leave absent sockets empty. `rotors`, `rotor_links` and `drones` opt into specific visual
   effects, including Servo-sized overlays. A press can hit without a fan. For a thrown
   object, check the held, released and returning positions of `projectile`.
4. **Share [materials](../../../project/dev/boss3d/duel_kit_3d.gd).** Assign `kit.armor[0]`
   to Rivet, `[1]` to boss parts and `[2]` to auxiliaries. Keep one vertex-painted surface
   per rigid part. [The Blender generator](../../../tools/art/servo3d.py) maps game
   coordinates to `(x, -z, y)`, writes point-domain `BYTE_COLOR` via `color_srgb` and exports
   the active colour. [Kiln's mesh builder](../../../project/dev/boss3d/examples/kiln_mesh.gd)
   calls `SurfaceTool.set_color` with `tone.srgb_to_linear()`. Convert once.
5. **Keep the same fight.** Choose the default `style` in the
   [boss row](../../../project/data/tables/boss3d.json). [The stage](../../../project/dev/boss3d/duel_stage_3d.gd)
   binds `rig`, `hero`, `lens` and `preview` before [style setup](../../../project/dev/boss3d/duel_style_3d.gd).
   Its `_pose` supplies fresh transforms and material feedback before `style.update`.
   Preserve `flash` and `powered` when changing shaders. Keep combat state, hit windows and
   [warning geometry](../../../project/dev/boss3d/duel_fx_3d.gd) under shared control.
   The stage calls `make_lettering()` earlier, before `rig` is bound. Defer any use of
   rig sockets until setup.

Start with the [generator's swatches](../../../tools/art/servo3d.py). Ink `#201b28`,
ivory `#ffe3b4`, vermilion `#fa431c` and enamel `#ffb12d` read well together. Reserve
`#ffff86` and `#45ffeb` for lamps. Carbon, Night and Express test linear green at 0.93.
Edition treats values above 0.91 as lamp colours. Pure white paint can accidentally light up
an entire body. Inspect the exported vertex colours before adjusting exposure.

## Reproduce and critique

Run from the checkout root with the usual Godot and native prerequisites. These commands
work from tracked sources. The original concept images and earlier galleries are optional.

```powershell
node tools/dev/boss3d.mjs check
node tools/dev/boss3d.mjs review
node tools/dev/boss3d.mjs play
node tools/dev/boss3d.mjs bench
```

Open the generated `build/boss3d/review/index.html`. Compare one opponent across styles,
then one style across opponents. Start with `servo` and `kiln`. [The review](../../../project/dev/boss3d/duel_review_3d.gd)
combines selected opening frames and cue-driven captures. Use the gallery's `runs.json` to
locate each pose. If the fight or pilot changes, inspect equivalent actions before judging
a visual regression. The [review writer](../../../tools/dev/boss3d_review.mjs) compares
runs of the same boss across styles. A successful comparison still needs a moving review.

- [ ] **Opening and turn.** Check centre, facing, scale and orientation as sprites give way
  to geometry. Move during the turn. Look for an abrupt zoom, a clipped tool or a sky seam.
- [ ] **Reveal.** Shrink the frame to a thumbnail. Find Rivet, the eye and both contacts
  immediately. Check the same view at 1280×800 and 1280×720 with the HUD present.
- [ ] **Combat.** Orbit both ways at the rim and at point-blank range. Follow the actual
  warning from its source to the ground. Try a dodge, counter and jump. Inspect contact
  shadows, the first hit after a pause, a break, a phase change and the final silhouette.
- [ ] **Repeat.** Switch opponents and styles twice. Look for leftover lights, overlays,
  viewport settings or altered camera framing. Record the pairing and the action that failed.
- [ ] **Pacing.** Aim for 60 Hz, about 16.67 ms per frame. Compare warmed runs on the same
  hardware, renderer and resolution. [The bench](../../../project/dev/boss3d/duel_bench_3d.gd)
  samples live combat from first tell through victory. Read `ms_95`, `ms_99` and `over_25` in `build/boss3d/pacing.json`.
  The last field counts intervals of at least 25 ms.
  Play through the opening and victory card separately. Still reviews skip draws and
  [movie captures](../../../tools/dev/boss3d.mjs) use a fixed clock.

Keep generated PNGs and movies outside source control. The tracked shaders, manifests,
rig examples and review commands are the durable references.

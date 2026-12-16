# Express Blue · 09

**Use frame 0310 of the playable Servo fight as the reference.** From behind Rivet, the red
collar and cyan fist lead the eye up to a single warm visor. Two dark racks break the blue
sky. The rotors flank the legs. The long shadow runs right across pale concrete. The camera pulls back
before the first delivery to keep the loaded courier and both feet in frame.

[Concept 09](../../art_src/servo3d.manifest.json) established the low angle, tall summer
clouds, yellow cranes and striped machinery. The game leaves some parcel bays empty to
preserve dark shapes at speed. Use the [fight guide](servo3d.md) for controls and
[Express style](../../project/dev/servo3d/express/style.gd) for the live implementation.

## Reproduce the reference

Run from the checkout root with the usual Godot prerequisites and the art tools' Python
(3.9+ with Pillow 9.1+). The [workshop review](boss3d.md) writes named poses
to `build/boss3d/review/servo/express/`.

```powershell
node tools/dev/boss3d.mjs review
python tools/art/check_express.py --review
python tools/art/check_express.py --review --json
node tools/dev/boss3d.mjs training
python tools/art/check_express.py --training
```

The 58 default checks cover fourteen poses. The seven training checks measure the
added guides separately. Look for three separate courier silhouettes and a low
disc sweeping past Rivet while the other arm lifts. The second delivery samples
Rivet's cyan dodge through the overlapping box. The parcel fades only during
that invulnerable overlap. The colour
samples do not judge timing, control feel or occlusion between stills. Use
`node tools/dev/boss3d.mjs film servo express` to check the moving shot.

Pass a directory as the final argument to check an archived set. The
[checker](../../tools/art/check_express.py) reads local PNGs and the review's projected part bounds when available. Exit 0 means every
band passed, 1 means a visual mismatch and 2 means missing or invalid input. Use `--json`
for all rectangles, measured percentages, limits and inspection hints. Keep the captures
under `build/`, outside source control.

### Poses after the movement pass

The review now writes `anchors.json` beside each set of poses. Five samples
follow the courier, returned parcel, active tool, airborne cargo and falling
courier. The original palette bands still apply to those samples. The training
check on the drop follows the right shoulder of the landing ring. It measures
amber on the runway instead of sampling the old yellow countdown location.
The current calibration is provisional until visual review. On this take its
coverage was above 4.5% with training enabled and 2.11% with it off.

Run the two negative controls when changing the rig. The training checker
on the plain review must fail. The review checker on the training renders
must also fail. An unreadable sidecar or missing required bounds are input
errors. Archived sets without sidecars keep their old regions. A good result
on these colour measurements cannot establish that an entire animation reads.

## Archived reference at `49ba465dd`

The numbered-frame modes (no flag and `--reel`) belong to the earlier scripted fight.
Use archived captures with those modes. Current pilots choose different moves after the opener.

These are **rendered frame numbers** from the 60 Hz pilot. The reel check covers the first five
rows (29 checks). The full take adds the phase change and collapse (36 checks). Measurements
below come from the approved 1280×800 full take. Percentages describe the corresponding
sample rectangles, except for positions, which use the whole frame.

| Frame | Read at a glance | Measured landmarks |
| --- | --- | --- |
| 0235 | During the dive the two figures still face across a clear arena. | Dark rig and shadow 24%, amber runway bars 18% |
| 0310 | A bright cloud rises left of the racks. The left crane and right tower frame the fight. | Top band 61% blue, cloud 20%, dark racks 32% and 31% |
| 0365 | Trace the sight line from visor to delivery mark through open space. | Red beam region 10%, orange ring 13% |
| 0415 | A parcel hangs clear of the helmet. The closing ring changes colour as the guard wraps Rivet. | Cyan guard 18%, yellow ring 4%, rust parcel 10% |
| 0500 | Two warm rails and chevrons point down the rush lane. The feet stay visible. | Warm lane 17%, dark racks 31% |
| 1740 | Each half of the back opens away from the head. An air slam can overlap the warning. | Dark wings 36% each, under 1% dark in the gap, cyan attack 8% |
| 2480 | The racks separate. Wind strokes vanish to reveal individual fan blades. | Gold bays 22% and 20%, dark blade region 42% |

The checker takes the central 16:10 rectangle of an opaque RGB or RGBA viewport PNG
(at least 400 rows, aspect ≥ 1.6) and box-filters it to 640×400. This matches the camera's
fixed vertical field of view on wide screens. Boxes use pixel edges from the top left,
with right and bottom exclusive. Colour tests run on displayed RGB bytes. They measure
coverage in a region, so other objects with similar paint can affect the count.

- **Placement.** The red collar centroid sits at (22.8%, 55.3%) and the bright visor at
  (57.6%, 28.8%). Allow X/Y bands of 19–26% / 51–60% and 55–61% / 27–31% respectively.
  The earlier framing put the collar at 28.5% X and left the shadow sample in sunlight.
- **Exposure.** Median grayscale of clear sky, lit deck and cast shadow reads 27%, 82%
  and 32% of 255. Keep these within 19–37%, 74–91% and 21–48%. Check colour conversion,
  key direction and the camera before changing paint.
- **Detail.** 12.6% of horizontal neighbour pairs across the racks differ by at least 42
  gray levels. Below 8% check blur and outlines. Above 18% look for visual noise.
- **Tolerance.** Region averages and broad limits absorb small raster differences. The
  reference passed with ±3 RGB levels and with one-pixel offsets at review size. A mirrored
  or blurred take failed. Inspect failures in motion first. If pilot timing changes, locate
  the equivalent poses and recalibrate against an approved take before changing limits.

## Build another boss in this style

1. **Keep one clear identity from both views.** Start with a top-down shape and one large
   feature either side of the eye. Separate the moving tools from the legs with daylight.
   Change the silhouette at half health and leave a recognisable, grounded wreck. Match
   the overhead drawing to the rig's facing, centre and dimensions through the turn.
2. **Bind the rig.** Use the `express` art ID. Supply a body, local eye offset and two foot
   meshes in [DuelRig3D](../../project/dev/boss3d/duel_rig_3d.gd). Put foot origins at
   floor level. Assign optional impact, vent, projectile and rotor sockets only where they
   apply. A rotor slot adds a 3.42 m wind plane 0.319 m above the local origin.
   [Kiln](../../project/dev/boss3d/examples/kiln.gd)
   shows how a press can share the finish without fans.
3. **Build rigid parts.** Work in metres on XZ, +Y up, +Z forward. Put origins at hinges.
   `DuelKit3D.link` maps local Y from 0 to −1 between its two ends. Keep round bolt heads
   off stretched shafts. Use a single narrow bevel for a glint, solid recesses for
   vents and hoses ending inside sockets. Reuse paired meshes. Inspect the extremes of
   recoil, jump, broken stance and collapse for gaps.
4. **Use vertex paint.** The [Blender kit](../../tools/art/servo3d.py) maps game coordinates
   to Blender `(x, -z, y)`. Set `Color` as a point-domain `BYTE_COLOR` via `color_srgb`.
   Export the active colour as `COLOR_0` with materials, UVs and animations off. For a Godot
   [procedural mesh](../../project/dev/boss3d/examples/kiln_mesh.gd), pass
   `tone.srgb_to_linear()` to `SurfaceTool.set_color`. Share one surface per rigid part.
5. **Keep feedback visible.** Use `kit.armor[0]` for Rivet, `[1]` for the boss and `[2]` for
   drones and returned cargo. Preserve `flash`, `powered` and the front-culled outline
   in `next_pass`. The stage updates these signals before the style draws. Leave the
   warning shapes and timing to the fight. Reserve the middle of the screen for them.

### Paint and light

| Role | Authoring swatches in sRGB |
| --- | --- |
| Enamel, ochre, ink, iron | `#ffb12d` `#bb6123` `#201b28` `#726d78` |
| Rivet's red stripe and ivory | `#fa431c` `#ffe3b4` |
| Hot visor and ion light | `#ffff86` `#45ffeb` |
| Crane, terminal white, steel and glass | `#ffbd20` `#fff3d4` `#687ba6` `#1561a3` |

In `enamel.gdshader` green ≥ 0.93 **in linear space** activates 4.9× lamp emission.
Reserve that range for lights. Red ≥ 0.88 warms the lamp. The shader bands the key light,
adds cool sky fill and a stronger rim on upward faces, and fades chipped paint with pixel
footprint. The dark outline grows by 0.00115 times view distance, clamped to 4–26 mm.
Check the material and vertex data first if every plate glows or the silhouette doubles.

Use Forward+ and 4× MSAA. The single shadow key rotates (−41°, −74°, 0°) and reaches 74 m.
Ambient colour is `#bed7ff` at 0.045 energy. The camera environment sets SSAO radius 0.48,
intensity 2.1 and light affect 0.85, SSR 24 steps with depth tolerance 0.37, and glow
bloom 0.012, intensity 0.87 and strength 0.93. Keep bright areas small around lamps.

### Airport and ground

- The [airport generator](../../tools/art/servo3d_express.py) makes five named batches.
  Paint the forms first, then set the same `airport.gdshader` material override on all five.
  Preserve the names when exporting. `Apron` holds near freight, `Hangars` the distant bays,
  `Skyway` the bridge and towers. Scale `Skyway` and `Tram` to 0.729 on Y so the cars meet
  the rail. Rotate the skyway by 0.119 rad and the tram by `0.74 - 0.19 * seconds`.
- Scale `Gantry` by (1.18, 0.86, 1.18) and rotate it 0.114 rad. Set instance `hoist` to 1
  here only. Local vertices between Y 3.65 and 5.85 with linear red < 0.08 or green > 0.4
  move by up to 0.76 m. Keep the hook and bottom cable ends in that mask. Check the top
  ends stay fixed.
- Shade the airport separately from the fighters. The shader adds warmth when red exceeds
  blue by 0.26–0.64 in the shaded base. Blue glass with very little red gets a vertical
  reflection. Red beacons above 12 m pulse. Paint new signs outside those colour ranges.
  Distance fog from 29 to 145 m keeps the horizon quieter than the rig.
- Wrap `cumulus.png` six times in `summer.gdshader` using `source_color` and linear filtering.
  Crossfade the last 13.6% of each repeat, then drift the sky by −0.0043 rad/s. Inspect all
  seams while circling. Use seconds from the duel tick so the preview remains stable.
- Share `runway.gdshader` across the 54 m deck at Y 0 and a sixfold extension 35 mm below.
  Use world XZ for the 2.4 m slabs and 12 m radius line. Fade small details with `fwidth`.
  Feed boot and claw positions from local (0, −0.441, 0.062) and (0, 0, 0.13) respectively.
  Contact darkening fades with height over 0.392 and 0.726 m. Check it lifts off on jump.

The baked [kit](../../art_src/servo3d_kit.manifest.json) and
[airport](../../art_src/servo3d_express.manifest.json) are sufficient to play. To deliberately
replace the two GLBs, run Blender 4.2.16 LTS from the root. Preserve part names, pivots,
`.import` files and the existing sky. Reimport and update manifests and provenance for changed assets.

```powershell
blender --background --factory-startup --python-exit-code 1 --python tools/art/servo3d.py
blender --background --factory-startup --python-exit-code 1 --python tools/art/servo3d_express.py
```

## Check the live fight

- Blend the reveal from a fresh camera pose on ticks 104–211. Peak at 151–157 near 11 m
  separation. The eye is 5.84 m back and 4.09 m to the side at 1.42 m, aimed 52% of the
  way to the boss at 1.68 m, with 34.05° vertical FOV. Both heights add half the jump.
  Fade out at very close or long range and skip the blend in previews.
- Play `node tools/dev/servo3d.mjs` at 1280×800, 1280×720 and 2240×960. Move during the
  turn, orbit both ways, counter, dodge out of the three drops, jump the rotor and watch the wreck.
  Check the HUD, loose cargo, joints, runway shimmer and foot sliding. Return to the picker
  and swap styles twice to catch accumulated lights or camera drift. PNG checks sample
  Servo poses only. For a new boss, keep the setup and add separate checks for its own
  silhouette, eye and attack marks. Keep Servo as the regression test for shared changes.
- Target 60 Hz (16.67 ms). Compare warmed runs on the same machine and renderer without
  movie capture or fixed FPS. Track frame intervals, GPU time and frames ≥ 25 ms separately.
  A local 1280×800 capped sample on RTX Spark N1X recorded 739 intervals, median 16.67 ms,
  p95 19.67 ms and zero ≥ 25 ms. Recheck on target hardware.
- The kit contains 15 unique surfaces, 50,776 vertices and 27,220 triangles. The airport
  adds five surfaces, 173,520 vertices and 87,448 triangles. These are GLB counts before
  instancing, LODs, shadows and outlines. If frame time rises, check extra material passes,
  transparent overlap and shadow casters first. Keep speed strokes in the corners during
  the dive, dodge and burst. Hide rotor overlays during break and collapse.

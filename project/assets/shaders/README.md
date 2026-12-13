# assets/shaders

Shared shaders.

## grade_ink.gdshader (the time-of-day grade)

The `light` canvas' `grade` rect (core/render/light_layer.gd). Reads the screen (`hint_screen_texture`)
and re-prints it at luminance `paper_level * l^gamma`, hue kept; accent pixels (palette gates) keep
`accent_keep` of their value. Uniforms come from a lights.json `grades` row (+ the palette gates);
`day` is the identity and hides the rect. See core/render/README.md "The 2D light model".
`age` (0 = off) is the page age: the D5 overlay's aged paper, applied here first, to neutral pixels only
(`age_dark` / `age_light`: per-channel gains solved so the aged D4 street / paper land on d4h2_mock.jpg's medians 81,71,72 / 243,218,188), so the world and the actors above it warm
together; the rect draws when the grade is not the identity OR the age is > 0 (core/render/README.md
"Page age").

## D4 "Ink and Hatch" print pass (F-08)

The slice look (owner decision 2026-11-02: D4 hybrid; fallback D3 Clear Line).

| File | Layer | What it does |
|---|---|---|
| `look_d4.gdshader` | full-screen pass over the world (ground, roofs, props, parked cars) | the tone budget: paper / light / mid / dark ink wash in flat steps; the art's own ink lines stay solid ink; hatching only in deep shadow; wobbly Sobel ink edges; `aquatint` grain inside the washes; flat off-register vermilion and teal plates (0 in every shipped profile since 2026-11-03: the world carries no accent) |
| `look_d4_item.gdshader` | traffic, actors' fx, HUD, ghosts (above the world pass) | nearest-ink snap; steel prints one flat wash value; drop shadows a flat ink tint; `ghost = 1` prints on the teal plate |
| `cast_shadow.gdshader` | the `building_shadows` band of every chunk (ChunkView, under the world pass) | a shadow silhouette as a light ink tint + world-locked 45-degree pen strokes (lattice wobble and gaps) that the world pass inks; this lane's placeholder for n-d5's `look_d5_shadow` (same uniforms; `data/tables/cast_shadows.json` picks whichever is in the tree) |
| `street_wear.gdshader` | n39 gfx, `--look-n39`: a print layer over the printed world, under the actors (`core/render/street_wear.gd`) | finds the flat charcoal field by tone + a four-tap flatness test and draws cracks, repair patches, tyre arcs, oil blots, puddles and grit in world metres; lays a grey-brown wash along the lines drawn on the paper (dirty joints); `wet` / `rain` flood it and add drop rings; ink, paper and neutral multiplies only |
| `contact_hatch.gdshader` | n39 gfx, `--look-n39`: every rig, card and crowd contact shadow (`core/render/contact_hatch.gd`) | the n31 soft rings' alpha becomes pressure on world-locked 45-degree pen strokes, the `cast_shadow` family |
| `ground_light.gdshaderinc` | n39 gfx round 2, `--look-n39`: included by `street_wear` and `grade_ink` (`core/render/ground_light.gd`) | the light model's live lights as uniform rows (40 at most) and the band / hatched-fringe function of `light_ink`: the wear pass prints the pools into the ground under the actors, the grade lifts inside the same shapes |
| `rain_ink.gdshader` | n39 gfx, `--sky-n39=rain`: a full-screen rect above the lights (`core/render/rain_layer.gd`) | two families of short slanted strokes (paper on the charcoal, ink on the pavement), timed by the sim tick, no screen read |

- Set `world_px` on the world pass every frame to the camera's world offset in screen pixels
  (`(cam.position * cam.zoom.x).round() - viewport_size / 2`), so the grime, hatch and paper tooth are locked
  to the world. Every per-pixel noise in the world pass hashes `w = FRAGCOORD.xy + world_px`, never `FRAGCOORD`
  alone (the paper tooth did until 2026-11-03 and swam on pans). Checked in the selftest evidence by
  `dev/selftest/world_lock.gd` (pan the paused junction; the whole frame must move rigidly). The item
  (`look_d4_item`, CityView sets it) and part (`print_part`, `PartMaterials.set_world_px` every frame) shaders
  take the same `world_px` for their tooth, shadow dots and ghost dots.
- Set `grime_tex` on the world pass to `GrimeLattice.texture()` (`core/render/grime_lattice.gd`): the two grime
  octaves sample that baked value lattice (one bilinear fetch each) instead of 4 sin hashes each (-17 % print
  pass on the low-end GPU). Unset, the grime is a flat offset, not blotches.
- The output inks are uniforms (`paper_tone`, `wash_tone`, `ink_tone` on the world pass; `paper_tone`, `ink_tone` on
  the item pass), set from palette.json tokens by `LookParams` (look_profiles.json `tones`); the defaults are the
  pre-2026-11-03 cool constants. Every other world-pass uniform is a look-profile parameter too.
- The pen work comes from the D4 art (`features/city/art/`), not from the shader. The colour doctrine
  (vermilion = threat, hazard, pickup, Rivet's collar; teal = the dead, the torch tip) lives in the assets.
- Cutout characters keep their own part print (`print_part`, ported with the rig in F-09); the cream sticker rim is
  the rig's halo, not painted into the parts.
- Ported from the spike's art-direction study (`gtai-spike/evolve/project-artdir`, `look.gdshader` mode 5 and
  `look_item.gdshader` mode 5, commit `821a3e7`) and tuned in the F-08 crop tests: `grime` 0.30, `wash_mid` 0.90,
  `step_hi` 0.84, `line_ink` 0.86; the item pass's shadows are a flat tint instead of the study's dot screen.

## D5 "Inked Grime" up close (d5-close night lane, 2026-11-02)

D5 is the Rivet-concept look (`pof games/gtai/art-direction/trivet/ref-4-rivet-concept.jpg`). Hand-drawn detail does
not survive on 32 px/m characters, so D5 lives up close and on big world surfaces only. At 32 px/m the frame is
exactly D4 (0 changed px, measured).

| File | Layer | What it does |
|---|---|---|
| `look_d5_part.gdshader` | the D5 character tier (`features/characters/rig_detail.gd`) | prints the D5 part art (`features/characters/art/d5/<char>/`) as one overlay sprite per part over the untouched D4 part, alpha = zoom fade (56 -> 64 px/m). Lavender-grey steel ramp (D4 wash ink, not a hue), hatch re-drawn at screen resolution in part space, rust only where it survives mip 3 (no speckle), an off-register vermilion plate; a form shade: a hatched band inside each part's lower-right edge and a cream lit rim on its upper-left, lit in SCREEN space (the roofs' and cast shadows' light) via the UV derivatives, so a rotating limb keeps the world's light. Two OWNER A/B options (iteration 8, default 0, fade in 64 -> 96 px/m via `fringe_fade`; dev switches `D5_FRINGE=1` / `D5_DOTS=1`): `fringe_k`, the concept's off-register vermilion along each part's down-right edge, on cool steel only (band depth in part px, dried 0.2 toward ink; pure vermilion unchanged; `evidence/item43_fringe_owner_ab.png`, `item43b`) and `dots_k`, the concept's halftone stipple in the shaded steel mid-tones (3 px screen in part space; `evidence/item47_dots_owner_ab.png`); walk at 96 px/m with both: no added shimmer. Tried and REJECTED (iteration 10): sampling the part art as look_d5_ui does (4 taps one mip finer): rig fine detail +7% and ink share +0.03 at 64 px/m, but walk shimmer HF 1.026 -> 1.068 (64) / 1.131 -> 1.178 (96) and the rig 0.008 darker vs the street; 0.5 halfway on both |
| `look_d5_print.gdshader` | PROPOSAL, not used by default | look_d4 verbatim + THREE changes: the Sobel edge ink only on the dark side of an edge, so thin pen lines stay thin (look_d4 inks both sides: 1 px -> ~3 px); the 5% paper grain on world pixels (48 px/m pan: junction 0.00814 -> 0.00049, mural roof 0.01075 -> 0, `evidence/item32_print_world_grain.png`; measured with the dev scenes' PIXEL-SNAPPED world: the game camera is sub-pixel and then every print re-quantizes, the thin print a little more than look_d4 and the ruled roof overlays most, `evidence/item53_subpx_camera.png`: snap the world camera before adopting this); no edge ink on the dark wash step (`street_edge`: cream road paint without an ink ring, as in the mock; 32 px/m solid-ink share 0.14 -> 0.11, mock 0.12, `evidence/item37_street_edge.png`). Iteration 9 option `paper_hi` (default 0; proposed 1.0 in look_d5.params.json): sources lighter than cream print a lighter paper (caps, signs, lit tops reach L 0.90+ as in the mock; `evidence/item49_paper_hi.png`). Dev A/B: `D5_PRINT=thin` with `dev/showcase/d5_hero.gd`, `D5_PRINT_SET=<uniform>=<v>,...` sets its uniforms; `evidence/item29_thin_print_proposal.png` |
| `look_d5_halo.gdshader` | PROPOSAL, not used by default | the mock's thin ink line OUTSIDE the cream sticker rim: a ring-only pass (width in screen px from UV derivatives) on a child sprite of each rig halo, z below every halo, so only the silhouette's outer edge gets it. Separates a character's rim from the cream zebra/pavement at 32-72 px/m, then fades with the halo's own shrink (CutRig hk) to 0 at 96 px/m (`fade` uniform: no pop at the halo switch). Dev A/B: `D5_HALO=ink` (`D5_HALO_PX` = width; `D5_HALO_RIM=1` = +1 px cream rim, owner A/B `item38`; `D5_HALO_SHADOW=1` adds the mock's soft drop shadow, 0.09 m down-right, ink 0.4) with `dev/showcase/d5_hero.gd` (`dev/showcase/d5_hero_halo_ink.gd`); `evidence/item34_halo_ink.png`. For the characters lane (rig_build.gd `_halo`) |
| `look_d5.gdshader` | over the `look_d4` world print, under the actors | ink-pressure hatch in the mid wash (in patches), a sparse darker street hatch (full at 64 px/m, `street_hatch_car` 40% at 48), an isotropic paper-tooth mottle, off-register ink ghost and vermilion pass, and the AGED PAPER (`age`: low-chroma pixels warm toward the mock's sepia, street 78,67,70 / paper 245,221,193 at 64 px/m; `age_floor` = the same warmth below the D5 zoom, default 0, a proposal for the D4 profile; `grain_floor` = the paper tooth below the D5 zoom, the mock's street mottle at 32 px/m, default 0, a proposal: `evidence/item26_grain_floor_32.png`); `amount` from the zoom |
| `look_d5_shadow.gdshader` | a building's cast-shadow quad on the world layer, under the look_d4 print | light ink tint + world-locked, hand-wobbled pen strokes (the mock's hatched building shadows); also thin kerb shadows (0.18 m, tint 0.55, stroke 0.6) on the street side of kerbs facing down-right; on a Sprite2D it takes the sprite alpha (a character's cast shadow, King in the arena); iteration 8: props and parked cars (their silhouette offset 0.12-0.45 m, tint 0.5; a capsule for props on a flat base plate, `dev/showcase/d5_hero_prop_shadow.gd`) and the rigs up close (`dev/showcase/d5_rig_shadow.gd`: every part mirrored each frame, strokes only, tint 0 / stroke 1, so overlapping parts never stack and no CanvasGroup is needed: +0.005 ms GPU at 16 rigs, `evidence/item46b_rig_shadow_nogroup.png`); set `zoom` (camera zoom, 1 = 32 px/m) so strokes stay ~10 screen px apart above 64 px/m (no change at 32-64); a proposal for the city lane Iteration 11: `anchor` (world px, default 0) is subtracted before hatching; D5RigShadow sets each rig's position, so a character's strokes travel with it (walk in-shadow flip 0.436 -> 0.184, `evidence/item54_rig_shadow_lock.png`). |
| `look_d5_soul.gdshader` | the teal souls on the actor layer (a proposal for the fx lane; used by dev/showcase/d5_hero_run.gd) | snaps the drawn soul to two teal inks + the cream rim + paper grain (soft ramps), faded in with the D5 tier (`amount`, 56 -> 64 px/m) because at 32 px/m the snap busies the minified art; replaces look_d4_item's ghost dot screen, which dissolves a drawn soul at 64 px/m |
| `look_d5_ui.gdshader` | PROPOSAL for the HUD lane (dialogue and phone UI), not used by default | the D5 portraits (512 px) and the phone frame draw at 0.3-0.7x; trilinear mipmaps blend two mips and blur the pen line. 4 rotated-grid taps one mip finer than the footprint + an unsharp mask (`sharp` 0.5) against the next mip: mean abs error vs a Lanczos reference 4.82 -> 2.53 at a 200 px panel, 4.95 -> 2.82 at 270 px (1080p), at any UI scale (no pre-scaled set); the phone close-up portrait (0.83x, mipmapped) 6.09 -> 4.77. Use on a TextureRect with `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` (mipmapped import). Dev A/B: `D5_UI=sharp` (`D5_UI_SHARP`, `D5_UI_PX`) with `dev/showcase/d5_hero.gd -- --dialogue=<l>,<r>` or `--phone=<p>`; `evidence/item50_ui_sharp.png`. Also for big MOVING minified sprites with `sharp` 0 (King's plan-view sprite, 0.18-0.72x in the arena: fine detail +11% at 64 px/m; in motion the extra frame-to-frame change is 1.03-1.06x the extra detail, vs 1.10-1.14x at sharp 0.5; `dev/showcase/d5_king_move.gd`, `D5_UI_KING=<sharp>` with `d5_showcase.gd --arena`, `evidence/item52_king_sharp.png`; not for the rig parts: rejected, see the part row). NOT for light minification or textures without mipmaps: the 1920x1081 cards (finishers, boss intro, loading) at 0.74x print best as imported (linear, no mips: error 3.00; look_d5_ui without mips 6.01, its unsharp then subtracts a point sample; trilinear 6.99; look_d5_ui + mips 3.31; `dev/showcase/d5_card.gd`, `evidence/item50b_cards.png`) |
| `look_d5.params.json` | (data for the visual-engine lane) | `world` uniforms, `zoom_amount` stops (32 px/m: 0, 48: 0.35, 64: 1), `part` defaults, the tier zooms, `shadow` (`offset_m` is placement data, the rest are uniforms: `tests/unit/test_look_d5_params.gd` checks it) |

- The D5 part set is silhouette-locked to the D4 set (same names, sizes, pivots, alpha), so the tier never moves an
  outline or the sticker halo. Both D5 layers only re-print ink and vermilion that D4 already put there; the colour
  doctrine is unchanged.
- Rust prints as dried rust (vermilion toward ink); pure vermilion only where it is coherent at mip 5 (the collar,
  a cop's plate), so the collar stays Rivet's signature. Parts with a palette swap keep their D4 print.
- No D5 shader hashes noise on screen pixels: grain is locked to the world (`w`), the part (part space) or the soul
  sprite. A screen-locked hash re-rolls on every camera move or walk step (`look_d4` line 96 still does: -93% pan
  swim when world-locked, measured with `dev/showcase/d5_pan.gd`).
- Zoom-tied warmth drifts while zooming (paper dE 2.8 from 32 to 48 px/m, 7.6 to 64); `age_floor` 1 removes it.
- D5 parts sample with mipmaps (`TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`). The project default (linear, no mips) turns
  the detailed art into speckle at 0.2 screen px per part px.
- D5 landmark roofs (`features/city/art/d5/roofs/`, art, not a shader): since iteration 5 they are a PEN-HATCH plate
  (the mock's even diagonal membrane hatch, lower-right cast hatch, no grey wash blotches: those printed as
  camouflage). At 32 px/m the roofs sit at the mock's tone (mural L 0.593 / paper 0.44 vs mock 0.589 / 0.41; D4 0.516
  / 0.27); the hatch prints as tone at 32-48 and as lines from 64. The mural fist is a light ink wash with its own
  ink line re-printed vermilion 3 px down-right. OSHA and tall have D5 plates too (the boss arena's yard and the hero's
  neighbours swap them in the d5 tier). Tone and visible hatch lines do not both survive 32 px/m through look_d4 (a bold
  hatch plate was tried and rejected). Build: masters `tools/build_roofs.py` (board `item21_mural_pen.png`).
- Evidence: `gtai-masters/night/d5-close/` (`item1_gate.png`, `item3_roofs_gate.png`, `item4_hero_vs_targets.png`,
  `ladder.png`); scenes `dev/showcase/d5_showcase.gd` (A/B tiers) and `dev/showcase/d5_hero.gd` (junction hero shot).

# n33 fight 03i: why a shot figure goes dark / posterised on the hit frames

## Cause (from code, 19:20, before any Godot run)

Two separate things draw over a struck figure under the tilt70 cards. Neither knows the cards are raw,
pre-printed colour art.

1. **The hit flash (the main cause: robots' posterised silhouette, humans' dark smudge).**
   `RigClips.sample` sets `CutRig.set_tint(hit_t > HIT_TINT_FROM)` for 0.08 s (about 5 ticks) after a hit.
   Under a card view the tint reaches the card as the shared print material
   `PartMaterials.get_mat(PART, tint=true, 0)` (print_part.gdshader):
   - robots (thug, gunner, shield robot, turret, war machine): `FoeThugCardView` / `FoeWarCardView` /
     `FoeTurretCardView` `sync_tint` -> `CastFarCard.tint_of(true)`;
   - humans: `RigHeadCard.on_tint` (the whole-figure walker card is `rig.head_card`, a raw p70 row, so
     its material is null at rest and the tinted PART material while lit).
   print_part.gdshader is the PARTS print pass: it snaps every pixel to one of the four inks, and at
   gameplay scale (`px_scale` 0.1 at 32 px/m, 0.2 at 64: `small` ~1) its solid-ink threshold drops to
   d >= 0.40, so every pixel darker than about luma 0.55 prints solid INK; then `tint > 0.5 && o != INK
   -> CREAM` turns everything else cream. A raw colour card (gunmetal robot, navy cop) therefore prints
   as an INK + CREAM two-tone: the black/white posterised silhouette, no armour, no stripes, no blue.
   Under the flamethrower the burn re-hits every few ticks, the tint never drops, so the posterised figure
   holds the whole strip.
2. **InkHit (the humans' black halo).** `InkHit.step` dresses `rig.head_card` with ink_line.gdshader for
   the class's flash_ticks: an INK ring of `ink_edge_px` (light 1, medium 1.5, heavy 2, blast 2.5) SCREEN
   px on BOTH sides of the alpha edge (about 2 w thick, w wobbling 0.7..1.3 w), the same at 32 and at
   64 px/m, so at 32 px/m a 46 px cop gets a ring twice as heavy relative to his size. It never reaches a
   robot (robots draw a CastFarCard sibling, not `rig.head_card`). It also fights the tint over
   `card.material`: InkHit runs in `ReactLink.apply` before the pose step's `set_tint`, so the +0 frame
   shows the posterised tint and the following frames InkHit's ring over the raw drawing.

Numbers: see "Measured" below. (Correction after measuring: the humans' dark smudge at 32 px/m is InkHit, not the tint: with `--feel=off` the patrol cop's near-black share stays at its stand value on every hit tick, and the tint never reaches a human card in the gauntlet.)

The scored before sheet agrees: `before/cells/pistol_robot_thug.png` +0 is the normal drawing (the robot
host syncs the card's tint before `_react` flashes the rig: one frame late), +2 is the INK + CREAM print,
+6 normal again: exactly the 0.08 s tint window.

## Fix (DECISION)

DECISION n33 03i: the hit flash on a raw colour card is the card's OWN drawing lifted 0.5 toward cream
(`ink_line.gdshader` `flash`; pixels under luma ~0.3, its own ink line, lift less so the shape stays), one
shared material `InkHit.flash_material()`; never the parts' print pass. InkHit's line press now scales with
the view (`InkHit.at_view`: level x view_px / 0.2, so 64 px/m draws the table as written and 32 px/m half,
at least one 0.5 px level), and while the rig is tinted InkHit's line material carries the same lift, so
the two no longer fight over `card.material` with different looks. Rejected: a light rim instead of the
press (the press already reads at 64 px/m), dropping the flash on cards (no "I hit him" read), a red tint
(red is blood only).

**Card wiring (the director widened 03i's allowlist to the hit-tint path at 19:45):** the cards take the
flash through `CastFarCard.tint_of` (robot card views) and `RigHeadCard.on_tint` / `_build` (humans' walker
cards); both now return `InkHit.flash_material()` for a raw card. The diff is also kept as
`03i/need_card_flash.patch` (landed as is; `test_cast_door.gd` and `test_rig_head_card.gd` pin it).

Follow-up after the first measure (DECISION, same line): at 32 px/m the ring, whatever its width, inks the
hit cells' soft edge into a black halo (patrol cop +0: 0.84 near-black before, 0.65 with the ring halved).
Below 0.75 x REF_VIEW_PX (48 px/m) InkHit draws no ring; its pulse wears the lifted drawing instead
(`InkHit.lifts`). At 64 px/m the ring stays exactly as before (a visible press on +0).

## Measured (flash probe, pistol, seed 1, tilt70; figure pixels = shown vs the same take without the victim)

`node tools/fight_n33/flash_probe.mjs --out=<dir> --ppm=32|64 [--root=<base worktree>] [--feel=off]`,
json in `03i/probe/`. Near-black share (luma < 0.15) of the figure's pixels, ticks -1 / +0 / +1 / +2 / +4:

| arm | patrol_cop | riot_cop | robot_thug |
|---|---|---|---|
| before 32 | 0.365 / 0.843 / 0.844 / 0.646 / 0.340 | 0.316 / 0.462 / 0.473 / 0.410 / 0.333 | 0.359 / 0.387 / 0.838 / 0.833 / 0.826 |
| before 32, `--feel=off` (fixed tree, InkHit off) | 0.342 / 0.323 / 0.330 / 0.324 / 0.340 | | |
| after 32 (ring halved only) | 0.365 / 0.654 / 0.657 / 0.646 / 0.340 | 0.316 / 0.388 / 0.403 / 0.410 / 0.333 | 0.359 / 0.387 / 0.282 / 0.271 / 0.264 |
| **after 32 (final)** | 0.365 / **0.283 / 0.291 / 0.280** / 0.340 | 0.316 / **0.279 / 0.306 / 0.316** / 0.333 | 0.359 / **0.387 / 0.282 / 0.271** / 0.264 |
| before 64 | 0.418 / 0.670 / 0.668 / 0.520 / 0.376 | 0.369 / 0.420 / 0.432 / 0.416 / 0.368 | 0.382 / 0.414 / 0.718 / 0.715 / 0.706 |
| after 64 | humans identical (ring as before) | identical | 0.382 / 0.414 / 0.291 / 0.281 / 0.281 |

Bar (32 px/m, +0..+2 at most 1.3x the stand frame): patrol 0.78-0.80x, riot 0.88-1.00x, thug 1.08x on +0
(the card's tint lags one frame: +0 is the plain drawing) then 0.75-0.79x. Mean figure luma on the flash
ticks rises (patrol 0.18 -> 0.33, riot 0.24 -> 0.37, thug 0.30 -> 0.40): a lit figure, colours and stripes kept.
At 64 px/m humans keep the press on +0 (0.67 vs 0.42 stand: the line), robots flash.

Look: `evidence/n33-fight/03-matrix/03i/look_03i.png` (before | after, 32 and 64 px/m, -1 +0 +1 +2 +4). A player
now sees the struck robot go pale cream with its armour, stripes and outline still drawn instead of a black
cut-out, and a cop at 32 px/m blink pale for three frames instead of swelling into a black smudge.

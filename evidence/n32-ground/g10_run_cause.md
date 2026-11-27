# n32 g10: Rivet's run hop, cause first (offline, no Godot, no images)

Started 02:40, NO GODOT, 0 images used (lane 9/60 unchanged). Measurement: `evidence/n32-ground/g10_measure.py`,
`evidence/n32-ground/g10_bob_travel.py` (PIL/numpy on the shipped PNGs, `project/data/tables/rivet_bob.json`
re-implemented as `RivetBob.fit`). Raw: `evidence/n32-ground/g10_run_before.json`, `evidence/n32-ground/g10_bob_travel.json`.
Floor checks (row S, side, side-left; P = planted, F = flight; red = floor line, green = detected sole):
`C:\Users\kazda\kiro\gtai-art\ground-n32\run\g10_rows_bare_floor.png`, `...\g10_rows_gloria_floor.png`.

## 1. Code facts

- **Run grid choice** (`project/features/characters/rivet_walk.gd`): run when `frames == 8` and
  `speed_now > RUN_FROM_MPS (2.5) * 32 px/m`; file `rivet_run8.png` bare, `rivet_run8_eq_<WeaponArtKey>.png`
  armed (only while `gun_out`; `RivetFrames.weapon_of` is `""` otherwise). Column = `int(phase * 8)`, row =
  `BASE_OCT[RivetStride.row]` (sheet rows: 0 toward/S, 1 3/4 toward, 2 right profile, 3 3/4 away, 4 away/N, 5-7 left).
  Phase advances by ground distance (bare: two measured half-strides, `bare_phase`; armed: `run_cycle_cell` x `row_k`).
- **Planted frames**: `stride_match.gd` / `rivet_stride.gd`: run8 = contact at 0/4, release at 2/6, flight 3/7
  (`STANCES` run8 `advances = 2`; `tools/film/foot_slide.py`: "on run8 its fourth cell is flight").
  So the code treats **cols 0,1,2 and 4,5,6 as planted** (48 of 64 cells per sheet), 3/7 as flight.
- **Floor line**: the grids are packed by `tools/art/rivet_walk.py` (via `tools/art/rivet_grid_repack.py`, RES 1.5):
  every cell's **lowest alpha row is placed PAD = 2 texels above the cell bottom** (bottom-aligned per frame).
  `RivetFrames._set_strip`: `card.offset.y = RivetStrips.foot_px(path) - cell_h` with `foot_px` = `PAD_PX` 2
  (no run sheet in `FOOT_PX` or `RivetCellFeet.FEET`), so floor line = cell bottom - 2 texels = the rig's ground point.
  (`tools/art/rivet_frames.py` / `.json` cut the one-row strips, not the run grids.)
- **Placement**: `RivetFrames.place` -> `RivetBob.lift_card`: card at the feet, scaled about the feet by
  `RivetBob.stretch` (0.92..1.12) and lifted by `RivetBob.up` only where the stretch cannot reach the row's aim,
  max `lift_max_cell` 2.2 (110-space) = 1.58 px at 32 px/m. Sway/BOB_PX are 0 on a drawn grid.
  `RivetBob.fit` returns **(1, 0) for a sheet missing from `rivet_bob.json` `grids`**: no damping at all.
- **Per-frame anchor table**: none for the run grids (`RivetCellFeet.FEET` is strips only). None is needed:
  the packer already registers every frame on its lowest pixel.
- Scale: 1.65 m x `PlayerScale.k` 1.5 x 32 px/m = 79.2 px per 110-space figure = 0.72 px per 110-space px,
  **0.48 screen px per sheet texel**; the 4 px bar = 8.3 texels.

## 2. Before numbers (all 19 p70 run sheets: bare + 18 armed; the brief's "20" is 19 on disk)

"lowest" = lowest opaque pixel (alpha > 40) vs the floor line; "sole" = lowest row holding a flat run of
>= 12 opaque texels (5.8 px; a toe tip does not count). Planted frames = cols 0-2, 4-6.

| sheet | cell px | lowest px gap, planted worst | sole gap worst / mean (px) | code lift on planted (px) | planted frames over 4 px (of 48) | in rivet_bob.json | helmet travel shown, worst / mean row (px) |
|---|---|---|---|---|---|---|---|
| `rivet_run8.png` | 194x197 | 0.00 | 0.96 / 0.19 | 0.00 | 0 | yes | 2.27 / 1.45 |
| `rivet_run8_eq_assault_rifle.png` | 173x190 | 0.00 | 1.44 / 0.30 | 0.00 | 0 | **no** | 12.00 / 8.76 |
| `rivet_run8_eq_chainsaw.png` | 175x197 | 0.00 | 1.44 / 0.23 | 0.00 | 0 | **no** | 12.48 / 7.38 |
| `rivet_run8_eq_electro_baton.png` | 211x193 | 0.00 | 1.44 / 0.26 | 0.00 | 0 | **no** | 17.76 / 10.32 |
| `rivet_run8_eq_electro_gun.png` | 192x191 | 0.00 | 1.44 / 0.31 | 0.00 | 0 | **no** | 12.96 / 8.22 |
| `rivet_run8_eq_flamethrower.png` | 178x205 | 0.00 | 0.96 / 0.25 | 0.00 | 0 | yes | 1.84 / 1.44 |
| `rivet_run8_eq_gatling.png` | 192x207 | 0.00 | 1.44 / 0.21 | 0.00 | 0 | yes | 1.85 / 1.40 |
| `rivet_run8_eq_gloria.png` | 194x196 | 0.00 | 1.44 / 0.32 | 0.00 | 0 | **no** | 19.20 / 13.50 |
| `rivet_run8_eq_hand_cannon.png` | 196x195 | 0.00 | 1.44 / 0.25 | 0.00 | 0 | **no** | 16.80 / 10.38 |
| `rivet_run8_eq_homing_shard.png` | 189x196 | 0.00 | 1.44 / 0.08 | 0.00 | 0 | **no** | 18.24 / 13.32 |
| `rivet_run8_eq_katana.png` | 194x195 | 0.00 | 1.44 / 0.25 | 0.00 | 0 | yes | 1.69 / 1.34 |
| `rivet_run8_eq_machine_pistol.png` | 190x194 | 0.00 | 1.44 / 0.27 | 0.00 | 0 | **no** | 12.00 / 8.40 |
| `rivet_run8_eq_mini_nuke.png` | 189x196 | 0.00 | 1.44 / 0.10 | 0.00 | 0 | **no** | 17.28 / 13.86 |
| `rivet_run8_eq_molotov.png` | 189x196 | 0.00 | 1.44 / 0.33 | 0.00 | 0 | **no** | 19.68 / 13.62 |
| `rivet_run8_eq_pistol.png` | 194x196 | 0.00 | 0.96 / 0.21 | 0.00 | 0 | yes | 3.00 / 1.63 |
| `rivet_run8_eq_plasma_rifle.png` | 189x196 | 0.00 | 0.96 / 0.21 | 0.00 | 0 | yes | 2.22 / 1.56 |
| `rivet_run8_eq_plasma_sword.png` | 194x195 | 0.00 | 0.96 / 0.37 | 0.00 | 0 | **no** | 16.80 / 12.72 |
| `rivet_run8_eq_ray_gun.png` | 189x196 | 0.00 | 1.44 / 0.09 | 0.00 | 0 | **no** | 18.72 / 13.56 |
| `rivet_run8_eq_rocket_launcher.png` | 171x207 | 0.00 | 0.96 / 0.21 | 0.00 | 0 | **no** | 12.00 / 8.94 |

Shared legs: none (lower 22 % of every cell compared pairwise, mean abs diff >= 2 on all pairs): each sheet is its own drawing.
Flight frames (3/7) too: sole within 1.44 px on every sheet (the packer puts the lowest foot on the floor in every cell).

## 3. The sheet the player sees most

- Gauntlet (`project/features/gauntlet/gauntlet_session.gd:41` `rivet.weapon = &""`): starts bare; weapons come from wave picks.
- Quest 1 yard (`project/boot/prologue/prologue_game.gd:96`, `prologue_pistol.gd:41`): bare claws, then the fallen pistol.
- **Most seen: `p70/rivet_run8.png` (bare)**, then `p70/rivet_run8_eq_pistol.png`. Both are in `rivet_bob.json`:
  feet on the floor in every planted frame (sole gap worst 0.96 px), code lift 0 on planted frames
  (bare lifts only flight cells (3,3), (4,3), (5,7) by <= 0.95 px; pistol <= 1.58 px), helmet travel 1.2-3.0 px.

## 4. Cause verdict

- **(a) drawn: NO.** 0 of 912 planted cells (19 sheets x 48) have the lower foot over 4 px off the floor; worst sole gap
  1.44 px, lowest-pixel gap 0.00 px everywhere (bottom-aligned packing). No art pass can improve the bar. Not generated.
- **(b) registration: NO** for the feet (every cell already seated on its lowest pixel, offset = PAD 2 for every run sheet).
- **(c) code: YES, a data-table gap, not the planted-frame choice.** Planted columns are right (0-2/4-6, lift 0 on all
  of them). But `project/data/tables/rivet_bob.json` lists only 6 of the 19 p70 run sheets (bare, flamethrower,
  gatling, katana, pistol, plasma_rifle; written before the n29/n30 own-grid weapons). The other **13 p70 run sheets**
  (assault_rifle, chainsaw, electro_baton, electro_gun, gloria, hand_cannon, homing_shard, machine_pistol, mini_nuke,
  molotov, plasma_sword, ray_gun, rocket_launcher) get `RivetBob.fit` = (1, 0): the full drawn helmet bounce shows,
  **12.0-19.7 px worst row, 7.4-13.9 px mean row** at 32 px/m, against 1.7-3.0 px on the listed sheets. The feet stay
  on the floor, so it reads as the whole figure pumping up and down: the hop n31 saw is this body bounce plus the flight
  cells, not a foot in the air. The same 13 `rivet_walk_eq_*` p70 sheets are missing too (drawn 2.9-11.5 px).
  p55: all 6 run sheets listed.

## 5. What the next (Godot) call must change

File `project/data/tables/rivet_bob.json`, key `grids`: add the 26 missing p70 rows from
`evidence/n32-ground/g10_bob_rows.json` (`grids` block; 110-space tops = shipped RES 1.5 top / 1.5, rounded; on the 3
sheets in both, within 0.88 px of the table's own values). Existing keys and the scalars (damp, stretch, lift) unchanged.
Alternative: `py -3 -I tools/art/rivet_bob.py <110-space layout root> project/data/tables/rivet_bob.json` if a 110-space
root with all 26 grids exists (the tool rewrites the whole table). Predicted after (offline `RivetBob.fit` replica):
run helmet travel worst 1.15-1.95 px, walk 0.86-3.46 px, planted lift 0.00 px, flight lift <= 1.29 px.
Verify: `node tools/tests/run_unit.mjs --select=test_rivet_bob,test_rivet_x15` (its loop over all `grids` rows),
then a 32 px/m sprint take with gloria or molotov (`item1`-style tour) main | HEAD.

# n33 fight 03q: why a struck figure still wears a thick dark ring at 64 px/m (read only, no Godot)

Paths below are under `project/`. Measured by eye and pixel reads on `03n/pistol_swat_64.png` (960 px = 5 cells of 192 native px).

## What draws it
- `InkHit` (`features/combat/hit_feel/ink_hit.gd`): `hit()` :34 starts a pulse per landed hit, `step()` :48 dresses `rig.head_card`
  (the human walker card) with `ink_line.gdshader` material; `_dress` :108. Robots never get it (they draw a CastFarCard sibling).
- Shader `features/combat/hit_feel/ink_line.gdshader`: 8 taps at radius `w` = `hit_edge x (0.7..1.3)` (:26, wobble per 3-texel lattice)
  in UV via `uvp = max(|dFdx(UV)|,|dFdy(UV)|)` (:24), i.e. SCREEN px, not world metres. Any alpha-edge pixel with an opposite-alpha tap
  is painted solid `INK` = (0.106,0.082,0.090) (:15, :41), on BOTH sides of the edge. Nothing about it is tied to the figure's size.
- Width as coded: light class `ink_edge_px` 1 (`data/tables/hit_feel.json`) -> level 2 (`_load`, STEP_PX 0.5) -> `at_view(2, 0.2)` = 2
  (:78; 64 px/m is REF_VIEW_PX 0.2 :19, so "as written") -> `hit_edge` 1.0 px -> ring about 2 px thick (1 px out, 1 px in), 1.4-2.6 with wobble.
  Level eases `ceil(level x k^2)` (`level_at` :62): light, 4 ticks: +0 level 2, +1 level 2, +2 level 1, +3 level 1, then 0. Heavy 8 ticks, blast 10.

## Why it exists at >= 48 px/m (design intent)
- n12 C1 comment (ink_hit.gd:2-9): "ink line weight on impact", the struck figure's line pressed harder = the "I hit him" read.
- 03i DECISION (`03-matrix/03i-cause.md`, Fix): the press "already reads at 64 px/m", so it stayed; `RING_FROM` 0.75 (:24, `lifts` :87)
  drops it below 48 px/m because it inked the soft edge into a black halo at 32. Rejected there: a light rim, dropping the flash. 03i never measured the ring's width at 64, only near-black share (cop 0.67 vs 0.42 stand; "a visible press on +0").

## How wide at 64 px/m in the picture (this is the surprise)
- SWAT +0 / +2 (`pistol_swat_64.png` cells 1-2): outside the silhouette the black band is about 3 px above the helmet and
  up to 8-12 px where it fills the gaps (right of helmet and vest, between arm and chest). Helmet is 38 px wide (03n-b.md), so the
  band is about 8% of the figure's width on a clean edge and 20-30% in the blobs. The code above predicts only about 1 px outward. So the picture
  shows 3-10x more than `hit_edge` 1.0 should draw, and it is the SAME at +2 where the level has dropped to 1.
- I cannot explain the excess from code alone. Candidates, cheapest first (none verified): (1) the SWAT atlas has a wide soft/low alpha
  fringe or baked haze, and a gap wider than 2w gets solid-filled because every tap near any edge fires (03n-b re-shifted the cells,
  `FILL` 1.11 -> 1.19); (2) `uvp` is larger than one screen px for this card (a downscaled hi-res card under a zoomed camera, `dFdx(UV)` taken on a
  scaled sprite), so `w` is really 3-5 px; (3) two layers inked (the lifted flash material of `flash_material()` plus the line). Test for 1/2: one
  `dev/fight_n33/flash` probe run printing the shader's `hit_edge` and the card's alpha histogram, or the same take with `hit_edge` forced to 0.

## Which kinds and weapons
- Human walker cards only, seen on every human at +0: contractor, patrol cop, SWAT (`after-03h/cells/assault-rifle_*`, `pistol_*`, `03n/*`). Riot cop, rocket trooper
  take the same path. SWAT is the worst (blue-black vest, heavy atlas); at +2 patrol cop and contractor are already thin, SWAT is not.
- Weapon-independent except through the class row: light (pistol, machine pistol, nails) 2 levels, 4 ticks; medium plasma 3; heavy 4; blast/slam 5, ram 4. So
  the heavier the weapon, the thicker and longer. Robots in after-03h still show the posterised print, but that sheet predates 03i's flash fix.

## Levers (what each changes; pins)
1. Width in world metres: `hit_edge` px = metres x `PartMaterials.view_px` (`part_materials.gd:36`) instead of `at_view` rounding. Same look at 64, scales
   correctly at 48 and 96; one more place a view number reaches the shader. Pins: `test_ink_hit.gd` :133-140 (`at_view` values at 0.1/0.2/-1) and :92-97 (table levels, `px_of`).
2. Cream/white rim instead of black: change `INK` to `CREAM` (shader :15/:16, a one-line colour). A pale rim on pale street kills the read; the ring is the one
   place ink-on-cream was chosen (03i rejected a light rim for the press). The palette is ink + cream only (decisions.md:114 tones), so cream is law-legal. Pins: none on the colour.
3. Drop it at 64 too (`RING_FROM` > 1.0, or `lifts` true everywhere): the lifted-drawing flash alone, as at 32. Cleanest look, loses the pressed line, and
   test_ink_hit :48 (hit_edge > 0 on a struck card), :133 and `lifts` expectations change. `test_cast_door` :79, `test_cast_flash_cards`, `test_rig_head_card` :43 stay (flash only).
4. Time it to 1 tick: `flash_ticks` light 4 -> 1 in `hit_feel.json` (or only the ring: `level_at` ticks cap 1). Frames +0 only, nothing at +2. The
   +2 SWAT blob goes. Pins: `test_ink_hit` :92 (`Vector2i(2, 4)`) and the schema (`ink_edge_px`, `flash_ticks`) unchanged; flash length for the lifted drawing would shorten too unless the ring is capped separately.

## Recommendation
Do 4 (cap the ring to 1 tick, keep flash_ticks) AND first run the width probe for candidates 1/2: if the real width is 3-5 px when the code says 1, that is a
bug (fix `uvp`/alpha fringe), and the ring should shrink to the coded 2 px with no policy change. If the probe shows 2 px, take lever 1 plus the 1-tick cap.
Not recommended: cream rim (reads weaker on cream paving) and dropping it (loses the "I hit him" read the owner asked for at 64).

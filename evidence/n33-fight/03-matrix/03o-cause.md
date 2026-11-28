# 03o: why a shot SWAT dies as three different men (read only)

Paths below are under `project/`. No Godot was run; the sheets and cells were read as images.

## Cause in one line
Nothing falls back. The pistol hit plays the SWAT's OWN `pistol_snap` death sheet, `features/characters/art/view/p70/swat_pistol_snap.png`, and that sheet is a different man from the one who walks, takes hits and falls. Phases +0/+2, +6 and rest are cell rows 0, 1-2 and 3 of that one sheet (`cells.at` 0/8/14/21).

## Q1 / Q2 How a bullet death picks its sheet
- Row: `data/tables/signature_kills.json` row `pistol_snap` (line 1270). `cells.grids.p70` (1237-1242) maps the pooled street row to a file: `cop/head_cap` -> `cop_patrol_pistol_snap.png`, `cop/head_helmet` -> `cop_riot_pistol_snap.png`, `cop/head_swat` -> `swat_pistol_snap.png`, `ped/head_hair` -> `ped_suit_pistol_snap.png`. `loose.p70` (1244-1249) gives the flying headgear, `swat_headgear_tumble.png` (622x311).
- Lookup: `features/combat/kills/kill_death_cells.gd:84-102` (`path_of` / `path_in`: the row key, else `"*"`, else the fall-grid art). `features/combat/kills/kill_fall_cells.gd:19-47` (`attach`) builds the hidden grid from it; `kill_death_cells.gd:140-157` (`step`) shows frame `frame_at(cells_at, age)` and faces it at the shooter. `fx.loose_at` 8 (JSON 1260) fires the helmet from `kill_loose_art.gd:29`.
- The cell fit table keys the sheet by name: `kill_death_cells.gd:22-24, 53-55` (`swat_pistol_snap` has its own size and lift entries).
- Card foes (`features/combat/kills/kill_card_fall.gd:57-60`, `cells_row` returns `"*"`): they take only cells drawn for any victim, else their own `fall` sheet from `data/tables/cast_cards.json` (`cast_cards.gd:89`). Pistol, smg, nail, gatling, baton, molotov and claw rows carry no `"*"`, so contractor / rocket_trooper / robots play only their own fall sheet.
- The SWAT, patrol cop and riot cop are NOT in `cast_cards.json` (archetypes: appliance_warden, contractor, robot_gunner, robot_thug, rocket_trooper, sentry_turret, sergeant_mulroney, shield_robot, war_machine). They are street-cop rigs keyed by `cop/head_swat` etc. (`features/characters/street_walker_cards.gd:104`, `street_walker_fall.gd:35,42,67,74`). So their weapon row cells DO apply.
- Generic bullet death (no signature: assault rifle, plasma rifle, hand-cannon...) = `StreetWalkerFall` (`street_walker_fall.gd:20-75`, `LONG = true`): `swat_long_fall.png` (4030x1446, 5 x 3 cells of 806x482), `swat_fall.png` (3600x1584, 5 x 3), `swat_between_fall.png` (4030x2410, 5 x 5). Own, no helmet pop.

## Q2 The three men
- Living / hit (`swat_hit`, `swat_armed_walk`, the 03n-b recoil): steel-blue helmet, mid-blue uniform, dark plate carrier.
- `swat_fall.png` (viewed): the same man in a dark navy uniform with an orange arm patch, helmet kept on. `after-03h/cells/assault-rifle_swat.png` shows it: dark navy corpse, helmet on. So even the living / fall pair already differ in tone.
- `swat_pistol_snap.png` (viewed, 4030x1928, 5 facings x 4 rows, cell 806x482): a bare-headed man with brown hair, no orange patch, lighter blue shirt and trousers, grey vest. Row 0 helmet pops off (a light-steel helmet drawn separately in the cell), row 1 buckling, row 2 pitched forward showing hair, row 3 lying (the "jeans"). The +6 "grey jacket" is row 1-2 seen from behind. The helmet is drawn OFF the head from frame 0, so there is no helmet-on-head frame to match him to the living man.
- The loose prop `swat_headgear_tumble.png` is a separate sprite; it is not the cause, but it is why the head must then be a face.

## Q3 Kind x death path (own sheet vs fallback), from code and after-03h cells
| kind | pistol / smg / nail / gatling / baton / molotov / claw | generic bullet (rifle, plasma...) |
|---|---|---|
| patrol_cop | own `cop_patrol_<sig>.png`, bare head, same blue uniform, reads as one man | `cop_patrol_long_fall` |
| riot_cop | own `cop_riot_<sig>.png`: helmet pops, bare shaved head, uniform matches | `cop_riot_long_fall` |
| swat | own `swat_<sig>.png`: bare brown hair, lighter blue, NO patch (mismatch) | `swat_long_fall`: dark navy, helmet on |
| contractor | no "*" cells -> own `contractor_cast_fall` (helmet and vest kept) | same |
| rocket_trooper | `rocket_trooper_fall` (helmet kept, launcher dropped) | same |
| robots, turret, war_machine | own fall / shutdown, no human sheet | same |
So the SWAT is the only kind whose own-death sheet and fall sheet disagree this strongly; the riot cop and patrol cop read as one man (viewed `pistol_patrol_cop.png`, `pistol_riot_cop.png`, `pistol_contractor.png`, `pistol_rocket_trooper.png`).

## Q4 Levers
1. Fastest, data only: in `signature_kills.json` remove the `"cop/head_swat"` entries of `pistol_snap` (and `loose` for it) so `path_in` falls to the fall grid (`StreetWalkerFall.FALLBACK` art). Then the SWAT dies on his fall sheet with no helmet pop: one navy man, helmet on, from hit to rest. Check `cells_at` is only read when `grids` hit; with no file `path_of` returns "" and the generic snap (22 deg head snap then fall grid, row doc line 1253) runs. Keep fx.loose off for him.
2. Repair, art: one Codex job, `swat_pistol_snap.png`, 5 facings x 4 rows, cell 806x482, same cell order and feet anchors as today (fit table `kill_death_cells.gd:55` 17/11/5/15/18). Reference sheets: `swat_long_fall.png` (uniform, patch, helmet colour) and `swat_hit.png` (living). Rows 0-3: helmet popping with the head under it drawn as his own face/hair; the head must wear the SAME hair colour as the corpse row. Second job, only if the swat hit and fall sheets are to match: recolour `swat_fall.png` / `swat_long_fall.png` to the hit sheet's mid blue (5 x 3 cells, 3600x1584 / 4030x1446), plus `swat_between_fall.png` (5 x 5, 4030x2410).
3. Pop rule: keep the pop only after lever 2; the head under the helmet has to match the lying head (hair colour, face). Until then a helmet that stays on (lever 1) is the one-man answer.
4. Same lint to run on riot_cop later (bare head under the pop reads fine today).

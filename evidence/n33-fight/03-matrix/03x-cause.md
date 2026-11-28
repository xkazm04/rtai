# n33 fight 03x-cause: why light guns read as "clutch, then pop back to aim" on humans (read only, no Godot)

Branch `n33-fight`, read at `53ef4e209`. Capture under study: `after-03n` (64 px/m). Cells read:
`after-03n/cells/{pistol_patrol_cop,pistol_swat,gloria_contractor}.png` (columns +0, +2, +6, +12, +24 = `HIT`,
`dev/fight_n33/matrix/matrix_take.gd:6`). Sim numbers: `after-03n/table.md`. Paths below are under `project/`.

## Short answer

1. In the view a light round is a **binary drawing swap**: the hit cell is on for exactly 12 ticks and then it is gone. There is no
   eased return. The only eased part is a small drawn shove (peak 8 world px at 32 px/m) and its tilt (8.6 deg). They peak at
   +2 and are back to zero by +12, while the sim body is **still drifting forward**. So between +6 and +12 the figure
   **moves back toward the shooter** (about 7 px at 64), and in the same window the cell swaps to the aim drawing. That is the pop.
2. **Nothing scales with weapon weight in the view.** Pistol, machine pistol, gatling (`medium`), gloria and the picked-up
   rifle all play the same `flinch` (0.24 s, 0.25 m, no snap) with the same 12-tick cell. Only the sim shove differs
   (0 / 0.16 / 0.19 / 0.20 / 0.32 m). The four kinds differ only by **the drawing in their hit cell**.
3. For guns the matrix crop does **not** re-centre on the body. The shove reaches the screen, but it is small:
   0.20 m = 6.4 px at 32 and 12.8 px at 64, on a 3 m tile.

## 1. A pistol on a full-hp patrol cop, contact to +24

Render path. The gauntlet's full-rig pool draws the near humans as a `CutRig` whose whole-figure card is posed by
`StreetWalkerCards.place` (`features/characters/street_walker_cards.gd:170-200`). That path covers the matrix at 64 (the
crop measures `cast.rigs.rig_for`, `matrix_crop.gd:80`) and the near gauntlet at 32. Pool overflow (far) draws
`CastFarCard` for cast kinds only (`foe_cast_view.gd:143-148`, hit sheet while `since_hit < hit_hold`, `cast_far_card.gd:26,38`).
- patrol_cop and swat are not cast cards (`data/tables/cast_cards.json` has no row). Their cell comes from
  `StreetWalkerHit.grid_of` (`street_walker_hit.gd:112-129`). The patrol cop's `cop/head_cap` gets the **shoulder clutch**
  `cop_patrol_shoulder_hit.png` (`SITE_GRIDS`, `:33-36`). The swat's `cop/head_swat` gets the thrown-back `swat_hit.png` (`:17`).
- contractor and rocket_trooper are cast cards (`cast_cards.json`: `contractor_cast_hit.png`, `rocket_trooper_hit.png`).
  `CastCardPose.path_for` shows `sheets.hit` while the **swat's** grid rule is on (`cast_card_pose.gd:56-59`). Then it shows
  `attack` if the AI's attack row is `>= 0`, else `walk` (`:62`).

Choice. `ReactLink._on_struck` -> `hit_class_of("pistol")` = `light` (`react_link.gd:74-80,294`; `weapons.json` pistol
`hit_class: light`) -> `_wound` -> `pipe.wound` -> `ReactTable.reaction_for` -> `map.light` = `flinch`
(`react_table.gd:101-111`; `human_reactions.json` map). `StreetHitClass.blow_of` returns `""` for light/medium
(`street_hit_class.gd:22,167-172`), so no class cell is drawn. `r.carry` = 0.4 (`react_link.gd:128`), but flinch has no `slide`, so the carry does nothing.
Family `flinch`: `len_s` 0.24 (14.4 ticks), `travel_m` 0.25, no `snap_m` (`human_reactions.json`). Drawn offset
`off = dir * travel * snap(k, 0.15)` (`react_pose.gd:49-54,169-172`). That is a smoothstep attack to k 0.15 (2 ticks) and a
smoothstep release to k 1. On the card, `StreetWalkerHit.shove` turns `off` into world px plus a tilt of `LEAN * e`, with `LEAN`
0.15 rad (`street_walker_hit.gd:105,177-188`). `place` adds it to the card position and rotation (`street_walker_cards.gd:187-194`).
The cell is held for `HOLD_S.flinch` = 0.2 s = 12 ticks (`street_walker_hit.gd:60,126`). `HumanReact.pre` clears the family at
t >= 0.24 s (`human_react.gd:101-105`).

Sim. `FightShove.land`: 1.5 m/s along the round, decay 0.88/tick, stop at 0.035 m/s (`fight_shove.gd:42-59,73-85`;
`hit_feel.json` `shove`), so x(n) = 0.208 (1 - 0.88^n) m. The fighter is held for `stun_ticks = 6 + 1`
(`fight_shove.gd:55-67`, class `light` `stagger_ticks` 6). From tick 7 the AI may tell or aim again, which gives the aim row
(`foe_cast_view.gd:90-104`, `CastCardPose.attack_frame`). The cells show the aim at +12 and +24.

| tick | drawing | drawn off (64: screen px) | tilt | sim shove (m / px at 64) | net along the hit (px at 64) |
|---|---|---:|---:|---:|---:|
| +0 | clutch cell (swat: thrown cell) | 7 | 3.8 deg | 0.03 / 1.6 | 9 |
| +2 | cell | 15.8 (peak) | 8.5 deg | 0.07 / 4.2 | 20 |
| +6 | cell | 10.5 | 5.6 deg | 0.12 / 7.9 | 18 |
| +12 | **walk/aim** (cell off at t >= 0.2 s) | 0.6 | 0.3 deg | 0.17 / 10.8 | 11 |
| +24 | aim, family cleared at +14 | 0 | 0 | 0.20 / 12.7 | 13 |

(Px at 64 = world px x 2. Part px -> world uses `HumanReact.PX_M` 320 = `CutRig.SC` 0.1 at 32, `human_react.gd:9-10`.)
How it ends: the drawn offset and tilt are eased, but they are eased out **before** the cell ends, and they ease out against the
sim drift. The net position runs 20 -> 18 -> 11 px: back toward the shooter. The drawing then swaps on one tick from clutch
to aim. Nothing fades or blends it (`cast_card_pose.gd:56-62`, `street_walker_hit.gd:126`). This is the "clutch, then pops
back to aim" / "drift then aim-pose switch" the owner described. **Yes**, the lean/offset is drawn on top of the sim shove, along the same `r.dir`. The two add
(`human_react.gd:69-71`, `street_walker_cards.gd:193-194`), but one releases early and the other arrives late.

## 2. Does the shove reach the screen?

Yes. The gun crop is anchored at the contact position (`_anchor = victim.pos` at elapsed 0, `matrix_take.gd:126-129`).
`crop_focus` = `body - (body - anchor).limit_length(0.35)` (`matrix_facts.gd:157-159`), and `frame()` takes the melee
re-centre only for `MELEE_IDS` or a lethal blowback (`matrix_crop.gd:35-40`). For a shove under 0.35 m the crop is fixed,
so all of the shove is visible. Gloria's 0.32 m only just fits, and anything past 0.35 m would be cropped out from then on.
Sizes: pistol 0.20 m = 6.4 px at 32, 12.8 px at 64. Gloria 0.32 m = 10.2 / 20.5 px. Machine pistol 0.16 m = 5.1 / 10.2 px. The tile is
3 m (`side = ppm * 3`, `matrix_take.gd:148`), so these are 7-11 % of the tile, spread over about 25 ticks of decay.
The rifle's 0 m is 03w's separate cause.

## 3. Five guns x four humans

| weapon | class (`weapons.json`) | family | cell hold | drawn off peak (32) | tilt | sim shove m / hold ticks | net at +6 -> +12 (64) |
|---|---|---|---:|---:|---:|---:|---|
| pistol | light | flinch | 12 | 8 px | 8.6 deg | 0.20 / 6 | 18 -> 11 px (back) |
| machine_pistol | light | flinch | 12 | 8 px | 8.6 deg | 0.16 / 6 (`shove_scale` 2) | 17 -> 10 (back) |
| gatling | **medium** (stagger 10, but `shove_ticks` 6) | flinch | 12 | 8 px | 8.6 deg | 0.19 / 6 (`shove_scale` 0.56) | as the pistol |
| gloria | light | flinch | 12 | 8 px | 8.6 deg | 0.32 / 10 (`shove_scale` 2.4) | 23 -> 18 (back, smaller) |
| assault-rifle | light (absent from `weapons.json`: `react_link.gd:79-80`) | flinch | 12 | 8 px | 8.6 deg | 0 / 0 (03w) | 10 -> 0.6 (pure pop) |

Shove values are from `after-03n/table.md`. Overrides are in `hit_feel.json` `weapons`. Gatling is `medium`, but `map.medium` = `flinch`, so
the view is the pistol's. The return is the same smoothstep in every row. No weapon id reaches `HumanReact` for a flinch:
`travel`/`snap`/`length` come per family (`human_react.gd:66-68`). Only `weapon_wound` (`plasma_rifle` -> stagger)
can change that (`react_link.gd:152-159`).

By kind (same weapon, different read, which is the owner's complaint):
- patrol_cop: the shoulder clutch is a hand on the shoulder, standing upright, so it reads as "clutch".
- swat: the thrown-back cell, which reads strongest. It still pops to aim at +12 (`pistol_swat.png`).
- contractor: `contractor_cast_hit.png` is the figure **turned away with the gun still up** (`gloria_contractor.png`
  +0..+6). It reads as a turn, then the aim, not a hit. rocket_trooper is the same path (`rocket_trooper_hit.png`).
- Kinds also differ by path. The patrol cop and the swat use the `StreetWalkerHit` grids. The contractor and the trooper use the `CastCardPose` hit sheet,
  under the swat's hold rule (`cast_card_pose.gd:58`). The far cards use `hit_hold` from `FoeCastView._wounded`
  (`foe_cast_view.gd:169-179`). The hold is the same 0.2 s everywhere.

## 4. Smallest levers to reach reaction 2 (view first)

L1 **Hand the drawn knock over to the sim, never back** (fight's, view, digests **no**). Record the rig position at
`HumanReact.play` and, in `_flinch`, draw `off = dir * max(0, travel*env - moved_along_dir)`, with an env that holds
to the end of the cell and eases out over 8-10 ticks after it. The net position then rises and settles and never reverses. Files:
`features/combat/react/human_react.gd` (one field), `react_pose.gd:49-54`. Start: attack 2 ticks, hold to 12-15,
release over 10, so flinch `len_s` 0.24 -> 0.42 (`human_reactions.json`, fight's).

L2 **Scale by weapon weight** (fight's, view, digests **no**). Add a per-weapon `react_k` (in the `hit_feel.json` `weapons`
rows, or `human_reactions.json` `weapon_k`). In `ReactLink.apply` after `_wound` (`react_link.gd:124`), multiply
`r.travel`, `r.snap_px` and `r.length` by it, and add `flinch.snap_m` 0.10. Start values (drawn knock at 32 px/m / tilt):
machine pistol 0.7 (6 px / 6 deg), gatling 0.8 per round (7 px / 7 deg, a burst restarts it), pistol 1.0 (8 px + 3 px snap / 9 deg),
rifle 1.1 (9 px / 9 deg), gloria 1.4 (11 px + 4 px snap / 12 deg, hold 18 ticks). The tilt scales by itself through `e`, up to `LEAN`.
For a tilt above 8.6 deg, `LEAN` (`street_walker_hit.gd:105`) needs a `r.lean_k` read. That file is **characters'**
(street/assets lane), not fight's: ask before touching it. Do not route gloria through `weapon_wound` -> `stagger`,
because `_heavy` also stamps a plasma scorch (`react_link.gd:157-159`).

L3 **Do not snap straight to aim** (foes', view, digests **no**). In `CastCardPose.path_for`/`row`
(`features/characters/cast_card_pose.gd:56-67`) and the walker card's aim row, show the walk (gun lowered)
for 6-8 ticks after the cell before the `attack` row. Same in `CastFarCard` (`:38`). The patrol cop/swat aim comes through
the rig's `aiming`/`gun_out`. `_stagger` already drops them (`react_pose.gd:94-96`). A flinch could do the same for its
first 70 % in fight's `react_pose.gd`, which would move the swat/patrol part of L3 into fight's files.

L4 **Better cells** (assets/characters owner). The contractor/trooper hit cells do not read as a knock. A new
thrown-back cell (like `swat_hit.png`) plus a `SITE_GRIDS`/`HOLD_S` extension is art work, not code.

L5 **Sim, only if the view is not enough** (fight's `hit_feel.json` / `fight_shove.gd`, digests **yes**). Raise
`shove_ticks`: pistol 6 -> 10, gloria 10 -> 14. That keeps the AI from aiming during the reaction, but it is a gameplay change
(suppression). The shove distance is already weight-ordered (0.16 < 0.19 < 0.20 < 0.32) and visible. 03w restores the rifle's.

Order: L1 + L2 (one fight's commit, no digest change, re-film `pistol`/`gloria` x 4 kinds at 32 and 64), then L3
with the foes' owner, then L4. Unverified here (no Godot): `RigContact.pin` at `frame_pre_draw` (`street_cop_walk.gd:157`)
may re-place an anchored walk card after `place`. The cells show the shove does reach the screen, so it does not cancel it.

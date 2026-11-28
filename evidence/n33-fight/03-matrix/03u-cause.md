# n33 fight 03u-cause: why robots pop to a bigger, different drawing after a hit (read only)

Read only, no Godot. Numbers come from the shipped p70 sheets (`project/features/characters/art/view/p70/`)
put through the card views' own scale and offset formulas, at 64 px/m (zoom 2 over `SimConst.PX_PER_M` 32),
facing LEFT as in the matrix (`RigHeadCard.frame_of(PI)` = column 2, flipped). The ink box is alpha > 32.
Script: `%TEMP%/n33u_tool/pop.py` (python -I, PIL; not committed, the table below is its output).
I could not measure from the matrix PNGs directly, because the floor texture has no clean background to
subtract, so the numbers are what the renderer draws while the body stands still. With the pistol it does:
the sim knockback is 0.13 m and lands inside the hold.

## 1. What draws each frame, and why they differ

The harness frames are ticks `[0, 2, 6, 12, 24]` after contact (`project/dev/fight_n33/matrix/matrix_take.gd:6`).
Every robot is a whole-sprite card standing in for a hidden CutRig. `show_rig` returns false, so the rig is
invisible (`foe_thug_card_view.gd:42`, and the same in gunner:42, shield:48, turret:39, war:36). The card picks
its sheet from `tick - h.hurt_tick`:

- **thug, gunner** (`CastFarCard.draw_pose`, `project/features/characters/cast_far_card.gd:38-41`): for
  `since_hit < pose.hit_hold` the card draws `sheets.hit` row 0, otherwise `sheets.walk`
  (`robot_*_planted8_armed_walk.png`, `CastCards._sheets` `cast_cards.gd:79-82`) at `STAND_FRAME` 1. The hold is
  `HIT_HOLD_S = 0.20` = 12 ticks (`foe_thug_card_view.gd:8,48`; `foe_gunner_card_view.gd:8,48`). Ticks 0/2/6 get the
  hit cell. At tick 12 the hold has ended, so ticks 12/24 get the alive cell.
- **shield**: the same `draw_pose`, `HIT_HOLD_S 0.20` (`foe_shield_card_view.gd:9,61`). The walk is the door
  FOUR `shield_robot_armed_walk.png` (`cast_door_anchors.gd:7`). `_rescale` then overrides the scale for every
  sheet (`foe_shield_card_view.gd:83-89`).
- **turret**: its own `update_fighter`, `HIT_TICKS 12`, `sheets.hit` vs `sheets.attack` row `attack_row`
  (`foe_turret_card_view.gd:9,70-73`).
- **war machine**: its own `sample`, `HIT_TICKS 12`, `sheets.hit` vs `war_machine_planted8_armed_walk.png` stand
  row 2 (`foe_war_card_view.gd:9,63-66,90-91`).

The scale and anchor are the same for the hit and alive cells of each kind. The cell height is 256 for thug,
gunner and turret, 192 for shield and 288 for war:

| kind | scale formula (px per texel at 32 px/m) | anchor |
|---|---|---|
| thug | 1.7 * 32 * 1.42 * 256/192 / 256 = 0.402 (`cast_far_card.gd:83-90`, `CastCardKinds.padded`/`anchored` `cast_card_kinds.gd:10-40`) | offset -cell*(0.5, 0.875) for both (both are padded or anchored, `cast_far_card.gd:79-81`) |
| gunner | same with 1.10 = 0.312 | same |
| shield | 2.0 * 1.03 * 32 / 160 = 0.412 for both (`foe_shield_card_view.gd:86`) | hit = not padded: foot_y **0.985**; walk = anchored: foot_y **0.875** (`cast_far_card.gd:79-81`) |
| turret | (1/160, 1/138) * 1.4 * 32 (`foe_turret_card_view.gd:86`) | -ANCHOR (128,141) for both |
| war | (1, 1/sin70) * 2.6 * 0.84 * 32 / 200 (`foe_war_card_view.gd:159-165`) | (-w/2, -264) for both |

The code does not rescale anything between the two cells, apart from the shield's foot. The pop is in the
drawings: the hit sheets are a different drawing of the robot, cropped to the same ink height. Rendered at
64 px/m, facing left, hit vs alive:

| kind | cell | ink h px | ink w px | top y | foot y (0 = ground, +down) |
|---|---|---|---|---|---|
| robot_thug | hit | 151.3 | 106.2 | -151.3 | 0.0 |
| robot_thug | alive | 150.5 | 171.4 | -150.5 | 0.0 |
| robot_gunner | hit | 116.6 | 84.1 | -115.9 | 0.6 |
| robot_gunner | alive | 116.6 | 90.4 | -116.6 | 0.0 |
| shield_robot | hit | 139.3 | 105.5 | -139.4 | -0.1 |
| shield_robot | alive | 115.4 | 100.5 | -98.1 | 17.3 |
| sentry_turret | hit | 113.6 | 95.2 | -59.7 | 53.9 |
| sentry_turret | alive | 113.0 | 99.1 | -59.1 | 53.9 |
| war_machine | hit | 145.0 | 124.4 | -145.0 | 0.0 |
| war_machine | alive | 137.6 | 113.9 | -137.6 | 0.0 |

"Bulk" below is sqrt(ink area hit / ink area alive), on the same column, in texels at an equal scale:

- **thug**: height 1.01, width **0.62**, bulk **0.78**. The hit cell is a lanky, thin-limbed robot with a small
  torso, seen from behind. The alive cell is the bulky hose-armed design with the claw forward. The head box
  is visibly about 0.7x, so "smaller, then bigger" is one design for another, not a scale.
- **gunner**: height 1.00, width 0.93, bulk 0.90. The hit column 2 is a rear three-quarter view (no optic). The
  alive column 2 is a front three-quarter view with the optic, so it reads as a turn plus about 10 % growth.
- **shield**: height **1.21**, bulk 1.13, top 41 px higher, foot **17 px higher**. This kind pops the other way
  (bigger on hit, the katana cell). The shield is also the one real anchor bug: the hit cell is placed with
  `StreetWalkerCards.FOOT_Y 0.985` and the walk with `StreetCopWalk.FOOT_Y 0.875`.
- **turret**: 1.01 / 0.96 / 1.00. It is in the bar. Its frames 4-5 change because the attack row turns hot, not
  because of the hit cell.
- **war machine**: 1.05 / 1.09 / 1.05, top 7 px higher. It is in the bar on size, and the drawing differs (the
  legs are re-posed).

## 2. Is it in play at 32 px/m too?

Yes. The harness renders the play path: `GauntletSession.open_street`, then `GauntletView`, then `ArenaRigs.attach`
(`matrix_take.gd:43,96-103`). `ArenaRigs._add_robots` builds `ArenaRobotRigs` (`project/features/arena/arena_rigs.gd:122-130`),
and that runs the five `Foe*CardView.show_rig` calls every frame (`arena_robot_rigs.gd:57-61`). The ppm only sets
`view.px_per_m` (`matrix_take.gd:97`), so 32 px/m gives the same swap at half the pixels: the thug is 75 px tall in
both cells, 53 px wide on hit and 86 px wide alive.

It happens whenever all four of these hold:
- the view row has `cards: true`; play's default `combo` is 70 degrees, p70, cards (`data/tables/view.json`), and
  a boss engagement eases it to p55, which has the same sheet family;
- the archetype's `cast_cards.json` row is `enabled`;
- `ArenaRobotRigs.takes(h)`: a BOSS, or a machine with an archetype that is not brain-owned and runs without
  `--no-robot-rig` (`arena_robot_rigs.gd:34-39`);
- `since_hit < 0.20 s` (12 ticks).

## 3. Why there is no flinch

- The robots never enter the human reaction path. `ArenaRigs` skips them from the cop feed
  (`arena_rigs.gd:152-153`), so `HumanReact`/`ReactPose` (`features/combat/react/react_pose.gd`, which moves a human
  card's parent) never sees them.
- The only render reaction is `ArenaRobotRigs._react`: `rig.hit(away, HIT_SHOVE 40)` plus `rig.clips.flash()`
  (`arena_robot_rigs.gd:12,101-105`; `CutRig.hit` `cut_rig.gd:197-201` adds `shove_v`/`twist_v`). That rig is hidden
  by the card (point 1), so the shove and twist go to an invisible body. The card keeps only the tint
  (`sync_tint(rig.is_tinted())`, `foe_thug_card_view.gd:40`).
- The card is placed on the bare sim point: `_place(h.pos * PX_PER_M)` (`cast_far_card.gd:52,56-63`). Turret and war
  use `position = h.pos * PX_PER_M` (`foe_turret_card_view.gd:83`; `foe_war_card_view.gd:166`). None of them reads
  the rig's shove.
- With a light gun the sim gives the pistol 0.13 m of knockback and a 6-tick stagger on thug and gunner, 0.09 m on
  the shield, 0.05 m on war and 0 on the turret (`after-03n/cells.json` `knockback_m`, `stagger_ticks`). The robot
  slides a few pixels while the drawing swaps, with no lean.
- Melee (claw 0.39 m, katana 2.0 m) slides the body far enough that the scorer reads it as "shoved back with
  dust", which is why only those cells scored reaction 2.

## 4. Levers, smallest first

1. **Draw no hit cell for machines; keep the alive cell and carry the hit as tint plus a card shove and lean.**
   - Set the hit hold to 0 for robots: `pose.hit_hold` in the thug, gunner and shield card views, and `HIT_TICKS`
     in the turret and war card views (5 lines).
   - Offset the card by the hidden rig's shove. `ArenaRobotRigs` already computes `rig.hit(away, 40)`, so read the
     rig's shove and twist into `card.position` and `card.rotation` for about 0.2 s. A small fight helper in
     `features/combat/react/` (say `MachineFlinch.apply(card, rig)`) is called from `ArenaRobotRigs._process` after
     `show_rig`.
   - This removes the pop for all five kinds (bulk 1.00 by construction) and gives a visible lean.
   - Owner: fight. The helper and the hit-cell use are fight's. The single-line hold changes sit in
     `features/combat/squad/foe_*_card_view.gd`, which hold foes' alive-pose placement code, so they need a heads-up
     to foes, not a `NEED foes`. No alive sheet changes.
2. **Fix the shield's hit foot.** Make `shield_robot_hit.png` seat at 0.875 like its walk: add `shield_robot_` to
   `CastCardKinds.padded` (`cast_card_kinds.gd:29-40`), or give the shield's hit its own anchor. This fixes the
   17 px drop and part of the 41 px top jump. It is a hit-cell anchor, so fight owns it. The 1.21 height stays
   unless the shield's hit cell is also scaled by 0.83.
3. **Per-kind hit-cell scale to the alive figure.** A hit scale table (thug x1.28, gunner x1.11, shield x0.88,
   war x0.95 from the bulk ratios) applied where `_base_scale` is computed (`cast_far_card.gd:84-90`), or in each
   card's scale line. This is fight's (hit cell scale) and the size would match, but the hit drawing is still a
   different design and facing (the thug's back view, the gunner's missing optic), so the swap still reads. Do this
   only if lever 1 is rejected.
4. **Redraw the robot hit cells from the alive stand cells** (the same design, column views and scale, recoiled
   and leaned) for thug and gunner first. Fight owns the hit cells, so this is an art regenerate, the largest
   lever, and needs no alive-sheet change. A `NEED foes` would only come up if the alive design itself were
   wrong, and nothing here says it is.

## 5. Measure for the bar

- Per robot kind, at 64 px/m facing left (column 2 flipped), compare the hit cell against the alive cell it hands
  over to. Measure the ink height, the ink width, the bulk (sqrt of the ink-area ratio) and the foot y relative to
  the ground point.
- Bar: height, width and bulk within 10 % (0.90-1.10), and foot within 0.1 m (6 px at 64).
- Before:

| kind | h | w | bulk | foot shift | verdict |
|---|---|---|---|---|---|
| robot_thug | 1.01 | **0.62** | **0.78** | 0.0 | FAIL |
| robot_gunner | 1.00 | 0.93 | 0.90 | +0.6 | edge (facing flips front to back) |
| shield_robot | **1.21** | 1.05 | **1.13** | **-17.4** | FAIL |
| sentry_turret | 1.01 | 0.96 | 1.00 | 0.0 | pass |
| war_machine | 1.05 | 1.09 | 1.05 | 0.0 | pass on size |

The same script re-run after a fix gives the after numbers. Lever 1 gives 1.00 everywhere by construction, so
its bar becomes a matrix look: in the hit row, frames 1-3 show the alive design leaned and shoved by 3 px or
more at 64 px/m.

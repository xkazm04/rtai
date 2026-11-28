# n33 fight 03y: cause of the weak rocket, chainsaw and flamethrower reads (read only, no Godot)

Read: notes `evidence/n33-fight/03-matrix/scores_after-03n_notes.md`, `after-03n/cells.json`, the cells
`rocket_launcher_{patrol_cop,robot_thug}`, `chainsaw_{patrol_cop,sentry_turret}`, `flamethrower_{patrol_cop,robot_thug}.png`,
`tools/fight_n33/README.md`. Paths below are under `project/` unless they start with `evidence/` or `tools/`.

Strip clocks (`tools/fight_n33/README.md:35`): upper = contact +0, +2, +6, +12, +24; lower = kill +0, +6, +15, +30,
+50. Ticks quoted from `after-03n/cells.json` (patrol_cop / robot_thug / sentry_turret rows). Melee crops FOLLOW the
victim's drawing (README:35), so a victim carried along with Rivet shows no travel in the strip.

## 1. Rocket launcher (h 1.00 / r 1.50 / d 2.40)

What draws it (contact = kill tick 57 in both strips; splash 3.5 m, `data/tables/weapons.json:165`):
- The card is `WeaponFxArt._blast_cells` (`features/combat/weapons/art/weapon_fx_art.gd:149-171`), called from
  `features/combat/weapons/fight_areas_art.gd:41`. `BLAST_FRAMES = [0, 4, 10, 20, 30]` (`weapon_fx_art.gd:10`):
  age 0-3 = frame 0 (cream/amber paper burst), 4-9 = frame 1 (the big amber card), 10-19 = frame 2 (smoke ring, open
  centre), from 20 the smoke wisps replace it (`weapon_fx_shell.gd:38` `WISP_FROM 20`, `:111-117`).
- The card is sized off the SPLASH radius: `size_k = 2 * b.z * PX_PER_M / 480` (`weapon_fx_art.gd:166`), so frame 0
  is 300/480 of 7 m = 4.4 m wide and frame 1 380/480 = 5.5 m: both wider than the 3 m crop.
- Upper strip: +0 f0, +2 f0, +6 f1 = victim hidden in 3 of 5 columns (hit 1 on all 10 kinds); +12 smoke ring, +24 wisps.
- Human reaction: knockback 7 m/s >= `KNOCKDOWN_MPS 4.0` (`features/combat/weapons/fight_areas.gd:13,156-158`) sets
  `DOWN_TICKS 54`; the rig plays `blast -> knockdown` (`data/tables/human_reactions.json` map; knockdown 2.2 s, travel
  0.9 m). The fall itself runs during +0..+6, behind the card; at +12 he is already flat (stagger_ticks 82).
- Human death: `rocket_gib` (`data/tables/signature_kills.json:374`, hitstop 0, six parts, spray 18, scorch 1.3 m):
  lower +0 f0, +6 f1 hide the first fling; +15 ring with the parts; +30, +50 parts in blood (settle 87, i.e. tick 144,
  after the strip but the parts are readable from +15: death 2.4 is fine).
- Robot: no signature (`death_style generic`, settle 0); hit body_travel 0. The robot's down pose is not drawn by the
  fight: robots are foes' card views, so after the card the same robot drawing "reappears" (reaction ~1).

Why weak: an opaque card 4.4-5.5 m wide over the victim for ticks 0-9 (3 of the 5 hit columns, 2 of the 5 kill
columns), and the whole human fall happens inside that window.

Levers (all view only, no replay digest):
- `weapon_fx_art.gd:166`: size frames 0-1 off a fixed burst radius, not the splash; start at `BURST_M = 1.2`
  (2.4 m card, 1.9 m frame 0); keep the ring (frame 2) on the splash so the damage area still reads. Expect hit 1 -> 2.
- `weapon_fx_art.gd:10`: `[0, 2, 5, 15, 25]` puts +6 on the ring (open centre): only +0, +2 covered. Together with the
  size cap the knockdown is visible from +2. Reaction 1.5 -> 2 on humans.
- Robots: the down/flinch is foes' (`*_card_view.gd`); a fight lever is 03u's machine jolt (`--machine-jolt`,
  not present in this tree: no `MachineJolt` in `project/`), extended to splash hits.

## 2. Chainsaw (h 2.00 / r 0.90 / d 2.00)

Contact tick 60 in both strips; human death_tick 82 (lower strip 82..132), robots die at 60 (generic).
- Hit: `MeleeContact.land` GRIND (`features/player/melee_contact.gd:19-21`) emits `wounded(f, chainsaw)` with no damage
  (damage 0 at contact; the grind damages later). `ClawMarks._add` stores the bite (`features/combat/react/claw_marks.gd:82-101`);
  `BladeMarks._bite` draws a jagged kerf and `SawMarks.burst` (`features/combat/react/blade_marks.gd:129-145`,
  `features/combat/kills/saw_marks.gd:30-41`, 7 rays) for 0.6 of `flash_ticks 36` (`data/tables/melee_marks.json`
  `chainsaw`: burst_m 0.42, edge 9 px, core 4 px). Each grind contact refreshes it (`claw_marks.gd:116-123`), so it holds
  in all 10 columns. Sparks: the `metal_spray`/saw sparks of the kill files (`kills/kill_saw_chunks.gd`).
- Reaction, humans: `hit_class melee` -> family `spin` (0.45 s = 27 ticks, travel 0.2 m; `human_reactions.json`).
  `MeleeWound.GAP_TICKS = 12` (`features/combat/react/melee_wound.gd:11`) re-queues it every 12 ticks of the grind, so
  the spin restarts before it reaches its peak (12 < 27): the cop stays in his aim pose (matches the cell, gun up in
  all 10 columns). Not verified by a run: a film of the rig's family age would settle it. The 1.71 m drive
  (`body_travel_m`, `_bitten` in `melee_contact.gd:20`) is invisible because the melee crop follows the victim
  (README:35): a harness limit.
- Death, humans: `chainsaw_grind` split (`signature_kills.json:789`); the halves wait `grind_ticks` from the kill in
  GibSim (`features/combat/kills/gib_sim.gd:102`): patrol_cop 40, contractor 46, rocket_trooper 52, swat 58,
  riot_cop 66 (default 54). Last kill column is +50: patrol_cop just starts to tip at +50 (cell), rocket_trooper,
  swat and riot_cop part AFTER the strip (ticks 82+52/58/66 = 134/140/148 > 132). **That is mostly a harness limit**
  (the strip is too short for the saw's designed hold), plus a long hold. patrol_cop settles at 82+136 = 218.
- Robots: no chainsaw signature for machines (signature_id empty, generic, settle 6); the hit is the pale flash +
  sparks, the "reaction" is the foes' card switching drawing; the sentry turret has no flinch at all (foes').

The white star = the saw bite's `SawMarks.burst` (cream fill `KillSplitFx.CREAM`, ink rim, `saw_marks.gd:40-41`), not a
muzzle flash. It sits at `f.pos + ShotLift.up_m() * TORSO_K` (`claw_marks.gd:143`, `TORSO_K 3.0` at `:24`, lift =
`GUN_H_M 1.0` through `ViewMode.lift_px`, `weapons/art/shot_lift.gd:12,20-23`), then `BITE_M 0.2` m toward Rivet
(`blade_marks.gd:15,131`). So it is three gun-heights up the screen at the victim's chest, off the saw bar (which is at
hip height in the cells), on Rivet's side: beside the cop's gun hand. On a short machine (turret: the dome is well under
a human chest) the same lift lands it above the dome, on Rivet's chest. Colour law: cream + ink = OK; the fault is
place and size (0.84 m across at 64 px/m, 7 rays, chattering every tick, refreshed for the whole grind).

Levers (view only unless said):
- Star: for `chainsaw` draw the bite at the saw's contact, not the torso: `TORSO_K` per weapon, start 1.0 for the saw
  (`claw_marks.gd:143`), and for machines scale by the drawn height (turret ~0.5); `burst_m 0.42 -> 0.25` and
  `GRIND_FRAC 0.6 -> 0.3` (`melee_marks.json`, `blade_marks.gd:17`). Hit stays 2, stops reading as a floating star.
- Reaction 0.9 -> 2: in `melee_wound.gd`, let the saw re-queue no sooner than the family's length (GAP 28 for
  chainsaw) or map the grind to a held shake (`stagger`, 0.55 s) instead of `spin`; view only, no digest.
- Death: harness first, add kill columns +70, +90 in `tools/fight_n33` (game unchanged). Game lever: cap variant
  `grind_ticks` at 44 (riot 66, swat 58, rocket_trooper 52 -> 44): GibSim state, **moves replay digests**
  (`kills/brutality_hook.gd:125`).
- Robots/turret motion: foes' (`*_card_view.gd`, alive cells); fight's only lever is the machine jolt (03u).

## 3. Flamethrower (h 2.30 / r 1.80 / d 2.00)

Contact = kill tick 52; hit strip 52..76, kill strip 52..102.
- Hit, humans: `FightAreas._strike` sets `burn_ticks`/`burn_dps`/`flee` (`fight_areas.gd:143-151`); the rig plays
  `burn -> burn` (2.5 s flail, travel 0.1 m); flames on the body via `ShockArcsView` ->
  `FightBurnArt.over` (`features/combat/react/shock_arcs_view.gd:93-97`). Knockback 0.2 m, stagger 6: the flail reads,
  the shove barely does (reaction 1.8).
- Hit, robots: the same `_strike` burns machines too (no machine gate, `fight_areas.gd:147-151`), but the flames are
  drawn only (a) by `FightAreasArt` on the FX layer (`fight_areas_art.gd:33-34`), which sits UNDER the actors
  (`weapons/fight_burn_art.gd:22-25`), so the robot card covers them, and (b) over the body only for human rigs
  (`shock_arcs_view.gd:93`). Result: no flame on metal, only the pale flash and dust.
- Death, humans: `burn_char` (`signature_kills.json:440`): hitstop 2 + `stand_ticks 55` charred statue, then
  `crumble_ticks 75` (`kills/kill_char_fx.gd:123-131`, ash `kills/kill_marks.gd:59`). Crumble starts at kill +57 and ends
  at +132; the last column is +50, so **every human flamethrower kill ends the strip as a standing statue: a harness
  limit** (the design never "falls": it crumbles to ash). Robots: generic, settle 0, the foes' wreck heap.

Levers (view only):
- Metal flames: draw a burning machine's flames over its card: in `fight_areas_art.gd:33` route machines to an over
  layer (the `FxView`/`ShockArcsView` band) with `FightBurnArt.over` at the card's torso height, or a short amber
  heat rim; amber is the law's fire colour. Hit 2 -> 2.5, robot reaction unchanged (foes').
- Death in the strip: `stand_ticks 55 -> 30`, `crumble_ticks 75 -> 45` (`signature_kills.json:440`); readers are view
  only (`kill_char_fx.gd`, `kill_marks.gd`, none in `gib_sim.gd`), so no digest expected (confirm with one scenario
  replay). Or the harness's +70/+90 columns, which show the crumble without a game change.

## Ownership
Foes': robot/turret poses and wrecks (`*_card_view.gd`, alive cells, `ai/**`, `squad/**`). Weapon-art lane origin:
`weapon_fx_art.gd`, `weapon_fx_shell.gd` (now in the fight's combat view tree). Everything else named above is fight's.
Digest movers named: chainsaw `grind_ticks` only.

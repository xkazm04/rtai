# n33 fight 03z: why the war machine and the sentry turret take every weapon weakly (read only)

Read only, no Godot. Sources: `evidence/n33-fight/03-matrix/scores_after-03n.json`, `scores_after-03n_notes.md`,
`after-03n/cells/gatling_war_machine.png` (looked at), 03u/03w causes, branch `n33-fight-03u` (MachineJolt).
This was a short pass (started 04:41, hard stop 05:00). Anything not checked is marked **unchecked**.

## 1. Weapon x machine (scores h/r/d after 03n, notes line)

Shared path for every weapon (the same for each row, so it is not repeated below):
- **Hit drawing**: the foe's own card view swaps to `sheets.hit` for `HIT_TICKS = 12`. War machine:
  `features/combat/squad/foe_war_card_view.gd:9,63-66`. Turret: `foe_turret_card_view.gd:70-73`. Owner: **foes**.
  The pale flash is `CastFarCard.tint_of` via `sync_tint` (`foe_war_card_view.gd:41-44`, `foe_turret_card_view.gd:53-56`).
- **Reaction**: the card is placed on the bare sim point (`foe_war_card_view.gd:166`, `foe_turret_card_view.gd:83`).
  It reads no shove and no lean. The sim shove is scaled by `mass_scale`: war_machine 0.24, sentry_turret 0
  (`data/tables/hit_feel.json:209,212`). That is 0.05 m (about 1.6 px at 32 px/m) on the war machine for a pistol, and 0 on the turret
  (03u-cause:102-103). Owner: the fight table, and the foes view for the drawing.
- **Death**: war machine plays `sheets.fall` from its own view (`foe_war_card_view.gd:59-62`, foes). The turret's
  "shell off, cage stays" is fight's `kills/robot_shutdown_fx.gd:57-72` (the shell is freed, a turret `Mount` is kept).
- **Yellow bolts on guns (war machine)**: `FightShove._hold` sets `stun_ticks` on every shoved hit, and for the war
  machine also `mind.stun_until` (`features/combat/weapons/fight_shove.gd:62-70`). `ShockArcsView` draws arcs wherever
  `StunCrowd.electric` holds (`react/shock_arcs_view.gd:98`, `react/stun_crowd.gd:18-19`; 03w-cause:44). Owner: fight.

| weapon | war_machine h/r/d | why weak (notes line) | sentry_turret h/r/d | why weak (notes line) |
|---|---|---|---|---|
| claw | 2/2/2 | rake bars, shoved back with dust; the only r2 (melee slide 0.39 m) (:18) | 2/1/2 | gun-light switch only (:16) |
| chainsaw | 2/1/2 | star + sparks, drawing switch (:21) | 2/**0**/2 | no motion (:19) |
| electro_baton | 3/1/2 | arcs, slight shift (:24) | 3/1/**1** | death 1 (json:137-141) |
| flamethrower | 2/1/2 | no flame on metal, stun bolts, barely moves (:29) | 2/1/2 | no flame, barely shifts (:27) |
| gatling | 2/1/2 | **yellow stun bolts on bullets**, drawing switch (:35) | 2/1/2 | muzzle glow only (:33) |
| gloria | 2/1/2 | stun bolts on nails, drawing switch (:40) | 2/1/2 | muzzle glow only (:38) |
| hand_cannon | 2/1/2 | drawing switch (:50) | 2/1/2 | gun drawing switch (:48) |
| katana | 2/1/2 | cut line, drawing switch (:60) | 2/1/2 | no motion (:58) |
| machine_pistol | 2/1/2 | stun bolts on bullets, drawing switch (:65) | 2/1/2 | muzzle glow only (:63) |
| pistol | 2/1/2 | stun bolts on bullets, drawing switch (:70) | 2/1/2 | muzzle glow only (:68) |
| plasma_rifle | 2/1/2 | ring on foot, drawing switch (:79) | 2/1/2 | gun glows only (:77) |
| plasma_sword | 2/1/2 | bars on body, drawing switch (:88) | **1**/1/2 | hit 1 (json:587-591) |
| rocket_launcher | **1**/1/2 | hit 1: no notes line (**unchecked**) | **1**/1/2 | hit 1: no notes line (**unchecked**) |
| assault-rifle | 2/1/2 | no bolts (03w: no shove spec), drawing switch (:93) | 2/1/2 | muzzle glow only (:91) |

Means after 03n (notes:127,132): war_machine reaction 1.07, turret 0.93. Hit and death sit near 2.

The gatling cell confirms this (looked at). Frames 1-3 are the pale hit drawing with yellow zig-zag bolts on the cab. Frame 4
snaps back to the armed stance. There is no lean and no visible slide. Only the dust puffs at the feet show the hit.

## 2. Is reaction 1 a size question?

No. It is mostly a drawing switch plus missing cues.
- The war machine is 2.6 m tall (`foe_war_card_view.gd:7`), with the same `mass_scale` 0.24 as the bosses
  (`hit_feel.json`, `boss`/`appliance_warden` rows). The owner's rule (memory: few huge slow enemies) keeps it near
  Rivet's scale and dangerous, so a hit must READ on it. "Barely moves" is right for travel. It is wrong as the only
  signal.
- What players see now: a 12-tick swap to a pale hit drawing (`:63-66`), a 1-2 px slide, and nothing at the contact point
  except the weapon's own generic mark. For guns, bolts that say "electric" when the weapon is not electric.
- The turret is bolted down, so `mass_scale` 0 is correct. Nothing replaces the motion: no rattle, no gun kick, no
  chips.
- To make a heavy machine read without travel: a jolt of 2-4 px with a 2-5 deg lean that settles in about 0.2 s, metal sparks
  and chips at the contact point scaled by blow class, the gun barrel knocked off its aim for a few ticks, and on
  heavy/blast hits a plate or bolt thrown loose. Dents that last are the strongest long-fight cue, but they also cost the most.

## 3. Levers: who owns them, start numbers, digests

Fight's own files (no foes edit):
- **F1 Kill the wrong bolts.** In `react/shock_arcs_view.gd:98`, or in `StunCrowd.electric` (`stun_crowd.gd:18-19`), require an
  electric cause (electro_baton, plasma) and not a bare shove hold from `fight_shove.gd:62-70`. This is view only. Digests: **no**
  if it gates in the view. Changing `_hold`'s `stun_ticks` would move the sim: **yes**, so do not.
- **F2 Metal contact sparks + chips by class.** This is a fight react node keyed on the hit point, with `MachineJolt.class_of(hp_lost)`
  for size: light 6 sparks / 0 chips, heavy 12 / 2, blast 20 / 4, life 8-12 ticks, white-yellow, not the yellow
  zig-zag. `react/shield_sparks.gd` is the nearest existing piece (its signature is **unchecked**). Digests: no.
- **F3 Part knocked loose (heavy/blast only).** One plate sprite thrown 0.4-0.8 m with a 6-10 tick arc and a bounce, at most
  one per 30 ticks per machine. This is new, in `react/` or `kills/`, view only. Digests: no.
- **F4 Flame on metal.** Flamethrower rows say "no flame on metal" (:27,:29). The cause is **unchecked**. See the 03y cause for
  the flamethrower.
- **F5 Shared jolt numbers.** On `n33-fight-03u`, `react/machine_jolt.gd:12-13` uses tilt 9/14/18 deg and push
  0.08/0.14/0.20 m. These are too big for a 2.6 m heavy. Add a per-archetype scale (`war_machine` 0.35, so about 3/5/6 deg and
  0.03/0.05/0.07 m; `sentry_turret` tilt 0.25 and push 0, so a 2-4 deg rattle about the base). Digests: no (view only).

Needs foes (`NOTE foes`, exact lines):
- `features/combat/squad/foe_war_card_view.gd:166`: after `position = h.pos * SimConst.PX_PER_M`, apply
  `MachineJolt.jolted(...)` with the age `arena.tick - h.hurt_tick` and the blow direction (the card must get the blow
  direction and hp lost. `ArenaRobotRigs` has `away` at `features/arena/arena_robot_rigs.gd:104`).
- `features/combat/squad/foe_war_card_view.gd:63-66`: when `MachineJolt.on()`, keep the walk/stand drawing (skip
  `sheets.hit`) and let the tint and the jolt carry the hit, as 03u-a does for the robots.
- `features/combat/squad/foe_turret_card_view.gd:83` and `:70-73`: the same two edits for the turret.
- Gun kick (turret): `foe_turret_card_view.gd:42-49` `attack_row` could hold row 3 (cool) or offset the barrel for
  4-6 ticks after a heavy hit. This is foes' drawing.
- Merge `n33-fight-03u` first: `MachineJolt` is not on this branch.
All foes edits are view only. Digests moved: **no**.

## 4. Ranked by how much a player feels them

1. **Jolt on both cards** (NOTE foes, lines above, with F5 numbers). This turns "drawing switch" into a body taking a
   blow. Expected: reaction 1 -> 2 on most war machine rows, and turret 0/1 -> 1/2.
2. **Metal sparks + chips at the contact point** (F2, fight). Every gun hit gets a source point. This lifts both hit and reaction.
3. **Kill the bolts on bullets** (F1, fight). It removes a wrong read on 5 war machine rows (gatling, gloria, pistol, machine
   pistol, and the flamethrower's "stun bolts").
4. **Part knocked loose on heavy/blast** (F3, fight). It is rare and memorable, and it helps rocket/hand cannon/katana.
5. **Gun knocked off aim** (foes). The turret has nothing else that moves, and this also tells the player "you bought time".
6. **Lasting dents/scorch** (fight, large). Best in long fights, but the slowest to build.

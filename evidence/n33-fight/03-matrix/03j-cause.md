# 03j cause: the riot cop does not react to bullets (item 3, pattern d)

From code and the committed after-03h evidence only (no Godot run). Paths are under `project/`.
CONFIRMED = read in code or measured in the table; HYPOTHESIS = needs one probe run.

## 1. What the riot cop takes from the front

- CONFIRMED: a front pistol/rifle round WOUNDS him, the plate does not absorb it. `after-03h/table.md`
  rows `pistol|assault-rifle | riot_cop`: hp 8 -> 7 (full 1.0 damage), Block False. The shield robot, same
  rifle, takes 0.2 (10 -> 9.8).
- Why: bullet armour goes through `FoeArmor.k` (`features/combat/squad/foe_armor.gd:53`):
  `if arch == null or not arch.explicit_spawn: return 1.0`. `enemies.json` `riot_cop` (rows ~54-70) has NO
  `explicit_spawn` (only the six machines/trooper rows at lines 223..402 do), so its `shield_front_mult 0.2`
  (line 61) and `shield_arc_deg` are never applied to a round. The only readers of the riot cop's
  `shield_front_mult` for him are melee: `features/player/melee_lethal.gd:51/80` and
  `features/combat/react/shield_sparks.gd:131`. The row doc ("frontal hits mostly absorbed") is true for
  the claw/baton only. This is sim balance, not ours: do not change it (it moves the replay digest).
- In the matrix the shot comes from the left, he faces LEFT (`dev/fight_n33/matrix/matrix_take.gd:84`):
  `dir` = (+1,0), local = `dir.rotated(-facing)` = (-1,0), x < 0, so the render side DOES call it a
  front hit: `ReactTable.reaction_for` (`features/combat/react/react_table.gd:104`) returns `shield`
  when `shielded` and `local_dir.x < 0`, `ReactLink._wound` (`react_link.gd:128-135`) plays the shield
  family and emits `blocked` (`:135`). So the picture is "a block that did not stop the bullet".

## 2. Why nothing is drawn

a) The sparks are suppressed by our own 03d code (CONFIRMED by reading, effect inferred from the table):
   `ShieldSparks.wire` listener (`features/combat/react/shield_sparks.gd:40-41`) returns early when
   `_gun_tick == arena.tick and _gun_bodies.has(victim)`. `_round` (`:53-68`) registers EVERY gun contact
   in `_gun_bodies` (03d), then splashes the human's RED blood (`:75-80`: `metal = victim.machine or
   robot_ids`, so the riot cop gets `blood.blood`, kind `GunFxWound.KIND`). The comment at `:30` ("its
   shield pose must not add a second, metal spray") was written for robots; for the riot cop it removes the
   only white slab sparks. Evidence: before-captures had `metal spray True` for assault-rifle|riot_cop,
   after-03h has False (`comparison.md` line 12); `scores_before_notes.md` line 110: "white shield spark but
   red drops". So the gun hit now reads as blood on a man whose plate is facing the shooter.
   Note `_arena.hit_at` is the contact point, not the slab face (`face_of`, `:128`, FACE_M 0.35).

b) The shield family draws almost nothing on the card the player sees (CONFIRMED by reading):
   - `ReactPose._shield` (`features/combat/react/react_pose.gd:111-116`): `r.off = (-travel*e, 0)` with
     `travel = 0.15 m` (`human_reactions.json` family `shield`, len 0.3 s), hands up 0.35, head tuck. That is
     a 0.15 m (10 px at 64 px/m) back-nudge for 0.3 s, snapped by `snap(k, 0.2)`.
   - The card path takes only that nudge: `StreetWalkerHit.shove` (`features/characters/street_walker_hit.gd:
     179-190`) pushes the card by `r.off` (+ a 0.15 rad lean). The drawn hit cell is chosen by `grid_of`
     (`:112-130`): `HOLD_S` (`:60`) has only `flinch`/`stagger`; `StreetHitClass` (`street_hit_class.gd:23`)
     "a shield block ... keeps its own". So for `shield` the cop stays in his ALIVE drawing: no hit cell,
     no flash cell (03i's flash is on the hit cell path), no shield jolt, no spark. Frames +0..+24 in the
     strip are the same drawing for exactly this reason.
   - `InkHit.hit` (`react_link.gd:104`) still runs (a 1 px ink edge, light class, `kick_px 1`): invisible.

c) The shove gives 0.2 m, not 0 (CONFIRMED): table row `pistol|riot_cop` knockback 0.1998 m, stagger 6.
   `FightShove.land` (`features/combat/weapons/fight_shove.gd:31-59`): not skipped (not Rivet, alive,
   knockback below KNOCKDOWN_MPS, kind not THROWN/CONE); `mass_scale` (`:25-27`) has no `riot_cop` entry so
   k = 1.0 (`hit_feel.json` mass_scale lists only machines/bosses). 0.2 m is 13 px at 64 px/m, spread over
   ~29 ticks of decay, and the matrix crop is fixed on the contact anchor (`matrix_take.gd`, `_anchor`), but
   the AI riot cop is also walking toward Rivet, so a 13 px slide reads as nothing. The rifle gets 0 m
   (its hit bypasses `FightAreas`, see `comparison.md` line 14).
   The stun hold (`_hold`, `:62-70`) is not drawn for him either (a stun family only plays after the
   shove ends, ticks ~6-7, `react_link.gd:184`: a 1-tick window).

d) The card skip (foes' NEED, `react_link.gd:95`, brief 03m): `apply` does `if rig == null: continue`
   BEFORE `_wound`, so a riot cop outside the 16-rig pool (`CharacterRigs.MAX_FULL`,
   `features/characters/character_rigs.gd:10`) gets no `blocked`, no pose, nothing. In the single-cop
   matrix he HAS a full rig, so (d) is not the matrix's cause, but it is the gauntlet's (many cops).

## 3. What a player should see, and the levers (smallest first)

Law of the brief: a shield hit = shield jolts back + white sparks off the slab + a half-step back;
a flank/rear hit = the human flinch like the patrol cop (already: `reaction_for` falls through to
`flinch` when `local_dir.x >= 0`, with `cop_riot_hit.png` in `GRIDS`, `street_walker_hit.gd:16`).

| # | Lever (file, function, change) | Owner | Art? |
|---|---|---|---|
| L1 | `shield_sparks.gd` `wire` listener `:40-41` and `_round` `:60-68`: do not register `_gun_bodies` (and do not splash red blood) for a body whose round `ReactLink.shield_test` / `ShieldSparks.fronts` says hit the slab; let `blocked` throw the white sparks at `face_of`. Smallest change: in `_round`, `if fronts(victim, _arena.hit_dir): return` before `_gun_bodies[...]` (the same 5-line test the melee path already uses, `:127-133`). Restores the before's spark; keeps blood for flank/rear. | ours | no |
| L2 | `react_pose.gd` `_shield` `:111`: a visible jolt. Raise `travel` for the shield family in `human_reactions.json` `shield.travel_m` 0.15 -> ~0.3 and lengthen `len_s` 0.3 -> 0.4; nudge is rig-local -x so it is a half step back from the shot. Data-only, reaction digest moves (render side: say so in the decision line). | ours | no |
| L3 | `street_walker_hit.gd` `HOLD_S` `:60`: add `&"shield": 0.15` plus a card `grid_of` entry that uses a short alive-card squash (scale 0.94 in x along the shot) instead of a hit cell; or reuse the `jab`/`stagger` cell `cop_riot_*_hit.png` (`street_hit_class.gd:39-41`) which exist. Using the existing `cop_riot_hit.png` for the shield block is wrong (it is the thrown-back, plate-less pose). Squash/jolt on the ALIVE card needs no new art. | ours | no (a hit-with-shield-up cell would be NEED foes/ours art, optional) |
| L4 | `shield_sparks.gd` spark position: use `face_of` for guns too (already does in `wire`), not `_arena.hit_at` (the `_round` splash at `:75-80`); only matters if L1 is skipped. | ours | no |
| L5 | `react_link.gd:95`: for a rig-less riot cop, compute the front test from the Fighter (`ShieldSparks.fronts`, `:127`) and emit `blocked(id, dir)`; no pose. This is brief 03m (running); L1 and L5 together make every blocked gun hit throw sparks. | ours (03m) | no |
| L6 | `FightShove` mass: leave `riot_cop` at 1.0 (shove 0.2 m is sim, 13 px). To make a half step read at game zoom (32 px/m = 6 px) raise only the DRAWN carry: `ReactLink.WOUND_CARRY` `:15` is 0.4 of the travel; for `shield` take 1.0 (`r.carry` assignment `:105`). | ours | no |
| L7 | Bullets do not lose hp to the plate: `enemies.json` `riot_cop` add `"explicit_spawn": true` or a pit rule so `FoeArmor.k` reads `shield_front_mult` 0.2. NOT ours: moves balance, replay digest, squad AI (`arena_squad.gd:49,53,177` branch on `explicit_spawn`). Record as a NEED to the owner/foes with the evidence line above; do not do it in this lane. | director / foes | no |

Recommended order: L1 (sparks back, 1 file) -> L6 (carry 1.0 for shield) + L2 (travel 0.3) -> L3 (card squash)
-> L5 is 03m. Bar for a probe: matrix `pistol|riot_cop`, `Metal spray True`, card x-offset of the cop >= 8 px
at 64 px/m in frames +0..+6 with the crop fixed.

## 4. Unknown (HYPOTHESIS, one probe run)

- That `blocked` is actually emitted in the matrix cell at all: the evidence says `Block False` (sim block,
  `matrix_facts.gd:60,108`: melee BLOCK or shield_robot only, NOT the render `blocked`). A run with a
  `ReactLink.blocked` counter (or `Log`) in the matrix cell would show whether the sparks were swallowed
  (L1's cause) or never emitted (`rig.variant.shield` false: `ReactLink.shielded`, `react_link.gd:171`,
  `CutRig` `:136-138`). The `scores_before_notes.md` "shield spark" lines say it WAS emitted before 03d.

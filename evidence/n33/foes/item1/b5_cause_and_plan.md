# b5 (foes n33, item 1): why every kind fights the same way + the signature plan

Read-only, from the tree at `27358eadc` plus the staged `project/dev/foes_n33/` (no Godot run). Cites
are `file:line` under `project/` unless the path says otherwise. Base numbers: `evidence/n33/foes/item1/base/kinds.md`
and `evidence/n33/foes/item1/base/runs/average-{1,2,3}.result.json`.

## 1. Why FLANK is 0 % and cover is so low

**The main cause: every ranged foe holds a token nearly all the time, and both branches need `not e.token`.**

- Cover: `seek_cover = not e.token and _blind <= blind_limit and draw < e.arch.cover_bias`
  (`features/combat/squad/squad_mind.gd:122`). Flank: `not e.melee() and not e.token and e.arch.flanks
  and pit.holder_centroid() != Vector2.INF and (_blind <= blind_limit and pit.tick >= _return_until)`
  (`squad_mind.gd:142-148`). A token holder always falls through to `elif e.sees: strafing = true`
  (`squad_mind.gd:151-154`). That gives the strafe ring `EnemyBrain.strafe` (`features/combat/ai/enemy_brain.gd:120-126`):
  the radial term is `clampf(dist - ring, -1, 1) * speed_mps` and the side term is only `strafe_mps`. While
  Rivet moves, the radial term dominates, so the probe reads close/back (74-91 %) and only 2-13 % `side`.
- Slots: `shooter_slots = maxi(max_shooters_min, ceili(max_shooters_share * ranged_alive))`
  (`features/combat/ai/enemy_squad.gd:78-81`). The values are share 0.9 and min 3
  (`data/tables/enemies.json:454-455`). `ranged_alive` counts EVERY non-melee member of the wave
  (`enemy_squad.gd:85-89`, called with `EnemySquad.ranged(pit.agents)` at `features/combat/squad/arena_squad.gd:117`),
  so rocket troopers, turrets and the war machine count too, and they take tokens from the same pool.

| ranged alive | slots = max(3, ceil(0.9 n)) | token holders | token-less |
|---|---|---|---|
| 4 | max(3, 4) = 4 | 4 | 0 |
| 6 | max(3, 6) = 6 | 6 | 0 |
| 8 | max(3, 8) = 8 | 8 | 0 |
| 10 | 9 | 9 | 1 |
| 13 (wave 1: 13 patrol_cop) | 12 | 12 | 1 |
| 14 (wave 2: 14 patrol_cop) | 13 | 13 | 1 |

The n32 note holds: under 10 ranged alive there is no cap. Waves 3-4 have 6-9 ranged foes
(contractor + patrol + swat + rocket), so nobody there is token-less.

- **A token release does not leave a gap.** When `token_ticks > hold` and the foe is not in WINDUP/FIRE, it
  drops the token (`enemy_squad.gd:29-31`). In the same loop it falls to `e.waited += 1; if e.sees or
  e.arch.uses_cover: want.append(e)` (`enemy_squad.gd:38-40`), and `_grant_waiters` gives the token back
  in the same call because `shooters < slots` (`enemy_squad.gd:63-65`). `assign` runs before `step`
  (`arena_squad.gd:117` vs `:142`), so `_plan` never sees the foe without its token. The 2.5 s `token_hold_s`
  rotation is a no-op when slots >= ranged.
- **Being blind does not free a token either.** Production sets `a.uses_cover = a.cover_bias > 0.0`
  (`features/combat/ai/enemy_roster.gd:113-114`). That makes patrol_cop (cover_bias 1, row `uses_cover: false`),
  contractor and swat `uses_cover` true, so a blind member still lands in `want`. It loses the token after
  `token_hold_ticks / 3` (`enemy_squad.gd:29`) and gets it straight back.
- **The few ways a foe does lose its token:** `available()` false (`squad_mind.gd:48-54`, applied at `arena_squad.gd:111-114`).
  That covers a stun (Ohm short, robot finish, dent shove), `tick < _return_until` after a peek, and FX areas
  that hold the foe (`arena_squad.gd:103-108`). `h.cooldown <= cap` is always true with own guns:
  `FoeOwnGun.trigger` sets `h.cooldown = w.cooldown_ticks` (`features/combat/squad/foe_own_gun.gd:41`)
  and the cap is the same `cooldown_ticks` (`squad_mind.gd:52-53`).

**Is that the whole cause? Nearly, but other gates would bite once tokens are scarce:**

1. **The peek cycle is never entered.** The "cover, peek, return" machine exists:
   `_update_peek` (`squad_mind.gd:98-114`) starts `_peek = peek_ticks` only `if _peek < 0 and motion == S.COVER`
   (`:106`). It counts down only while `has_shot_at`, drops the token, and sets `_return_until = tick + BLIND_LIMIT`
   (360 ticks, `:111-113`). After that the foe walks back to its hide (`SquadCoverHold.walks_back`, sticky:
   within 3 m, `features/combat/squad/squad_cover_hold.gd:64-65`). A foe only reaches `motion == COVER` while
   token-less, so with 0.9 the peek never starts. That explains patrol_cop's 2 % cover despite `cover_bias 1`:
   it comes from waves 1-2, where 1 of 13-14 cops is token-less.
2. **Blind limit:** `blind_limit = BLIND_LIMIT * lerpf(1.0, 0.25, aggression)` (`squad_mind.gd:121`):
   patrol (aggr 0.5) 225 ticks, contractor/swat (0.7) 171 ticks. A foe blind for longer neither covers nor
   flanks; it routes to Rivet (`:155-156`).
3. **The cover_bias draw:** `draw = hash(Vector2i(id, slot)) / 65536` (`squad_mind.gd:119-120`). With patrol
   and contractor at 1.0, every token-less plan tries cover first. Swat (0.18) tries cover on 18 % of its plan
   slots and goes to the flank branch otherwise. Contractor only flanks when `best_cover` finds nothing
   (`squad_mind.gd:133-141`).
4. **The cover search budget:** `plan_pending = ... and map.cover_searches >= cover_ceiling`
   (`squad_mind.gd:123`), with the ceiling `cover_searches + ceil(n / 12)` (`arena_squad.gd:125-126`). This
   only defers a search; it never denies one.
5. **Few cover spots:** `boxes_near(e.pos, COVER_RADIUS_M = 8)` (`squad_mind.gd:7,134`). A gauntlet segment
   has 2 cover boxes in 30 m (`data/tables/gauntlet.json` segments `cover_high` / `cover_low`), and taken
   spots are excluded (`pit.claims(e)`). Many plans find no spot: patrol (flanks false) then strafes, and
   contractor/swat would flank.
6. **Sticky hold:** `_keeps` (`squad_mind.gd:160-168`) holds a token-less spot until `SquadCoverHold.reason`
   names an event (`squad_cover_hold.gd:37-50`). One of those events is TOKEN, so at 0.9 any hold ends on
   the next grant. Sticky is fine. It just never gets a chance.
7. **The shield escort:** when a shield_robot is raised, `FoeShieldCover.velocity` overrides every
   `uses_cover` foe to `motion = COVER` at a shoulder spot (`features/combat/squad/foe_shield_cover.gd:17-24`).
   That only happens from wave 9 (shield_robot is tier 4).
8. **Probe effects (small):** "cover" counts only within 0.75 m of the goal
   (`project/dev/foes_n33/kind_class.gd:65-67`), so the walk to cover is counted as close/back. Flank ranks
   after tell/fire/cover and needs moving (`kind_class.gd:82-85`). FLANK's 0 % is still a true 0, because
   `motion = FLANK` is never assigned.

Also, riot_cop has `flanks: true`, but the flank branch excludes melee (`squad_mind.gd:143`), so that row
field is dead in the squad path.

## 2. robot_gunner: what drives its shots, and why 0 % tell and 0 % fire

- Its row is a production row (no `explicit_spawn`), with `weapon: cannon` and `production_weapon: assault-rifle`
  (`data/tables/enemies.json` row `robot_gunner`). `ArenaSquad.spawn_member` gives it `h.weapon = a.production_weapon`
  (`arena_squad.gd:48`). In `_ranged` it skips `FoeAttacks.trigger` (that path is explicit-only,
  `arena_squad.gd:177-178`) and fires through `FoeOwnGun.trigger` (`arena_squad.gd:189`).
  `FoeOwnGun.carries` is true because `squad.own_weapons: true` (`enemies.json` squad) and
  `h.weapon == production_weapon` (`foe_own_gun.gd:12-16`). So it fires its own `cannon` row: burst 1,
  `cooldown_s 2.2`, `speed_mps 11`, `round: large`, at the squad's `own_weapon_damage.cannon = 8`
  (`foe_own_gun.gd:35`), not the row's 32. The `assault-rifle` id is used only for the rig and the dropped gun.
- Its cadence is gated by token + `has_shot_at` (sight and `attack_m 18`) + `gaits.may_fire` (FIGHT mode and
  settled, `features/combat/squad/foe_gait.gd:41-42`) + sight (`arena_squad.gd:179-180`). The ceiling is
  1 / (132 + 1 ticks), about 0.45/s. The measured 0.22/s is the TRAVEL time and blind time on top of that.
- **There is no tell.** `FoeOwnGun.trigger` arms `burst_left = 1` one tick before the round (`foe_own_gun.gd:40-42`).
  `_ranged` marks that one tick `WINDUP` (`arena_squad.gd:194-195`), and the round tick is `FIRE` with
  `shot_tick` set (`:190-193`). Each release is therefore 1 tell tick + 1 fire tick. At 0.22 releases/s that is
  0.22 / 60 = 0.37 % of alive ticks each, which rounds to 0 %. The probe reads correctly: the gunner really
  has no tell window. Patrol_cop's 0 % tell has the same cause: 1 WINDUP tick per burst.
- `telegraph_s: 0.9` is parsed (`enemy_roster.gd:213`) but `telegraph_ticks` is only read by the dev pit
  (`enemy_brain.gd:81`), melee (`features/combat/squad/foe_attacks.gd:71`), FoeRocket (`foe_rocket.gd:54`),
  FoeShield (`foe_shield.gd:48`), FoeTurret (`foe_turret.gd:30`) and FoeWalker (`foe_walker.gd:56,59`).
  It is never read on the production ranged path.
- **Plant, charge and glow are not implemented.** The grep for `plant|charge|glow|gunner` finds no gameplay
  code for the robot gunner:
  - `_planted` in `features/combat/squad/foe_gunner_card_view.gd:12-66` is a rig drawing freeze.
  - `features/combat/weapons/enemy_gunner.gd` is the gunplay lane's dodge-drill gunner (REST/TELL/VOLLEY),
    which is not wired to the squad.
  - `GuardTell` (`features/combat/weapons/guard_tell.gd`) runs only for station guards through `CombatArena`
    line 227, not for squad members.

  The only "stop" the gunner has is the FIGHT gait: it walks at 0.45 x 2.2 = 1 m/s while firing
  (`foe_gait.gd:45-47`). Its row doc describes a fight that was never built.
- What the probe should add (optional): count the `h.burst_left > 0` WINDUP tick separately as `arm`. It is
  not a tell. Leave `tell` meaning a readable window of 6 ticks or more, so a 1-tick arm is not mistaken for one.

## 3. Levers that already exist, per kind

| kind | in gauntlet | path | row levers already live | kind-specific code |
|---|---|---|---|---|
| patrol_cop | waves 1+ (13-14 alone in waves 1-2) | SquadMind + FoeOwnGun pistol (burst 2 / 0.25 s / cd 1.6, dmg 1.2) | cover_bias 1 (so uses_cover true), peek_s 0.8, preferred_m 9, aggression 0.5, morale 0.5 (flee 13 %), strafe_mps 1.6, danger_m 4, fight_speed_k | the peek cycle (`squad_mind.gd:98-114`, dormant), SquadCoverHold sticky, FoeGait |
| contractor | waves 3+ | same, rifle (burst 3 / 0.1 s / cd 1.8, dmg 1.2) | cover_bias 1, flanks, peek_s 1.25, strafe 2.4, preferred 9.5 | none of its own; flank branch (dormant), FoeShieldCover escort |
| swat | waves 3+ | same, rifle | cover_bias 0.18, flanks, peek_s 1, preferred 12, attack_m 20 | none of its own; flank (dormant) |
| riot_cop | waves 3+ | SquadMind melee + FoeAttacks.swing baton (tell 0.55 s, `production_damage` 2.4) | aggression 0.9 ring, max_melee 2 token, `shield_front_mult 0.2` | **front plate is NOT live**: `FoeArmor.k` returns 1.0 for any non-`explicit_spawn` row (`features/combat/squad/foe_armor.gd:53-54`); `flanks` dead (melee) |
| robot_thug | waves 6+ | melee + claw (tell 0.8 s, lunge 3 m at 9 m/s, dmg 3.6) | stagger_s 0 (already no hit stagger in the squad path; only Ohm / finish / dent stuns write `stun_until`), turn 150, speed 2.4, strafe 0.8 | FoeThugCardView only (view) |
| robot_gunner | waves 6+ | FoeOwnGun cannon (dmg 8) | telegraph_s 0.9 (unused), turn 200, fight_speed_k 0.45 | none |
| rocket_trooper | waves 3+ (in every seed's waves 3-4) | FoeRocket (explicit): kneel, tell 0.8 s, lock, `relocate_after_shots 2`, orbit lead, ≤ max_shooters (2) rockets live | preferred 14, MIN_RANGE_M, splash | FoeRocket, FoeRocketFlight, RocketLead |
| shield_robot | waves 9+ | FoeShield: head-on walk, tell + lunge shove (dmg 28) | shield_arc 170, front 0.2 (live: explicit) | FoeShield, FoeShieldCover (rifles take its shoulders) |
| sentry_turret | waves 6+ | FoeTurret, pinned | arc 120, front 0.25 | FoeTurret, FoeMounts |
| war_machine | wave 5 boss | FoeWalker shell + stomp | rear_mult 1.5, alt tell | FoeWalker, TonnageCrack |
| appliance_warden | **never** (`data/tables/gauntlet.json:20-22` `roster_exclude`) | explicit; shove pole (reach 2.2, `production_damage` 2.4) | row doc: "Human appliance catcher. The pole holds Rivet off at its tip." | FoeWardenCardView (view) |
| sergeant_mulroney | **never** (same exclude) | explicit; shotgun 8 pellets | row doc: "Human squad commander. Fires his shotgun from behind the shield line in the prologue." | prologue only |

The gauntlet takes the tier from each row's own `tier` field. `tier_map` is only the fallback
(`features/gauntlet/gauntlet_composer.gd:39-41`). Unlocks are `[1, 3, 6, 9, 5]` and the budget is 180 + 16 x wave,
so waves 1-2 are only patrol_cop, and riot/swat/contractor/rocket start at wave 3. Shared flags today:
`--foe-moves`, `--foe-fire`, `--foe-cover`, `--foe-shooters`, `--foe-gun-damage` (`boot/launch_args.gd:146-150`).

## 4. The signature plan

### Common frame (lands with the first signature, about 10 minutes of that call)

- New `features/combat/squad/foe_sig.gd` (`class_name FoeSig`, about 60 lines):
  - `const FLAG = "--foe-sig"`.
  - `static func on(roster: EnemyRoster, id: StringName) -> bool`. The flag wins; otherwise the data value
    `squad.signature` applies, with the same pattern as `SquadCoverHold.sticky` (`squad_cover_hold.gd:31-33`).
    It accepts `none`, `all`, or `a+b` (split on `+`).
  - `static func make(arch) -> FoeSig`, which returns the kind's subclass or null.
  - Virtual methods, all with ≤ 5 params:
    - `velocity(mind, pit, map) -> Vector2` (INF = no override)
    - `may_fire(mind, tick) -> bool` (true = no veto)
    - `turn_cap(mind) -> float` (`-1` = row)
- Add `"--foe-sig"` to `KNOWN_FLAGS` (`boot/launch_args.gd:146-150`, a `# n33 foes` comment).
- Data:
  - `squad.signature`: string, default `"none"` until the evidence call flips it.
  - An optional `signature` object per archetype row. Parse it in a new `foe_sig_row.gd` (`FoeSigRow.from_row(t, row)`),
    because `enemy_roster.gd` is already 244 lines. That costs +2 lines in `_read_foe` (`enemy_roster.gd:226`)
    and +1 `var sig: FoeSigRow` in Archetype.
  - The schema (`data/schemas/enemies.schema.json`, `additionalProperties: false` on rows and squad) needs:

```json
"signature": {
  "type": "object", "additionalProperties": false, "required": ["kind"],
  "properties": {
    "kind": {"enum": ["peek", "pair", "wall", "charge", "plant", "screen", "still"]},
    "peek_out_m": {"type": "number", "minimum": 0, "maximum": 3},
    "hide_s": {"type": "number", "minimum": 0, "maximum": 5},
    "swap_s": {"type": "number", "minimum": 0.5, "maximum": 8},
    "wall_gap_m": {"type": "number", "minimum": 0.6, "maximum": 3},
    "plant_s": {"type": "number", "minimum": 0, "maximum": 5},
    "planted_turn_deg_s": {"type": "number", "minimum": 0, "maximum": 720},
    "side_step_m": {"type": "number", "minimum": 0, "maximum": 6},
    "still_s": {"type": "number", "minimum": 0, "maximum": 3},
    "still_mps": {"type": "number", "minimum": 0, "maximum": 3}
  }
}
```

  Add `"signature": {"enum": ["none", "all"], "type": "string"}` under squad as well. The `kind+kind` form is
  only a flag value; the data default is `none` or `all`.
- Hooks, each 2-4 lines:
  - `SquadMind._init` gets `sig = FoeSig.make(arch) if FoeSig.on(...) else null`.
  - `SquadMind.velocity` runs after the PANIC block and `_update_peek` (`squad_mind.gd:77`):
    `if sig != null: var v := sig.velocity(self, pit, map); if v.is_finite(): return v`.
  - `ArenaSquad._ranged` (`arena_squad.gd:179`) adds `and (mind.sig == null or mind.sig.may_fire(mind, pit.tick))`
    to `ready`.

  SquadMind goes from 219 to about 226 lines and ArenaSquad from 198 to about 200. Determinism: there is no
  RNG. Pairing and sides come from `e.id` parity / `hash(Vector2i(id, slot))`, the same as `_plan`.
- `--foe-sig=none` must be bit-identical to today. Check it with the existing gauntlet parity method
  (`tools/gauntlet/kinds.mjs` parity run, as in `evidence/n33/foes/item1/parity`).

### The signatures, ordered by player feel per line of code

| # | kind | signature (smallest change) | insertion point | new row data | size |
|---|---|---|---|---|---|
| 1 | robot_gunner | **plant**: on arming a shot, stand still for `plant_s` (tell = `WINDUP` state for those ticks, so the existing aim/tell views and the probe see it). Fire a long burst at the end (`burst` 3 on a new `heavy_cannon` weapon row, or keep `cannon` and set burst in the sig). While planted, cap the turn to `planted_turn_deg_s`. After the burst, side-step `side_step_m` perpendicular to Rivet (sign by `id` parity, flipped each plant), then plant again | `foe_sig_plant.gd` (about 90 lines): `velocity` returns ZERO while planted and the side-step target after; `may_fire` holds the round until `plant_s` has elapsed since arm. Arm detection: `h.burst_left > 0` at `arena_squad.gd:194`. Turn cap: the facing step in `gaits.steer` / `EnemyMotor.steer` gets a `cap` from `sig.turn_cap` | `"signature": {"kind": "plant", "plant_s": 0.9, "planted_turn_deg_s": 60, "side_step_m": 3}` (plant_s reuses telegraph_s 0.9) | 35-40 min |
| 2 | robot_thug | **charge**: never strafe and never ring. Velocity is always `dir_to(rivet) * speed_mps` (route when blind), including token-less. With no melee token it still closes to `attack_m` and stands there, so the claw arrives when a token frees. Ignore `EnemyMotor.separation` toward Rivet (keep the lateral part only). It already has no hit-stagger (`stagger_s 0`); the finish/dent stuns stay (they are Rivet's moves) | `foe_sig_charge.gd` (about 40 lines) via the `velocity` hook | `"signature": {"kind": "charge"}` | 25 min |
| 3 | patrol_cop | **peek**: a token holder also takes cover. With the sig, `seek_cover` drops its `not e.token` term (`squad_mind.gd:122`), which also enters the dormant peek cycle (`:106`). Because the hide spot blocks sight (`EnemySenses.cover_spot`/`covers`, `features/combat/ai/enemy_senses.gd:35-66`), the sig adds a **peek spot**: hide + `away.orthogonal() * sign * (box half-extent + radius + peek_out_m)`, accepted only if `map.sight_line(peek, rivet)`. Cycle: HIDE (gun cooling, ≥ `hide_s`) → step to PEEK (FIGHT gait, settle, one burst) → back to HIDE. No cover within 8 m → today's strafe | `foe_sig_peek.gd` (about 110 lines). `velocity` hook: COVER motion with `_hide`/`_hold` kept. `may_fire` true only at the peek spot. SquadMind needs read access to `_hide` (make it public or add a getter: +3 lines) | `"signature": {"kind": "peek", "peek_out_m": 0.9, "hide_s": 1.2}` (peek_s already 0.8) | 35-40 min |
| 4 | contractor | Its row reads as a professional rifleman: cover_bias 1, flanks, the fastest strafe (2.4), long peek 1.25. Signature: **peek + flank on reload**. It uses the same peek cycle as patrol, but when no peek spot has a line (or after 2 peeks from one box), it takes the flank spot (`EnemyBrain.flank_spot`) as its next cover, so it never strafes the ring | reuses `foe_sig_peek.gd` with a `flank_after` field (+15 lines) | `"signature": {"kind": "peek", "peek_out_m": 0.9, "hide_s": 1.0, "flank_after": 2}` (add `flank_after` integer 0-5 to the schema) | 25 min after #3 |
| 5 | riot_cop | **wall**: (a) make the front plate live in the gauntlet: `FoeArmor.k` (`foe_armor.gd:53`) accepts `arch.explicit_spawn or (arch.sig != null and arch.sig.front_plate)`, so `shield_front_mult 0.2` blocks from the front and the rear is open. (b) Line up: riot cops sorted by id take slots on a line perpendicular to Rivet at `wall_gap_m` spacing, centred on their centroid. Each walks to its slot at the slowest member's pace and faces Rivet; the line advances together (slot line distance = min over members − step). The token holder still swings (FoeAttacks.swing unchanged). The builder must check how a 0.2 plate interacts with a 1-hit human: `MeleeLethal.damage_scale` (`features/player/melee_lethal.gd:93-99`) and the shot kill path. A plate that only scales damage may still kill a 1-hp body | `foe_sig_wall.gd` (about 90 lines): `velocity` hook plus a static `slots(pit)` computed once per tick in `ArenaSquad.assign` (+2 lines) | `"signature": {"kind": "wall", "wall_gap_m": 1.1}` | 40 min (the plate half alone: 15 min) |
| 6 | swat | **pair**: pair members by id order (0-1, 2-3, ...; an odd one is solo). One member is the suppressor: it keeps the token, holds position and fires. The other is the mover: no fire (`may_fire` false) and walks to `flank_spot`. Roles swap every `swap_s` or when the mover arrives. This needs the token-less branch to be reachable, so the sig drives motion directly through the `velocity` hook and does not depend on `e.token` | `foe_sig_pair.gd` (about 100 lines); partner lookup via `pit.agents` by id, swap clock from `pit.tick / swap_ticks + pair index` (deterministic) | `"signature": {"kind": "pair", "swap_s": 2.5}` | 40 min |
| 7 | rocket_trooper | **still**: the fire condition at `foe_rocket.gd:52` adds `rivet_still_ticks >= still_s`, where still = `pit.rivet_vel.length() < still_mps`. The counter lives in the sig and is updated each step. With a moving Rivet it keeps its kneel and tracks but holds the tell. A still Rivet gets a shorter tell (0.8 → 0.5 s) | `foe_sig_still.gd` (about 40 lines). Hook in `FoeRocket.step` (+2 lines; foe_rocket.gd is 169 lines) | `"signature": {"kind": "still", "still_s": 0.6, "still_mps": 0.5}` | 25 min |
| 8 | shield_robot | **screen**: the FoeShield walk target becomes the point on the segment from the nearest ranged ally to Rivet, 1.5 m in front of the ally (facing Rivet). When there is no ranged ally, it keeps today's head-on approach. The lunge is unchanged | `FoeShield.step` walk at `foe_shield.gd:29-34` (+4 lines calling `FoeSigScreen.target(e, pit)`); `foe_sig_screen.gd` (about 40 lines) | `"signature": {"kind": "screen"}` | 25 min, but it only shows from wave 9 (tier 4) |
| - | appliance_warden, sergeant_mulroney | none: both are in `roster_exclude` (`gauntlet.json:20-22`), so the gauntlet never spawns them. Their rows: warden = "Human appliance catcher. The pole holds Rivet off at its tip." (shove, reach 2.2, knockback); Mulroney = "Fires his shotgun from behind the shield line in the prologue." (shotgun, cover_bias 1, uses_cover). Mulroney's row already describes the `screen` + escort pairing; if the prologue wants it, it is the shield_robot sig plus FoeShieldCover as today | - | - | 0 |

How the ranking was decided: the gunner (1) and thug (2) are the most visibly "wrong" today and are fully
local. The patrol peek (3) changes waves 1-2, which every run plays, and unlocks contractor (4) cheaply. The
wall (5) and pair (6) are group behaviours with more code. The rocket (7) and screen (8) refine fights that
are already distinct.

A related lever that is not a signature: `--foe-shooters=0.5:3` (`features/combat/ai/squad_fire_flags.gd:13-19`)
alone would revive cover/flank/peek for every ranged kind (4 → 3, 6 → 3, 8 → 4 holders), but it would make
them all do the same thing again. The signatures above deliberately do not depend on token scarcity.

## 5. What each signature does to waves 1-4

Base damage taken in waves 1-4 (average bot, `runs/average-N.result.json` waves[0..3].damage_taken):

| seed | w1 | w2 | w3 | w4 | sum |
|---|---|---|---|---|---|
| 1 | 13.2 | 2.4 | 35.4 | 21.2 | 72.2 |
| 2 | 7.2 | 3.6 | 11.4 | 7.2 | 29.4 |
| 3 | 7.2 | 8.4 | 8.4 | 2.4 | 26.4 |

The mean is 42.7 and the guard rail (+15 %) is **≤ 49.1**. With 3 seeds the per-seed spread (26-72) is far
wider than ±15 %, so the gate needs at least 10 paired seeds (the same seeds with `--foe-sig=none` vs `=<kind>`).
Waves 1-4 contain patrol, contractor, swat, riot and **rocket_trooper** (in every seed's waves 3-4, at 48.6
dmg/min the largest per-minute source in `kinds.md`). Thug, gunner and shield never reach waves 1-4, so
signatures 1, 2 and 8 cannot move the guard rail. Measure them on waves 6-9 instead.

| sig | waves 1-4 effect | direction |
|---|---|---|
| plant (gunner) | none (wave 6+). Later waves: fewer but larger bursts with a 0.9 s tell, a planted target | 0 in 1-4; later probably lower (readable) unless the burst is too big |
| charge (thug) | none (wave 6+) | 0 in 1-4; later higher (no orbit delay) |
| peek (patrol) | waves 1-2. Fire only from peek spots after a hide: fewer rounds per cop per second, but each cop is harder to hit (the hide blocks sight) and lives longer | **lower** damage per second, longer waves; net probably lower or flat. Watch the 15 s `target_wave_s` |
| peek+flank (contractor) | waves 3-4 (1-4 per wave). A flank opens a second line of fire | slightly **higher** |
| wall (riot) | waves 3-4 (1-5 per wave). A live front plate makes riot cops much harder to kill head-on and keeps them alive longer, but a slow shared advance delays the baton | **higher** if the plate lands without the slower walk; keep the advance at the slowest member's full speed |
| pair (swat) | waves 3-4 (1-4 per wave). Half the swat stop firing at any time (the mover) | **lower** fire, plus the flank angle; probably flat to lower |
| still (rocket) | waves 3-4 (1-5 per wave), the largest base source. A moving bot is rarely fired at | **lower**, possibly a lot. The average bot's still time decides it; guard the other side (waves too easy) by checking that rocket releases/s do not fall below about half the base 0.20 |
| screen (shield) | none (wave 9+) | 0 in 1-4 |

For the default decision after evidence: patrol peek + swat pair + rocket still lower damage in waves 1-4, and
contractor flank + riot wall raise it. Turned on together they roughly offset, which is why `--foe-sig=all`
needs its own paired run against the +15 % guard rail, not only the per-kind runs.

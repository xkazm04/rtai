# n33 fight 03w-cause: why the assault rifle moves nobody (read only, no Godot)

Branch `n33-fight`, read at `8909fe190`. The capture under study is `after-03n` (`after-03n/table.md` rows 9-20, compared
with the gatling at 59-68 and the pistol at 110). Paths below are under `project/` unless they start with `evidence/`.

## Short answer

Rivet's picked-up rifle has **no WeaponSpec**, so its round never takes the table-gun branch of the shot step.
`ArenaProjectiles.step_shots` sends a round to `FightAreas.land` only when `s.spec != null and arena.areas != null`
(`features/combat/arena_projectiles.gd:13,26-27`). The rifle round takes the bare branch instead (`:28-31`): `arena.damage`
plus `arena.struck.emit`. That branch never calls `FightAreas._strike` (`features/combat/weapons/fight_areas.gd:143-165`).
So `FightShove.land` (`fight_shove.gd:31-59`) never runs, there is no recoil and no 6-tick hold, and the matrix reads knockback
0 and stagger 0. In the matrix take `arena.areas` is still **null** too. Only `rivet_fire`'s GunHand branch creates it
(`features/combat/combat_arena.gd:120-123`), so every reading that hangs off `areas` is empty for the rifle.

The hit-feel table already has a shove for the rifle: `shove_mps: 1.5` on the `assault_rifle` row
(`data/tables/hit_feel.json:221-224`, added in `c7b37ed82` 03d), and the loader adds the hyphen alias for it
(`features/combat/hit_feel/hit_feel.gd:60`). Nothing ever reads that value for this weapon, because the only reader is
`FightShove.land` (`fight_shove.gd:43`). The row's doc says "The picked-up rifle gives a light 1.5 m/s shove". That is false today.

## 1. The hit path, trigger to victim

1. **Who fires it**: Rivet, in the gauntlet street. `MatrixTake.start` drops a rifle at his feet and interacts
   (`dev/fight_n33/matrix/matrix_take.gd:50-53`). `RivetCarry.take` -> `select`: the id is not a `weapons.json` gun, so
   `arena.gun = null`, `rivet.weapon = &"assault-rifle"` (`features/player/rivet_carry.gd:123-153`). The wheel's sync keeps
   it null: `carry.hand_for(RIFLE)` returns no hand (`features/player/rivet_wheel.gd:130`, `rivet_carry.gd:177-178`). Quest 1's
   `StageGuns.sync` nulls it the same way (`boot/collect_call/stage_guns.gd:32-36`).
2. **Trigger**: `CollectCallStage` -> `GauntletCombat.rivet_fire` (tags the round, `features/gauntlet/gauntlet_combat.gd:73-79`)
   -> `CombatArena.rivet_fire`. `gun == null`, so it skips the GunHand branch (`combat_arena.gd:120-129`, where
   `areas` would be made). It takes the combat.json branch instead: `Shot.fire(rivet, facing, tuning.weapon(...))`
   (`combat_arena.gd:130-140`; `Shot.fire` sets no `spec`, `shot.gd:32-42`). The magazine runs dry into Gloria (`:136-139`).
3. **Flight and contact**: `ArenaProjectiles.step_shots`. `lands` is false (`arena_projectiles.gd:13`), so the round goes to
   `arena.damage(victim, s.damage, ...)` and `struck.emit(victim, dir, lethal, &"assault-rifle")` (`:28-31`).
4. **Damage**: `CombatArena.damage`, the shared chokepoint (`combat_arena.gd:177-195`). This part is the same as the gatling.

Where it differs from the gatling and the pistol (both are `weapons.json` guns: GunHand -> `Shot.spec` set -> `FightAreas.land`):

| step | gatling / pistol | assault rifle |
|---|---|---|
| FightAreas | `land` -> `_strike` (`fight_areas.gd:61-64,143-165`); `areas` made at the first shot (`combat_arena.gd:121-123`) | never reached; `areas == null` in the matrix take |
| `fight_shove.gd` | `land` gives speed `knockback_mps x knock_scale x shove_scale`, then `_hold` (`:42-59,62-70`). Pistol 1.5 m/s light = 0.1998 m, 6 ticks; gatling 2.5 x 0.56 = 0.1865 m, `shove_ticks` 6 | never called. `shove_mps` 1.5 in hit_feel is dead data |
| HitLink (camera/feel) | class from spec, `knock_mps` from spec; returns early when FightShove already moves the body (`features/combat/hit_feel/hit_link.gd:76-94`) | spec null: class `light`, `knock_mps` 0 (`:77-81`), so the legacy push (`:95`) is zero as well |
| ReactLink (drawn reaction) | `_on_struck` -> `hit_class_of` from spec (`features/combat/react/react_link.gd:74-80,286-299`) | **the same path**: `struck` carries the rifle, so its class falls back to `light` (`:79-80`), the same class as the pistol. The riot cop's card block treats the rifle as a round (`riot_card_shield.gd:14-19`). `state_family` is empty because `areas` is null (`react_link.gd:186-187`), so there is no held state |
| war-machine bolts | `ShockArcsView` draws arcs where `StunCrowd.electric` holds (`features/combat/react/shock_arcs_view.gd:98-101`, `stun_crowd.gd:18-19`: `stun_ticks > 0` past `hold_look_until`). For a bullet, the only stun source is `FightShove._hold` (`fight_shove.gd:62-70`, incl. the war machine's `mind.stun_until` `:68-70`) | `_draw` returns at once because `arena.areas == null` (`shock_arcs_view.gd:75`). Even with areas there would be no stun, because no hold is set |
| view stand-ins | WeaponFxArt / GunFx (spec rows) | BareGunFx and BareGunTrail draw it **because** `spec == null` (`boot/collect_call/view/bare_gun_fx.gd:48`); `fx_view.gd:264` |

So the drawn reaction already gets the rifle hit. The missing parts are sim parts: the recoil, the hold, and the area state.
The matrix measures those from sim state (`dev/fight_n33/matrix/matrix_facts.gd:102-110,129`).

## 2. The hyphen

`assault-rifle` is a **combat.json id**, from quest collect-call's original tuning. That table predates `weapons.json` (lane
gunplay), and its weapon keys are kebab-case: `gloria`, `robo-tazer`, `assault-rifle` (`data/tables/combat.json:15,85`).
The schema requires the key (`data/schemas/combat.schema.json:390,516`). The contractors fire the same id:
`CombatArena.spawn_guard` (`combat_arena.gd:76`), `enemies.json` `production_weapon` (`:26,59,94,...`), and the enum and
default at `data/schemas/enemies.schema.json:158-161`. The hyphenated id also appears in `quest_rules.json:29`,
`held_classes.json:70`, `rivet_arsenal.json:82`, `arena.json:131`, `RivetCarry.RIFLE` (`rivet_carry.gd:12`) and
`dev/gauntlet/pressure_take.gd:22`.

- `weapons.json`: **absent** (the ids are pistol, machine_pistol, flamethrower, rocket_launcher, electro_gun, molotov,
  gloria, plasma_rifle, hand_cannon, ray_gun, homing_shard, mini_nuke, gatling, shotgun).
- `combat.json`: present, `weapons["assault-rifle"]` (`:85-95`; damage 1, burst 4, magazine 30).
- `hit_feel.json`: present as snake `assault_rifle` (`:221`). The loader maps it to the hyphen (`hit_feel.gd:60`), and
  `tests/unit/test_feel_quest_rifle.gd:7` covers that mapping.
- The art uses snake `assault_rifle` (`weapon_art.json:754`, through `WeaponArtKey`).

A rename would cross every lane listed above and move quest 1's replay. It is not needed for the fix.

## 3. Levers, smallest first

**L0 (fight, data only, no effect on its own).** Correct the `hit_feel.json` rifle row's doc ("gives a light 1.5 m/s
shove" is not true until L1 lands). No digest moves.

**L1 (recommended; NEED director: `arena_projectiles.gd` and `fight_shove.gd` are not fight's).** Route the spec-less
**Rivet** round through the same FightShove as the table guns, without giving the Shot a spec:
- `features/combat/arena_projectiles.gd:28-31`, the `elif victim != null:` branch. Keep `hp` before `arena.damage`.
  After it, if `s.from_rivet and victim.alive() and victim.hp < before`, call
  `PlayerShock.areas_of(arena).shove.land(arena, victim, FightShove.bare_spec(s.weapon), arena.hit_dir, false)`.
  Only then emit `struck`, the same order as `_strike` (`fight_areas.gd:161-165`). `PlayerShock.areas_of` already exists
  (`features/player/player_shock.gd:155-160`; hp_scale 0.01 when no gun).
- `features/combat/weapons/fight_shove.gd`: a new static `bare_spec(id) -> WeaponSpec` (`kind` BULLET, `hit_class` light,
  `knockback_mps` 0, `stun_ticks` 0, `id` = the round's weapon). `land` then takes speed from the existing hit_feel row,
  `weapon_num("assault-rifle", "shove_mps")` = 1.5 (`:43`), and ticks from `stagger_ticks(light)` = 6 (`:56-58`). It is the
  pistol's exact recipe. `--hit-shove=off` still gives the before (`:12-14,32`).
- With this, the same class reads the same everywhere: the same FightShove, the same hold, the same `state_family`, and the
  same ShockArcsView input as the pistol and gatling. The rifle's own draw and audio stand-ins stay untouched (they key on
  `spec == null`).
- Digests that move: any replay where Rivet's rifle round lands on a **surviving** hostile. Once `areas` exists,
  `CombatArena.write_state` writes its state (`combat_arena.gd:211-212`), and the recoil changes positions. Quest 1's
  contractors die to one rifle round (1 hp, damage 1), so they skip the shove, but a robot or boss that survives a hit moves.
  Expect `tests/scenarios/scenario_quest1_*` digests, `scenario_moves_street`, `scenario_enemy_waves` /
  `scenario_gunplay_fight` and any `--replay` log with a rifle pickup to need checking. Expect unit movement in
  `test_stage_guns`, `test_rivet_wheel*` and `test_gauntlet_*` only where they assert positions. New unit test: a Rivet
  rifle round on a living 8-hp hostile leaves `areas.shove.moving(id)` true and a 6-tick hold.

**L1b (larger, not recommended).** Give the rifle Shot a WeaponSpec at `combat_arena.gd:134`, so it goes through
`FightAreas.land`. That flips every `spec == null` view and audio branch the rifle relies on (`bare_gun_fx.gd:48`,
`weapon_fx_art.gd:65`, `gun_fx_rounds.gd:13`, `fx_view.gd:264`, `stage_audio.gd:74,90`, `arena_dodges.gd:24`).

**L2 (not viable as "one data row").** A `weapons.json` row would make the rifle a GunHand gun. `RivetCarry.select`
(`rivet_carry.gd:141-146`) and `StageGuns.sync` (`stage_guns.gd:32-34`) would then retire combat.json's magazine-to-Gloria
path, and the row would join WeaponTable's playable list (`weapon_table.gd:71-75`: wheel, rack, bonuses). The id would also
have to be the hyphen. That needs an owner/director call.

**React-side hook: cannot meet the bar.** ReactLink already receives the rifle hit (above). The matrix's knockback and
stagger are **sim** readings (`matrix_facts.gd:102-110,129`). ReactLink acts in the view (`apply(rigs)`), and moving the sim
from the view would break replay determinism (SIM-05). A react-side hook could add only a drawn flinch, which the rifle
already gets through class `light`.

Not traced: the rifle's kills are all `generic` with 0 signature (`after-03n/table.md:9-12`), against the pistol's
`snap pistol_snap`. That is a `kills/**` (fight) question for a separate brief.

## 4. Bars for the fix (matrix cells, 64 px/m)

- `assault-rifle/{patrol_cop,swat,contractor,rocket_trooper}`: knockback **0.20 m +-0.01**, stagger **6**. L1 predicts the
  pistol's 0.1998 / 6 exactly (`table.md:110`); the gatling's is 0.1865 / 6. Plus the drawn flinch, unchanged.
- `assault-rifle/riot_cop`: the same 0.20 m sim shove, with the white block spark kept. The drawn block cell is 03v's
  separate gap.
- `assault-rifle/war_machine`: the gatling's row as the reference (`table.md:68`: 0.04476 m, 7). Under L1 the rifle's
  1.5 m/s x mass 0.24 should land near it. `shield_robot` near 0.08, `sentry_turret` 0 (mass 0, `hit_feel.json` shove
  `mass_scale`).
- **Bolts on the war machine: a caution on the bar.** L1 gives the rifle the same ShockArcsView input as the gatling, so
  whatever the gatling draws there, the rifle will draw too. But the 03n scorer called the gatling's yellow bolts on the war
  machine "wrong for bullets" (`evidence/n33-fight/03-matrix/scores_after-03n_notes.md:35`). Suggested bar: "the rifle reads
  as the gatling does on the war machine". Treat a bullet drawing electric bolts as its own ticket. This read did not pin
  the exact tick where `StunCrowd.electric` turns true after a single bullet hold.
- `--hit-shove=off` must reproduce `after-03n`'s rifle rows (0 / 0).

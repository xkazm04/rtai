# Area 07 vehicles-city: week plan, 2026-12-02 to 2026-12-08

Planner: area lead 07 (read-only analysis of main `28ab137b1`, 2026-12-01; re-checked against `int-n36`
`502fba491`, the 11 n36 lanes expected on main before Day 1). Executed by builder lanes in their own
worktrees; the director merges, gates and runs the owner's verdict pages. Every claim below cites the code or
evidence it rests on. "Derived" figures are computed from committed constants, not measured; "measured"
figures name their evidence file.

## 1. Summary

The vehicle and city code is solid underneath (a tested arcade handling model, a deterministic 256-chunk
city with a golden hash list, parity-gated native traffic), but **vehicles do not exist for combat, and the
owner cannot drive in any mode he plays**. The week turns cars into fight objects first, then puts Rivet in
the driver's seat where he fights, then makes driving feel measurable and choosable, and gives the city
fight spaces that quests can use. Four outcomes, in order of value:

1. **Cars become combat objects: cover, damage, a fused explosion, chain reactions and burning wrecks that
   stay as cover** (VC-02..VC-06). Today a round passes through every car (only `ArenaWalls` boxes stop
   shots: `project/features/arena/arena_dodges.gd:18-33`), no weapon can hurt one (`VehicleDamage` converts
   only collision speed into damage: `project/features/vehicles/vehicle_damage.gd:32-53`), a wreck's
   "explosion" is an FX cue with no damage (`project/features/vehicles/vehicle_cues.gd:54-55`), its fire kills
   only city-sim pedestrians within 1.2 m (`project/features/vehicles/vehicle_contacts.gd:14-17,123-136`), and
   the wreck pops after 45 s (`project/data/tables/vehicle_handling.json:9`,
   `project/features/vehicles/vehicle_service.gd:184-190`). The owner asked for exactly this ("cars as cover,
   wrecks and explosions in fights"), and every building block exists: the shot cull, `FightAreas` blasts and
   fire patches (`project/features/combat/weapons/fight_areas.gd:44,75,121`), the one damage chokepoint
   (`project/features/combat/combat_arena.gd:179-191`), Dent's car bomb as the precedent
   (`project/features/souls/dent_stage.gd:190-204`), and the corpse `DecayLedger`
   (`project/features/combat/decay/decay_ledger.gd:1-8`).
2. **Rivet drives where he fights: enter with key 1, ram, take fire, bail out of a burning car** (VC-07, VC-08,
   VC-11). The owner decided "1 beside a car enters and drives it" (`docs/decisions.md:1518,1523,1540`); a
   unit test proves it on a bare `VehicleWorld` (`project/tests/unit/test_ghost_number_keys.gd:107-125`). But
   every combat stage hands its cars an `ArenaCars` world whose `player_pos()` is `NOWHERE`
   (`project/features/arena/arena_cars.gd:7-11,89-90`), quest 1 ships zero cars (`ghost_cars: []` in
   `project/data/tables/collect_call_city.json`, `docs/decisions.md:637`) and zero traffic
   (`project/boot/collect_call/quest1_session.gd:11-13,148`), the gauntlet street has no cars
   (`project/features/gauntlet/gauntlet_session.gd:3-4`), and `StagePilot` logs the car key as a stub
   (`project/boot/collect_call/stage_pilot.gd:8,106-108`). The decided key does nothing anywhere the owner plays.
3. **Driving feel made measurable, then chosen by the owner** (VC-09, VC-10, VC-18). The in-car camera zooms
   *in* to 48 px/m (on foot is 32) with a 7 m lead cap (`project/data/tables/camera.json:35-38`,
   `project/core/render/camera_rig.gd:126-140`): derived, at 28 m/s in the shipped `combo` view at 1920x1080
   that is 0.96 s of road ahead east-west and 0.68 s north-south. The grip cap (`GRIP_YAW` 0.85,
   `project/features/vehicles/vehicle_body.gd:20,143-147`) gives a derived 51 m turn radius at top speed in a
   city of 64 m blocks. Steering is car-relative only. No instrument measures any of it. We add the
   instruments (road-ahead seconds, a deterministic drive course), two or three filmed settings per knob,
   and a place to drive from the test-mode menu.
4. **City geometry that fights and reads** (VC-15, VC-12, VC-13, VC-14). In quest 1 rounds cross buildings,
   props and parked cars: only `ArenaStage` culls shots (`project/features/arena/arena_stage.gd:95`), quest 1's
   `CollectCallStage` never does, and `CombatArena.walls` stays null there
   (`project/features/combat/combat_arena.gd:50`). The generated city is one 64 m lattice of identical 12 m
   streets around solid 40 m blocks (`project/features/city/gen/city_gen.gd:4-16`,
   `project/features/city/gen/block_painter.gd:33`) in three zones. City cells that stop rounds, plus alleys
   and courtyards in downtown and the docks (findable by places rules, measured by an arena audit, golden-hash
   gated), give quests distinct fight spaces without touching traffic routing.

Not this week: new road types, kerb-parked cars that turn into real cars, interiors, chase or race missions
(the owner: "don't overuse car missions"), anything humongous (the King's throne-car stays the one model).

## 2. Current state

### 2.1 What exists

| Topic | State today | Source |
|---|---|---|
| Handling | Arcade top-down model on the 60 Hz tick: forward/lateral split, grip-limited yaw, drift with hysteresis, handbrake (1.35x yaw, grip x0.25), slip-restoring yaw, impact spin, steering slew per archetype. 8 profiles (sedan, hatchback, taxi, van, pickup, police_cruiser, ambulance, bike). Constants (`GRIP_YAW`, `STEER_FULL_V`, `STEER_HIGH_FADE`, `RESTORE`, `HANDBRAKE_YAW`) are code, not data | `project/features/vehicles/vehicle_body.gd:10-34,64-90`, `project/data/tables/vehicle_handling.json`, `docs/decisions.md:150,153` |
| Enter / exit / hijack | `try_enter` (nearest parked car within 3.6 m, else hijack the nearest sim car, driver thrown out), `exit` on the driver's side; timed doors exist but are off (owner n19: doors cosmetic) | `project/features/vehicles/vehicle_service.gd:51-103`, `project/features/vehicles/vehicle_traffic.gd:83-118`, `docs/decisions.md:1393-1394` |
| Car-car, walls, run-overs | Mass impulses with lever spin; D1 30 / D2 65 / wreck 100 hp; rammed traffic at D2+ leaves the sim as a service body; run-overs kill above 4 m/s; traffic brakes for service cars (`set_obstacles`, cap 24 points = 8 cars) | `project/features/vehicles/vehicle_contacts.gd:42-148`, `project/features/vehicles/vehicle_damage.gd`, `docs/decisions.md:151-154` |
| Wrecks | Explosion = FX cue only; fire 24 s kills sim peds within 1.2 m; wreck removed at 45 s; no cap | `project/features/vehicles/vehicle_cues.gd:54-60`, `project/features/vehicles/vehicle_contacts.gd:123-136`, `project/features/vehicles/vehicle_service.gd:184-190` |
| Combat x cars | Rounds ignore cars; no weapon damages a car; ghosts are the only combat link (Dent seizes and blows cars, Ohm's bolt hits a car when no foe is in the cone, Tonnage's slam flattens cars) | `project/features/arena/arena_dodges.gd:18-33`, `project/features/souls/dent_stage.gd:190-204`, `project/data/tables/ghost_attacks.json` (ohm, tonnage docs) |
| Where the player drives | Only the free-roam `boot/main.tscn` World (city + vehicles + heat, **no guns**) and dev films. Quest 1: no cars, no traffic, car key a stub. Gauntlet and survival: no cars. Stage car worlds report the player as `NOWHERE` and no solids (`ArenaCars` never overrides `solid()`) | `project/boot/world.gd:51-84`, `project/features/arena/arena_cars.gd:10-11,89-90`, `project/features/vehicles/vehicle_world.gd:27-29` |
| Camera | `car` mode 48 px/m, lead 0.35 m per m/s capped at 7 m; `combo_lead` (x1.5) was offered and not picked | `project/data/tables/camera.json:35-38`, `docs/decisions.md:858,954` |
| Controls | Car-relative: `move_y < 0` throttle, `move_x` steer, Space / pad B handbrake, key 1 / pad Y car | `project/features/vehicles/vehicle_service.gd:137-142`, `project/data/tables/input_actions.json` (`car`, `handbrake`) |
| Police cars | Sim police cars pursue and ram; heat 2 dispatches 2-3 cars that park and unload; heat 3 roadblocks; a parked cruiser can be hijacked (police_cruiser profile, vmax 34) | `project/features/police/city_dispatch.gd`, `project/features/police/city_roadblock.gd`, `project/features/vehicles/vehicle_profile.gd:57-72` |
| Rivet rammed | Free roam: a tier-A car at speed knocks Rivet's body down (`rivet_knocked`); combat stages: no moving cars except Dent's | `project/features/city/sim/sim_body_cars.gd`, `project/tests/scenarios/scenario_car_knocks_rivet.gd` |
| King's throne-car | Boss-owned vehicle drawn and driven by King's moves; its phase-3 wreck is cover (3 AABBs) | `docs/bosses/king.md` (DECISION iteration 1), `project/features/bosses/king/king_moves.gd:15-17` |
| City generator | Deterministic, GENERATOR_VERSION 35; 64 m period: 12 m street (6 m walk + 2 m parking + 8 m lane tile with one lane each way + 2 + 6) around a 5x5-tile (40 m) block stamped solid; every lattice point a 4-way junction with 4 zebras; plazas by `plaza_share`; zones as data (mixed, downtown, docks); named places by rule | `project/features/city/gen/city_gen.gd:4-16`, `project/features/city/gen/tile_painter.gd:29-42`, `project/features/city/gen/block_painter.gd:26-33`, `project/data/tables/city_district.json`, `project/data/tables/places.json` |
| Kerb-parked cars | Baked props (`C_PROP` cells, 40 % of kerb tiles, 1 in 12 a burnt wreck), drawn as cards through a render-only registry; never enterable or destructible | `project/features/city/gen/kerb_dresser.gd:61-67`, `project/features/vehicles/vehicle_parked.gd:1-11` |
| Streaming | 128 m chunks, sim residency a pure function of the focus (R_SIM 190 / prefetch 260 / drop 330 m), draw radius 190 m, 1.5 ms time slice | `project/features/city/stream/city_residency.gd:10-12`, `project/features/city/view/chunk_view.gd:6-7`, `docs/decisions.md:54` |
| World interaction | Solid props and buildings (1 m cells); arena cover boxes, cover peek and vault in stages; no destructibles, no interiors, car doors cosmetic | `project/boot/collect_call/stage_cells.gd`, `project/features/arena/arena_walls.gd:8`, `docs/decisions.md:1394` |
| STANDARDS 21 row 7 (native) | Done: plain C++ core (`native/sim_core/src`, no godot types) + thin binding, generated constants (`tools/gen_constants`), godot-cpp submodule pinned (`native/GODOT_CPP_VERSION`, master of 2026-10-30), parity 1200 steps exact with a planted fault caught at step 629. Open: the Linux ASan/UBSan job; `DEVIATION DAT-01` (tuning literals in both runtimes, re-check at the first traffic tuning) | `native/README.md`, `docs/decisions.md:50`, `docs/day/2026-12-01/n35-wrecks/REPORT.md` |
| STANDARDS 21 row 9 (stalls) | Hitch recorder in every World; present-wait frames explained; no driving-specific stall on record | `docs/decisions.md:68-76,457` |
| STANDARDS 21 row 13 (chunks) | Done: GTCH header, golden list `project/data/generated/city_chunks.sha256` (256 + header line), `bake_city.gd -- --check` bakes twice and compares | `project/dev/bake_city.gd`, `docs/decisions.md:53` |
| n36 (on main before D1) | Untouched: `features/vehicles`, `features/city`, `native`, `arena_walls/dodges/stage/cars.gd`. New and relevant: the dev test-mode menu (`project/dev/test_menu/`: `MODES` rows, `TestModeLaunch.choose/attach/leave` hands a mode its flags as `ArenaArgs` because `change_scene_to_file` passes none); the shooting range (`project/dev/range/`: `RangeYard`, `RangeDummies` hook, `RangePost` readouts); `DamageResist` gains `--light-floor` (a robot row's `light_floor` under light rounds, `is_light`, `floor_on`); `CombatArena.damaged(victim, amount, weapon, at, k)` (view only, read by `CombatOverlays`: bars, numbers, hit tone); `boot/launch_args.gd` 276 lines (09 moves `KNOWN_FLAGS` out on D1 morning); `dev/gauntlet/gauntlet.gd` 288 lines (hard stop 300) | `git diff --stat main int-n36`; `int-n36:project/dev/test_menu/test_mode_launch.gd`, `int-n36:project/dev/range/range.gd`, `int-n36:project/features/combat/damage/damage_resist.gd`, `int-n36:project/features/combat/combat_arena.gd` |

### 2.2 Figures

| Figure | Value | Kind, source |
|---|---|---|
| City size | 2048 x 2048 m, 16 x 16 chunks, 32 x 32 street lattice (1024 junctions), 8.03 MB of chunks | measured, STANDARDS section 20 "Chunk file"; `project/features/city/gen/city_gen.gd` |
| Zones | mixed 183 chunks (71.5 %), docks 48 (18.75 %), downtown 25 (9.8 %); tiles: mixed 16125 block + 2175 plaza, downtown 2000 + 500, docks 3832 + 2408 plaza/yard/quay | measured, `docs/day/2026-11-17/districts/REPORT.md` |
| Full bake | 256 chunks in 4.8-4.9 s (contended) | measured, same report |
| Driving service cost | `VehicleService.step` 80.4 us/tick avg, 179 us max, one driven car, headless, contended | measured, `evidence/vehicles/it6/vehicle-drive.json` (`service_us_avg`) |
| Drive frame cost | drive70 (48 px/m, tilt70): debug editor p50 2.52 / p99 5.12 ms; release exe p50 2.46 / p99 5.37 ms | measured, `docs/perf/LEDGER.md:812,865` |
| Streaming | main-thread share 0.6-0.85 ms; worst swap 1.8-5.3 ms | measured, STANDARDS section 20 |
| Section 20 vehicles cost | unmeasured: the city bench drives a camera along a route, no `VehicleService` car | `project/dev/bench/city_bench.gd:74`, `docs/day/2026-11-03/vehicles/REPORT.md` |
| Road ahead at 28 m/s | 27 m east-west = 0.96 s; 19.0 m north-south = 0.68 s (48 px/m, 7 m lead, 70-degree tilt adds about 6 % ground) | derived from `camera.json:35-38`, `docs/decisions.md:858` |
| Grip-turn radius (sedan) | R = v^2 / (0.85 x 18): 6.5 m at 10 m/s, 9.4 m at 12, 26 m at 20, 51 m at 28; a junction turn without the handbrake needs about 10-12 m/s or less | derived from `vehicle_body.gd:20,143-147` and the sedan row |
| Peak speed, slide | 28 m/s, 90-degree handbrake slide in the feel route | measured, `evidence/vehicles/it6/vehicle-drive.json` |
| Walk Harbor Road to Dock 9 | 348 s on foot (under `--quest1-places`; "the quest has no car leg") | measured, `docs/day/2026-11-17/districts/REPORT.md` |
| Generator mutation | `kerb_dresser.gd` 2/10 killed by unit tests (the rest guarded only by the golden list); `dock_painter.gd` 4/12 | measured, same report |
| Gate on main | n35 final gate PASS (`docs/decisions.md:1866`); on the n35 wrecks lane: full unit 5141 / 0, scenarios 68 / 68, parity exact (planted fault caught at step 629) | measured, `docs/day/2026-12-01/n35-wrecks/REPORT.md` |

### 2.3 Gaps, ranked

| # | Gap | Player-visible cost | Risk to fix | Items |
|---|---|---|---|---|
| 1 | Cars are invisible to combat (no cover, no damage, no blast, wrecks pop) | the owner's "cars as cover, wrecks and explosions" ask is unmet; Dent/Ohm/Tonnage have nothing to use in the street | low: GDScript, flag-gated, reuses combat seams | VC-02..VC-05 |
| 2 | No driving where the owner plays | the decided key 1 does nothing; vehicles cannot be judged | medium: shared quest/stage files | VC-06, VC-07, VC-18 |
| 3 | Driving feel never tuned against play; no instruments | camera sees under 1 s ahead at speed; turn-in limited; one control scheme | low-medium | VC-09, VC-10 |
| 4 | Quest 1 rounds cross buildings and cars | cover in the city is fake; immersion break | medium: balance, 04 sight lines | VC-15 |
| 5 | Cars cannot hurt fighters except through Dent | no ramming in fights | low | VC-08 |
| 6 | City layout is one repeated street and solid blocks | few distinct fight spaces for 01's quests | medium: golden re-bless | VC-12, VC-13, VC-14 |
| 7 | Shared files at the debt cap | any growth fails the ratchet | low if split first | VC-01 |
| 8 | World never changes (props solid forever, kerb cars baked) | a hydrant or bollard acts as a wall (a 15 m/s hit costs about 42 of 100 hp, derived), while lamp posts and traffic lights are not solid at all and cars drive through them | high: native + parity | VC-16 (stretch) |
| 9 | Fights never bring cars in | police and gangs arrive on foot only | medium, 04-owned decisions | VC-17 (stretch) |
| 10 | Streaming | none found | n/a | no item |

## 3. Work items

Priorities: **P0** lands this week; **P1** should land; **P2** stretch. Hours are builder-hours (a builder day
is about 6-8 focused hours). Every behaviour change ships behind a flag whose absence or `=off` is the before;
a default flips on only after its bar is measured and the owner says so (model: the `--armed-run` line,
`docs/decisions.md:1865`). Flags that change sim state are added to `ReplayLog.SIM_FLAGS`
(`project/core/replay/replay_log.gd:10-35`) so tapes replay with their switches.

### VC-01 Split the at-cap vehicle files and cut the lane seams (P0, lane A, 3 h)
- **Why:** `vehicle_contacts.gd`, `vehicle_view.gd` and `vehicle_cards.gd` are exactly 200 lines and
  `vehicle_service.gd` 190; the debt ratchet's `files_past_soft_cap` fails the first line any lane adds there
  (`tools/debt/README.md`). Lanes A and B both need `VehicleService` and must not edit it in parallel.
- **Change:** move the input decode (`vehicle_service.gd:128-142`) into a new `VehicleControls`
  (`project/features/vehicles/vehicle_controls.gd`, `read(input, car, world) -> throttle, steer, handbrake`,
  today's mapping exactly, plus an empty `after_step(car, world)` the service calls per car after its step:
  lane B's kerb bump lands there); move wreck aging (`:184-190`) into `VehicleWrecks` (`vehicle_wrecks.gd`,
  with its own `write_state` slot called from `VehicleService.write_state`, writing nothing yet); split
  `VehicleContacts.people()/burn()` into `vehicle_contacts_people.gd`; split `VehicleView`'s marked-traffic
  overlays into their own file. No behaviour change. After this, lane B owns `vehicle_controls.gd`, lane A owns
  `vehicle_wrecks.gd`, and neither edits `vehicle_service.gd` again this week.
- **Bar:** every scenario that holds a car replays with an unchanged digest (`scenario_vehicle_drive`,
  `_carnage`, `_yield`, `_doors`, `scenario_car_knocks_rivet`, `scenario_traffic_yields_rivet`,
  `scenario_quest1_dent`, `scenario_quest1_dent_lock`, `scenario_ghost_attacks`); `run_unit --changed` green;
  lint clean; `debt.mjs --check` clean (run `--update` and commit the baseline if it prints `tighten`).
- **Tests:** `test_vehicle_controls.gd` pins today's mapping (throttle sign, steer, handbrake on the bit,
  parked cars held with the handbrake).
- **Deps:** none. Merge to main the same day (lane B merges main into its branch). **Risk:** the vehicle classes reach 158
  test files (`node tools/tests/test_map.mjs project/features/vehicles/vehicle_body.gd`), mostly through
  Dent; the unchanged digests are the proof. **Rollback:** revert the commit.

### VC-02 Cars stop rounds both ways and are offered as AI cover (P0, lane A, 6 h)
- **Why:** gap 1. The King's stalled wreck already proves three axis-aligned boxes along a car work as cover
  (`docs/decisions.md:663`, `project/features/bosses/king/king_moves.gd:15-17,43-46`).
- **Change:** `VehicleCover` (`project/features/vehicles/vehicle_cover.gd`, static, no arena names): three
  AABBs per car (nose, waist, tail circle centres at `VehicleContacts.CIRCLE_OFF` 1.25 m, side
  2 x `CIRCLE_R`), with the owning car id. `ArenaWalls` gains a `moving` list (boxes, kinds, owner ids)
  that `blocks()`, `blocks_kinds()` and `push_out()` also read; kind `car` counts as `cover_low` for blasts.
  `ArenaDodges.cull` records which moving box stopped a round (`walls.struck`: car id, damage, weapon, point).
  `ArenaCarCombat` (`project/features/arena/arena_car_combat.gd`, new, a `WorldSystem` registered right after
  the stage's `VehicleService`, as `ArenaCars.attach` registers the service after the stage, so it works on
  `ArenaStage` and on quest 1's `CollectCallStage`) rewrites the moving boxes from `stage.cars()` every tick
  and exposes `cover_boxes()` for 04 to add to `EnemyPit.cover` (04 wires it or grants the one line). Only
  `ArenaStage` culls rounds today (`arena_stage.gd:95`): quest 1's cars become cover when VC-15 gives quest 1
  a cull. Flag `--car-combat` (absent = the moving list stays empty = the before). One-tick lag of the boxes
  behind a moving car is accepted and documented.
- **Bar:** unit: a fan of 200 segments through a sedan at headings 0/30/45/90 degrees: at least 95 % blocked;
  segments 0.3 m outside the drawn hull: at most 10 % blocked at 45 degrees, 0 % at 0/90; flag off: 0 blocked.
  Scenario (`scenario_car_combat`, arm "cover", dev arena city block, seed 1): three pistol guards at 12 m,
  placed inside the car's shadow, fire 10 s at Rivet 1.5 m behind a broadside sedan: hits on Rivet flag off
  (record the number) vs flag on at most 1; rounds stopped by the car at least 90 % of those fired at him.
- **Tests:** `test_vehicle_cover.gd`, `test_arena_car_cover.gd`.
- **Deps:** VC-01. **Risk:** `ArenaWalls`/`ArenaDodges` are shared with 03/04: keep the diff small, the moving
  list empty when off. **Rollback:** flag off.

### VC-03 Cars take weapon damage by damage type (P0, lane A, 5 h)
- **Why:** gap 1; the n35 type system already types every weapon
  (`project/features/combat/damage/damage_types.gd:10-18`), so cars can resist and fear the same types foes do.
- **Change:** new table `project/data/tables/vehicle_combat.json` + `project/data/schemas/vehicle_combat.schema.json`
  (`gtai.vehicle_combat/1`): `hp_units` per archetype (fighter-hp units equal to a car's 100 hp; proposed
  sedan 8, hatchback 7, taxi 8, van 11, pickup 10, police_cruiser 10, ambulance 12, bike 3), `resist` per
  type (proposed pierce 0.5, slash 0.2, rend 1.5, blunt 0.6, electric 0.5, plasma 1.5, fire 1.2, blast 2.0),
  and the `blast`, `fuse`, `wrecks`, `ram` and `seat` blocks the later items read. The car rows use the same
  keys as an `enemies.json` row (`resist`, `plate_ignore`, `light_floor`) and are read through the **same
  DamageResist path** robots use (n36): the type from `DamageTypes.resisted_type(weapon)` (ghost moves stay
  untyped), the switches `DamageResist.on()` (`--damage-types`) and `floor_on()` (`--light-floor`), the
  `MIN_K`/`MAX_K` clamp and the light floor via `DamageResist.is_light(weapon)`. That needs one small public
  seam in `features/combat/damage/damage_resist.gd` (03's file: a row parsed from any dictionary, and the
  factor of a row for a weapon, which `scale()` itself then calls), so `--damage-types=off` and
  `--light-floor=off` move cars exactly as they move robots and the rule exists once. `VehicleDamage.hurt_by(car,
  amount, weapon)` converts a hit in fighter-hp units (what the arena already deals a body; a table amount
  goes through `FightAreas.hp_scale` first) into car hp: amount x factor / hp_units x 100, then moves the
  state, and `ArenaCarCombat` emits a view-only `car_damaged(car_id, amount, weapon, at)` in the shape of
  n36's `CombatArena.damaged`, so 06 can show car hits in `CombatOverlays` if the owner wants them.
  `ArenaCarCombat` drains `walls.struck` into the cars; this tick's `FightAreas.blasts` (falloff by distance)
  and fire `patches` hurt the cars inside them. Ghost paths (Dent, Ohm, Tonnage) are unchanged. `hit_metal`
  sparks per hit already exist. Same flag.
- **Bar:** a time-to-wreck table (unit-computed, checked in the scenario at seed 1) inside an envelope 03
  confirms: pistol 12-20 rounds (proposed numbers give 16), machine pistol and gatling 2-4 s of fire, shotgun
  5-9 shells (7), plasma 3-6 bolts (4), one direct rocket (direct + splash = 130 car hp), a molotov's patch
  takes it to D2 and the fuse; with `--damage-types=off` and `--light-floor=off` the car factor follows the
  robots' before exactly; flag off: no car hp moves from weapons (digests unchanged).
- **Tests:** `test_vehicle_damage_types.gd` (every type, clamps, light floor on and off, damage types off,
  state moves, the conversion); `test_damage_resist.gd`, `test_damage_types.gd` and `test_light_floor.gd`
  stay green on the seam.
- **Deps:** VC-02. **Risk:** balance (cars as damage sponges or paper); the numbers are 03's to tune
  (section 5) and live in one table. **Rollback:** flag off.

### VC-04 Fuse, blast, chain reaction and fire (P0, lane A, 8 h)
- **Why:** gap 1; telegraphed danger reads well (the boss doctrine: every attack has a tell, `docs/bosses/king.md`).
- **Change:** a car pushed to `burn_at` (D2) catches fire (the hood flame `VehicleFire` already draws, started
  at the burn instead of the wreck) and blows `fuse_s` (4 s) later: the tell. A car wrecked outright (rocket,
  blast, chain at full damage) blows at once. `VehicleBlast` (`project/features/vehicles/vehicle_blast.gd`,
  pure: returns this tick's blasts) and `ArenaCarCombat` apply `arena.damage(f, blast_damage x falloff,
  by_id, &"car_blast", &"blown")` (proposed `blast_damage` 3 fighter hp at the centre, linear falloff: a
  human dies within 3 m; Dent's car bomb deals a flat 6, `ghost_attacks.json` `dent`) to every exposed live
  fighter within `blast_m` (4.5) unless a `wall_high`
  or `cover_high` box stands between (`ArenaWalls.blocks_kinds`, as `RivetBlast.falloff` does,
  `project/features/combat/rivet_blast.gd:32-41`); knockdown inside `knock_m` by the FightAreas rule; Rivet
  takes `rivet_k` (owner Call 2); cars within `chain_m` (3.5) take `chain_hp` (60: they start burning, so a
  row of cars ripples with fuse delays); the wreck leaves a fire patch (`FightAreas.add_patch`, radius 1.6 m,
  24 s, `dps` in the table). Burning state lives in `VehicleWrecks` (hashed in its state slot), not in
  `VehicleBody`. New weapon ids `car_blast` and `car_ram` (VC-08) get rows copied from `dent_blast` /
  `dent_car` in `signature_kills.json`, `hit_feel.json` and `audio_cues.json`; a `car_fuse` FX/audio cue
  (fx_triggers row) for the burn start. New event `vehicle_wrecked(vehicle_id, cause)` in
  `project/core/events/events.gd` and `project/data/schemas/events.json` for heat (02/04) and quests (01).
  Cars blown by Dent's overload or flattened by Tonnage do not blast twice. Blast, fire and (VC-08) ram damage
  on fighters all go through `arena.damage`, so n36's `CombatArena.damaged` drives the damage numbers, enemy
  bars and Rivet's hit tone with no extra wiring. Same flag.
- **Bar:** `scenario_car_combat` arm "blast" (dev arena city block, seed 1): one rocket into the middle of
  three parked sedans among 5 patrol cops and 2 robot thugs: the middle car blows on the impact tick, both
  neighbours catch fire and blow `fuse_s` later (chain count 2), every cop within 3 m dies by `car_blast`,
  thugs take the blast (times their blast resist if 03 types `car_blast`), knockdowns counted, the run
  replays identically; flag off: no blast and
  every listed digest unchanged. A 20 s take at 48 px/m (combo) for the owner.
- **Tests:** `test_vehicle_blast.gd` (falloff, wall shadow, chain order by car id, no double blast, fuse
  timing), `test_arena_car_blast.gd`.
- **Deps:** VC-03. **Risk:** ghost interplay (Dent's overload and Tonnage's crush already wreck cars; a
  second blast would double-dip) and kill-feed rows owned by 03/10; both covered above. **Rollback:** flag off.

### VC-05 Wrecks persist as cover through a decay ledger (P0, lane A, 4 h)
- **Why:** gap 1; a wreck vanishing mid-fight at 45 s removes cover, and unbounded wrecks grow the per-tick
  contacts (every service car scans `cars_near`). The corpse rule is the house pattern (n35 robot wrecks K1,
  `docs/decisions.md:1846`).
- **Change:** under `--car-combat`, `VehicleWrecks` keeps a `DecayLedger.make(linger_s 90, fade_s 2, cap 6,
  room 2)` keyed by car id (numbers in `vehicle_combat.json` `wrecks`); a lingering wreck keeps its cover
  boxes; the fade inks the burnt card out (the corpse `ink_k` look through `VehicleCards` wear); release
  removes body and boxes. Flag off keeps `wreck_s` 45 exactly.
- **Bar:** unit: never more than 6 wrecks drawn, the oldest fades early past cap minus room, release drops
  the boxes; scenario: 8 wrecks made in 60 s on the city block: at most 6 drawn, `svc.max_us` at most 300 us
  per tick headless (state CONTENDED if so).
- **Tests:** `test_vehicle_wrecks.gd`.
- **Deps:** VC-04. **Risk:** low; the ledger class is proven by the corpse decay. **Rollback:** flag off.

### VC-06 Cars where the owner fights: stations, the street, the range (P1, lane A, 6 h)
- **Why:** gap 2; with no car in the gauntlet street, Dent's seize, Ohm's car bolt and Tonnage's crush have
  nothing to use there, and the owner never meets car cover.
- **Change:** (a) the city proving block station gets parked `car` spawns for the takes (stations already park
  them: `project/features/arena/arena_cars.gd:51-60`); (b) `project/features/gauntlet/gauntlet_cars.gd` (new,
  02/03 review): parks a segment's `cars` rows (`[{at, head, kind, art}]`) when the street's `window_changed`
  brings its block in and drops them when it leaves, only under `--street-cars`; each parked car's footprint
  is also a `cover_low` box in the segment's props so the squad route map sees it; two or three segments
  dressed (`plain_block` bus bay, `loading_bay`, `kiosk_plaza`); one line in `GauntletSession.open_street`;
  (c) the n36 shooting range: `project/dev/range/range_cars.gd` (new, an `ArenaHook` beside `RangeDummies`
  on the `RangeYard` stage): a VehicleService over an `ArenaCars` world parks a sedan, a van and a police
  cruiser on their own row clear of the human (y -6.5 m) and robot (y +6.5 m) rows, with a `RangePost`-style
  readout per car fed by `car_damaged` (last hit's car hp and weapon, hits and seconds to wreck) and a fresh
  car once the wreck is released; car combat is forced on inside the range through a static override (the
  `DamageResist.mode` pattern: the range is a dev bench and its `KNOWN_FLAGS` stay as they are). One line in
  `dev/range/range.gd` appends the hook (06's file).
- **Bar:** gauntlet seeds 1-5, average bot, `--street-cars --car-combat`: waves complete, no 60 s damage-free
  stall (the n23 stall guard, `docs/decisions.md:1535`), at least one car seized or blown per run where a
  ghost is dealt; flag off: the seed-7 gauntlet result digest byte-identical (no RNG draw for cars).
- **Tests:** `test_gauntlet_cars.gd` (park and drop by window, no RNG use, flag off empty),
  `test_range_cars.gd` (rows clear of the dummies, readout per hit, respawn after release);
  `test_range_dummies.gd` and `test_range_post.gd` stay green.
- **Deps:** VC-02..VC-05; 02, 03 and 04 consent (shared table and route map); 06 for the range line. **Risk:** foes snagging on
  cars the squad map does not know (the footprint boxes address it; a pushed car keeps only its moving box).
  **Rollback:** flag off.

### VC-07 The seat: Rivet drives in the fight (P0, lane B, 10 h)
- **Why:** gap 2; makes the owner's key decision real.
- **Change:** `ArenaCars` gets a seat mode under `--car-seat` (production version of the dev `RangeLot`,
  `project/dev/controls/keys_film.gd:183-192`): `player_pos()` is the stage's Rivet instead of `NOWHERE`;
  `set_focus(at, in_car)` moves Rivet's fighter to the car and sets `exposed = not in_car`; `solid(x, y)`
  reads the stage walls and city cells (the `DentStage.push_out` pattern,
  `project/features/souls/dent_stage.gd:227-232`) so the car meets buildings; `people_near()` and
  `strike_person()` reach the city crowd where there is one (run-overs on the quest street raise heat through
  the existing `pedestrian_struck` path, `project/features/police/city_heat.gd:78`); a new `VehicleBody.seated` flag makes
  `ArenaCars.push_out` skip the driven car (as it skips a seized one, `arena_cars.gd:70-71`). While seated,
  motion already stops (`project/features/player/player_motion.gd:54-61`) and ghost deploys already yield
  (`GhostNumberKeys.in_car`); add: no interact, no melee, no fire (until VC-11). Hits on the car feed Rivet
  `seat_share` (0.25) from D2 on (owner Call 3), read from lane A's per-tick car hits; the burning fuse is the
  "get out" moment (06 hint); a car that blows with Rivet inside throws him out at the door with `rivet_k` of
  the blast. Quest 1: `collect_call_city.json` gains `seat_cars` (read only under the flag; the three spots
  fitted for the ghost cars, kept in that file's doc), `CollectCallWorld.in_vehicle()` returns the seat state
  (`project/boot/collect_call/collect_call_world.gd:31-32`), Rivet's rig hides while seated (as
  `keys_film.gd:163-174` does), the stub log in `stage_pilot.gd:106-108` goes. Quest 1's view keeps its zoom
  for now (the speed camera follows the owner's pick, VC-09).
- **Bar:** new `scenario_quest1_drive`: Rivet walks to a seat car, presses 1, drives 60 m in at most 6 s,
  exits with 1, the run replays identically; on the city proving block a seated Rivet under three pistol
  guards loses 0 hp until his car reaches D2 and is out of the car at or before its blast; with the flag
  absent every quest 1 scenario keeps its digest (`scenario_quest1_input`, `_keys`, `_dent`, `_dent_lock`,
  `_kerf`, `_ohm`, `_tonnage`, `scenario_quest_collect_call`).
- **Tests:** `test_arena_car_seat.gd` (enter with 1 in reach, Dent away from cars, exit door, exposed toggles,
  solids, push-out skip, eject on blast), extend `test_ghost_number_keys.gd` with the `ArenaCars` world.
- **Deps:** VC-01; the damage half needs VC-02/03 merged (land the seat flag-off first), and in quest 1 the
  car is a target only once VC-15 gives quest 1 a cull (until then judge the seat on the city proving block).
  01 consent for `collect_call_city.json` and the QuestWorld port. **Risk:** quest beats that assume Rivet on
  foot (interact, hide spots, line triggers); the seat blocks interact and the flag stays off until 01 has
  played it. **Rollback:** flag off.

### VC-08 Rams: the car against fighters (P0, lane B, 6 h)
- **Why:** gap 5; a car in a fight can only touch city-sim pedestrians (`vehicle_contacts.gd:104-120` reads
  `people_near`, empty on stages).
- **Change:** `ArenaCarRams` (`project/features/arena/arena_car_rams.gd`, new): each tick every moving service
  car against every exposed live hostile inside its oriented footprint grown by the body radius; closing speed
  `v_n` at least `ram_min_mps` (3): `arena.damage(h, ram_k x (v_n - ram_min), rivet.id, &"car_ram", &"blown")`,
  knockdown at 4 m/s or more (the FightAreas rule), a wall-clipped shove along the car's velocity, once per
  car-fighter pair per `ram_gap_ticks`; the car loses `v_n x m_f / (m_c + m_f)` with the fighter's mass from
  its `bodies.json` class (human 75, robot 300, boss 900; every robot kind is class `robot` today, the war
  machine included) unless `vehicle_combat.json` `ram.mass_by_kind` overrides it (proposed `war_machine` 2500,
  `shield_robot` 900, so the big machines stop a car instead of being mown), and takes
  `VehicleDamage.damage_for(dv, true)`. A car Dent has seized is skipped (`DentStage` owns its hits). Data in
  `vehicle_combat.json` `ram` (lane A creates the block on day 2; lane B tunes it after that merge).
- **Bar:** unit: a sedan at 10 m/s kills a patrol cop (hp 1); at 4 m/s knocks him down without a kill;
  against a plain robot the car keeps 1450 / 1750 = 83 % of its closing speed; with the proposed override a
  war machine brings a 15 m/s sedan to at most 40 % (derived 37 %) and loses at most 15 % hp; scenario: a
  scripted 12 m/s pass through a line of four patrol cops puts at least 3 down; flag off: no contact.
- **Tests:** `test_arena_car_rams.gd`.
- **Deps:** VC-07. **Risk:** a car that mows waves trivialises fights; `ram_k`, the gap and the car damage
  per contact are data, and Call 10 keeps the gauntlet's cars static for now. **Rollback:** flag off
  (`--car-seat` gates it).

### VC-09 A car camera that sees the road (P0, lane B, 7 h)
- **Why:** gap 3 (figures in 2.2).
- **Change:** a pure `CarCamera.road_ahead_s(ppm, lead_m, view_px, pitch_deg, speed, heading)`
  (`project/core/render/car_camera.gd`, maths only, so core stays free of features) with a unit
  test and a baseline table; `camera.json` `car` row gains `ppm_top`, `top_mps`, `zoom_follow` and a
  `look_ahead_max_m` for the speed mode; `CameraRig.step` blends the target ppm by speed under
  `--car-cam=speed` (`fixed` or absent = the before), eased so the zoom never pumps. Free roam and the
  drive start (VC-18) get it first; quest 1's view gets it through one hook after the owner's pick.
- **Bar:** at 28 m/s, combo, 1920x1080: road ahead east-west from 0.96 s to at least 1.6 s and north-south
  from 0.68 s to at least 1.1 s (proposed speed mode: 36 px/m at rest to 26 px/m at 28 m/s, lead cap 10 m);
  zoom rate at most 6 px/m per second over the drive-course trace; three filmed settings (fixed 48 + 7 m,
  speed 36 to 26 + 10 m, fixed 32 + 10 m) for owner Call 4; drive frame cost at the widest zoom reported to 08.
- **Tests:** `test_car_camera.gd` (road-ahead maths, blend, ease, reduced motion, flag off identical).
- **Deps:** none (VC-10's course for the trace). **Risk:** below 32 px/m the cards and the print were
  never judged (05), more of the street is drawn (08); both are reported with the take.
  **Rollback:** `--car-cam=fixed`.

### VC-10 Steering and handling you can choose, plus the drive course (P0, lane B, 10 h)
- **Why:** gap 3; no instrument exists, so feel changes cannot be compared.
- **Change:** `VehicleAutopilot` (`project/features/vehicles/vehicle_autopilot.gd`: waypoints to throttle and
  steer, deterministic, reused by VC-17 and by 08's bench) and `project/dev/sim/drive_course.gd` (+ `.tscn`):
  a 2x2-block loop with four junction turns, one 90-degree turn taken fast, a slalom between two parked cars;
  writes JSON (lap ticks, wall contacts, hp lost, handbrake ticks, junction entry speeds, max slip).
  `VehicleControls` screen mode under `--car-steer=screen`: the stick is the wanted heading, steer from the
  cross and dot of heading and stick (no trig: keeps replays bit-stable across machines), throttle by stick
  length, brake then reverse when the stick points more than 110 degrees behind. The handling constants move
  into `vehicle_handling.json` `presets` (`shipped` = today's values, bit-identical; `tight`; `loose`) under
  `--car-handling=<preset>`; `tight` adds a kerb bump (crossing from kerb-side asphalt onto the walk above
  4 m/s: speed x 0.94 and a `kerb_bump` cue; needs `VehicleWorld.surface(x, y)`).
- **Bar:** a baseline table today (shipped, car steer) and per arm (tight, loose, screen steer on shipped):
  the bot completes the course in every arm; in `tight` the highest junction entry without the handbrake rises
  from about 12 m/s to at least 15 m/s with wall contacts not above the baseline; the shipped preset keeps
  `scenario_vehicle_drive`'s trace byte-identical; the owner plays the presets and both steer modes
  (Calls 5, 6).
- **Tests:** `test_vehicle_controls.gd` (screen mode cases, dead zone, reverse), `test_vehicle_presets.gd`
  (shipped equals the old constants), `test_vehicle_autopilot.gd`.
- **Deps:** VC-01. **Risk:** a bot completing a course is not a human enjoying it; the course is a
  regression instrument, the owner's play decides. Moving constants to data must keep 158 mapped tests green
  (`node tools/tests/test_map.mjs project/features/vehicles/vehicle_body.gd`). **Rollback:** flags absent.

### VC-11 Drive-by from the driver's window (P1, lane B, 6 h)
- **Why:** owner's list ("drive-bys"); depends on the seat.
- **Change:** under `--drive-by`, a seated fire press shoots the carried one-hand gun from the window facing
  the aim (origin = car centre + side x 1.1 m), aim from the stick or mouse, the half-plane through the car's
  own body refused, rate x `driveby_rate_k` (0.75), extra spread `driveby_spread_deg`; two-hand, shoulder and
  heavy guns refuse with a hint (owner Call 8). Rounds are the gun's own. Uses `StagePilot`'s fire path with a
  seat origin.
- **Bar:** unit: no round starts inside its own car's boxes, the cone rule, the rate; scenario: a 10 m/s pass
  along three guards firing hits at least one and puts 0 damage on its own car; flag off: seated fire does
  nothing.
- **Tests:** `test_drive_by.gd`.
- **Deps:** VC-07, VC-02. **Risk:** weapon balance is 03's (rate and spread are data); the aim cursor while
  driving is 06's. **Rollback:** flag off.

### VC-12 City arena audit (P0, lane C, 5 h)
- **Why:** gap 6 needs a number before any layout change; mutation of the generator is guarded mostly by the
  golden list (2.2).
- **Change:** `project/dev/sim/city_audit.gd` (`-s` script, `const KNOWN_FLAGS`: `--zone`, `--out`):
  generates chunks in memory (`CityGen.from_tables`) and writes, per block and per zone: walkable m2 by tile
  kind (sidewalk, plaza, yard/quay, alley, court), solid cover pieces per 100 m2 walkable and per 10 m of
  sidewalk, parked cars per 100 m of kerb, straight open sight lines over walk cells (p50 / p95 / max per
  street segment and plaza), entrances per enclosed space, dead ends; plus a PNG heat map of cover density per
  block in the style of `evidence/n18-districts/zone_map_v32.png`. One AGENTS.md command row.
- **Bar:** headless run under 90 s; the v35 baseline JSON + PNG committed under `evidence/w07-city/`; a unit
  test on a hand-made 3x3-tile map (exact counts, a planted off-by-one caught).
- **Tests:** `test_city_audit.gd`.
- **Deps:** none. **Rollback:** dev only.

### VC-13 Alleys and courtyards in downtown and the docks (P0, lane C, 12 h)
- **Why:** gap 6; quests need distinct fight spaces (owner notes: "level design: progress through unique
  areas"), and the street lattice offers only streets and open plazas.
- **Change:** zone keys `alley_share` (blocks that get one 8 m service alley through the middle tile row or
  column; never a big-roof or plaza block), `court_share` (blocks whose 3x3 interior is an open court with one
  8 m mouth), `alley_props` / `court_props` from existing rows (dumpster 34, crate_stack 39, trash_can 26,
  police_barrier 42, car_wreck 50, parked sedans 44-46; decals 54/56/58/59; fire_escape 40 overhead on alley
  walls); alley ground the plain asphalt 72 plus decals, court ground the zone's plaza or yard ground. Tiles
  are `T_PLAZA` with `C_WALK` cells: traffic never routes there and the sim and native code do not change.
  `BlockPainter._edge` puts parapets on the faces that meet an opening; `KerbDresser` keeps a mouth clear (no
  kerb prop, wall prop or parked car in front of it). Places rules `alley_nearest` and `court_nearest`
  (`CityPlaces`, rows in `places.json`). GENERATOR_VERSION 35 to 36 and one golden re-bless. Absent keys
  must bake byte-identical: prove it with `bake_city.gd -- --check` before turning them on. Downtown and docks
  only this week: both sit beyond `R_DROP` (330 m) of quest 1's stage origin (276, 264) and of `CitySystem.START`
  (268, 270), so quest 1 and the city replay scenarios should not move (check, do not assume). Exception to
  check: under `--quest1-places` (off by default) Dock 9 sits in the docks, so run `test_stage_dock_place`
  and the flag-on quest 1 run, and leave the dock_9 block without an alley or court if it moves them.
- **Bar:** `bake --check` deterministic and matching the re-blessed list; `test_city_zebra_clear`,
  `test_city_lane_grid`, `test_city_zone_lint` pass unchanged; audit: downtown at least one alley per three
  blocks and one court per eight blocks (or the owner's numbers), every court at least 4 solid cover pieces and
  a longest open sight line of at most 18 m, every opening reachable from a sidewalk; quest 1 and city replay
  digests unchanged; 60 s of tier-A traffic in downtown: cars killed by the stuck rule unchanged; mutation on
  the new painter with `--oracle=tests,bake-check` at least 70 % killed; stills before and after at the same
  points (combo, 32 and 48 px/m), including the tilted facades into an alley.
- **Tests:** `test_city_alleys.gd`, `test_city_courts.gd`, `test_city_places` rows for the new rules.
- **Deps:** VC-12 for the baseline. **Risk:** tilted facades and roof occluders over a narrow opening
  (ChunkLift draws a south face into every alley; check at 70 degrees); pedestrians wandering into dead
  courts (low `dens_ped` there). **Rollback:** drop the zone keys and re-bless (the v35 list is in git).

### VC-14 Turf as zone data for 01's factions (P1, lane C, 5 h)
- **Why:** the owner's arcs give factions their own areas ("the King ... turns a whole area into his luxury
  palace"); zones are already data (`docs/decisions.md:1324`), but every new zone row repeats every key.
- **Change:** zone rows take `base` (inherit every key of another row; list only what differs) and `faction`
  (an id 01 names); `CityZones.faction_at(pos)` and a places rule `turf_point`; one placeholder turf rect in
  `zone_map` dressed only with existing art (which faction and where: owner Call 9b with 01). Schema update.
- **Bar:** refactor proof first: rows unchanged, bake byte-identical; unit tests for inheritance and lookup;
  the placeholder turf re-blessed with before/after stills.
- **Tests:** `test_city_zone_base.gd`, `test_city_turf.gd`.
- **Deps:** VC-13 (same files, sequential). **Risk:** a turf with no art of its own reads as nothing; the
  value this week is the seam for 01 and 05. **Rollback:** drop the rect and re-bless.

### VC-15 City geometry stops rounds on the city stages (P1, lane C, 7 h)
- **Why:** gap 4.
- **Change:** `StageCells.first_solid(a, b)` (a DDA over 1 m cells: building, prop, parked car, void) and a
  cull step for quest 1's stage under `--city-cover` (rounds stop, rockets land at the wall through
  `FightAreas.land`, the same as `ArenaDodges`; it also reads VC-02's car boxes, so quest 1's seat cars are
  cover and targets), in a new glue file `project/boot/collect_call/stage_cover.gd` called from one line of
  `CollectCallStage`'s tick (286 lines: pay the line by moving a helper out);
  the city proving block's `ArenaStage` checks cells beside its station walls. Director decision: 04 adopts
  `StageCells.first_solid` for guard sight (`EnemySenses` on the city; cover there is boxes, cells need a
  callable) before VC-15 turns on, so the query lands first (D4) and stays stable; `--city-cover` flips only
  after 04's adoption is merged.
- **Bar:** unit: DDA exact on a planted grid including diagonal corners, a planted off-by-one caught;
  `scenario_quest1_input` with the flag (and 04's sight): still pays, rounds stopped by buildings above 0,
  Rivet's damage taken reported; flag off: every quest 1 digest unchanged.
- **Tests:** `test_stage_cells_shots.gd`.
- **Deps:** VC-02 (cull seam); 04's sight adoption (decided) for default-on. **Risk:** quest 1 balance shifts
  (guards behind buildings stop landing hits, and so does Rivet); a changed `first_solid` signature after D4
  would break 04's adoption, so it is frozen once shipped. **Rollback:** flag off.

### VC-16 Breakable street props (P2 stretch, lane C, 14 h)
- **Why:** gap 8; a car meeting a fire hydrant or a bollard at 15 m/s bounces off it as off a wall and loses
  about 42 hp (derived: (15 - 3) x 3.5, `vehicle_handling.json` `per_dv`), while it drives straight through
  lamp posts, traffic lights and street signs, which are not solid (`city_textures.json` rows 24, 35, 36;
  the generator adds lamps and corner posts without a footprint, `kerb_dresser.gd:39-48`,
  `tile_painter.gd:102-104`).
- **Change:** `city_textures.json` rows take `breakable`: the solid smalls (hydrant 25, trash can 26, mailbox 27,
  bench 28, bollard 37, barriers 42/43, litter bins 122, news boxes 126) and the poles (24, 35, 36, which become
  knockable instead of ghost-like);
  `CityEdits` (`project/features/city/city_edits.gd`): a deterministic ledger of knocked prop instances
  (chunk, command index) while their chunk is resident; the sim gets `clear_cells(rects)` (native `CityCore`,
  binding, GDScript twin, the parity driver exercising it: a rare-event call per NAT-02); `StageCells` and
  `ChunkView` read the ledger (the quadrant's prop band re-records without the prop, a debris decal in its
  place); a car at 6 m/s or more knocks a breakable (speed x 0.85, 4 hp), a blast knocks breakables in its
  radius. Flag `--props-break`. Split `city_sim_ref.gd` and `chunk_view.gd` (both 200 lines) first.
- **Bar:** parity bit-exact with the planted mutation still caught; a car at 15 m/s through a hydrant or a
  lamp post: speed loss 10-20 %, at most 8 hp, the prop drawn knocked; drive-course wall contacts drop; replay
  identical; flag off identical.
- **Tests:** `test_city_edits.gd`, a `clear_cells` case in the parity driver and in
  `native/sim_core/tests/test_core.cpp`.
- **Deps:** VC-10's course; after VC-15 in `stage_cells.gd`. **Risk:** high: native + parity + a view
  redraw path; it is the stretch item and the first to drop. **Rollback:** flag off.

### VC-17 Vehicle arrivals for fights (P2 stretch, lane A, 8 h)
- **Why:** gap 9; a cruiser or a gang van screeching in, parking as cover and unloading is the car as a combat
  complement the owner described, without a car mission.
- **Change:** `VehicleArrival` (features/vehicles): a car on `VehicleAutopilot` along a path into the stage
  that handbrake-stops across its mark and reports `arrived`; `ArenaCarArrivals` hook: on a request from 04's
  wave code a police cruiser or a van enters, parks (cover, VC-02), and its crew spawns through the stage's
  roster API (04's). It can be shot to a fuse before they get out. Flag `--car-arrivals`.
- **Bar:** seeds 1-5: every arrival stops within 1 m and 15 degrees of its mark; deterministic; flag off none.
- **Tests:** `test_vehicle_arrival.gd`.
- **Deps:** VC-02..VC-05, VC-10 (autopilot), 04's spawn API. **Risk:** who arrives and when is 04's and 02's
  design; this item ships only the mechanism and one demo. **Rollback:** flag off.

### VC-18 A place to drive: the drive start and the menu's City drive (P0, lane B, 5 h)
- **Why:** gap 2; the free-roam city (`boot/main.tscn`) is the only place driving fully works, and nothing
  puts the owner next to a car.
- **Change:** `project/boot/drive_start.gd` (new): under `--drive-start=<place id | x,y>` Rivet starts on
  foot beside a parked sedan there (places.json ids or metres); `DriveStart.apply(world, place)` does the same
  from code. The test-mode menu entry (n36, dev only) is concrete: a new scene `project/dev/sim/city_drive.tscn`
  (+ `city_drive.gd`, lane B) calls `TestModeLaunch.attach(self)` (so Esc returns to the menu), reads
  `--seed`, `--drive-start` (default `toner_room`) and the car flags from the `ArenaArgs` handoff, sets the
  car-feel overrides as static vars (the `DamageResist.mode` pattern: menu flags never reach `LaunchArgs`),
  starts the free-roam `World` with that seed and calls `DriveStart.apply`. `boot/world.gd` (199 lines) takes
  at most two hook lines (the seed seam and the drive start), paid by moving a helper out. 06's side, four
  small edits in their files: a fourth `MODES` row in `dev/test_menu/test_menu.gd`
  (`[TestModeLaunch.CITY, &"MENU__MODE_CITY", &"MENU__MODE_CITY_HINT"]`), the `CITY` path constant in
  `dev/test_menu/test_mode_launch.gd`, the two strings in `data/loc/en.po`, and `dev/test_menu/test_menu_flow.gd`
  counting `MODES.size()` modes instead of its hard-coded 3 (digit keys already accept `MODES.size()`).
- **Bar:** `node tools/dev/run.mjs res://boot/main.tscn --quit-after=600 --drive-start=toner_room
  --car-cam=speed` ends with an ok verdict line (`toner_room` is a downtown place in `places.json`); the
  menu flow (`-s res://dev/test_menu/test_menu_flow.gd`, windowed at `--position 0,1440`) reports 4 of 4
  modes back at the menu; a unit test for the place resolution and the handoff.
- **Tests:** `test_drive_start.gd`; `test_test_mode_launch.gd` extended for the city scene.
- **Deps:** none for the command line; 06's four edits for the menu entry. **Risk:** low (dev start; free
  roam has no guns, so it judges feel, not combat). **Rollback:** flag absent; drop the menu row.

### Flag registry for the week

| Flag | Values (before first) | Items | Sim state | Registered in |
|---|---|---|---|---|
| `--car-combat` | absent / `on` | VC-02..05 | yes | KNOWN_FLAGS, `ReplayLog.SIM_FLAGS`, `dev/gauntlet/gauntlet.gd` |
| `--street-cars` | absent / `on` | VC-06 | yes | the same three |
| `--city-cover` | absent / `on` | VC-15 | yes | KNOWN_FLAGS, SIM_FLAGS |
| `--car-arrivals` | absent / `on` | VC-17 | yes | KNOWN_FLAGS, SIM_FLAGS |
| `--car-seat` | absent / `on` | VC-07, VC-08 | yes | KNOWN_FLAGS, SIM_FLAGS (not the street while Call 10 keeps its cars static) |
| `--drive-by` | absent / `on` | VC-11 | yes | KNOWN_FLAGS, SIM_FLAGS |
| `--car-steer` | `car` / `screen` | VC-10 | yes | KNOWN_FLAGS, SIM_FLAGS |
| `--car-handling` | `shipped` / `tight` / `loose` | VC-10 | yes | KNOWN_FLAGS, SIM_FLAGS |
| `--car-cam` | `fixed` / `speed` | VC-09 | no (view) | KNOWN_FLAGS |
| `--drive-start` | absent / `<place>` | VC-18 | yes (spawn) | KNOWN_FLAGS, SIM_FLAGS |
| `--props-break` | absent / `on` | VC-16 | yes | KNOWN_FLAGS, SIM_FLAGS |

KNOWN_FLAGS: director decision, 09 moves the list out of `boot/launch_args.gd` (276 lines after n36) on D1
morning; every lane adds its flags to the new home 09 names, never to `launch_args.gd`. Still tight:
`core/replay/replay_log.gd` (204 lines, `SIM_FLAGS`) and `dev/gauntlet/gauntlet.gd` (288 lines after n36, the
hard stop is 300): only lane A's `--car-combat` and `--street-cars` go into the gauntlet's list this week;
each added line is recorded with `node tools/debt/debt.mjs --update --accept-regression="w07 <lane>: +N flag
lines, retired when the defaults flip"` unless 09's move covers those lists too. Menu-launched modes get
flags through `TestModeLaunch`, not the command line, so a feature that a menu mode needs reads a static
override as well as its flag (VC-06c, VC-18). Generator changes are data keys, not flags: an absent key bakes
byte-identical, and the before is the previous golden list in git.

## 4. Schedule

### 4.1 Lanes and write sets

| Lane | Items | Owns (writes freely) | Shared (one-line hooks, named in the report) |
|---|---|---|---|
| **A `w07-carcombat`** | VC-01, 02, 03, 04, 05, 06, (17) | `features/vehicles/`: `vehicle_service.gd` (VC-01 only), `vehicle_wrecks.gd`, `vehicle_cover.gd`, `vehicle_blast.gd`, `vehicle_damage.gd`, `vehicle_fire.gd`, `vehicle_cards.gd`, `vehicle_view*.gd`, `vehicle_contacts*.gd`, `vehicle_arrival.gd`; `features/arena/arena_car_combat.gd`, `arena_car_arrivals.gd`; `data/tables/vehicle_combat.json` + schema; `features/gauntlet/gauntlet_cars.gd`; `dev/range/range_cars.gd` (new); new tests and `scenario_car_combat.gd`; `dev/showcase/car_combat_take.*` | `features/arena/arena_walls.gd`, `arena_dodges.gd` (03/04: lane A owns this week's seam, lane C calls it); `features/combat/damage/damage_resist.gd` (03: one public seam for car rows); `dev/range/range.gd` (06: one hook line); `core/events/events.gd` + `data/schemas/events.json`; rows in `signature_kills.json`, `hit_feel.json`, `audio_cues.json`, `fx_triggers.json` (03/10; lane A adds every new cue row this week, including lane B's `kerb_bump`); `data/tables/gauntlet.json` segments + `features/gauntlet/gauntlet_session.gd` one line (02/03); flag lines |
| **B `w07-drive`** | VC-18, 10, 09, 07, 08, 11 | `features/vehicles/`: `vehicle_controls.gd` (after VC-01), `vehicle_body.gd`, `vehicle_profile.gd`, `vehicle_world.gd`, `vehicle_autopilot.gd`; `core/render/car_camera.gd` (new); `data/tables/vehicle_handling.json`; `features/arena/arena_cars.gd`, `arena_car_seat.gd`, `arena_car_rams.gd`; `boot/drive_start.gd`; `dev/sim/city_drive.*` (new, the menu's city scene); `dev/sim/drive_course.*`; `dev/showcase/drive_take.*`; new tests and `scenario_quest1_drive.gd` | `core/render/camera_rig.gd` + `data/tables/camera.json` (10 touches shakes and hit-stops); `boot/world.gd` (at most two lines); `dev/test_menu/test_menu.gd`, `test_mode_launch.gd`, `test_menu_flow.gd` and `data/loc/en.po` (06: the menu row, only with their consent); `boot/city_vehicle_world.gd` (`surface()` for the kerb bump); `boot/collect_call/stage_pilot.gd` (removes the stub, adds the drive-by hook); `boot/collect_call/view/cast_view.gd`, `collect_call_view.gd` (05/06); `boot/collect_call/collect_call_world.gd` and `data/tables/collect_call_city.json` (01); `vehicle_combat.json` `ram`/`seat` blocks after lane A's day-2 merge; flag lines |
| **C `w07-city`** | VC-12, 13, 15, 14, (16) | `features/city/gen/*`, `features/city/city_edits.gd`; `data/tables/city_district.json`, `places.json`, `city_textures.json` + schemas; `data/generated/city_chunks.sha256`; `boot/collect_call/stage_cover.gd` (new); `features/city/sim/*`, `native/sim_core/*`, `native/binding/*`, `tests/parity/*` (VC-16 only); `features/city/view/chunk_view.gd` (VC-16); `dev/sim/city_audit.gd`; new tests | `boot/collect_call/stage_cells.gd` (VC-15, VC-16); `boot/collect_call/collect_call_stage.gd` (286 lines: pay the hook line); `features/arena/arena_stage.gd` (199 lines: one line for the city block's cell check); AGENTS.md command rows; flag lines |

No two lanes write the same owned file. The shared files more than one lane needs are sequenced:
`vehicle_combat.json` (A creates it day 2, B tunes after the merge), the `ArenaWalls`/`ArenaDodges` seam
(A builds it day 2, C calls it from day 4), `test_vehicle_controls.gd` (A creates it in VC-01, B owns it after). Every lane appends flag lines to the same
three registries and its own section to `project/features/vehicles/README.md` or `features/city/README.md`;
those conflicts are one-line or prose and the director resolves them at the merge.

### 4.2 Day by day

| Day | Lane A car-combat | Lane B drive | Lane C city | Director |
|---|---|---|---|---|
| D1 Wed 12-02 | **VC-01** split (morning, digests identical), then VC-02 `VehicleCover` + unit tests | **VC-18** drive start + `city_drive` menu scene; VC-10 autopilot + `drive_course` **baseline JSON**; VC-09 road-ahead maths + **baseline table** (only shared edit: `world.gd` hooks) | **VC-12** audit + **v35 baseline JSON/PNG** | merge VC-01 to main by midday; B merges main |
| D2 Thu 12-03 | VC-02 finish (`ArenaWalls` moving list, cull owner, cover hand-off to 04); VC-03 table + `hurt_by` | VC-09 speed camera in free roam; VC-10 screen steering | VC-13 alleys (painter, parapets, clear mouths; absent-key byte-identical proof) | evening: merge A (VC-02/03) to the integration branch; first car-cover take |
| D3 Fri 12-04 | VC-04 fuse, blast, chain, fire; weapon-id rows; `vehicle_wrecked` event | VC-10 presets + kerb bump, course arms; films for Calls 4-6; start VC-07 seat (flag off) | VC-13 courts, places rules, v36 re-bless, audit after | merge A (VC-04); B merges it for the seat's damage half |
| D4 Sat 12-05 | VC-05 wreck ledger; `scenario_car_combat` complete; blast take | VC-07 seat in stages and quest 1, damage share, eject; `scenario_quest1_drive` | VC-13 mutation + stills; merge the integration branch (A's seam); VC-15 `first_solid` + quest 1 cull | **mid-week verdict page**: car combat take, camera/steer/handling takes, alley stills (Calls 2-7, 9) |
| D5 Sun 12-06 | VC-06 stations + gauntlet hook + range row | VC-08 rams; port the picked camera to quest 1's view | VC-15 with 04's sight, `quest1_input` run; VC-14 turf data (refactor proof first) | |
| D6 Mon 12-07 | VC-06 gauntlet seeds 1-5; VC-17 if time | VC-11 drive-by; takes in quest 1 and the street | VC-14 placeholder turf; VC-16 if time (split files, `CityEdits`, native `clear_cells` + parity) | |
| D7 Tue 12-08 | flips with bars and owner OK only; full gate with reels; REPORT | same | same | integration merge, final gate, **final verdict page** (Calls 1, 8, 10, 11) |

Day 1 lands three small verifiable things: the split with unchanged digests (A), the drive-course and
road-ahead baselines (B), the city audit baseline (C).

### 4.3 Dependencies

VC-01 before every lane-A item and before VC-07/VC-10 touch vehicles; VC-02 before VC-03 before VC-04 before
VC-05; VC-07's damage half after VC-02/03 are merged; VC-08 and VC-11 after VC-07; VC-06 after VC-05;
VC-15 after VC-02's seam is merged and before VC-16's `stage_cells.gd` change; VC-12 before VC-13 before
VC-14; VC-17 after VC-05 and VC-10.
External: 09's KNOWN_FLAGS move (D1 morning, before any flag); 04 for AI cover (VC-02) and guard sight on
cells (VC-15, decided); 03 for the damage envelope and the `damage_resist.gd` seam (VC-03/04); 01 for quest 1
seat cars (VC-07); 02/03 for street cars (VC-06); 06 for the menu row (VC-18), the range line (VC-06) and
hints; 05 for art follow-ups after the D4 takes (decided).

### 4.4 Capacity

P0 items 81 h, P1 24 h, P2 22 h (127 h). Per lane: A 32 h + 8 h stretch, B 44 h, C 29 h + 14 h stretch.
Three lanes for seven days at about 6 focused hours is about 126 h, of which gates, takes, merges and
reports take roughly a third, so P0 and P1 fit and the P2 items (VC-16, VC-17) are the buffer, dropped first.
If only two lanes can run at once, keep A and B; lane C starts when A frees its slot (about D5) with VC-12
and VC-15, and VC-13 and VC-14 move to the next week.

## 5. Cross-area interfaces

| Area | We need | We give | Files both may touch |
|---|---|---|---|
| 01 narrative-quests | consent for `seat_cars` in `collect_call_city.json` and the seat state in `CollectCallWorld.in_vehicle()`; which faction gets the first turf and where (VC-14); confirmation that the car stays a tool, not a mission | places rules `alley_nearest`, `court_nearest`, `turf_point`; `vehicle_wrecked` for objectives (the port's `vehicle_wrecked(tag)` stub, `collect_call_world.gd:66-71`); a car leg option for long walks (348 s Harbor Road to Dock 9) | `data/tables/collect_call_city.json`, `data/tables/places.json`, `boot/collect_call/collect_call_world.gd` |
| 02 core-loop-economy | heat rules for car crimes (`vehicle_wrecked`, `vehicle_hijacked`; today only run-overs add heat via `pedestrian_struck`); consent and a call on street cars in the gauntlet and survival yard | the events; the street-cars hook and segment `cars` key | `data/tables/gauntlet.json`, `features/gauntlet/gauntlet_session.gd`, `features/police/city_heat.gd` (theirs) |
| 03 combat-balance | the time-to-wreck envelope and blast numbers (VC-03/04); OK on `car_blast`/`car_ram` rows (on top of n36's `signature_kills.json` additions); whether `car_blast`/`car_ram` are typed (`DamageTypes.ALIASES`) or untyped like ghost moves; one public seam in `damage_resist.gd` so car rows share the n36 path (`--damage-types`, `--light-floor`, `light_floor`); a car `light_floor` value; drive-by weapon rules | `vehicle_combat.json` (numbers editable by them), the weapon-vs-car table, the range car row | `signature_kills.json`, `hit_feel.json`, `features/arena/arena_walls.gd`, `arena_dodges.gd`, `boot/collect_call/collect_call_stage.gd`, `features/combat/damage/damage_resist.gd`, `damage_types.gd` (theirs) |
| 04 ai | add car boxes to `EnemyPit.cover` (or grant the line); adopt `StageCells.first_solid` for guard sight on the city before VC-15 turns on (director decision; we freeze its signature on D4); keep cars in the street's route map; traffic decisions stay yours (routing, fleeing burning wrecks, police ramming and roadblocks); wave code that requests arrivals (VC-17) | `ArenaCarCombat.cover_boxes()`, `StageCells.first_solid`, `VehicleArrival` API, `vehicle_wrecked`; police cars as bodies (hijack, damage, wreck) | `features/combat/ai/enemy_pit.gd`, `enemy_senses.gd` (theirs), `features/police/*` (theirs) |
| 05 graphics-art | director decision: 05 takes the car combat art follow-ups (the burning flame on an intact card, the ink-out wreck fade, debris) as freed capacity after our D4 takes; later also alley ground and corner parapets, knocked-prop decals, turf dressing, the look below 32 px/m. Our lanes ship v1 on existing art (`VehicleFire`'s flame started at the burn, the card `wear` for the fade, existing decals) | the takes and stills at fixed points that show each gap | `features/vehicles/art/*`, `features/city/art/*`, `data/tables/city_textures.json` |
| 06 frontend-ux | the "City drive" row in the n36 test-mode menu (four small edits in their files, VC-18: a `MODES` row, the `TestModeLaunch.CITY` path, two `en.po` strings, the flow script counting `MODES.size()`); the range hook line for the car row (VC-06c, `dev/range/range.gd`); HUD hints ("1: drive", "get out" on the fuse), maybe a car-hp chip or car hits in `CombatOverlays`; a settings toggle for steering mode and camera if the owner wants them; pad bindings in the car | `dev/sim/city_drive.tscn` (reads the `TestModeLaunch` handoff), `dev/range/range_cars.gd`, `car_damaged`, the seat state and fuse events | `dev/test_menu/*`, `dev/range/range.gd`, `data/loc/en.po`, `boot/collect_call/view/*`, settings files (theirs) |
| 08 performance | a bench arm with a real `VehicleService` car (the section 20 vehicles cost is unmeasured); the speed camera's widest frame cost; `VehicleService` cost with 6 wrecks + 8 cars; handheld `DeviceProfile.zoom()` with the speed camera | `VehicleAutopilot` to drive the bench route; `svc.last_us/max_us`; the drive course | `tools/bench/*`, `dev/bench/*` (theirs) |
| 09 code-health | KNOWN_FLAGS out of `boot/launch_args.gd` on D1 morning (director decision; we add flags only to the new home); SIM_FLAGS in `replay_log.gd` (204) and the gauntlet entry's list (`gauntlet.gd`, 288) split too, or accept our recorded regressions; retirement of `--traffic-yields`, `--bikes`, `--car-doors` if the owner agrees | the VC-01 split; new dev tools referenced from AGENTS.md rows (no orphan dev dirs) | `boot/launch_args.gd`, `core/replay/replay_log.gd`, `tools/debt/baseline.json` |
| 10 audio-feel | crash, `car_blast`, `car_fuse`, `car_ram`, `kerb_bump` sounds; shake and hit-stop sized by impact (our cues carry the impact) | the cue ids and their events | `data/tables/audio_cues.json`, `fx_triggers.json`, `camera.json` (shakes and hit-stops are theirs; the `car` mode row is ours) |

## 6. Calls for the owner

Shown on the director's verdict pages with stills and takes; D4 holds Calls 2-7 and 9, D7 the rest.

1. **Where cars enter play first.** (a) quest 1 street seat cars, key 1 drives; (b) parked cars as cover and
   explosives in the gauntlet street; (c) a "City drive" row in the n36 test-mode menu (free roam, no guns);
   (d) all three, staged. *Recommend (d): (c) from D2 for feel, (b) and (a) once the car-combat bars pass.*
2. **A car blast against Rivet.** (a) full damage; (b) half; (c) knockback only. *Recommend (b): it keeps the
   fuse a real threat without punishing his own rocket.*
3. **Shot while driving.** (a) the car soaks everything until it blows, then he is thrown out hurt; (b) the
   car soaks, he takes 25 % from D2 on; (c) no protection. *Recommend (b).*
4. **In-car camera.** (a) today: fixed 48 px/m, 7 m lead; (b) speed zoom 36 to 26 px/m, 10 m lead; (c) fixed
   32 px/m (the on-foot scale), 10 m lead. *Recommend (b): 1.6 s of road ahead at top speed instead of 0.96 s.*
5. **Steering.** (a) car-relative only (today); (b) screen-relative point-to-steer by default, car-relative as a
   setting; (c) per device: pad screen-relative, keyboard car-relative. *Recommend (c) after playing both.*
6. **Handling preset.** (a) shipped; (b) tight (sharper turn-in, kerb bump); (c) loose (more drift).
   *Recommend choosing after playing all three on the drive start; lean (b).*
7. **Burning, fuse and wrecks.** (a) today: a wreck blows at once and disappears at 45 s; (b) D2 burns, blows
   4 s later, the wreck lingers 90 s as cover, at most 6; (c) as (b), wrecks stay until the area unloads.
   *Recommend (b).*
8. **Drive-by.** (a) none (cars are for ramming and cover); (b) one-hand guns from the window; (c) any carried
   gun. *Recommend (b).*
9. **City layout.** (a) alleys and courts in downtown and the docks; (b) the whole city; (c) none this week.
   *Recommend (a).* 9b (with 01): which faction's turf is laid first, and where.
10. **Cars in the gauntlet.** (a) static props only: cover, explosives, ghost targets; (b) drivable too (ram
    through waves); (c) no cars in the street. *Recommend (a) now; (b) after the seat is judged in quest 1.*
11. **Breakable props** (if VC-16 lands). (a) hydrants, bins, bollards, benches and barriers knocked flat by
    cars and blasts, and the lamp posts, traffic lights and signs that cars now pass through knocked down too;
    (b) knock only the poles; (c) keep today's props. *Recommend (a).*

## 7. Out of scope / later

- **Road types** (two-lane avenues, a boulevard with a median, closed or pedestrian streets): they change the
  lane graph, junction reservation and native routing; needs `car_route_trails.gd` before/after U-turn counts,
  a new `test_city_lane_grid` rule and parity. Week 2 at the earliest.
- **Kerb-parked cars that become real cars** (promotion of the baked props into `VehicleService` bodies near
  Rivet): builds on VC-16's `CityEdits` to clear their cells; week 2.
- **Interiors and enterable doors**; rooftops.
- **Chase, race and delivery missions** (owner: not early); enemy drivers that pursue Rivet in combat stages
  (04 decides); police pursuit tactics (04).
- **New vehicle classes**: no new humongous vehicle (the King's throne-car stays the model and stays
  boss-owned, `docs/bosses/king.md`); whether Dent may seize it is an owner option left open there.
- **Rivet's explicit take-cover on a car** (`PlayerCover` spots on car boxes): after VC-02, with 03.
- **Section 20 vehicle bench arm**: 08 owns it; we give the autopilot.
- **BC7 / Deck tuning of the speed camera**: 08 and 06.
- **3D work**: frozen.

## 8. Builder briefs

Each block is pasted as one brief. The director fills `<base sha>`, the run folder and the report date.

### 8.0 Common rules (paste at the top of every lane brief)

```
You are a builder in the RTAI game repo (Godot 4.7, GDScript + the CitySim C++ GDExtension). Read AGENTS.md,
STANDARDS.md sections 6-9 and 20, and docs/week/2026-12-01/07-vehicles-city/PLAN.md (your items in full).
Unattended: never ask; decide, record the judgement in your report, go on.
Environment: export APPDATA=C:/Users/kazda/kiro/gtai-w07/appdata/<lane>; export
GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe. A fresh
worktree: run `node tools/dev/wt_init.mjs`; if native/godot-cpp is missing, copy it from another worktree and
build with scons (template_debug and template_release); never copy old DLLs. ONE Godot at a time. Every
windowed Godot launch adds the engine argument `--position 0,1440` (the secondary screen). After encoding a
take, delete the raw .avi files. The machine is shared: label any timing CONTENDED when other Godots run;
never quote a contended frame time as a verdict.
Git: commit by path (`git commit -m "..." -- <paths>`); never `add -A`/`.`/`-u`, stash, reset, amend, rebase
or skip the hook; never stage JOURNAL.md, REPORT.md or evidence/briefs/**. Commit each item as it lands.
Write set: edit only the files your lane owns; a shared file gets the smallest hook and is named in your
report; anything else is a line `NEED <area or lane>: <file> <what>` in your report, not an edit.
Debt: a .gd file at or over 200 lines is split before it grows; `node tools/debt/debt.mjs --check` must stay
clean; flags go into the KNOWN_FLAGS home 09 creates on D1 morning (never boot/launch_args.gd); a flag line in
core/replay/replay_log.gd or dev/gauntlet/gauntlet.gd (288 lines, hard stop 300) is recorded with
`--accept-regression="w07 <lane>: +N flag lines"` unless 09's move covers it; on `tighten`, run `--update`
and commit the baseline. Base: main with the n36 lanes merged (int-n36 502fba491 or later).
Flags: every behaviour change sits behind its flag (PLAN section 3 registry); absent or =off is the before,
byte-identical; sim-affecting flags go into ReplayLog.SIM_FLAGS. Never flip a default without the measured
bar AND the director saying the owner agreed.
Gates per item: `node tools/lint/lint.mjs`; `node tools/tests/run_unit.mjs --changed` (then the named tests
with --select); the item's scenarios with `node tools/tests/run_scenarios.mjs --only=<names>`; with the flag
absent, every digest named in the item's bar unchanged (quote them). Sim or generator changes: also
`node tools/tests/run_parity.mjs` and `"$GODOT_BIN" --headless --path project -s res://dev/bake_city.gd --
--check`. New logic files: commit, then `node tools/mutate/mutate.mjs --file=<path> --max=20` (generator code:
`--oracle=tests,bake-check`) and quote killed/(killed+survived). Before your last commit of the week:
`node tools/gate/run.mjs --reels` on your head, PASS.
Play: before each report, run res://boot/quest1.tscn and `res://dev/gauntlet/gauntlet.tscn -- --pick-view`
with your flags on, watch a take, and write two or three sentences on how it FEELS (gameplay first; colour
and small FX values are the director's).
Evidence: JSON and small stills under evidence/w07-<lane>/ (committed); videos and full stills under
C:/Users/kazda/kiro/gtai-masters/w07/<lane>/ with a frames.json listing each file and what it shows.
Decision lines: append one line per behaviour or flip to docs/decisions.md in the item's commit, in the model
of the --armed-run line: `- [2026-12-0X] DECISION vehicles/<topic> (w07 <lane>, VC-NN): <what changed>; <bar
numbers before -> after>; `--<flag>=off` = the before. Rejected: <...>. Re-check: <trigger>.` Baselines are
`MEASURE` lines; a golden re-bless is a `RE-BLESS` line naming what moved and why.
Report = your final message (the director saves it as docs/day/<date>/w07-<lane>/REPORT.md): how it feels
(3 lines); per item: commits, flag, the bar with before -> after numbers, evidence paths; takes; checks with
result lines (lint, unit, scenarios, parity, bake, mutation counts, gate); digests unchanged with flags off;
calls for the owner (options, the built default, the still or take that shows each); NEEDs; limits; next.
```

### 8.1 Lane A `w07-carcombat` (VC-01, 02, 03, 04, 05, 06, then 17)

```
Lane A car-combat. Branch w07-carcombat from main <base sha>, worktree C:/Users/kazda/kiro/gtai-wt/w07-carcombat.
Goal: cars become combat objects. A car stops rounds both ways, takes damage by damage type, burns at D2 and
blows after a fuse (blast, knockdown, chain to nearby cars, a fire patch), and its wreck lingers as cover under
a decay ledger. Then parked cars appear where the owner fights. Lane C builds on your ArenaWalls/ArenaDodges
seam from D4 (city cells stop rounds): keep it general (a moving box list with owners, a struck list).
Order and timebox:
D1 VC-01 (merge-ready by midday: no behaviour change, digests identical), then VC-02 VehicleCover + tests.
D2 VC-02 finish (ArenaWalls `moving` list, ArenaDodges records the car a round hit, ArenaCarCombat hook,
   cover_boxes() for 04) and VC-03 (vehicle_combat.json + schema with enemies.json-shaped car rows: resist,
   plate_ignore, light_floor; VehicleDamage.hurt_by through the n36 DamageResist path via one public seam in
   damage_resist.gd, only after the director confirms 03's consent; without it, NEED 03 and compose the factor
   from the public pieces that exist (DamageTypes.resisted_type, DamageResist.on, floor_on, is_light,
   MIN_K/MAX_K) so nothing but the clamp and the floor's max is repeated; the view-only car_damaged signal;
   blasts and fire patches hurt cars). Create the `ram` and `seat` blocks in vehicle_combat.json with the
   proposed numbers for lane B.
D3 VC-04 (fuse, VehicleBlast, arena damage `car_blast`/`blown`, wall shadow via blocks_kinds, chain, fire
   patch; weapon-id rows car_blast and car_ram copied from dent_blast and dent_car in signature_kills,
   hit_feel and audio_cues; cue rows car_fuse and kerb_bump in fx_triggers and audio_cues; event
   vehicle_wrecked(vehicle_id, cause) in events.gd + events.json). Expose per-tick car hits and blasts
   (car id, amount, weapon; car id, point, radius) for lane B's seat.
D4 VC-05 (DecayLedger wrecks: linger 90 s, fade 2 s, cap 6, room 2) and scenario_car_combat (arms: cover,
   damage table, blast/chain, ledger); the 20 s take at 48 px/m combo.
D5 VC-06 (station cars, features/gauntlet/gauntlet_cars.gd under --street-cars, two or three dressed
   segments, the range row: dev/range/range_cars.gd beside RangeDummies, its readout fed by car_damaged, one
   hook line in dev/range/range.gd only after the director confirms 06's consent).
D6 VC-06 gauntlet seeds 1-5; VC-17 only if everything above is green.
D7 gate with reels, report.
Owned: features/vehicles/{vehicle_service.gd (VC-01 only), vehicle_wrecks.gd, vehicle_cover.gd,
vehicle_blast.gd, vehicle_damage.gd, vehicle_fire.gd, vehicle_cards.gd, vehicle_view*.gd,
vehicle_contacts*.gd, vehicle_arrival.gd}, features/arena/{arena_car_combat.gd, arena_car_arrivals.gd},
data/tables/vehicle_combat.json + data/schemas/vehicle_combat.schema.json, features/gauntlet/gauntlet_cars.gd,
dev/range/range_cars.gd, your new tests, tests/scenarios/scenario_car_combat.gd, dev/showcase/car_combat_take.*.
Shared (smallest hook, name it): features/arena/arena_walls.gd, arena_dodges.gd;
features/combat/damage/damage_resist.gd (03: the one seam); dev/range/range.gd (06: one line); core/events/events.gd +
data/schemas/events.json; the four cue tables; data/tables/gauntlet.json segments and one line in
features/gauntlet/gauntlet_session.gd (only after the director confirms 02/03 consent); flag lines.
Never edit (after your VC-01 commit, which creates vehicle_controls.gd and its test): vehicle_body.gd,
vehicle_controls.gd, vehicle_profile.gd, vehicle_world.gd, vehicle_autopilot.gd, vehicle_handling.json,
arena_cars.gd (lane B), features/city/** and boot/collect_call/** (lanes B and C), features/combat/** except
through the hooks above (03/04).
Flags: --car-combat, --street-cars, --car-arrivals (absent = before).
Bars: PLAN VC-01..VC-06, VC-17. Must quote: hits on Rivet behind the car (off vs on), rounds stopped, the
time-to-wreck table per weapon (also with --damage-types=off and --light-floor=off), the range car readouts
against that table, the blast scenario numbers (deaths, knockdowns, chain count), wrecks drawn max and
svc.max_us, the gauntlet seed-7 digest with the flags off.
Decision lines: vehicles/split (VC-01, no behaviour), vehicles/car-cover, vehicles/car-damage,
vehicles/car-blast, vehicles/wreck-ledger, vehicles/street-cars (+ MEASURE for the time-to-wreck table).
Report extras: the weapon-vs-car table; every shared file you hooked with the line count before -> after;
NEEDs to 03 (numbers, typed ids, the DamageResist seam), 04 (cover adoption), 02 (heat on vehicle_wrecked),
06 (car hits in CombatOverlays, the range line). Art: ship on existing art; list each art gap with a still
for 05, who takes the flame, wreck fade and debris follow-ups after the takes (director decision).
```

### 8.2 Lane B `w07-drive` (VC-18, 10, 09, 07, 08, 11)

```
Lane B drive. Branch w07-drive from main <base sha>, worktree C:/Users/kazda/kiro/gtai-wt/w07-drive.
After the director merges lane A's VC-01 (D1) and VC-02/03/04 (D2-D3), bring them in with
`git merge --no-ff <integration branch>` (never rebase) before touching features/vehicles beyond your owned
files.
Goal: put the owner in the driver's seat. First a place to drive and the instruments (drive start, a
deterministic drive course, road-ahead seconds), then choosable feel (speed camera, screen steering, handling
presets), then the seat in combat stages (key 1 by a car), rams, and drive-by.
Order and timebox:
D1 VC-18 boot/drive_start.gd and dev/sim/city_drive.tscn/.gd (TestModeLaunch.attach, the seed and car
   flags from the ArenaArgs handoff, static car-feel overrides, DriveStart.apply; at most two hook lines in
   boot/world.gd are the day's only shared edit), VC-10 VehicleAutopilot + dev/sim/drive_course baseline JSON
   (MEASURE line), VC-09 CarCamera.road_ahead_s + baseline table. The menu row itself is 06's: ask the
   director for 06's four edits (MODES row, TestModeLaunch.CITY, two en.po strings, the flow script counting
   MODES.size()), or for leave to make them yourself.
D2 VC-09 speed camera (camera.json car row keys, CameraRig blend under --car-cam=speed), VC-10 screen
   steering in VehicleControls (cross/dot, no trig).
D3 VC-10 presets in vehicle_handling.json (shipped byte-identical, tight with the kerb bump via a new
   VehicleWorld.surface(), loose), course arms; film the three camera settings, both steer modes and the
   three presets on the drive start (combo, 1920x1080, 60 s each) for Calls 4-6. Start VC-07 flag-off.
D4 VC-07 seat: ArenaCars seat mode (player_pos, set_focus moves Rivet and toggles exposed, solid() from
   stage walls and cells, people_near from the city crowd, VehicleBody.seated, push_out skip), StagePilot
   gates and stub removal, seat_share from lane A's per-tick car hits, eject on the blast, quest 1 seat_cars
   (only after the director confirms 01 consent), CollectCallWorld.in_vehicle, Rivet's rig hidden while
   seated; scenario_quest1_drive.
D5 VC-08 ArenaCarRams (vehicle_combat.json ram block); port the camera the owner picked to quest 1's view
   through one hook.
D6 VC-11 drive-by under --drive-by; takes in quest 1 and on the city block (enter, ram a line, take fire,
   bail out before the fuse).
D7 gate with reels, report.
Owned: features/vehicles/{vehicle_controls.gd, vehicle_body.gd, vehicle_profile.gd, vehicle_world.gd,
vehicle_autopilot.gd}, core/render/car_camera.gd, data/tables/vehicle_handling.json (+ schema),
features/arena/{arena_cars.gd, arena_car_seat.gd, arena_car_rams.gd}, boot/drive_start.gd,
dev/sim/city_drive.*, dev/sim/drive_course.*, dev/showcase/drive_take.*, your new tests,
tests/scenarios/scenario_quest1_drive.gd.
Shared (smallest hook, name it): core/render/camera_rig.gd (197 lines: split first) and data/tables/camera.json
(the car row only; shakes and hit-stops are 10's); boot/world.gd (at most two lines, 199 today: pay them);
boot/city_vehicle_world.gd
(surface() for the kerb bump); boot/collect_call/stage_pilot.gd
(252 lines: the stub removal pays for the drive-by hook); boot/collect_call/view/cast_view.gd and
collect_call_view.gd (230 and 238 lines: pay every line); boot/collect_call/collect_call_world.gd and
data/tables/collect_call_city.json (01); the ram/seat blocks of vehicle_combat.json (after lane A's D2 merge);
flag lines. Cue rows (kerb_bump): NEED lane A, do not edit the cue tables.
Never edit: vehicle_service.gd, vehicle_wrecks.gd, vehicle_cover.gd, vehicle_blast.gd, arena_walls.gd,
arena_dodges.gd, arena_car_combat.gd (lane A), features/city/** (lane C); dev/test_menu/** and
data/loc/en.po only with the director's leave (06's).
Flags: --drive-start, --car-cam, --car-steer, --car-handling, --car-seat, --drive-by.
Bars: PLAN VC-07..VC-11, VC-18. Must quote: road ahead E-W/N-S at 28 m/s before -> after; zoom rate; the
course table per arm (lap ticks, wall contacts, hp lost, handbrake ticks, highest no-handbrake junction
entry); scenario_vehicle_drive trace identical on the shipped preset; the quest 1 digests unchanged with
--car-seat absent; the seated-under-fire numbers; the ram line results; drive-by hits and own-car damage.
Decision lines: vehicles/drive-start, vehicles/car-camera, vehicles/steering, vehicles/handling-presets,
vehicles/seat, vehicles/rams, vehicles/drive-by (+ MEASURE for the course and road-ahead baselines).
Report extras: how each camera/steer/handling setting feels to drive, in two sentences each; NEEDs to 06
(menu entry, hints, settings), 10 (sounds), 08 (bench arm with the autopilot).
```

### 8.3 Lane C `w07-city` (VC-12, 13, 15, 14, then 16)

```
Lane C city. Branch w07-city from main <base sha>, worktree C:/Users/kazda/kiro/gtai-wt/w07-city.
Goal: measure the city as a fight space, give downtown and the docks alleys and courtyards that quests can
find, make the city's buildings, props and parked cars stop rounds on the city stages, lay turf as data for
01's factions, and (stretch) make street props break.
Order and timebox:
D1 VC-12 dev/sim/city_audit.gd (+ AGENTS.md row) and the v35 baseline (JSON + PNG, MEASURE line).
D2 VC-13 alleys: zone keys alley_share/alley_props (absent = byte-identical: prove with bake --check before
   setting any key), the alley painter (T_PLAZA tiles, C_WALK cells, plain asphalt 72 + decals, dressing from
   existing rows), parapets toward openings in BlockPainter._edge, KerbDresser keeps mouths clear.
D3 VC-13 courts (court_share/court_props), places rules alley_nearest and court_nearest (CityPlaces +
   places.json), keys on for downtown and docks, GENERATOR_VERSION 35 -> 36, re-bless the golden list
   (RE-BLESS line), audit after.
D4 VC-13 mutation with --oracle=tests,bake-check, stills before/after at fixed points (combo 32 and 48 px/m,
   include a tilted facade into an alley). Merge the integration branch (lane A's cull seam, never rebase),
   then VC-15: StageCells.first_solid (DDA) and the quest 1 cull in boot/collect_call/stage_cover.gd under
   --city-cover (it also reads lane A's car boxes).
D5 VC-15: the city block's cell check (one line in ArenaStage), the query offered to 04 for sight, the
   quest1_input run with the flag; VC-14 refactor proof (base inheritance with rows unchanged =
   byte-identical bake).
D6 VC-14 faction key, CityZones.faction_at, turf_point rule, the placeholder turf (only once the director
   passes the owner's or 01's pick; otherwise ship the mechanism with no rect). VC-16 if time: split
   features/city/sim/city_sim_ref.gd and features/city/view/chunk_view.gd (both 200 lines), CityEdits, native
   clear_cells (CityCore + binding + GDScript twin + parity driver), the StageCells overlay, ChunkView
   re-records the quadrant; drive course rerun with breakables.
D7 gate with reels (parity and bake check included), report.
Owned: features/city/gen/*, features/city/city_edits.gd, data/tables/{city_district.json, places.json,
city_textures.json} + schemas, data/generated/city_chunks.sha256, boot/collect_call/stage_cover.gd,
dev/sim/city_audit.gd, your new tests; for VC-16 only: features/city/sim/*, native/sim_core/*,
native/binding/*, tests/parity/*, features/city/view/chunk_view.gd.
Shared (smallest hook, name it): boot/collect_call/stage_cells.gd; boot/collect_call/collect_call_stage.gd (286
lines: pay the hook line by moving a helper out); features/arena/arena_stage.gd (199 lines: one line);
AGENTS.md rows; flag lines (--city-cover, --props-break).
Never edit: features/vehicles/**, features/arena/** other than the one ArenaStage line (lanes A and B).
VC-15 rule (director decision): 04 adopts StageCells.first_solid for guard sight before --city-cover turns
on; land the query on D4, tell 04 its signature in your report and do not change it afterwards; the flag
stays default off until 04's adoption is merged. Bar: the DDA unit tests with a planted off-by-one caught;
quest1_input with the flag still pays, rounds stopped by buildings above 0; every quest 1 digest unchanged
with the flag absent.
Rules for the generator: downtown and docks only this week; no wall, barrier or solid prop on a zebra unless
the road is closed there (none is closed this week); traffic routing must not change (test_city_lane_grid
unchanged); re-bless the golden list once per GENERATOR_VERSION; check (do not assume) that quest 1, the city
replay and parity digests are unchanged, and name any that moved with the reason.
Bars: PLAN VC-12..VC-16. Must quote: the audit table per zone before -> after (alleys, courts, cover
per 100 m2, sight lines), bake --check result, zebra/lane-grid/zone-lint tests, the downtown traffic
stuck-rule count before -> after, mutation counts, quest1_input with --city-cover (pays, rounds stopped by
buildings, Rivet's damage taken), parity result (VC-16), the hydrant and lamp-post numbers (VC-16).
Play extra: once lane B's drive start is merged, drive and walk downtown from `--drive-start=toner_room`
through an alley and a court, film it, and say how the spaces feel to fight in.
Decision lines: city/audit (MEASURE), city/zones-v36-alleys-courts (RE-BLESS), city/places-alleys,
combat/city-cover, city/zone-base-faction, city/props-break.
Report extras: the stills list with place ids; NEEDs to 05 (alley ground variant, corner parapets, debris
decals), 01 (which places they want first), 04 (sight through alleys and city cells, guard routes), 03 (the
quest 1 balance shift under --city-cover).
```

### 8.4 Notes for the director

- Merge points: VC-01 to main on D1 midday; lane A's VC-02/03 by D2 evening and VC-04 by D3 evening so lane B's
  seat can use the car hits and lane C's VC-15 can call the cull seam from D4.
- Verdict pages: D4 (car cover and blast take, three camera settings, two steer modes, three handling presets,
  alley and court stills; Calls 2-7, 9) and D7 (the seat in quest 1 and on the city block, rams, drive-by,
  street cars, breakables if landed; Calls 1, 8, 10, 11).
- Default flips this week happen only with a passed bar and the owner's pick; expected candidates: `--car-combat`
  where cars exist, `--car-cam=speed`, one steering mode, one handling preset.
- Consents to route before the lanes need them (n36 files): 06 for the menu row (`dev/test_menu/*`, `en.po`,
  D1-D2) and the range hook line (`dev/range/range.gd`, D5); 03 for the `damage_resist.gd` seam (D2); 04's
  `first_solid` adoption lands after lane C's D4 query and before `--city-cover` flips; 09's KNOWN_FLAGS move
  lands D1 morning, before any lane adds a flag.

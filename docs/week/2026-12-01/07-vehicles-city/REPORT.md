# Area 07 vehicles-city: builder report (session 1, 2026-12-01/02)

The harness refused the builder's write, so the director saved this report from the builder's final message. One builder covered all three lanes.
- **Branch:** `wk-07-vehicles`, last commit `b297f2931`; int-week merged once (`2b99707a0`).
- **Evidence:** `evidence/week/07-vehicles-city/`.
- **Gate:** passes except one unit test (5,462 pass, 1 fails). It is 09's flag-registry test, which pins the exact list of sim flags, so any new sim flag fails it. The director has since changed it on int-week to a check that the old list is still included.
- **Flags:** every new behaviour is behind a flag that is off by default, and the flag-off build is byte-identical to before.

## How it feels
Quest 1 and the gauntlet were not played, so this section reports measurements only.
- **Behind a sedan:** with car combat on, 1 of 75 pistol rounds reached Rivet, against 75 of 75 with it off.
- **Rocket into parked cars:** a rocket into three parked cars sets off a ripple. The middle car blows on the impact tick and the two beside it 4 s later.
- **Speed camera:** at top speed it shows 1.67 s of road ahead east-west, up from 0.96 s.

## Items

| Item | Status | Commit | Flag (default / before) |
|---|---|---|---|
| VC-01 file split | DONE | `5eedfaad9` | none |
| VC-12 city audit | DONE | `53d9df4d6` | none (dev tool) |
| VC-09 camera | DONE except the films of each setting | `e7cd3a9b9`, `0c35712ae` | `--car-cam` (fixed / fixed) |
| VC-10 course, presets, steering | DONE except films | `b190b09f6`, `9e3b89459` | `--car-handling` (shipped), `--car-steer` (car) |
| VC-02 cover + VC-03 damage | DONE | `61d99cb33` | `--car-combat` (off / off) |
| VC-04 fuse, blast, chain | DONE except the take | `51d0a09b7` | `--car-combat` |
| VC-05 wreck ledger | DONE except the timing number | `a12f0ea94` | `--car-combat` |
| VC-18 drive start | DONE except the menu row (06's files) | `32ecce1f1` | `--drive-start` (dev) |
| VC-15 `first_solid` + quest 1 cull | DONE; the flag stays off until 04 uses it for guard sight | `f2feb3bdc`, `7871abd07`, `b297f2931` | `--city-cover` (off) |
| VC-07 seat | PARTIAL | `7871abd07` | `--car-seat` (off) |
| VC-08 rams | DONE in unit tests; no scenario yet | `7871abd07` | `--car-seat` |
| VC-06, 11, 13, 14, 16, 17 | NOT STARTED | | |

VC-07 is missing three pieces:
- `seat_cars` in `collect_call_city.json` (01's file);
- hiding Rivet's rig while he is seated;
- `scenario_quest1_drive`.

## Measured (bar → result)

### VC-01 file split
Nine car scenarios write byte-identical evidence. Only the wall-clock `service_us` differs.

### VC-12 city audit
The audit runs in about 45 s (bar: under 90 s), and its unit test has 9 cases. The baseline for city generator v35, in `audit_v35.json`:

| Zone | Cover per 100 m² | Parked cars per 100 m of kerb | Alleys / courts |
|---|---|---|---|
| mixed | 2.474 | 4.98 | 0 / 0 |
| downtown | 2.661 | 4.894 | 0 / 0 |
| docks | 2.309 | 4.886 | 0 / 0 |

### VC-09 camera
At 28 m/s, the road visible ahead:
- east-west: 0.96 → 1.67 s (bar 1.6);
- north-south: 0.68 → 1.14 s (bar 1.1).

The zoom changes by at most 6 px/m per second.

### VC-10 course, presets, steering
The bot finishes the course in every arm.

| Arm | Lap ticks | Contacts | hp lost | Sidewalk ticks | Max slip | Best clean junction entry |
|---|---|---|---|---|---|---|
| shipped, car steer | 1664 | 0 | 0 | 0 | 1.39° | 14.48 m/s |
| tight, car steer | 1653 | 0 | 0 | 0 | 5.29° | 16.47 m/s |
| loose, car steer | 1678 | 0 | 0 | 0 | 1.25° | 13.41 m/s |
| shipped, screen steer | 2169 | 2 | 7.89 | 330 | 66.26° | 11.45 m/s |

- **Tight preset:** it gains 2 m/s on the shipped baseline, not the planned 3. The shipped baseline is 14.5 m/s, not the plan's estimated 12.
- **Screen steering:** the poor numbers come from the bot driving it badly, so they say nothing about the mode itself.
- **Shipped preset:** the drive, carnage, yield, car_knocks_rivet and quest1_dent scenarios write byte-identical evidence.

### VC-02 cover
- **Hit box:** the planned three square boxes stopped 34 % of near misses at 45°, so the car uses one box aligned with the drawn hull instead.
- **Fan of 200 rounds:** 100 % stopped at every heading (bar ≥95 %).
- **Rounds ending 0.3 m short of the car:** 0 % stopped (bar ≤10 %).
- **`scenario_car_combat`:** Rivet was hit by 75 of 75 rounds with car combat off. With it on he was hit once, by the car's own blast, and the car stopped 75 of 75 rounds.

### VC-03 damage
Hits to wreck a sedan:

| Weapon | Hits to wreck | Envelope |
|---|---|---|
| pistol | 16 | 12–20 |
| machine pistol | 32 (3.2 s) | 2–4 s |
| gatling | 32 (1.6 s) | 2–4 s: **fails, too fast** |
| shotgun | 7 shells | 5–9 |
| plasma | 4 | 3–6 |
| hand cannon | 4 | |
| rocket | 130 car hp from one hit (a wreck) | |

A molotov only reaches D1. With `--damage-types=off`, every weapon's factor is 1.0.

### VC-04 fuse, blast, chain
- **The ripple:** the middle car blows on tick 79 and its two neighbours on tick 319.
- **Cops within 3 m:** none survive. One is killed by the car blast and two by the rocket's splash, with one knockdown.
- **Robot thugs:** both take damage.
- **Repeatability:** the result is deterministic.

### VC-05 wreck ledger
With 8 wrecks made 7 s apart, at most 6 exist at once. The 300 µs service-time bar is not claimed, because the machine was busy.

### VC-15 city cover
- **Tests:** the line-walk (DDA) unit test has 8 cases; mutation score 7/10.
- **With `--city-cover`:** quest 1 still pays and replays identically. The city stops 29 rounds, with 0 deaths.
- **With the flag absent:** `scenario_quest1_input` keeps its pinned hash `1111b382…`.
- **Earlier failure:** the first gate run failed the prologue pilot and city fight because an `ArenaStage` override was bypassed. `b297f2931` fixed it.

### VC-07 seat
Unit tests:
- in reach, Rivet gets in and rounds no longer hit him;
- from damage stage D2, hits reach him;
- a blast throws him out.

### VC-08 rams
Unit tests:
- a hit at 10 m/s kills a patrol cop; 4 m/s knocks him down.
- a plain robot leaves the car with 83 % of its speed.
- a war machine slows a 15 m/s sedan to 37 % and loses 11.5 % of its hp.

### VC-18 drive start
`main.tscn --drive-start=toner_room --car-cam=speed` and `city_drive.tscn` both run to the end without errors.

## Shared files hooked
- **Arena:** `arena_walls.gd` +19 (moving boxes), `arena_dodges.gd` +1, `arena_projectiles.gd` 1 line changed.
- **Stage and world:** `collect_call_stage.gd` 286 → 282, `stage_pilot.gd` 252 → 253 (debt ledger), `world.gd` 199 → 200.
- **Camera:** `camera_rig.gd` 197 → 191 (`camera_rig_events.gd` split out).
- **Data:**
  - `events.gd` and `events.json`: `vehicle_wrecked`.
  - `camera.json`: a car `speed` block.
  - `vehicle_handling.json`: `presets`.
  - `car_blast` and `car_ram` rows in `signature_kills.json`, `hit_feel.json` and `audio_cues.json`.
  - `launch_flags.json`: 7 rows.
- **Debt ledger:** 3 `dev/sim` lines and 1 `stage_pilot.gd` line.

## Decision lines
- [2026-12-02] DECISION vehicles/split (w07 VC-01): `VehicleControls`, `VehicleWrecks`, `VehicleContactsPeople` and `VehicleViewMarked` are split out of the vehicle files that were at their size cap, with no behaviour change. Nine car scenarios write byte-identical evidence.
- [2026-12-02] MEASURE city/audit (w07 VC-12): city generator v35. Cover per 100 m²: mixed 2.474, downtown 2.661, docks 2.309. Parked cars per 100 m of kerb: 4.98, 4.894, 4.886. 0 alleys and 0 courts (`evidence/week/07-vehicles-city/audit_v35.json`). Re-check on every GENERATOR_VERSION bump.
- [2026-12-02] DECISION vehicles/car-cover (w07 VC-02): cars stop rounds both ways, using one box aligned with the hull; three square boxes stopped 34 % of near misses at 45°. Fan: 100 % stopped, 0 % of rounds ending 0.3 m short. Rivet behind a sedan: hit by 75 → 1 of 75 rounds. Flag `--car-combat` (experiment, before off, sim true; retire: owner verdict). Rejected: square boxes.
- [2026-12-02] DECISION vehicles/car-damage (w07 VC-03): cars take typed damage through DamageResist's row parser (sedan 8 hp units; blast 2.0, plasma 1.5, pierce 0.5). MEASURE hits to wreck:
  - pistol 16;
  - machine pistol 32;
  - gatling 32 (1.6 s, under the 2–4 s envelope);
  - shotgun 7;
  - plasma 4;
  - rocket 130 car hp.
- [2026-12-02] DECISION vehicles/car-blast (w07 VC-04):
  - **Fuse:** damage stage D2 lights a 4 s fuse; a car wrecked outright blows at once.
  - **Blast:** 3 hp within 4.5 m, and Rivet takes ×0.5 (Call 2 b).
  - **Chain:** 60 car hp within 3.5 m.
  - **Fire:** a 24 s fire patch.
  - **No blast:** crash, Dent and Tonnage wrecks never blast.
  - **Scenario:** impact tick 79, neighbours tick 319.
- [2026-12-02] DECISION vehicles/wreck-ledger (w07 VC-05): under `--car-combat`, wrecks linger 90 s, fade over 2 s, are capped at 6, and need room 2 (DecayLedger). With it off, `wreck_s` stays 45.
- [2026-12-02] DECISION vehicles/car-camera (w07 VC-09): `--car-cam=speed` eases the zoom from 36 to 26 px/m with speed, and the lead is capped at 10 m. Road ahead at 28 m/s: 0.96 → 1.67 s east-west, 0.68 → 1.14 s north-south. Zoom changes at most 6 px/m per second. Flag (experiment, before fixed, sim false; retire: owner verdict).
- [2026-12-02] DECISION vehicles/handling-presets + vehicles/steering (w07 VC-10): the shipped, tight and loose presets are in data, and shipped is bit-identical to before. Screen-relative steering uses cross and dot products. Best clean junction entry: shipped 14.48, tight 16.47, loose 13.41 m/s; screen steering 11.45. Flags `--car-handling` and `--car-steer` (experiments, sim true).
- [2026-12-02] MEASURE vehicles/drive-course (w07 VC-10): shipped preset, car steering: lap 1664 ticks, 0 contacts, 0 hp lost, 0 sidewalk ticks.
- [2026-12-02] DECISION vehicles/drive-start (w07 VC-18): `--drive-start=<place | x,y>` starts free roam beside a parked sedan. `dev/sim/city_drive.tscn` is the scene for the test-menu row. Flag (dev, sim true; retire: keep).
- [2026-12-02] DECISION combat/city-cover (w07 VC-15): `StageCells.first_solid(a, b) -> Vector2` (a grid line walk, signature frozen for area 04). `--city-cover` stops quest 1 rounds at city cells: 29 stopped, quest 1 still pays and replays identically. Flag (experiment, before off, sim true). It stays off until area 04 uses it for guard sight.
- [2026-12-02] DECISION vehicles/seat + vehicles/rams (w07 VC-07/08): `--car-seat` seats Rivet in stage cars. He is hidden, takes a 25 % share of hits from damage stage D2, and a blast throws him out. Rams deal 0.25 × (v − 3) hp and knock down from 4 m/s, with mass by kind for big machines. Flag (experiment, sim true).

## Needs
- **09:** make `test_flag_registry` check that the old sim list is still included, not that the list is exact. The director has done this on int-week.
- **03:**
  - Confirm the car numbers: the gatling's 1.6 s is under the envelope, and the molotov only reaches D1.
  - Cars still call the private `DamageResist._row`. Move them to the public seam: 03 has now merged `DamageResist.factor_row`.
  - Decide whether `car_blast` and `car_ram` should be typed.
- **04:**
  - Use `StageCells.first_solid` for guard sight before `--city-cover` turns on.
  - `ArenaCarCombat.cover_boxes()` is ready for `EnemyPit.cover`.
- **06:**
  - The City drive menu row: a `MODES` row, `TestModeLaunch.CITY`, two `en.po` strings, and the flow test's count.
  - Hints for driving and getting out on the fuse.
  - Car hits in `CombatOverlays`.
- **01:** consent for `seat_cars` in `collect_call_city.json` and for `CollectCallWorld.in_vehicle()`.
- **05 art gaps (no stills yet):**
  - flame on an intact burning car;
  - wreck fade (`VehicleWrecks.alpha()` exists, nothing draws it);
  - debris;
  - hiding Rivet's rig while he is seated.
- **05 GA-08 `PropCards` hook:** 07 agrees. Key it off the `city_textures` `solid` flag, the same rule `first_solid` uses.
- **02:** heat on `vehicle_wrecked`.
- **10:** `car_fuse` and `kerb_bump` sounds.
- **08:** a bench arm can drive with `VehicleAutopilot`.

## For the owner
- **Calls 2 to 7:** each recommended option is built behind its flag, default off. No films or stills were taken this session.
- **Next:**
  - films of the camera settings and the handling arms;
  - VC-06 street cars and range;
  - VC-11 drive-by;
  - VC-13 alleys and courts (needs a generator re-bless);
  - VC-14 turf.


## Session 2 (2026-12-02; saved by the director from the builder's final message)

Last commit `f1127854e`, with int-week merged. The full unit suite passes on that head (5585 passed, 0 failed), and so do six key scenarios: quest 1 input, quest 1 city cover, car combat, prologue pilot, city fight and vehicle drive. The full evidence gate was not re-run.

| Item | Status | Commits |
|---|---|---|
| Merge int-week; cars on `DamageResist.factor_row` | DONE | merge, then "car factor through factor_row" |
| Films of camera and handling | DONE | `c62fefc7f`, `d17575712` |
| VC-06 street cars | PARTIAL | `c62fefc7f`, `f1127854e` |
| VC-11 drive-by (C8 b) | DONE (unit tests only) | `c62fefc7f` |
| VC-09 wide camera (Call 4 c) | DONE | `c62fefc7f` |
| Hooks for 06 | DONE | `d17575712` |
| VC-13, VC-14, VC-16, VC-17 | NOT STARTED | VC-13 is a 12-hour generator change, and its golden images must be blessed again |

### Car damage
The car factor is now `DamageResist.factor_row(armour, weapon, 1.0)`. The table of hits needed to wreck a car is unchanged.

### Films
- **Scene:** `res://dev/showcase/drive_take.tscn` drives the autopilot round a left-turn loop with traffic off.
- **Takes:** six 40-second takes, in `C:/Users/kazda/kiro/gtai-masters/w07/drive/`:
  - `cam_fixed`, `cam_speed`, `cam_wide`;
  - `handling_tight`, `handling_loose`;
  - `steer_screen`.
- **Stills:** `evidence/week/07-vehicles-city/takes/`.

### Wide camera
`--car-cam=wide` is 32 px/m with a 10 m lead. At 28 m/s that gives 1.42 s of road ahead east-west and 0.99 s north-south.

### VC-06 street cars
`--street-cars=on` parks two cars in each of three gauntlet segments, using the data in `vehicle_combat.json` `street_cars`. 02's `gauntlet.json` is untouched. The cars are low cover, draw no RNG, and hook in with one line in `gauntlet_session.gd`.

Average bot, gauntlet seeds 1–5, waves reached with the flag off and on:

| Seed | Off | On |
|---|---|---|
| 1 | 10 | 10 |
| 2 | 5 | 5 |
| 3 | 7 | 5 |
| 4 | 6 | 6 |
| 5 | 8 | 6 |

All ten runs ended in a death, none in a stall. Not done: the range car row, which needs a hook in 06's `range.gd`.

### VC-11 drive-by
With `--drive-by=on`, a one-hand gun fires from the window on the side Rivet aims at:
- the shot starts 1.1 m across the car;
- it bends up to 4° in a fixed pattern by tick;
- fire rate is ×0.75.

Two-hand guns refuse to fire. Tested at unit level only.

### For 06
- **Car combat:** `ArenaCarCombat.of(arena: CombatArena) -> ArenaCarCombat`. Returns null without car combat. It has a signal `car_damaged(car_id, amount, weapon, at)`.
- **Screen anchor:** `ArenaCarCombat.screen_anchor(car: VehicleBody) -> Vector2` gives the hull centre in world px.
- **Drive hint:** `ArenaCarSeat.near_car(service: VehicleService, at: Vector2) -> VehicleBody` is for "1: drive".
- **Get-out hint:** `ArenaCarSeat.in_car(service: VehicleService) -> VehicleBody` is for "get out". Use it with `ArenaCarCombat.burning(car.id)`.

### Decision lines (session 2)
- [2026-12-02] DECISION vehicles/street-cars (w07 VC-06): `--street-cars` parks the `vehicle_combat.json` `street_cars` in the gauntlet window as static low cover that draws no RNG. Average bot, waves reached off → on: 10→10, 5→5, 7→5, 6→6, 8→6; no stalls. Flag (experiment, before off, sim true; retire: owner verdict). Re-check: owner Call 10.
- [2026-12-02] DECISION vehicles/drive-by (w07 VC-11): `--drive-by` fires a seated one-hand gun from the window on the side Rivet aims at (rate ×0.75, a fixed 4° bend pattern); two-hand guns refuse. Flag (experiment, before off, sim true; retire: owner verdict). Re-check: owner Call 8.
- [2026-12-02] DECISION vehicles/car-camera (w07 VC-09): `--car-cam=wide` (32 px/m, 10 m lead) gives Call 4 option c its own setting.

### Answers and needs
- **To the director:**
  - 09 may move `stage_cells.gd` to core. Keep `first_solid(a, b) -> Vector2` and `first_solid_in` unchanged.
  - 05's `PropCards` hook is OK.
- **06 needs to add:**
  - the range car row;
  - the drive hints and car hits;
  - a hint when a two-hand gun refuses a drive-by.
- **03:** please tune `drive_by.rate_k` and `drive_by.spread_deg`.

### For the owner
- **Calls 4, 5 and 6:** watch the six takes in `gtai-masters/w07/drive/`.
- **Call 8:** drive-by is built as option b.
- **Call 10:** street cars are built as option a.


## Session 3 (2026-12-02; saved by the director from the builder's final message)

The full evidence gate passes on `a5f86481a`: lint 22/22; unit 5691 passed, 0 failed; scenarios 71/71; parity exact; selftest and the export audit pass.

| Item | Status | Commits |
|---|---|---|
| VC-13 alleys and courts | DONE in downtown; docks not done | `2c9e7bc03` (code only; byte-identical while the data keys are absent), `a5f86481a` (keys on, v36, re-bless) |
| VC-14, VC-16, VC-17 | NOT STARTED | |

### What VC-13 does
- **Alleys:** a downtown block can get an 8 m alley across tile row 6, open onto both side streets.
- **Courts:** a block without the 2×2 big building can get a 24 m court, with one 8 m mouth on the south street.
- **Exclusions:** plaza blocks get neither.
- **No routing change:** openings are walkable plaza cells, so traffic, the sim and native code are unchanged.
- **Buildings:** they get a parapet facing the alley.
- **Mouths:** the kerb in front of an opening stays clear.
- **Dressing:**
  - alleys: a trash can, a wreck, a barrier and a sedan;
  - courts: a trash can, a barrier and a wreck.
- **Places:** new rules `alley_nearest` and `court_nearest`, and new places `downtown_alley` and `downtown_court`.
- **Old generator kept for A/B:**
  - with the keys absent, the bake is byte-identical to the v35 goldens;
  - `city_audit --openings=off` paints v35;
  - `--district=<file>` dry-runs new keys.

### Audit v35 → v36
Files: `evidence/week/07-vehicles-city/audit_v36.json` and `.png`.

| Per 100 downtown blocks | v35 | v36 | Bar |
|---|---|---|---|
| Alleys | 0 | 44, each with 2 entrances | 1 per 3 blocks: met |
| Courts | 0 | 15, each with 1 mouth | 1 per 8 blocks: met |
| Fewest cover pieces in a court | | 7 | at least 4: met |
| Longest sight line in a court | | 32 m | at most 18 m: **not met** |
| Cover per 100 m² | 2.661 | 2.417 | |
| Parked cars per 100 m of kerb | 4.894 | 5.363 | |

- **Sight line:** the 32 m line runs from the court's back wall straight out through its mouth.
- **Parked cars:** the count rises because the alley sedans and wrecks are counted as parked cars.

### Tests
- **New:** `test_city_openings.gd`, 5 cases.
- **Adapted:** `test_city_places` and `test_city_zone_grounds`.
- **Not done:**
  - the mutation run (`--oracle=tests,bake-check`);
  - the before/after stills;
  - the 60 s downtown traffic stuck-rule count.

### Decision line
- [2026-12-02] RE-BLESS city/zones-v36-alleys-courts (w07 VC-13): downtown `alley_share` 0.6 and `court_share` 0.45; GENERATOR_VERSION 35 → 36. Every golden line moved (the version stamp), plus the downtown chunks and the kerbs in front of openings.
  - Audit: 44 alleys and 15 courts per 100 downtown blocks; at least 7 cover pieces in every court; the longest court sight line is 32 m against the 18 m bar.
  - Rejected: the whole city (owner call 9 a).
  - Deferred: the docks, which need a pass for their merged blocks.
  - Re-check: owner call 9 stills; the docks.

### Needs
- **05:**
  - alley ground art (alleys use the plain asphalt);
  - corner parapets (a court's inner faces have none).
- **01:** `downtown_alley` and `downtown_court` are ready as quest places.

### Next
1. Docks openings.
2. The VC-13 mutation run and stills.
3. VC-14 turf seam.
4. VC-16 breakable props (high risk: native code and parity).
5. VC-17 car arrivals.


## Session 4 (2026-12-02, second builder)

Started from `213f11c9a` with int-week merged (fast-forward to `37b3a5b88`) and the city re-baked.

| Item | Status | Commits |
|---|---|---|
| VC-13 docks alleys (call 9 a) | DONE | `5c9e1a392` (code, keys absent: `bake --check` matches the v36 golden), `becf5ecb5` (keys on) |
| VC-13 court sight lines ≤ 18 m | DONE | `becf5ecb5`, props fixed in `09fc8c41f` (v39, see below) |
| VC-13 mutation and stills | DONE | mutation run on `becf5ecb5`; stills in `becf5ecb5` |
| VC-14 turf seam | DONE (placeholder turf; the faction is the owner's call 9 b) | `a78106708` (refactor, bake byte-identical), `27ae1cb89` (turf, v38) |
| VC-16 breakable props (call 11 a) | DONE behind `--props-break` (off) | `89bce03db`, `6b6001d04`, `666a081a9`, `a3f637186`, `8814818db` |
| VC-17 car arrivals | PARTIAL: the mechanism and its bar; no stage hook, no flag | `280e3673c` |
| Merge int-week (03 session 2); car pierce 0.5 → 0.4 (03's answer) | DONE | `ea344e4c6`, `09fc8c41f` |

### Car damage retune (03's answers)
- **Pierce resist:** `vehicle_combat.json` car pierce resist 0.5 → 0.4. The gatling now wrecks a sedan in 40 rounds: 2.0 s spun up, 2.5 s from cold, inside the 2-4 s envelope (it was 32 rounds, 1.6 s).
- **Light guns:** unchanged, because the light floor holds them at 0.5. The pistol still takes 16 rounds; with the floor off it reads 0.4.
- **Hits to wreck now:** pistol 16, machine pistol 32, gatling 40, shotgun 7, plasma 4, hand cannon 4.
- **Untyped hits:** `car_blast` and `car_ram` stay untyped for resistance. They read as blast and blunt for deaths only, so a robot that is 2× weak to blast does not take a car explosion twice.

### VC-13 docks alleys
- **Rule:** `CityOpenings.dock_row` picks one warehouse row (v 1-3, never the yard row) of a docks long block under the docks row's `alley_share` (0.5; props crates, dumpster, barrier). The alley is 8 m wide and 104 m long, open onto both kept north-south streets.
- **Excluded:** whole-yard blocks, blocks that meet the quay, and so Dock 9's block. `test_city_dock_alleys` checks Dock 9's block has no opening; `test_stage_dock_place` and `scenario_quest1_input` pass unchanged.
- **Kept rules:** the kerb before both ends stays clear; warehouse roofs take a parapet facing the alley; a yard's loading apron never faces an alley.
- **Place:** `dock_alley` (rule `dock_alley_nearest`).
- **Audit:** docks 0 → 56 alley windows (each alley spans two 64 m audit windows).

### VC-13 court cover
`court_cover` (downtown row) places nine fixed pieces, stamped as C_PROP and replacing the random corner props:
- a planter screen 4 m inside the mouth, 12 m wide, with a newsstand stub that splits the entry;
- a tree-grate grove in the middle;
- planter buttresses and inner pieces;
- bike-rack wings.

The first version (v37) used planter beds, the coffee kiosk and tree benches. Those are downtown's once-a-block plaza singles, so the full gate failed `test_city_plaza_singles`. v39 swaps in plain plaza props and keeps the same rects.

| Downtown courts | v36 | v39 | Bar |
|---|---|---|---|
| Longest sight line | 32 m | 18 m | ≤ 18 m: met |
| Fewest cover pieces | 7 | 7 | ≥ 4: met |
| Courts / entrances | 15 / 1 each | 15 / 1 each (no pocket split off) | |
| Cover per 100 m² (zone) | 2.417 | 2.391 | |
| Parked cars per 100 m kerb | 5.363 | 5.113 (the court wrecks are gone) | |

Evidence: `evidence/week/07-vehicles-city/audit_v37.json`, `audit_v38.json` and `audit_v39.json` (each + `.png`). v39 is current.

### VC-13 mutation (`--oracle=tests,bake-check`, `--max=8`, at `becf5ecb5`)
`features/city/gen/opening_painter.gd`: 8 of 8 killed (100 %; tests 3, golden 5), bar 70 %.

### Stills (32 and 48 px/m, combo look, `dev/showcase/city_frame.tscn --places=...`)
`evidence/week/07-vehicles-city/stills/`:
- `court_{32,48}ppm_{v36,v39}.jpg`
- `dock_alley_{32,48}ppm_{v36,v37}.jpg`
- `alley_{32,48}ppm_v36.jpg` (the downtown alley is unchanged in v37)
- `turf_{32,48}ppm_{v37,v38}.jpg`

The full-size PNGs are in `C:/Users/kazda/kiro/gtai-masters/w07/city/`. `city_frame` gained `--at=x:y,...` and `--places=id,...`.

### VC-14 turf seam
- **Rows:** zone rows take `base` (inherit every key of another row, chains up to 4 deep, unknown or circular bases stop) and `faction`.
- **Lookups:** `CityZones.faction_at(at: Vector2) -> StringName` and the places rule `turf_point`.
- **Refactor proof:** with the data unchanged, `bake --check` matches the v37 golden (`a78106708`). `test_city_zone_base` has 6 cases.
- **Placeholder turf:** `turf_a` (base `mixed`, faction `unassigned`) on chunks 1-3 × 11-13, far from quest 1. It uses existing art only (barricades, barrel clusters, dumpsters, crates) and `alley_share` 0.4. GENERATOR_VERSION 37 → 38. Place `turf_a`.
- **Audit v38:** turf_a 2.316 cover per 100 m², 15 alley windows; the other zones are unchanged.
- **How it reads:** in the stills the turf looks like an ordinary street with gang clutter. That is the plan's named risk: the seam is the value until 05 draws turf art and 01 names the faction.

### VC-17 car arrivals (mechanism)
`VehicleArrival` (features/vehicles) drives a path on `VehicleAutopilot`'s steering, lines up on an 18 m run-in along the mark's heading, brakes to stop on the mark (handbrake for the last metre), emits `arrived(car_id)` once and holds still.

Seeds 1-5 (`test_vehicle_arrival`):

| Seed | Ticks | Miss | Heading error |
|---|---|---|---|
| 1 | 1488 | 0.629 m | 0.00° |
| 2 | 1411 | 0.627 m | 0.00° |
| 3 | 1348 | 0.628 m | 0.00° |
| 4 | 1263 | 0.630 m | 0.02° |
| 5 | 1188 | 0.627 m | 0.00° |

Bar: within 1 m and 15°. Met. The same seed replays the same pose.

Not done: `ArenaCarArrivals`, the crew spawn and the `--car-arrivals` flag. They need 04's wave request and roster API, so no flag row was added for a hook nothing calls yet.

### VC-16 breakable props (owner call 11 a), added after the coordinator's go
- **What breaks:** `city_textures` rows carry `breakable`. They are the smalls (hydrant, trash can, mailbox, bench, bollard, police barrier, barricade, litter bins, news boxes) and the poles (lamp, traffic light, sign).
- **The rule:** under `--props-break`, a car at 6 m/s or more whose hull touches one knocks it flat. The car keeps 85 % of its speed and loses 4 hp. A car blast (`ArenaCarBlasts`) knocks every breakable within its `blast_m`.
- **Sim:** `CityEdits` (features/city) is the ledger of knocked commands for each resident chunk; a dropped chunk forgets its knocks. The knocked prop's own footprint cells open, and cells another standing prop covers never do. `CityResidency.restamp` stamps the resident chunk again.
- **Native:** none. `stamp_chunk` is already exact in the native core and the GDScript reference, so no `clear_cells` was added. No DLL rebuild was needed. Parity was exact before and after: 1200 steps, planted mutation caught at step 629.
- **View:** `ChunkView` re-records a chunk when its knock count moves, skips the knocked prop and its shadow, and draws it flattened and dimmed (`ChunkViewMarks`).

Bar (`test_props_break_drive`, the real streamed city, sedan at 15 m/s):

| Hit | Speed before → after | Kept | hp lost | Bar |
|---|---|---|---|---|
| A solid small | 12.34 → 10.37 m/s | 0.84 (drag included) | 4 | 10-20 % lost, ≤ 8 hp: met |
| A lamp post | 13.04 → 10.96 m/s | 0.84 | 4 | met |
| Flag off, the same small | | | 15.5 (it clipped the small and stayed solid) | |

- **Cells:** the knocked small's cell reads C_WALK in the sim. The same drive replays identically.
- **Flag off:** the base world and the city world return no breakables, and every scenario is unchanged.
- **Finding:** with the flag off, a centred small can slip between the hull's six contact points. Only a corner hit makes a hydrant act as a wall.
- **Not measured:** the drive-course wall contact count.
- **Mutation:** `city_edits.gd` (tests oracle, `--max=8`): 5/8 at first. A neighbour-cell test (`a3f637186`) brought it to 7/8 (87.5 %). The survivor sets the ledger value `true → false`, which nothing reads (only `has()` is checked), so it is an equivalent mutant.
- **Stills:** `evidence/week/07-vehicles-city/props/knock_48ppm_{off,on}.jpg`.

Decision line:
- [2026-12-02] DECISION vehicles/props-break (w07 VC-16, call 11 a): breakables (smalls and poles) fall to a car at 6 m/s or more (speed × 0.85, 4 hp) or a car blast; their cells open by re-stamping the resident chunk. Flag `--props-break` (experiment, before off, sim true; retire: owner verdict).
  - Measured at 15 m/s: small 12.34 → 10.37 m/s, lamp 13.04 → 10.96 m/s, 4 hp each (bar 10-20 % lost, ≤ 8 hp).
  - Rejected: a native `clear_cells` (`stamp_chunk` is already exact on both sides, parity unchanged).

Needs for VC-16:
- **05:** toppled and debris art for each breakable. Today the placeholder is a flattened, dimmed copy, and the cast shadow stays.
- **05:** the prop lights on a knocked lamp still glow.

### Checks
- `bake --check` passes on v38. The city unit tests pass.
- Scenarios pass: `city_bake`, `city_replay`, `city_parity_ref`, `replay_60s`, `quest1_input`, `quest1_city_cover`, `arena_city`, `city_chase`.
- **Full gate on `09fc8c41f`:** passes. Lint 22/22; unit tests 5794 passed, 0 failed; scenarios 71/71; parity exact (planted mutation caught); selftest and export audit pass.
- **Full gate on `8814818db` (after VC-16):** passes. Lint 22/22; unit tests 5804 passed, 0 failed; scenarios 71/71; parity exact; selftest and export audit pass.
  - The gate on `a3f637186` failed to load `test_chunk_lift`, which still named `ChunkView.quadrant_order` after that function moved to `ChunkViewMarks`. `8814818db` changes that one line in the test.
  - An earlier gate on `280e3673c` failed one test, `test_city_plaza_singles`. The court cover had used downtown's plaza singles; `09fc8c41f` fixes it.

### Decision lines (session 4)
- [2026-12-02] DECISION vehicles/car-damage (w07 VC-03, area 03's call): car pierce resist 0.5 → 0.4. The gatling wrecks a sedan in 40 rounds (2.0 s spun up, 2.5 s cold; envelope 2-4 s, was 1.6 s). The light floor keeps light guns at 0.5 (pistol 16 rounds). `car_blast` and `car_ram` stay untyped for resistance (blast and blunt for deaths only), so blast-weak robots do not take car explosions twice. Rejected: typing the car blast.
- [2026-12-02] RE-BLESS city/zones-v37-docks-alleys-court-cover (w07 VC-13): docks `alley_share` 0.5 (one warehouse-row alley per chosen long block, never a yard row, a whole-yard block or a quay block, so Dock 9 stays shut). Downtown `court_cover`: nine fixed pieces (a screen inside the mouth with a kiosk stub, a grove, buttresses, wings). GENERATOR_VERSION 36 → 37.
  - Audit v36 → v37: court longest sight line 32 → 17 m (bar 18); fewest court cover 7 → 6 (bar 4); 15 courts, 1 mouth each; docks alley windows 0 → 56; downtown cover per 100 m² 2.417 → 2.388.
  - v39 (`09fc8c41f`) swaps the court props off downtown's plaza singles (planters, newsstand, tree grates, bike racks) and keeps the rects. Court sight max 18 m, fewest cover 7, cover per 100 m² 2.391. GENERATOR_VERSION 38 → 39.
  - Mutation on `opening_painter.gd`: 8/8 killed.
  - Rejected: random corner props in courts (no bound on sight lines); barrier-row screens (they read as a crime scene downtown).
  - Re-check: owner call 9 stills.
- [2026-12-02] DECISION city/zone-base-turf (w07 VC-14): zone rows take `base` (inherit, chains up to 4, unknown or circular stop) and `faction`. Adds `CityZones.faction_at` and the places rule `turf_point`. Refactor proven byte-identical (bake --check on v37).
- [2026-12-02] RE-BLESS city/zones-v38-placeholder-turf (w07 VC-14): `turf_a` (base mixed, faction `unassigned`) on chunks 1-3 × 11-13, existing art only. GENERATOR_VERSION 37 → 38; only those chunks and the version stamp move. Re-check: owner call 9 b (faction and place, with 01).
- [2026-12-02] DECISION vehicles/arrival (w07 VC-17): `VehicleArrival` stops 0.63 m from the mark with ≤ 0.02° heading error on seeds 1-5 (bar 1 m, 15°), deterministic. No flag until 04's wave code calls it.

### Needs
- **04:** a wave request and roster API so `ArenaCarArrivals` can bring a cruiser or van in through `VehicleArrival` and spawn its crew beside it. The car is then VC-02 cover and can be shot to a fuse before the crew gets out.
- **05:** turf art for `turf_a` (it reads as nothing without it). Alley ground art. The court screen and newsstand read fine with existing props. The roof overlay hook for corner and court parapets is ready (see "For 05").
- **01 (with the owner, call 9 b):** which faction gets the first turf and where. Places `dock_alley` and `turf_a` are ready.
- **03/02:** none new.

### For the owner
- **Call 9 (stills):** court before/after, the docks alley before/after, the turf before/after, all at 32 and 48 px/m, in `evidence/week/07-vehicles-city/stills/`.
- **Call 9 b:** the turf's faction and place; it is a placeholder named `unassigned`.
- **Call 11 (breakable props):** built as option a behind `--props-break` (off). Stills are in `evidence/week/07-vehicles-city/props/`. The toppled look is a placeholder (flattened and dimmed), and the knocked prop's cast shadow stays: that is an art gap for 05.

### For 05: the roof overlay hook (corner and court parapets)
`ChunkLift.roof_hook` (a `RoofOverlay`, `features/city/view/roof_overlay.gd`) runs right after each lifted roof is drawn, so an edge drawn there sits ON the roof art. No flag. While nothing is connected, it costs one `is_valid()` check per roof and draws nothing (`test_roof_overlay`).

- **Connect:** `city_view.chunks.lift.roof_hook.callback = my_func`. `lift` is null under a flat view; see "Views" below.
- **Signature:** `my_func(item: RID, roof: RoofOverlay) -> void`. Read the roof from the object's fields, which hold only during the call:
  - `item`: the canvas item the roof went into. Draw into it, so you share its band and draw order; the transform `roof.xf` is already set on it.
  - `roof.tile: Vector2i`: the world tile (8 m) of the roof's north-west corner.
  - `roof.tiles: Vector2i`: the roof's size in tiles (1×1 square, 2×1 long roof, 2×2 big plate).
  - `roof.sides_open: int`: `SIDE_N | SIDE_E | SIDE_S | SIDE_W` (1, 2, 4, 8). A side is open when any neighbouring tile inside the chunk is not a building block (a street, kerb, plaza, alley or court tile). A neighbour across the chunk edge reads closed.
  - `roof.xf: Transform2D`: the roof's draw transform in px (rotation and the lifted centre).
  - `roof.tex: int`: the roof's city_textures id.
- **Helper:** `RoofOverlay.sides(chunk, at, size)` is public, for a test or a planner.
- **Views:** the hook lives in ChunkLift, so it runs under the tilted views (p55, p70, combo). Under the flat `top` view ChunkView draws roofs itself and the hook is not called. Say if you need it there; ChunkView is at its 200-line cap, so it needs a split first.
- **Hook commit and gate:** `8aa1ff9ad`. The full gate passes there: lint 22/22; unit tests 5807 passed, 0 failed; scenarios 71/71; parity exact; selftest and export audit pass.

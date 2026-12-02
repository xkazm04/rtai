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

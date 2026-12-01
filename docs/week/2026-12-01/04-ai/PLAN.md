# 04 ai: week plan, 2026-12-02 to 2026-12-08

Area: enemy behaviour (gauntlet, survival, arena squads), police tactics, crowd and pedestrians, traffic, and the
headless bot that measures them. Base: `int-n36` at `502fba491` (92 commits over `main` `28ab137b1`, all 11 n36 lanes),
which is expected on `main` before Day 1. Planner: the 04 planning lead. This file is the whole brief for the area's
builders; section 8 holds the paste-ready lane briefs.

**Checked against n36 (revision).** What n36 already did and what it changed in this plan:
- n36 tells: render-only wind-ups before the opening round, `--ranged-tell` on, 91 of 92 opening bursts warned
  (`docs/decisions.md:1882`). This is DONE for the "light guns have no tell" point. AI-02 no longer claims to give
  patrol, SWAT and contractor their first tell, and it now carries tick-exact strike phases for the cells 05 draws.
- The register was re-scored: waivers went from 41 to 22 (`docs/decisions.md:1883`). The five behaviour and five dots
  waivers are untouched, so 10 of the 22 are this area's.
- n36 soften: `--light-floor` is on. Street waves are identical to n35, and survival late waves rose from 9 to 12
  (`docs/decisions.md:1879`). All baselines are re-measured on the merged tree.
- n36 testmenu: the shooting range holds dummies with `RangeSquad`, not `brain_owned`.
- n36 hudfx: Rivet's hit reaction keys on `CombatArena.damaged`. AI-08 uses that instead of a new event.
- n36 react: render only, no AI change.
- The director's decisions add:
  - AI-16, guard sight through `StageCells.first_solid`, which 07's VC-15 waits on;
  - 09 moves `KNOWN_FLAGS` out of `launch_args.gd` on Day 1.

Every behaviour change ships behind a launch flag whose `=off` (or named before value) is today's behaviour, and the
default flips only after the measured bar in its item (the `--armed-run` line, `docs/decisions.md:1865`, is the
model). Sim changes keep the native and GDScript reference bit-identical (NAT-06/07) and never touch the heat -1 path.

## 1. Summary

1. **Ranged foes answer a rush instead of turning their backs.** Inside `danger_m` (4 m; robot gunner 3 m) a ranged
   squad member is `urgent` and goes to TRAVEL: it lowers its gun and runs (`project/features/combat/squad/foe_gait.gd:26-27`,
   `foe_gait_drive.gd:31-41`). It runs at 3.2 m/s (`project/data/tables/enemies.json:34`) from a Rivet who walks
   6.75 m/s (`project/data/tables/combat.json:67`) and sprints 9.3 m/s (`rivet_motion.json:323`), so it is caught
   with its back turned. Patrol cops die at a median 1.3 m from Rivet (414 of the 694 spawned die to the claw) and
   deal 7.63 HP a minute, the least of the gun kinds (`evidence/n35/coverage/kinds/base/kinds.md`). n31 split the two moves the owner
   named on 2026-11-25 (`docs/decisions.md:1633`, `:1646`). n36 made the opening round readable at range
   (`docs/decisions.md:1882`). The rush half is still a free kill (`docs/day/2026-11-26/n31-foes/REPORT.md:18-20`).
   AI-01 measures it, AI-02 gives each ranged kind a close strike with a wind-up (`--foe-close`), and AI-11 judges it
   with a rush-style bot.
2. **The owner's open squad asks either land or come back with a named cause.** The owner asked for "SWAT flank to
   cover boxes and side alleys, a riot rank that holds, ... signatures that show in a dot's path" (`docs/decisions.md:1771`).
   n34 missed both behaviour bars. SWAT flank was 12.67 % against a 20 % bar because legs are cancelled after about
   1 s by `FoeSigPair._decide`. The riot rank was whole 59.6 % of the time against an 85 % bar
   (`docs/day/2026-11-30/n34-foes-shoot/REPORT.md:39`, `:78`). Patrol, SWAT and contractor are 1, 1 and 3 judges short of
   being named from their dot paths (7/12, 7/12, 5/12; `docs/enemies/register.md:66,104,161`). AI-03 and AI-05 fix the
   causes n34 named. AI-04 gives patrol cops a pressing advance: the owner already keeps "patrol cops press and fire",
   and the advance is also a registered signature, which retires the `patrol_cop/behaviour` waiver (the owner's n35
   lead: burn down waivers, `docs/decisions.md:1866`). n36 cut the waivers from 41 to 22; 10 of the 22 are this area's
   behaviour and dots stages.
3. **City police get teeth, a tell and a chase.** A city cop's round can kill only pedestrians
   (`native/sim_core/src/projectiles.cpp:39`). It passes through Rivet and kills whoever stands behind him, and it is
   fired with no wind-up (`native/sim_core/src/police.cpp:127`). Only foot cops can see Rivet
   (`native/sim_core/src/flow.cpp:150`), so nobody chases a driving Rivet: dispatched cars drive to the last-seen point
   and park 12 m short (`police.cpp:173-178`). Quest 1 runs this police at heat 2 from its first beat. AI-07 measures it
   headless. AI-08 stops rounds at Rivet behind a readable aim tell (damage is an owner call). AI-09 lets police cars
   see and pursue, and AI-10 makes traffic pull over for sirens. AI-16 gives quest 1's Dock guards the same
   building-aware line that 07's VC-15 rounds use (`StageCells.first_solid`), so `--city-cover` can turn on.
4. **The street remembers danger and stops locking up.** Pedestrians flee 2.5-4.5 s from a bang, then walk back
   into the fight (`projectiles.cpp:59-73`, `people.cpp:62-80`). One junction reservation held a pile of 9 cars at
   0 m/s until the 20 s stuck despawn cleared it (`docs/day/2026-11-17/police/JOURNAL.md:196-198`). That despawn
   (`car_route.cpp:39`) is the only jam breaker, but WLD-09 requires progress-based ones. AI-13 adds lasting fear that
   spreads, AI-14 adds a don't-block-the-box breaker, and AI-15 (stretch) adds witnesses who call the police.
5. **A bot that plays like different players.** The gauntlet bot has one style: it closes to weapon reach and
   strafes (`project/features/gauntlet/bot/bot_brain.gd:175-178`). n35 could not judge the war machine's siege
   because the bot brawls it at about 4.3 m, inside the stop distance
   (`docs/day/2026-12-01/n35-coverage/REPORT.md:41`). AI-11 adds kite, rush and camp styles, with the default brawl
   style byte-identical, so each AI change is judged against the player behaviour it exists to punish.

## 2. Current state

### 2.1 Gauntlet, survival and arena squads (`project/features/combat/squad/`, `project/features/combat/ai/`)

| Question | How it works today | Number | Source |
|---|---|---|---|
| Target pick | Rivet is the only target, and no foe targets a ghost form. A foe that loses sight paths to Rivet's true position, not its last sighting (`squad_mind.gd` `_plan` falls through to `_set_goal(pit.rivet_pos, ...)`). | - | `project/features/combat/squad/squad_mind.gd` |
| Who may shoot | Squad tokens: `max_shooters_share` 0.9 of the ranged foes alive (min 3), `max_melee` 2, token hold 2.5 s | token share 86 % | `enemies.json:560`; `evidence/n34/foes/press/waiting_on.md` |
| Approach / range | A foe re-plans every 12 ticks: cover by `cover_bias` draw (sticky hold since n32), flank (`flank_spot`: 1.75 rad off the shooters' centroid at `preferred_m`), else a strafe ring between `attack_m` and `preferred_m` by `aggression` | patrol dist p10/p50/p90 4.3/8.8/18.3 m | `squad_mind.gd`, `enemy_brain.gd`; kinds.md |
| Two moves (n31) | FIGHT: walk at 0.45 x speed facing Rivet, may fire. TRAVEL: full speed, faces the run, no fire. Each mode is held at least 0.6 s; TRAVEL to FIGHT settles 0.25 s | TRAVEL was 61 % of clear-line in-range ticks before sticky cover; cover walks 37.7 -> 18.5 % of TRAVEL after it | `foe_gait.gd`; `evidence/n31/foes/travel-cause/cause.md`; `docs/decisions.md:1699-1700` |
| Close range | Inside `danger_m` the foe is `urgent`: TRAVEL at once, gun down, runs | patrol: back 31 % of alive ticks, flee 6 %, death m p50 1.3, 414 of 694 die to the claw, dmg/min 7.63 | `foe_gait.gd:26`; `evidence/n35/coverage/kinds/base/kinds.md` (the shipped default adds only the sentry scan) |
| Fire rhythm | Own guns (pistol 2-round, rifle 3-round bursts), reload while moving (n34 press), 1.5 s ranged morale retreat. Since n36 a render-only wind-up shows on the figure before the opening round: `RangedTell` samples the live trigger clock, there is no second clock, and patrol and SWAT get a muzzle glint. A loaded foe that reacquires sight can still fire with little warning | react in range p50/p90 0.28/1.3 s; idle 19 %; 122 of 901 ranged foes never fired with a clear line in range. n36: 91 of 92 opening bursts warned, median 30 ticks, shortest 0 (seeds 1-3) | `evidence/n34/foes/press/waiting_on.md`; `docs/decisions.md:1773,1882`; `project/features/combat/squad/ranged_tell.gd` (int-n36); `docs/day/2026-12-01/n36-tells/REPORT.md` (int-n36) |
| Retreat / morale | A foe breaks when the fallen share exceeds its `morale`. The panic run lasts 3 s for melee and 1.5 s for ranged | morale retreat idle ticks 22,035 -> 9,926 (n34) | `squad_mind.gd`, `foe_press.gd` |
| Coordination | Cover claims; the flank spot comes from the shooters' centroid; the riot wall has formation slots; the shield robot screens escorts; SWAT works in pairs (one moves on the partner's shot) | SWAT flank 12.67 %, median leg 1.08 s, 13 of 76 legs arrive; riot in slot 73.15 %, rank whole 59.56 % | `evidence/n34/foes/pair/base.json`, `evidence/n34/foes/wall/base.json` |
| Signatures (register) | ON: thug charge, riot wall, SWAT pair, gunner plant, contractor shift, shield screen, sentry scan. OFF: patrol peek, rocket still, war machine siege. Mulroney and the warden have none (prologue only) | 5 behaviour waivers of 22 on int-n36 (41 on main). Every kind's `tells` now passes from n36's 13 attack rows | `enemies.json:572`; `docs/enemies/register.md`, `tools/enemy/waivers.json` (int-n36) |
| Dot paths | Blind judges name a kind from an 8 s dot clip | patrol 7/12, SWAT 7/12, contractor 5/12 (bar 8/12) | `docs/enemies/register.md:66,104,161` |
| Guards on city streets | Quest 1's Dock guards (`CombatArena.spawn_guard`, `GuardBrain` or `GuardTell`) get no `GuardRouteMap`. Only `ArenaStage` (`project/features/arena/arena_stage.gd:60`) and the prologue (`project/boot/prologue/prologue_stage.gd:17`) set one. So nothing routes them round a building or holds their fire behind one. The arena's city block already turns city cells into route-map boxes (`project/features/arena/guard_route_map.gd` `_index_city`) | - | 07 PLAN VC-15 (`docs/week/2026-12-01/07-vehicles-city/PLAN.md`) |
| Ghost powers | Foes do not perceive deploy markers or apparitions. Ghosts act on them (Tonnage crack, Ohm short circuit, Kerf blink behind shields), but no foe reacts to a ghost strike or a ghost kill | no measurement exists | `project/features/combat/squad/foe_armor.gd:15,64` |
| Cost | Squad tick per hostile 14.2 us at 10 guards and 20.3 us at 40 (about 0.2 ms and 1.07 ms a tick) | inside the 2 ms GDScript gameplay target | `evidence/n19-ai/cost-profile.md` (Final rows) |

**Why "backpedal-shoot vs sprint-no-shoot" still feels off.** n31 did what the owner asked: a slow facing walk that
shoots (FIGHT) and a full run that does not (TRAVEL). The owner kept 45 % speed (`docs/decisions.md:1692`), and the
glide lane fixed the diagonal walk art (n35 glide). The remaining fault is the trigger for TRAVEL at close range.
Every rush inside 4 m turns a gunman's back to Rivet, and a 3.2 m/s run cannot escape a 6.75 m/s walk. So the player
sees enemies sprint away without shooting at the moment he engages them, and he gets a free kill. That is the
"AI engagement timing" problem in today's numbers: patrol cops spend 31 % of their life backing off and die in claw
reach. Long-range engagement is no longer the problem: react p50 is 0.28 s and idle 19 % since n34, and the opening
round has carried a visible wind-up since n36.

### 2.2 Police (`project/features/police/`, `native/sim_core/src/police.cpp` + reference `project/features/city/sim/sim_police*.gd`, `sim_cops.gd`)

| GTA response | Today | Source |
|---|---|---|
| Wanted ladder | Heat 0-3 from `HeatMeter`. In the city a kill seen by a foot cop raises it, and it drains 25 s per level out of sight. At heat 1/2/3, 3/4/6 foot cops (nearest the last-seen point) path there on the flow field and search 10 s within 3 m; then the claims are cancelled | `project/data/tables/heat.json`; `docs/decisions.md:1317` |
| Cars | At heat 2/3 the game dispatches 2/3 cars 60-110 m out. They route to the last-seen point, park within 12 m, and a crew of 2 (squad of 4 at heat 3) gets out. A car stuck 4 s bails out. Under heat a dispatched car brakes like traffic, so it never rams | `city_dispatch.gd`; `police.cpp:173-208`; `docs/decisions.md:1318-1319` |
| Cordon | Heat 3: two cruisers park across the road 6 m past the first junction 25-90 m ahead of Rivet's heading. Nothing at heat 1-2 | `city_roadblock.gd`; `docs/decisions.md:1321` |
| Pursuit | None. Only foot cops see (`flow.cpp:150`), and cars go to where a foot cop last saw Rivet, then stop. A driving Rivet is left behind and heat drains | `flow.cpp:147-156`; `city_heat.gd:93` |
| Cops' fire | Within 20 m and with sight, a cop fires straight at Rivet every 0.8-2.4 s with a +-0.08 rad spread at 38 m/s and no wind-up. The only pose is `t1 = 0.25` after the shot | `police.cpp:127-134` |
| Fire effect | A round kills the first live pedestrian within 0.45 m and scares people within 9 m. It never tests Rivet's body, and `body_result` has no shot field, so cops cannot hurt Rivet anywhere in the city | `projectiles.cpp:27-57`; `project/features/city/sim/sim_shots.gd:36-61`; `sim_constants.gd:156-163` |
| Giving up | The 10 s search at the point, then heat drains 25 s a level unseen. The search is an amble on a heading that turns from the sim clock (`cop_search`) | `police.cpp:140-149` |
| Quest 1 | Heat 2 from the first beat. `CityHeat.mount_quest` drives the sim police with 6 patrol foot cops, and no cars (`quest1_cars` 0/0/0/0, the owner's n18 call). The stage's scripted patrols see by distance alone, with no line of sight or facing (`stage_police.gd:31-34`); `--sim-police` stays off by owner verdict | `quest1_session.gd:141`; `docs/decisions.md:1351` |
| Numbers that hold | Heat 1: 3 cops at A by t808. Heat 2: all 4 crew within 4 m of A by t2244. Heat 3: 12 squad cops by t2176, roadblock at t524. CityHeat 55 us a tick; sim step 34-40 us at heat 3 with 400 peds; bench at heat 3 p99 2.389 ms (CONTENDED) | `docs/day/2026-11-17/police/REPORT.md` |

### 2.3 Crowd (`native/sim_core/src/people.cpp`, `projectiles.cpp`; render-side `project/features/combat/react/`)

- A pedestrian walks its sidewalk and steps onto a lane cell with a 4 % chance per meeting (`people.cpp:115`). It
  does not look for cars; cars brake for it.
- `scare(x, y)` (a cop round's kill, or `CityScare` from the fight's muzzles and landings,
  `project/features/combat/react/city_scare.gd`) sends every walker within 9 m running away at 4.5 m/s for 2.5-4.5 s.
  It then snaps to an axis and strolls on (`people.cpp:62-80`). Nothing remembers the danger, so people walk back
  into a live fight within seconds.
- Render-only reactions on top: a cower on flight onset, a ripple delay (`crowd_ripple.gd`), a trip over bodies, and
  a startle within 2.5 m of a death (`docs/decisions.md:278,301,302,345,346`).
- Missing: lasting fear, fear that spreads from runner to walker, witnesses who call the police, any reaction to
  Rivet himself, to a drawn gun or to a car on the sidewalk.
- Evidence: `scenario_city_scare` needs at least 4 people near the fight to flee (last recorded 7 fled of 60 scares,
  `build/test-results/city-scare.json`, old). There is no number for people coming back into danger.

### 2.4 Traffic (`native/sim_core/src/car_route.cpp`, `car_drive.cpp`, `car_pass.cpp`; reference `sim_car_route.gd`, `sim_cars.gd`)

- Lanes run on the 8 m tile grid. At a junction a car turns right, goes straight or turns left with weights
  0.25/0.5/0.25, and only onto a road of the exit's own orientation. A car U-turns before a dead-end tile
  (`CAR_DEAD_END_TILES` 65 = void or building, the owner's c-2; `docs/decisions.md:1173,1180,1233`).
- The generated city never ends a road at a plaza, kerb or building (`tests/integration/test_city_lane_grid.gd`), so
  U-turns happen only at the city edge or before unloaded tiles. `project/dev/sim/car_route_trails.gd` is the U-turn
  check for hand-made maps.
- Cars brake for a car, an obstacle point (a service car) or a person ahead. A car stopped 2.5 s behind a service car
  passes it in the oncoming lane (`docs/decisions.md:152,154`).
- Tier-A cars reserve the junction tile. A car waits while another car holds the reservation (`car_route.cpp:161-172`),
  and no rule stops a car from taking the box when its exit is full. The only jam breaker is the stuck despawn after
  8 s in tier B or 20 s in tier A (`car_route.cpp:39`), which pops cars on screen.
- Traffic does not react to danger: no reaction to gunfire, sirens, police cars or a wreck beyond braking.

### 2.5 Measurement we have

- **Gauntlet probes.** These all run the real gauntlet through `tools/dev/run.mjs` under a lane lock:
  - `tools/gauntlet/waiting.mjs` (idle share, react, firing/s, HP per wave);
  - `tools/gauntlet/kinds.mjs` (per-kind class shares, distance, release rate, dmg/min, deaths by cause, dot tracks);
  - `tools/gauntlet/dot_clips.mjs` (blind-judge dot clips);
  - `tools/gauntlet/play_takes.mjs` (before|after films, `--follow`, `--stalk`, `flags:` arms);
  - the n34 probes `project/dev/foes_n34/{pair,wall}_probe.gd`.
- **Waves batch.** `tools/gauntlet/batch.mjs` with `compare.mjs` and the null-salt floor rule
  (`docs/decisions.md:1444,1449`) covers difficulty. Damage per seed is noisy (sd 21-37 HP), so 20 paired seeds is the
  minimum.
- **n36 effects on baselines.** n36's `--light-floor` (default on) leaves the street waves identical to n35, because
  the bot holds a light gun in 4 of 20 seeds, and raises survival late waves cleared from 9 to 12 (`docs/decisions.md:1879`).
  n36's ranged tell, hit answers and HUD effects are render only. Every before arm this week is measured on the merged
  tree, not taken from older evidence.
- **City.** There is no headless police measure. `project/dev/sim/heat_clip.gd` needs a renderer and only times the
  ladder; `heat_cost.tscn` gives cost. `scenario_city_chase` holds the 2 ms nav budget (flow field max 162-179 us,
  `evidence/arena/scenarios-it4.log`). Neither the crowd nor traffic has a re-entry or gridlock measure.
- **The bot.** It reads `BotView` only. Its profiles (novice/average/expert in `project/data/tables/test_player.json`)
  change skill, not style. It is a brawler: it chases to reach x 0.88 (13 m cap) and strafes at 0.55 input. `--bot-switch`
  stays off (owner, n35).

### 2.6 Constraints a builder hits on the first commit

- **Debt ratchet (`tools/debt/baseline.json`).** These files are past the 200-line soft cap and may not grow:
  - `squad_mind.gd` 233, `enemy_roster.gd` 255, `enemy_pit.gd` 244, `foe_sig_pair.gd` 201;
  - `foe_cast_view.gd` 212 (int-n36: the ranged tell added 10);
  - `combat_arena.gd` 267;
  - `project/features/city/sim/sim_people.gd` 202, `crowd_react.gd` 235.
  
  These files are at the edge, so one more line is a NEW soft-cap entry:
  - `bot_brain.gd` 200;
  - `project/features/arena/guard_route_map.gd` 200;
  - the reference sim's `city_sim_ref.gd` 200, `sim_state.gd` 199, `sim_cars.gd` 199 and `sim_flow.gd` 198
    (`project/features/city/sim/`).
  
  Put new logic and new state in new files (section 4 says who makes room in the shared sim files).
- **Native file size.** Native TUs are meant to be 200 lines or fewer (`native/README.md`); `police.cpp` is already
  208. New sim logic goes in new TUs (`pursuit.cpp`, `fear.cpp`, `witness.cpp`) and matching reference files.
- **Launch flags.** `project/boot/launch_args.gd` holds one `KNOWN_FLAGS` array. It was 268 lines on main and is 276
  on int-n36, where n36 accepted the debt. Director's decision: 09 moves `KNOWN_FLAGS` out on Day 1 morning, and lane A
  registers this week's nine AI flags in the new home.[^flags]
- **Pinned outcomes.** Quest 1 runs the city at heat 2, so any sim change active at heat 0 or above moves
  `project/tests/scenarios/scenario_quest1_input.gd:92` (final hash). The prologue pilot pins finish ticks
  (`scenario_prologue_pilot.gd:107`). Stages that set `EnemyRoster.max_shooters` (the prologue, the pits) must get the
  before of every new squad rule, as FoePress does.
- **Sim flags byte.** `flags_` is a uint8 with 7 of 8 bits used (`sim_constants.gd:35-41`). Prefer a mode value
  (`mode_` is per actor; M_WALK..M_DOWN = 0-4 are used) for new per-actor states.
- **Held dummies (n36).** The shooting range and the reaction matrix hold foes by overriding
  `ArenaSquad.step(h, arena, rng) -> Shot` (`project/dev/range/range_squad.gd`, MatrixInput.StandSquad). Keep that
  signature, and keep every new squad behaviour inside `step`, so dummies stay still.

[^flags]: Fallback, only if 09's move has not landed by Day 1 noon: lane A adds the nine names to `launch_args.gd`
    in one commit, with `node tools/debt/debt.mjs --update --accept-regression="<why>"` and a DECISION line, after the
    director's OK.

### 2.7 Gaps, ranked by player value

1. A rush is a free kill: ranged foes turn their backs inside 4 m (AI-01, AI-02).
2. City cops are toothless and untold: their rounds pass through Rivet and can kill bystanders, with no aim tell
   (AI-07, AI-08).
3. SWAT flank legs die after 1 s, and the owner's flank ask is open (AI-03).
4. Quest 1's guards have no building-aware line. Without one they would fire into walls once 07's VC-15 stops
   rounds there, so VC-15 stays off until AI-16 lands.
5. Patrol cops have no signature and back off 31 % of the time. They are the most common foe (694 of 1,412 squad
   spawns in 20 seeds) and the least readable (AI-04).
6. Police never chase a car (AI-09, AI-10).
7. Junction gridlock is cleared only by visible despawns (AI-14).
8. Crowds forget a fight in 4.5 s (AI-13), and nobody calls the police (AI-15).
9. The riot rank does not hold (AI-05).
10. The bot cannot play the styles the AI should punish (AI-11).
11. Foes ignore ghost strikes (AI-12 survey; build later).
12. (n36, DONE) Light-gun bursts had no wind-up. n36 tells fixed this (`--ranged-tell`).

## 3. Work items

Sizes are builder-hours. Priority 1 is highest. "Lane" refers to section 4. Evidence goes under
`evidence/wk49-ai/<lane>/<item>/`, films under `C:\Users\kazda\kiro\gtai-masters\wk49\ai-<lane>\` (with `frames.json`,
best first). The standard arms are: average bot, greedy picks, wheel controls, seeds 1-20, unless the item says otherwise.

### AI-01 Close-range and rush metrics (measure only)
- **Lane A, Day 1, 5 h, priority 1.**
- **Why.** No tool counts what the owner feels at close range. AI-02's bar needs a number before anything changes.
- **Change.**
  - In `project/dev/foes_n33/kind_tally.gd` and `kind_class.gd`, add these per kind, for every non-explicit ranged squad
    member (patrol, SWAT, contractor, robot gunner):
    - `rush_entries`: the first tick Rivet comes inside the member's `danger_m` after at least 30 ticks outside
      `danger_m + 1 m`;
    - `rush_answered`: the member damages Rivet within 90 ticks of the entry;
    - `rush_free_kills`: the member dies within 90 ticks of the entry without damaging Rivet since the entry;
    - `back_near_ticks`: Rivet is within 6 m and the member's facing points away from him (dot product below -0.3);
    - `close_strikes`: reserved for AI-02.
  - Aggregate these in `tools/gauntlet/kinds_agg.mjs` (+ `kinds_agg.test.mjs`) as columns `rush n`, `answered %`,
    `free kill %`, `back near %`.
  - Also on Day 1, as the lane's first commit after 09 has moved `KNOWN_FLAGS` out of `launch_args.gd` that morning,
    register the week's AI flags in the new home (see section 5, 09):
    - names: `--foe-close`, `--foe-legs`, `--bot-style`, `--cop-fire`, `--cop-pursuit`, `--siren-yield`, `--crowd-fear`,
      `--jam-break`, `--witness`;
    - keep the n36 entries that are already in those lists (`--ranged-tell`, `--light-floor`, `--hit-answer`,
      `--hud-fx`, ...);
    - add the gauntlet ones to the gauntlet's KNOWN list and value checks (`project/dev/gauntlet/gauntlet.gd:8-48,241-245`),
      to the survival entry (`project/dev/survival/survival.gd:4`), and to the probes' KNOWN/GAME_FLAGS lists:
      `project/dev/foes_n31/{play_take,waiting_probe,take_args}.gd`, `project/dev/foes_n33/kind_probe.gd`;
    - this is one commit, early, so lanes B and C never edit those lists.
- **Bar.**
  1. The probe's run result is byte-identical to plain `gauntlet` on 3 seeds (`node tools/gauntlet/kinds.mjs --parity`).
  2. The Node tests pass.
  3. Baselines are written:
     - `node tools/gauntlet/kinds.mjs --out=<abs>/evidence/wk49-ai/foes/ai01/kinds --seeds=20 --waves=10`;
     - `node tools/gauntlet/waiting.mjs --out=<abs>/evidence/wk49-ai/foes/ai01/waiting --profiles=average --seeds=20 --waves=4`.
  4. The REPORT quotes patrol `free kill %` and `back near %`.
- **Tests.** `kinds_agg.test.mjs` cases for each new column; a GUT test that a scripted rush on one cop counts 1 entry
  and 1 free kill (`project/tests/unit/test_kind_rush_tally.gd`).
- **Deps.** 09's Day 1 `KNOWN_FLAGS` move. **Risk.** Measure only. If the move slips, use the footnote in 2.6.

### AI-02 Close-range answer (`--foe-close=run|answer`)
- **Lane A, Days 2-3, 12 h, priority 1. Owner call C1.**
- **Why.** Gap 1, the owner's 11-25 complaint, and the owner's standing rule "give them a threat against a moving
  player (reach, turn rate, a fast move)". n36 already shows a wind-up before the ranged opening round and the
  `tells` stage passes for all 12 kinds. What is missing is a close-range answer, and it must carry its own wind-up.
  REDUCED by n36: the earlier "first measurable tell" reason is gone.
- **Change.**
  - Data, with `enemies.schema.json` updated:
    - `enemies.json` weapons get `pistol_whip` (melee, reach 1.6 m, `hit_half_width_m` 0.15, knockback 1.2 m, cooldown 1.6 s)
      and `rifle_butt` (reach 1.7 m, knockback 1.4 m);
    - patrol_cop gets `alt_weapon: pistol_whip`; SWAT and contractor get `alt_weapon: rifle_butt`. All three get
      `alt_telegraph_s` 0.3. The roster already parses `alt_weapon` for any kind (`enemy_roster.gd:245-250`);
    - damage starts at 2.0 Rivet HP through the production damage path the riot baton uses. 03 owns the final number;
    - squad gets `close_answer: "run"`, today's behaviour.
  - New `project/features/combat/squad/foe_close.gd` (FoeClose):
    - When the gait is urgent because Rivet is inside `danger_m` (not panic), the member has an `alt_weapon`, its alt
      cooldown is ready and it faces within 60 degrees of Rivet, it starts the strike instead of TRAVEL. The strike
      stands for `alt_telegraph` ticks with `h.swing_left` set so the existing views and `TellCues` see a wind-up, then
      lands with the existing capsule test (`FoeAttacks`, the n32 melee volume).
    - After the strike the member gets one FIGHT settle and may shoot.
    - Otherwise it does today's TRAVEL, but sideways to Rivet's approach rather than straight away.
  - Wiring:
    - hook the strike in `foe_gait_drive.gd` `steer` (76 lines);
    - `EnemyRoster.max_shooters`' setter resets `close_answer` to run. Put the new fields in one small row class
      (`FoeCloseRow`) so `enemy_roster.gd` gains at most one line, or first move `_archetype` parsing out of
      `enemy_roster.gd` to free lines (net shrink; `node tools/debt/debt.mjs --update`);
    - check that `bot_arena_foe.gd:29-33` does not treat a melee `alt_weapon` as a stomp (`stomp_m` must stay 0 for these kinds);
    - n36's `RangedTell.left()` (`ranged_tell.gd`) returns 0 while a close strike winds up, so the gun-raise and the
      strike never show at once.
  - **Tick-exact phases (the contract with 05, which draws the cells as its top freed-capacity item).**
    - The strike drives the rig's strike clip through `RigInput.pack_strike(18, 6, 12, arm)`, the same packed clip a
      riot baton swing uses. `RiotAttackCard.row_at` picks the rows from it (`project/features/characters/riot_attack_card.gd`).
    - Ticks are counted from the strike's start at 60 Hz:

      | Ticks | Row | What is drawn | Sim |
      |---|---|---|---|
      | 0-8 | 0 cocking | gun hand or rifle butt drawn back | aim tracks Rivet to tick 5, then locks from tick 6 (the squad's `aim_lock_s` 0.2 s, a dodge window) |
      | 9-17 | 1 cocked | held at the top | aim locked |
      | 18-23 | 2 blow | the strike | the hit capsule is tested on tick 18, and the knockback (1.2 m whip, 1.4 m butt) starts that tick, as the shove weapon's does |
      | 24-35 | 3 recovery | back to the armed stance | no round before tick 36 |
    - Sheets: one per kind, in the `cop_riot_attack.png` layout (5 facings mirrored to 8, 4 rows, p70 and p55). They
      are named apart from n36's ranged attack sheets, for example `cop_patrol_whip.png`, `swat_butt.png`,
      `contractor_butt.png`.
    - The selector goes with the sheets (05's `features/characters`). If 05 hands over PNGs only, lane A adds
      `close_strike_card.gd` beside `RiotAttackCard` as a NEED-director exception.
    - Until the cells merge, the cut parts draw the strike, as the riot swing did before n35 V1.
    - When the cells land, add the three strike rows (`patrol_whip`, `swat_butt`, `contractor_butt`, Rivet at 1.4 m)
      to n36's tell studio (`project/dev/foes_n33/tell_stills.gd` KINDS), so `tells.json` covers every attack row.
- **Bar.** Measured on one tree, `--foe-close=run` against `=answer`:
  1. With the rush bot (AI-11), 20 paired seeds, waves 1-6 (kinds):
     - ranged `free kill %` at most 0.7 x the run arm;
     - `answered %` at least the run arm + 15 points;
     - `back near %` at most 0.5 x the run arm.
  2. Every close strike has at least 18 wind-up ticks. A unit test pins it, and the kinds `tell` class is above 0 for patrol.
  3. Brawl bot, 20 seeds (waiting, `--waves=4`): waves 1-4 HP paired change at most +10 % of the run arm (base about
     80.7 HP, `docs/decisions.md:1773`), and deaths by wave 5 at most +2 of 20. If this misses, the item still lands
     off and the numbers go to C1; it does not ship quietly.
  4. Press is kept: ranged idle share at most 21 % (base 18.99 %), rounds per living ranged foe-second at least 0.50
     (base 0.522). n36's ranged tell still warns at least 90 % of opening bursts on seeds 1-3 (n36: 91 of 92, same method
     as `docs/day/2026-12-01/n36-tells/REPORT.md`).
  5. Prologue pilot finish ticks and quest scenarios are unchanged (`node tools/tests/run_scenarios.mjs
     --only=prologue_pilot,quest1_input,arena_squad,enemy_pit,enemy_waves`).
  6. Squad cost per hostile at most +10 % (`node tools/dev/run.mjs squad_cost --enemy-brain=squad --seeds=5 --out=<abs.json>`).
  7. Takes, with the REPORT saying how it feels after the builder plays both arms in the gauntlet `--pick-view`:
     - 64 px/m rush on a patrol cop: `play_takes.mjs --follow=patrol_cop --ppm=64 --left=flags:--foe-close=run,--bot-style=rush
       --right=flags:--foe-close=answer,--bot-style=rush`;
     - 32 px/m wave 2 before|after.
  
  The default flips to `answer` when 1-6 pass, on the director's say. The owner sees the take on the C1 card.
- **Tests.** `test_foe_close.gd`:
  - the strike starts only inside `danger_m`, not in panic, and not while facing away;
  - the wind-up precedes the hit;
  - the stage cap resets to run;
  - with `run`, the `test_foe_gait.gd` legacy trace digest is unchanged.
  
  Expected re-pins: `test_foe_gait.gd` urgent-TRAVEL cases (DECISION line). Mutation:
  `node tools/mutate/mutate.mjs --file=project/features/combat/squad/foe_close.gd --max=20`, at least 16 killed.
- **Deps.** AI-01 (metrics), AI-11 (rush style, merged by night 2), 05's strike cells (the phases are fixed on Day 2,
  so 05 can start then). **Risk.** Difficulty rise (C1), and the parts draw the strike until 05's cells merge.
  **Rollback.** `--foe-close=run`.

### AI-03 SWAT legs that finish (`--foe-legs=cancel|commit`)
- **Lane A, Day 4, 7 h, priority 2.**
- **Why.** This is the owner's n33 ask, and n34 named the cause: `FoeSigPair._decide` cancels a leg when either member
  is inside `danger_m`, when the holder cannot hold cover, or when the mover is unavailable
  (`foe_sig_pair.gd:86-120`, `pair.clear_run()` at `:99`, `:110`). A leg dies after about 1 s and 5 m.
- **Change.**
  - Log every cancellation by cause in `project/dev/foes_n34/pair_probe.gd` first (the before).
  - With `commit`, a started leg runs until it arrives (`ARRIVAL_M`) or `swap_s` ends. Only the mover entering
    `danger_m`, or its death, cancels the leg. A holder that loses cover swaps at the leg's end instead of cancelling.
  - Move the leg bookkeeping into a new `foe_sig_pair_leg.gd`, because `foe_sig_pair.gd` is at 201 lines and must not grow.
  - SWAT row: `signature.leg_commit` (default false).
  - Re-measure n34's `--foe-flank=cover` on top.
- **Bar.**
  - `pair_probe`, 10 seeds x 10 waves (`node evidence/n34/foes/pair/run_pair.mjs` pattern):
    - flank share at least 20 % (base 12.67 %);
    - median leg at least 1.2 s (1.08);
    - legs that arrive at least 40 % (13/76 = 17 %).
  - SWAT dmg/min within +25 % of base (kinds; n33's bar).
  - Waves 1-4 HP within +10 % (waiting, 20 seeds).
  - Keep `cover` only if it adds 2 or more flank points.
  - Take: `play_takes.mjs --follow=swat --ppm=32`, before|after, wave 4 seed 9 (n33's take 4 seed).
- **Tests.** `test_foe_sig_pair.gd`: a leg survives the holder losing sight; the mover inside `danger_m` cancels;
  `cancel` gives the before trace.
- **Deps.** None. **Rollback.** `--foe-legs=cancel`.

### AI-04 Patrol cop "advance" signature (register behaviour + dots)
- **Lane A, Day 5, 7 h, priority 2. Owner call C5.**
- **Why.** Patrol cops are the most common foe and back off 31 % of their life. Their `peek` signature is parked
  (n33: releases fell 0.38 -> 0.11-0.18/s, against the owner's "waiting to shoot too much", `docs/decisions.md:1746`),
  so `patrol_cop/behaviour` is waived, and their dots fall one judge short (7/12). The owner
  kept "patrol cops press and fire" (`docs/decisions.md:1771`).
- **Change.**
  - New `FoeSigAdvance` (`project/features/combat/squad/foe_sig_advance.gd`), registered in `FoeSig.make`
    (`foe_sig.gd:21-34`):
    - in FIGHT the radial term only closes, to a ring of `max(danger_m + 1.5, preferred_m - 4)` m;
    - side strafe is halved, so the path reads as a line;
    - after each burst the cop stops 0.4 s and then steps in again, which reads as stop-go in a dot.
  - With AI-02 on, a rush inside 4 m meets the pistol whip.
  - Data: patrol_cop's `signature` becomes `{kind: advance, ring_m, side_k, hold_s}`, and `squad.signature` gains
    `+patrol_cop` only after the bar. `--foe-sig=<list without patrol_cop>` is the before.
  - Delete `FoeSigPeek*` (3 files) only if nothing else references `peek` (check with `node tools/tests/test_map.mjs`),
    with a DECISION line.
- **Bar.** Kinds, 20 x 10, brawl and kite:
  - patrol `back` at most 15 % (base 31), `close` at least 55 % (48), dist p50 at most 7.5 m (8.8);
  - release rate at least 0.48/s, fire share at least 11 %;
  - against kite, patrol dmg/min at least 1.2 x the kite base;
  - waves 1-4 HP within +10 %; idle at most 21 %;
  - `node tools/enemy/register.mjs --check` passes with `patrol_cop/behaviour` retired (waivers 22 -> 21 on the
    merged tree);
  - n36's tell studio row `patrol_pistol` still changes at least 300 px (`node tools/dev/run.mjs tell_stills --windowed
    --out=<abs dir>`; n36: 756). `FoeSigAdvance.may_fire` answers truthfully, because `RangedTell` reads it;
  - dots at least 8/12 in AI-06.
- **Tests.** `test_foe_sig_advance.gd` (closes but never inside the ring; pauses after a burst; off gives the before).
- **Deps.** AI-11 (kite). **Rollback.** Drop `+patrol_cop` from `squad.signature`.

### AI-05 Riot rank that holds (cause first, on `--foe-wall=hold`)
- **Lane A, Day 6 afternoon (cause split) and Day 7 (one fix, measure), 6 h, priority 3. Owner call C6.** Moved half a
  day later to make room for AI-16. If Day 7 runs short, the cause table ships and the fix moves to next week.
- **Why.** This is the owner's n33 ask. n34 missed it (whole rank 59.56 % against an 85 % bar). The largest miss
  group, "near", is 6,770 cop-ticks and has no cause yet (`evidence/n34/foes/wall/base.json`).
- **Change.**
  - Split the near misses in `project/dev/foes_n34/wall_probe.gd` by cause: the token cop's attack step, the steer
    speed cap in `gaits.steer`, the depth catch-up, other.
  - Fix the top cause in `foe_sig_wall.gd` / `foe_sig_wall_hold.gd`. For example, if the attack step leads, the token
    cop strikes from its slot (baton reach 1.6 m) unless Rivet stands at least 1.5 m past the line.
- **Bar.**
  - `wall_probe`, 20 seeds x 6 waves, hold: rank whole at least 85 %, in slot at least 80 % (73.15), no stall over 3 s.
  - Riot dmg/min within +-25 %; waves 1-4 HP within +10 %.
  - On a miss, stay off and give the cause table plus the next cause (C6).
- **Tests.** `test_foe_sig_wall_hold.gd` for the fixed cause.
- **Rollback.** `--foe-wall=off` (shipped default).

### AI-06 Behaviour read: dots, register sync, contractor lever
- **Lane A on Day 7 (register sync, final tables); lane C on Day 7 (step 1, tools only). 5 h + the director's
  judging round, priority 3.**
- **Why.** The register is the owner's next lead. On int-n36, 10 of the 22 waivers are behaviour (5) and dots (5),
  the AI stages.
- **Change.**
  1. Lane C runs the dot tracks at the week's defaults on `int-wk49` into `evidence/wk49-ai/street/ai06-dots/`:
     `node tools/gauntlet/kinds.mjs --tracks-seeds=1-8 ...`, then `node tools/gauntlet/dot_clips.mjs` for swat,
     patrol_cop and contractor.
  2. If contractor dots are below 8/12 in a quick 3-judge read, try `shift_deg` 40 -> 70 (kinds: side share up;
     release rate at least 0.62/s, n33's bar).
  3. `node tools/enemy/register.mjs --check` (then `--update`) with retired waivers. The director runs the 12-judge
     protocol (n35 judges: own shuffles, merged, `JUDGE_SHARE` 2/3).
  4. Final kinds + waiting on the merged tree with every lane A default.
- **Bar.** Patrol and SWAT at least 8/12 judges; the waiver count goes down by every stage that passes; the final
  tables are in the REPORT.
- **Deps.** AI-02, AI-03 and AI-04 merged.

### AI-07 Headless police run probe
- **Lane B, Day 1, 6 h, priority 1.**
- **Why.** No headless number exists for what city police do to Rivet. AI-08, AI-09 and AI-10 need a before.
- **Change.**
  - New `project/dev/sim/police_run.gd` (SceneTree script with a declared `KNOWN_FLAGS`) builds World + CitySystem +
    VehicleService-free car arm + CityHeat, as `dev/sim/heat_clip.gd` does, but headless.
  - Flags: `--mode=foot|car`, `--heat=1|2|3`, `--seed`, `--seconds=90`, `--backend=native|ref`, `--out`, plus pass-through
    `--cop-fire`, `--cop-pursuit`, `--siren-yield`.
  - Rivet follows a scripted route away from the last-seen point:
    - foot at 6.75 m/s along sidewalks;
    - car at 12 m/s along roads, with the body off and three hull points through `set_obstacles`, as `CityVehicleWorld` does.
  - Per-run JSON (`gtai.police-run/1`):
    - heat by second, seen ticks, nearest engaged foot cop distance p10/p50;
    - ticks with a police car within 15 m;
    - cop rounds fired, rounds crossing Rivet's 0.6 m circle, pedestrians killed while heat is above 0;
    - crews out, bail-outs, roadblock tick, ticks to heat 0 after the last sighting.
  - A Node aggregator `tools/police/police_run.mjs` (+ test) runs the seeds one Godot at a time through
    `tools/dev/run.mjs` and writes a markdown table.
- **Bar.**
  - Same seed twice gives identical JSON; native equals reference on 2 seeds at heat 1.
  - Baseline at HEAD: foot at heat 1-3 and car at heat 2-3, 10 seeds, in `evidence/wk49-ai/police/ai07/base/`.
  - The REPORT quotes rounds through Rivet, bystanders killed, and the car arm's within-15 m share (expected near 0).
- **Tests.** Aggregator Node test; a GUT smoke test that 600 ticks write a valid file.

### AI-08 City cop fire: aim tell, rounds stop at Rivet, damage by call (`--cop-fire=off|stop|on`)
- **Lane B, Days 2-3, 12 h, priority 1. Owner call C2.**
- **Why.** Gap 2. In quest 1's hot walk cops shoot at Rivet with no wind-up, the rounds pass through him, and a round
  can kill whoever stands behind. The house rule "enemy fire is a promise you can read" (`docs/decisions.md:191`)
  does not hold in the city.
- **Change.** The heat 0+ path only; `cop()` at heat -1 (`people.cpp:142`) stays byte-identical.
  1. Tell, in `police.cpp` `cop_heat` and the reference `sim_cops.gd` `_shoot`:
     - when a cop could fire, it enters a new mode `M_AIM` for `PT_TELL_S` (0.45 s);
     - it stands, faces Rivet, and locks its heading for the last 0.15 s;
     - it fires along the locked heading;
     - `PT_TELL_S` 0 is the before.
  2. Body: `projectiles.cpp` `projectile_sub` and `sim_shots.gd` test the body circle (`BD_X/BD_Y`, `BD_R` + 0.1 m)
     when `BD_ON` and `PT_ROUND_HITS` are set. A round that touches it stops and counts. `body_result` gains
     `BR_SHOTS`, `BR_SHX` and `BR_SHY`, and `BR_HEAD` moves 6 -> 9. All BR constants are generated from
     `tools/gen_constants/sim_constants.json` (`node tools/gen_constants/gen.mjs`), and `RivetBody.take` reads them by name.
  3. Game:
     - new `project/features/police/city_cop_fire.gd` (WorldSystem after CitySystem) reads the shots;
     - in quest 1 it applies `heat.json city.round_damage` through the stage's `CombatArena.damage`, with one mount
       line in `quest1_session.gd` like `CityHeat.mount_quest`. Since n36, `CombatArena.damaged` on Rivet drives the
       hit tone, the `FeelCam.hurt` kick and the damage numbers that quest 1 mounts (`docs/decisions.md:1889-1891`),
       so a city cop hit reads like any other hit with no new event;
     - in the sandbox (no Rivet HP) it only counts;
     - `CityHeatTune` reads `tell_s`, `round_hits` and `round_damage`, overridden by `--cop-fire`.
  4. View: new `project/features/police/view/city_cop_tells.gd` draws the dashed vermilion aim line of the gauntlet
     tell (`boot/collect_call/view/fx_view.gd:104-113` look) for `M_AIM` cops from `CityFxFeed.last_snap`. Mount it
     with one line in `boot/world.gd` and one in quest 1's city view.
  5. Defaults:
     - sandbox and arena city: `stop` after the bar (director);
     - quest 1: `off` until C2, because `on` or `stop` there moves `scenario_quest1_input.gd:92`, which the DECISION
       line then re-pins.
- **Bar.**
  1. Unit tests on both backends:
     - every round follows at least `PT_TELL_S` of `M_AIM`;
     - a target that sidesteps 2 m during the tell is missed and a still one is hit;
     - a round that reaches Rivet stops, so no pedestrian behind him dies;
     - `PT_ROUND_HITS` 0 with `PT_TELL_S` 0 is byte-identical to HEAD.
  2. Parity:
     - new `project/tests/unit/test_city_cop_fire_parity.gd`, 1,500 ticks at heat 0/1/3/2/0 with tells and hits, exact,
       and a planted mutation caught;
     - `node tools/tests/run_parity.mjs` exact (heat -1);
     - `native/build/tests/sim_core_tests.exe` passes.
  3. Probe, foot, heat 1-3, 10 seeds, with `stop`:
     - rounds through Rivet's circle -> 0;
     - pedestrians killed by cop rounds while Rivet stands between down at least 80 %;
     - 100 % of rounds told.
  4. Probe with `on`: Rivet HP lost per heat-minute at each level, reported for C2. Quest 1 `on` run: the
     `quest1_input` bot still pays (quote the tick), or the C2 card says why not.
  5. `dev/sim/heat_cost.tscn` sim step at heat 3 at most +10 %.
  6. Stills and a 20 s film at 32 px/m (sandbox, heat 2) with the aim lines; the REPORT says how the hot walk feels
     with `on` after playing quest 1.
- **Deps.** AI-07. NEED 10 (an aim cue), NEED 05 (a drawn aim pose for sim cops, optional; n36's
  `cop_aim_glint.gd` muzzle glint can be reused on the full-rig sim cops).
- **Risk.** Quest 1's difficulty (C2); the new mode may skip a render case that reads `mode_`. **Rollback.** `--cop-fire=off`.

### AI-09 Police cars see and pursue (`--cop-pursuit=off|on`)
- **Lane B, Days 4-5, 13 h, priority 2. Owner call C3.**
- **Why.** GTA's core police beat is missing: no car ever chases a driving Rivet. `cop_sees` counts foot cops only
  (`flow.cpp:150`).
- **Change.** New TU `native/sim_core/src/pursuit.cpp` and `project/features/city/sim/sim_pursuit.gd`.
  - Seeing: a dispatched `K_PCAR` within `PT_CAR_SIGHT_M` (25 m) and with `sight` to the target counts as seen, both
    in `cop_sees` and in CityHeat, so heat does not drain while a car has Rivet. Extend `cop_sees` and keep its name:
    `boot/collect_call/stage_police.gd:36` calls it.
  - Pursuit:
    - a dispatched car within `PT_PURSUE_M` (40 m) and with sight leaves lane following;
    - it steers at the target plus `0.5 s` of the target's velocity, on road and junction tiles only (the hull and
      solid rules stay);
    - it caps at `PT_PURSUE_V` (16 m/s), does not brake for the player's hull points, and so rams;
    - without sight for `PT_LOSE_S` (4 s) it returns to routing to the last-seen point.
  - Box: the second dispatched car takes the first junction ahead of the target's heading (the roadblock rule's
    window) instead of the point. It stops past the zebra: the roadblock window already parks 6 m past the junction
    edge, beyond the 2.4 m zebra decal. The owner's rule is no wall on a zebra crossing unless the road is closed.
  - The state lives in a car mode value (`mode_` is unused for cars; check every `mode_` reader in `render.cpp`,
    `snapshot.cpp`, `city_feed_rows.gd` and the view feeds) or in the last free flag bit. Wiring is one call in
    `car_route.cpp` `car()` and the steer and speed overrides in `car_drive.cpp`.
- **Bar.** Probe, car arm, heat 2-3, 10 seeds:
  - share of the episode with a police car within 15 m at least 35 % (base from AI-07);
  - at least 1 police contact with Rivet's hull per chase minute at heat 3;
  - tier-A traffic stuck despawns per 10 min up at most 10 %;
  - heat holds while a car sees.
  - Gates: parity unit test `test_city_pursuit_parity.gd` exact + planted mutation; `run_parity.mjs` exact;
    `scenario_city_chase` within 2 ms; `heat_cost` at heat 3 at most +10 %.
  - Film: sandbox car chase at 32 px/m, before|after.
- **Deps.** AI-07; NEED 07 (damage on the player's car from police contacts, `VehicleService` contacts).
- **Rollback.** `--cop-pursuit=off`.

### AI-10 Traffic pulls over for sirens (`--siren-yield=off|on`)
- **Lane B, Day 6, 5 h, priority 3.**
- **Why.** n18 found dispatched cars held 63-70 m out behind traffic and added a 4 s bail-out. Crews then walk
  60 m (`docs/decisions.md:1319`).
- **Change.**
  - In `car_drive.cpp` / `sim_cars.gd` (steer and speed only): a `K_CAR` with an engaged or pursuing `K_PCAR` within
    `PT_SIREN_M` (25 m) behind it, in the same lane and heading, steers 1.5 m toward the kerb strip (the 2 m parking
    asphalt) and slows to 2 m/s for 2 s.
  - The police car passes it.
- **Bar.** Probe, foot arm, heat 2, 10 seeds:
  - dispatched car arrival time to the point p50 down at least 20 %;
  - bail-outs per episode down at least 50 %;
  - no new traffic-traffic contacts;
  - parity exact.
- **Rollback.** `--siren-yield=off`.

### AI-11 Bot play styles (`--bot-style=brawl|kite|rush|camp`)
- **Lane C, Days 1-2, 9 h, priority 1.**
- **Why.** Gap 10. Every AI bar this week needs the player behaviour it punishes.
- **Change.**
  - `test_player.json` (+ `test_player.schema.json`) gains a `styles` block:
    - `kite`: hold 9-12 m from the target, back off when a melee foe is within 5 m or any foe within 4 m, prefer guns;
    - `rush`: sprint to melee reach, prefer melee slots;
    - `camp`: take the best cover box within `cover_seek_m` (`bot_cover.gd`), fight from it, and move only when hit
      from the side or when the box is lost.
  - New `project/features/gauntlet/bot/bot_style.gd` holds all style logic (`bot_brain.gd` is at 200 lines and gets
    one call line).
  - `BotStreetStats` counts per-style signals.
  - `tools/gauntlet/commands.mjs` / `contract.mjs` / `batch.mjs` accept `--bot-style` (default brawl), and the run
    result records it.
- **Bar.**
  1. The default brawl gives byte-identical run results to HEAD on seeds 1-10.
  2. Each style shows its signature:
     - kite: median distance to its target at least 8 m;
     - rush: at least 70 % of kills by melee;
     - camp: at least 40 % of ticks within 1 m of a cover box.
  3. Each style clears wave 1 on at least 18 of 20 seeds.
  4. Per-style baselines (20 seeds x 10 waves: waves reached, HP per wave) are in `evidence/wk49-ai/street/ai11/`,
     measured on the merged tree with n36's defaults (`--light-floor` on).
- **Tests.** `test_gauntlet_bot_style.gd` (one intent per style); contract and batch Node tests.
- **Deps.** None. **Rollback.** The style is a measurement option. Default brawl.

### AI-12 Street and ghost probes (measure only)
- **Lane C, Day 3, 7 h, priority 2.**
- **Why.** AI-13 and AI-14 need before numbers, and C7 needs a picture of how foes treat ghost strikes today.
- **Change.**
  1. `project/dev/sim/crowd_fear_probe.gd`: `ArenaSession.open(..., on_city = true)` with the range bot, 420 peds,
     20 s fight, 10 seeds, as `scenario_city_scare`. It records people within 20 m of the fight at +10 s, and
     re-entries into 9 m of a bang within 10 s after their flight ends.
  2. `project/dev/sim/traffic_jam_probe.gd`: sandbox World, seeds 1-10 and 18 (n18's gridlock seed), 120 s, tier A.
     It records stuck despawns per 10 min, standstill p99, and cars crossing reserved junction tiles per minute.
  3. `project/dev/foes_wk49/ghost_react_probe.gd`: for each ghost strike in the gauntlet (20 seeds), foes within 6 m at
     commit, split by form, into left the area before impact / kept firing / died.
- **Bar.** Each probe is deterministic (same seed twice gives identical JSON) and writes its baseline. The ghost table
  goes on the C7 card.

### AI-13 Pedestrian fear that lasts and spreads (`--crowd-fear=off|on`)
- **Lane C, Days 4-5, 10 h, priority 3. Native.**
- **Why.** Gap 8. A street that empties and stays empty around a fight reads as a city that noticed.
- **Change.** New `native/sim_core/src/fear.cpp` and `project/features/city/sim/sim_fear.gd`.
  - When a flight ends (`people.cpp:80`), a ped with fear on enters `M_SHAKEN` (new mode) for `ST_FEAR_S` (8 s). It
    walks at `ST_FEAR_V` (2.2 m/s) and turns off any heading within 60 degrees of the scare point. A re-scare
    refreshes it.
  - Spread: a ped entering `M_FLEE` scares walkers within `ST_SPREAD_M` (3 m) once, on the next tick, from an ordered
    pending list (slot order, so parity holds).
  - Rioters (`F_RIOTER`) keep their path back to the riot.
  - Tune: a new sim input `set_street(tune)` (`ST_LEN` doubles; native core, binding, `CitySimBackend`, `CitySimNative`,
    `CitySimRef`). It is read by a new `CityStreetTune` from a new `project/data/tables/city_street.json`
    (`gtai.city-street/1` + schema) and set once by `CitySystem.setup` (one line). All zeros is the before.
- **Bar.**
  - Crowd probe, 10 seeds: re-entries into 9 m within 10 s down at least 70 %; people within 20 m at +10 s down at least 40 %.
  - Riot bench sim step within +-10 % (via 08's bench slot); look goldens unchanged (`node tools/evidence/run.mjs
    --no-bench` look section, or keep the riot scene's rioters out of it as designed).
  - `scenario_city_scare` and `crowd_react` pass.
  - Parity unit test `test_city_fear_parity.gd` exact + planted mutation; `run_parity.mjs` exact.
  - Film: arena city fight at 32 px/m, before|after.
- **Deps.** AI-12; lane B's shared-header block discipline (section 4).

### AI-14 Junction gridlock breaker (`--jam-break=off|on`)
- **Lane C, Day 6, 6 h, priority 2. Native.**
- **Why.** WLD-09 requires progress-based jam breakers. Today the stuck despawn pops cars on screen after 20 s.
- **Change.**
  - In `car_route.cpp` `car_reserve` / `car_plan` and `sim_car_route.gd` only:
    - a car reserves a junction only if the first `ST_BOX_CLEAR_M` (8 m) of its exit lane is clear of standing cars
      (don't block the box); otherwise it sets `c.waiting` and stops before the box through the existing
      `car_desired_speed` rule;
    - a reservation owner standing still for `ST_JAM_S` (3 s) inside the box with a blocked exit releases the tile.
  - Lane B's `car()` hook in the same file must already be merged (night 5).
- **Bar.**
  - Traffic probe: tier-A stuck despawns per 10 min down at least 50 %; standstill p99 down at least 50 %; junction
    throughput at least the base.
  - `scenario_vehicle_yield`, `traffic_yields_rivet` and `test_city_lane_grid.gd` pass.
  - `car_route_trails.gd` U-turn count on the hand-made map is unchanged.
  - Parity unit test exact + planted mutation.

### AI-15 Witnesses call the police (`--witness=off|on`)
- **Lane C, Day 7, 6 h, priority 4 (stretch). Owner call C4.**
- **Why.** GTA's heat comes from witnesses too. Today only a foot cop's own sight raises it (`city_heat.gd:93-99`).
- **Change.**
  - Sim (native `witness.cpp` + `sim_witness.gd`): a new rare-call API `witness(x, y)`. Pedestrians within
    `ST_WITNESS_M` (15 m) and with `sight` become callers with a timer `ST_CALL_S` (8 s fixed, no draw, so the sim's
    single LCG sequence does not shift).
    A caller alive at 0 adds 1 to a new counter `CN_CALLS` and records the call point. A caller who dies does not call.
  - Game: new `project/features/crowd/city_witness.gd` (the empty crowd feature's first file):
    - it calls `witness` on Rivet's kills (`Events.actor_killed`, `pedestrian_struck`) and reads `CN_CALLS` deltas;
    - it asks CityHeat to raise one level at the call point, through one public method lane B adds to `city_heat.gd`
      (02 owns the raise rule's numbers).
- **Bar.**
  - Unit tests on both backends: a kill with a surviving witness gives a call after about `ST_CALL_S`; a killed witness
    gives none.
  - Probe, sandbox: a kill with no cop in sight raises heat about 8 s later with `on`, and never with `off`.
  - Parity exact.

### AI-16 Quest 1 guards use the city's building line (adopt `StageCells.first_solid` under 07's `--city-cover`)
- **Lane A, Day 6 morning, 4 h, priority 1 (07's VC-15 waits on it; director's decision).**
- **Why.** 07's VC-15 makes buildings, props and parked cars stop rounds on quest 1's stage under `--city-cover`. It
  stays off by default until 04 adopts the same line for guard sight (07 PLAN VC-15 and its lane C rule).
  - Today quest 1's Dock guards have no `GuardRouteMap` (gap 4). `GuardBrain.approach` therefore walks them straight
    at Rivet and lets them fire whatever stands between.
  - With VC-15 on and nothing else changed, they would empty bursts into walls.
  - The arena's city block already routes and sights its squads over city cells (`guard_route_map.gd` `_index_city`).
- **Change.** 07 builds `StageCells.first_solid(a, b)` (a DDA over 1 m cells) on its Day 4. It offers the query and
  the quest 1 cull hook in `boot/collect_call/stage_cover.gd` on its Day 5. AI-16 starts after that night-5 merge.
  - New `project/features/combat/guard_cell_sight.gd` with `GuardCellSight.install(arena, cells, region)`. Under
    `--city-cover` it gives quest 1's `CombatArena` a `GuardRouteMap` over the stage region built with `StageCells`.
    Its line test answers through `first_solid`, so guards, rounds and the cull agree cell for cell.
  - With a route map, `CombatArena.spawn_guard` already attaches a `GuardPursuit` (`combat_arena.gd:82-83`), so the
    install runs at stage setup, before the first Dock guard spawns. `GuardBrain.approach` then routes a blocked guard
    round the building and returns early, so it does not fire while it knows the line is blocked.
  - `GuardPursuit` re-checks the line only every 15 ticks (`CHECK_TICKS`). So `GuardBrain.trigger` and `GuardTell.step`
    each get one `first_solid` check at the moment a tell or burst would start (small edits, allowed in the write set).
  - `guard_route_map.gd` (200 lines) and `combat_arena.gd` (267) may not grow. The delegation to `first_solid` is
    either a net-zero edit (move `_index_city` out) or lives in the new file.
  - The arena city block's squads keep `GuardRouteMap.sight_line`. A unit test shows it agrees with `first_solid` on
    a planted grid, diagonal corners included, or the builder switches it to `first_solid` too.
  - The one call sits in 07's `stage_cover.gd` (07 adds it, or grants the line to lane A). `--city-cover` stays 07's
    flag.
  - NEED 01/02, optional: under the flag, `StagePolice.seen` (`stage_police.gd:38-39`) still counts a guard within
    2 x `sight_m` through walls for heat.
- **Bar.**
  - Unit (`test_guard_cell_sight.gd`): a guard with a solid cell between it and Rivet starts no tell and no burst. It
    reaches a clear line by routing within 10 s on the planted grid. A guard with a clear line keeps today's timing.
  - With the flag absent: `scenario_quest1_input` (`:92` hash), `quest_collect_call` and the Dock scenarios are
    unchanged.
  - With `--city-cover` on (run jointly with 07, which owns the VC-15 run):
    - guard tells or bursts started while `first_solid` is blocked: 0. Rounds that hit a wall because Rivet stepped
      behind it mid-burst are expected; that is cover working;
    - `quest1_input` still pays (quote the tick);
    - Rivet's damage taken in quest 1 is reported for 07's call.
  - `node tools/tests/run_scenarios.mjs --only=quest1_input,quest_collect_call,arena_city,rivet_city_fight` passes.
- **Deps.** 07 lane C VC-15 `first_solid` (their Day 4), merged night 5. **Risk.** Quest 1's fight pace changes under
  the flag, but that is 07's call. **Rollback.** `--city-cover` off (07).

## 4. Schedule

Three lanes, one worktree each, branched from the director's integration tip (`int-wk49`, starting at `main` once
int-n36 `502fba491` has merged).
The director merges every lane each night into `int-wk49` and runs `node tools/gate/run.mjs --rev=<int sha>` (with
`--reels` on nights 3, 5 and 7). Each lane starts its next day from the merged tip.

| Lane | Worktree / branch | Write set (only these paths) |
|---|---|---|
| A foes | `gtai-wt/wk49-ai-foes` / `wk49-ai-foes` | `project/features/combat/squad/**`; `project/features/combat/ai/{enemy_roster,enemy_brain,enemy_agent,enemy_squad}.gd` (+ new extractions); `project/data/tables/enemies.json` (`squad` fields, `signature` blocks, new melee weapon rows; not stats, resist or plates, which are 03's); `project/data/schemas/enemies.schema.json`; `project/dev/foes_n31/**`, `project/dev/foes_n33/**`, `project/dev/foes_n34/**`, `project/dev/foes_wk49/**` (except the ghost probe, which is lane C's); `tools/gauntlet/{kinds,kinds_agg,waiting,waiting_agg}.mjs` (+ tests); the Day 1 flags commit in 09's new `KNOWN_FLAGS` home, `project/dev/gauntlet/gauntlet.gd` and `project/dev/survival/survival.gd`; AI-16: new `project/features/combat/guard_cell_sight.gd`, net-zero edits in `project/features/arena/guard_route_map.gd`, a one-line start-of-burst `first_solid` check each in `project/features/combat/guard_brain.gd` and `weapons/guard_tell.gd`; `project/tests/unit/test_foe_*`, `test_kind_*`, `test_squad_*`, `test_guard_cell_sight.gd`; `tools/enemy/waivers.json` (retire only) |
| B police | `gtai-wt/wk49-ai-police` / `wk49-ai-police` | `native/sim_core/src/{police,projectiles,body,flow,car_drive}.cpp`, new `pursuit.cpp`; `native/binding/**` (its own entries); `project/features/city/sim/{sim_police,sim_police_cars,sim_cops,sim_shots,sim_body,sim_flow,sim_cars}.gd`, new `sim_pursuit.gd`, the Day 2 room-making files (`sim_state_cars.gd`, `sim_car_hull.gd`, `sim_state_police.gd`, empty `sim_state_street.gd`); `project/features/police/**`; `project/data/tables/heat.json` (`city` block) + `heat.schema.json`; `project/dev/sim/{police_run,heat_*}.gd`; `tools/police/**`; one mount line each in `project/boot/world.gd` and `project/boot/collect_call/quest1_session.gd` (announced as NEED to 01); `project/tests/unit/test_city_{police,heat,cop,pursuit,dispatch,roadblock}*`; parity drivers it adds |
| C street | `gtai-wt/wk49-ai-street` / `wk49-ai-street` | `project/features/gauntlet/bot/**`; `project/data/tables/test_player.json` + schema; `tools/gauntlet/{commands,contract,batch,test_bot}.mjs` (+ tests); `native/sim_core/src/{people,car_route,car_pass}.cpp`, new `fear.cpp`, `witness.cpp`; `project/features/city/sim/{sim_people,sim_car_route,sim_car_pass}.gd`, new `sim_fear.gd`, `sim_witness.gd`; `project/features/crowd/**`; new `project/data/tables/city_street.json` + schema; `project/features/city/city_system.gd` (one `set_street` line); `project/dev/sim/{crowd_fear_probe,traffic_jam_probe}.gd`; `project/dev/foes_wk49/ghost_react_probe.gd`; its own tests |

**Shared files, append-only by block (the director merges them nightly).** Each lane adds only its own marked block
(`// wk49 lane B (police)` or `// wk49 lane C (street)`) and never edits the other block:
- `native/sim_core/src/city_core.h`;
- `tools/gen_constants/sim_constants.json` (group `police_wk49` for B; `street_wk49` and the new modes for C), with
  `sim_constants.gd` / `.h` regenerated by `node tools/gen_constants/gen.mjs` after every merge;
- `project/features/city/sim/{sim_state,city_sim_ref,city_sim_native,city_sim_backend}.gd`;
- `native/binding/city_sim.{h,cpp}`.

Modes: lane B owns 5 (`M_AIM`) and the car pursuit value; lane C owns 6 (`M_SHAKEN`). Counter: C adds `CN_CALLS`
(`CN_COUNT` 10 -> 11). Lane C edits `car_route.cpp` only after lane B's Day 5 merge (lane B's one-line `car()` hook).

**Room in the reference sim (Day 2, lane B, one commit, merged night 2).** `city_sim_ref.gd` (200 lines),
`sim_state.gd` (199) and `sim_cars.gd` (199) cannot grow, so lane B makes room before either lane adds state. It
moves a self-contained group out of each into a new file, for example the car-state arrays into `sim_state_cars.gd`
and `_hull` / `_contacts` into `sim_car_hull.gd`. It also adds two empty holders, `sim_state_police.gd` and
`sim_state_street.gd`, each reached through one member line. The commit is net zero or negative, and it ends with
`node tools/debt/debt.mjs --update`. From then on each lane's new state lives only in its own holder. Lane C starts
sim work on Day 4, on top of that merge.

| Day | Lane A foes | Lane B police | Lane C street |
|---|---|---|---|
| 1 Wed 12-02 | Flags commit (all nine names, into 09's new `KNOWN_FLAGS` home after its morning move, plus the probe lists); AI-01 metrics + brawl baselines on the merged tree (kinds 20x10, waiting 20x4) | AI-07 probe + baselines (foot heat 1-3, car heat 2-3, 10 seeds; native = ref) | AI-11 part 1: style plumbing, brawl byte-identical, kite + rush |
| 2 Thu 12-03 | AI-02 build (FoeClose, rows, tests, mutation), first measure vs brawl; the tick phases go to 05 the same day | Room-making commit in the reference sim (first, alone); AI-08 sim: tell + body hit (native + ref + parity test + core tests) | AI-11 part 2: camp, batch/contract plumbing, per-style baselines |
| 3 Fri 12-04 | AI-02 measure vs rush + brawl (20 seeds), one iteration, takes; owner card material (C1) | AI-08 game + view: CityCopFire, tune, aim lines, quest flag off; probe after; film; card (C2) | AI-12 probes: crowd, traffic, ghost survey + baselines (C7 table) |
| 4 Sat 12-05 | AI-03 cause log, leg commit, measure; cover on top | AI-09 part 1: cars see, pursuit steer, parity | AI-13 part 1: fear mode, `set_street`, parity |
| 5 Sun 12-06 | AI-04 advance signature, measure (brawl + kite), register check | AI-09 part 2: ram, box, CityHeat seen-by-car, probe car arm, film (C3) | AI-13 part 2: spread, crowd probe, film; bench via 08 |
| 6 Mon 12-07 | AI-16 guard sight on `first_solid` (after 07's night-5 merge; joint `--city-cover` run with 07 lane C); AI-05 cause split | AI-10 siren yield, probe heat 2 | AI-14 gridlock breaker (after B's night-5 merge), traffic probe |
| 7 Tue 12-08 | AI-05 one fix + measure (if the cause is clear); AI-06 register sync, contractor lever, final tables; wire 05's strike cells if they have merged; REPORT | Heat 3 bench on a quiet machine (`node tools/bench/run.mjs --heat=3`, 08's slot), final probe table on `int-wk49`, quest 1 hot walk films with/without `--cop-fire=on`, REPORT | AI-06 step 1: dot tracks + clips on `int-wk49` (tools only), then AI-15 witness (stretch) or finish AI-13/14, REPORT |

**Owner cards.** Night 3: C1 (AI-02 take), C2 (AI-08 film). Night 5: AI-03 take, C5 (AI-04), C3 (chase film).
Night 7: C4, C6, C7 and every flip. C8 is n36's pending tells call, already on the n36 sheet.

**If fewer lanes are granted:** run lane A first, keeping AI-16 on Day 6 because 07 waits on it. Then lane B (AI-07 and
AI-08 only), then lane C (AI-11, AI-12, AI-14).

## 5. Cross-area interfaces

| Area | We need | We give | Files both may touch |
|---|---|---|---|
| 01 narrative-quests | OK for one mount line in `quest1_session.gd` (`CityCopFire`, as `CityHeat.mount_quest`), and its view mount; the quest 1 decision with C2 | Told, dodgeable city fire for any mission that runs heat; pursuit and roadblock for future chase beats | `project/boot/collect_call/quest1_session.gd`, `boot/collect_call/view/*` (one line each), `scenario_quest1_input.gd:92` (re-pin only with C2) |
| 02 core-loop-economy | Numbers for heat raise by witness and drain (`heat.json` top-level, `HeatMeter`); the rule that a call raises one level | The `CN_CALLS` signal and call point; police that hold heat while a car sees | `project/data/tables/heat.json` (02: top-level keys; 04: the `city` block), `project/features/police/heat_meter.gd` (02) |
| 03 combat-balance | The final damage of `pistol_whip` / `rifle_butt` and `city.round_damage` (we ship starting values); keeping off our enemies.json fields | The behaviour and dots stages (04 owns them this week; 10 of int-n36's 22 waivers). `tells` already passes for every kind since n36, so the close strike only adds rows to n36's tell studio once 05's cells land | `project/data/tables/enemies.json` (03: stats, resist, plates, own-gun damage, n36's `light_floor`; 04: squad fields, signatures, new melee rows), `tools/enemy/waivers.json`, `docs/enemies/register.md` (generated) |
| 05 graphics-art | The close strike sheets, 05's top freed-capacity item: patrol whip, SWAT and contractor butt, 5 facings x 4 rows, p70 and p55, in the `cop_riot_attack.png` layout; the selector with them; a sim cop aim pose (optional) | The tick-exact phases on Day 2: cocking 0-8 (aim locked from 6), cocked 9-17, blow 18-23 (hit on 18), recovery 24-35, as `RigInput.pack_strike(18, 6, 12, arm)` (AI-02) | cast sheets and `project/features/characters/*` card selectors (05) |
| 06 frontend-ux | The test-mode menu's flags list (our nine flags exist for A/B). If the owner answers n36's testmenu call ("Waves and Survival pass a bot or difficulty choice?") with yes, AI-11's styles are the choice list | n36's range holds dummies with `RangeSquad` (`project/dev/range/range_squad.gd`), which overrides `ArenaSquad.step` (not `brain_owned`, which the view skips). AI keeps that signature and keeps new behaviour inside `step` (2.6) | none |
| 07 vehicles-city | Damage to the player's car from police contacts (VehicleService contacts with sim cars), and not touching `car_hit.cpp` / `car_route.cpp` this week without the director. For VC-15: `StageCells.first_solid` merged by night 5, and the one `GuardCellSight.install` call in `stage_cover.gd` | AI-16 on Day 6: quest 1 guards route and hold fire on `first_solid`, so `--city-cover` can go default on; the joint `quest1_input` run. Also pursuit pressure for driving feel, a jam breaker that stops traffic pops, and `car_route_trails.gd` checks for any hand-made map | `native/sim_core/src/car_hit.cpp` (07), `car_route.cpp` (04, lane C), `project/boot/city_vehicle_world.gd` (07), `project/boot/collect_call/{stage_cells,stage_cover}.gd` (07), `project/features/arena/guard_route_map.gd` (04, net zero) |
| 08 performance | A quiet bench slot on Day 5 (riot, AI-13) and Day 7 (heat 3, all B and C flags on), and not optimizing `native/sim_core/src/{police,people,projectiles,car_*}.cpp` this week | Cost numbers per item: `squad_cost` per hostile, `heat_cost` sim step, `scenario_city_chase` nav | `tools/bench/run.mjs` (read only for us) |
| 09 code-health | The `KNOWN_FLAGS` move out of `launch_args.gd` (276 lines on int-n36) on Day 1 morning, as decided by the director (fallback in the 2.6 footnote); no retirement of foe flags or moves of `dev/foes_n3x` while lane A runs | Net debt shrink: `enemy_roster.gd` parser extraction, `foe_sig_pair.gd` leg split, possible `FoeSigPeek*` deletion; old foe flags we confirm dead for retirement next week (`--foe-moves` legacy, `--foe-fire` calm, `--foe-cover` legacy, `--foe-shooters`, `--foe-gun-damage`, `--foe-ranged-panic`) | `project/boot/launch_args.gd`, `tools/lint/launch_flags*.mjs`, `tools/debt/baseline.json` |
| 10 audio-feel | Hostile cues for the pistol whip / rifle butt, the city cop aim, the siren on pursuit, crowd panic murmur | City cop hits in quest 1 go through `CombatArena.damage`, so n36's hit tone, camera kick and damage numbers fire with no new event (REDUCED: n36 hudfx built the reaction); the strike tick phases for cue timing | `project/features/audio/stage_audio.gd`, `tell_cues.gd` (10) |

## 6. Calls for the owner

- **C1 What a gunman does when Rivet rushes inside 4 m (AI-02).**
  - (a) Today: drops his gun and runs, and is caught with his back turned.
  - (b) A told strike (0.3 s wind-up: pistol whip for patrol, rifle butt for SWAT and contractor) that knocks Rivet back
    1.2-1.4 m, then fires. **Recommended**: a fast move with a read, the owner's "threat against a moving player".
  - (c) Stands and fires point-blank after a 0.3 s aim line.
  - (d) Dives sideways, then fires.
- **C2 City cop rounds (AI-08).**
  - (a) Today: through Rivet, no wind-up.
  - (b) Stop at Rivet with a 0.45 s aim line, no damage. **Recommended as the default now** for the sandbox and arena.
  - (c) As (b) and they hurt: 1.2 HP a round, the gauntlet pistol's. **Recommended for quest 1 after the owner plays the
    hot walk film**, since it re-pins quest 1.
  - (d) Hurt only at heat 2 and above.
- **C3 Police car chase (AI-09).**
  - (a) Today: drive to the last sighting and park.
  - (b) Follow and box, no ramming.
  - (c) Follow, ram and box. **Recommended**, behind the flag until the film.
  - (d) Ram only at heat 3.
- **C4 Witnesses (AI-15).**
  - (a) Today: only a cop's own sight raises heat.
  - (b) A witness who survives 8 s calls it in: heat +1 at the call point. **Recommended.**
  - (c) Any witness raises heat at once.
- **C5 Patrol cop signature (AI-04).**
  - (a) None, and keep the waiver.
  - (b) A steady advance while firing, stopping after each burst. **Recommended.**
  - (c) Revive the parked corner peek (n33).
- **C6 Riot rank if it misses 85 % again (AI-05).**
  - (a) Park it, shipped off. **Recommended unless the film reads as a held line.**
  - (b) Accept 75 % on the film.
  - (c) Drop the rank and keep the n33 line.
- **C7 Foes and ghost strikes (survey AI-12, build next week).**
  - (a) Today: ignored.
  - (b) Fear: foes near a ghost kill flinch and back off for 1 s, so the power reads. **Recommended.**
  - (c) Dodge: foes leave a deploy marker before impact. This makes the ghosts harder.
- **C8 A minimum dodge window when a loaded cop reacquires Rivet (n36 tells' pending call, already on the n36
  sheet).** On seed 3, 1 of 17 opening bursts gave no warning (`docs/day/2026-12-01/n36-tells/REPORT.md`).
  - (a) Today: keep the trigger timing; a reacquired, loaded gun can fire at once.
  - (b) Hold that burst until the wind-up has shown 12 ticks (0.2 s). **Recommended**: one in about 90 bursts waits
    0.2 s, and the n3 rule "enemy fire is a promise you can read" holds every time.
  - (c) The full 30-tick wind-up every time.
  
  If (b) or (c) is picked, lane A builds it on Day 7 (2 h): a sim gate in `ArenaSquad._ranged` beside `RangedTell`,
  behind a new `--foe-warn` flag registered in 09's new home, whose before is today's timing. The bar is waiting idle
  share at most +1 point.

## 7. Out of scope / later

- **Traffic in danger.** Drivers who speed away from bangs, or stop and flee on foot: an owner call next week once
  AI-12's traffic probe exists. **Option (b), speed away, is recommended.**
- **Foes reacting to ghost strikes.** Built after C7.
- **A police search that fans out.** Today cops amble within 3 m for 10 s. Search spots and an expanding radius
  belong with 02's wanted and evade design.
- **Light-gun tells for squad gunners. DONE in n36.** A render-only wind-up and glint now show before the opening
  round (`--ranged-tell` on, `docs/decisions.md:1882`). The one open timing question is C8.
- **War machine siege and rocket still** stay off (owner, n35). Their behaviour waivers stay; retiring the war
  machine's by registering its stomp is 03's call.
- **Mulroney and warden behaviour waivers.** Prologue only, 01/03.
- **Quest 1 Dock 9 guards on the squad brain.** The owner kept them (`docs/decisions.md:1756,1771`).
- **Combat in the sandbox city.** Rivet has no HP there.
- **Pedestrians reacting to Rivet himself, a drawn gun, or a car on the sidewalk.**
- **Arrests ("busted").**
- **Porting the squad AI to native.** At 1 ms for 40 guards GDScript is enough (NAT-01).
- **3D** (frozen) and bot weapon switching (`--bot-switch`, owner: off).

## 8. Builder briefs

Each block is pasted as the whole prompt of that lane's builder. Each Day, the director pastes the block and says
which Day it is. Where a block says "this PLAN", it means `docs/week/2026-12-01/04-ai/PLAN.md`.

### 8.1 Lane A: foes

```text
You are the builder of lane A "foes" of RTAI: Uprising (gtai), week of 2026-12-02, area 04 ai. Worktree
C:\Users\kazda\kiro\gtai-wt\wk49-ai-foes, branch wk49-ai-foes (from int-wk49, which holds main plus the n36 merge).
Read AGENTS.md, STANDARDS.md sections 7 and 20, and docs/week/2026-12-01/04-ai/PLAN.md: the n36 note under the
title, sections 2.1 and 2.6, and your items AI-01..AI-06 and AI-16, before anything else. The director tells you
which Day this is; do only that Day's items (PLAN section 4), then report.

GOAL: ranged foes answer a rush instead of turning their backs (AI-02, with the tick-exact strike phases handed to
area 05 on Day 2), SWAT legs finish (AI-03), patrol cops get a pressing advance signature (AI-04), quest 1's guards
route and hold fire on 07's StageCells.first_solid so 07's --city-cover can go on (AI-16, Day 6, after 07's night-5
merge), the riot rank gets a cause and one fix (AI-05), and the register's behaviour and dots stages move (AI-06).
AI-01 measures first. Every behaviour change ships behind its flag with =off/run/cancel as today; a default flips
only after the item's bar passes, and only with the director's say. Since n36, RangedTell
(project/features/combat/squad/ranged_tell.gd) draws a wind-up from the live trigger clock: a close strike must
silence it, and FoeSigAdvance.may_fire must answer it truthfully. n36's RangeSquad overrides ArenaSquad.step to hold
range dummies: keep that signature and keep new behaviour inside step.

WRITE SET (nothing else; anything outside is a NEED director line in your report):
project/features/combat/squad/**; project/features/combat/ai/{enemy_roster,enemy_brain,enemy_agent,enemy_squad}.gd
and new files you extract from them; project/data/tables/enemies.json (squad fields, signature blocks, new melee
weapon rows only; never stats, resist, plates or own_weapon_damage: those are lane 03's);
project/data/schemas/enemies.schema.json; project/dev/foes_n31/**, project/dev/foes_n33/**, project/dev/foes_n34/**,
project/dev/foes_wk49/** (not ghost_react_probe.gd); tools/gauntlet/{kinds,kinds_agg,waiting,waiting_agg}.mjs and
their tests; project/tests/unit/test_foe_*, test_kind_*, test_squad_*, test_guard_cell_sight.gd;
tools/enemy/waivers.json (retire only). AI-16 only: new project/features/combat/guard_cell_sight.gd, a net-zero edit
of project/features/arena/guard_route_map.gd (200 lines), and one start-of-burst first_solid check each in
features/combat/guard_brain.gd and weapons/guard_tell.gd (GuardPursuit re-checks only every 15 ticks).
combat_arena.gd (267) may not grow, and the one install call sits in 07's
boot/collect_call/stage_cover.gd (07 adds it or grants it). Day 1 only: after lane 09 has moved KNOWN_FLAGS out of
launch_args.gd that morning, add all nine week flags (--foe-close --foe-legs --bot-style --cop-fire --cop-pursuit
--siren-yield --crowd-fear --jam-break --witness) to the new home, and to the KNOWN lists + value checks of
project/dev/gauntlet/gauntlet.gd, project/dev/survival/survival.gd and the probes. Keep n36's entries. If the move
has not landed by noon, ask the director (fallback: PLAN 2.6 footnote).

SETUP (once): copy C:\Users\kazda\kiro\gtai\native\godot-cpp into native\godot-cpp of your worktree (never copy
old DLLs), then `cd native && scons platform=windows arch=x86_64 target=template_debug` and template_release, then
`"$GODOT_BIN" --headless --path project --import`. GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/
Godot_v4.7.2-stable_win64_console.exe. Set APPDATA to C:/Users/kazda/kiro/gtai-wt/wk49-appdata/foes before every
Godot run. One Godot of yours at a time, only through the repo runners. Windowed runs and takes use
--position 0,1440 (secondary screen). Delete raw .avi files after encoding.

RULES: AGENTS.md top rules. Commit each task as it lands with pathspec only: `git commit -m "..." -- <paths>`
(new files `git add -- <path>` with its .uid), message ends with
"Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>". Never git add -A/./-u, stash, reset --hard, rebase,
amend, push or --no-verify. If index.lock exists, wait and retry. These files may not grow (debt ratchet):
squad_mind.gd 233, enemy_roster.gd 255, enemy_pit.gd 244, foe_sig_pair.gd 201, foe_cast_view.gd 212,
combat_arena.gd 267, guard_route_map.gd 200; put new logic in new files. Every new squad rule resets to its before under the stage cap (EnemyRoster.max_shooters
setter), like FoePress, so the prologue pilot (scenario_prologue_pilot.gd:107) and the pits do not move.

GATES per commit: `node tools/gate/quick.mjs --fix`, `node tools/lint/lint.mjs`,
`node tools/tests/run_unit.mjs --changed` (use --select=<basenames> for the named tests). Per item:
`node tools/tests/run_scenarios.mjs --only=arena_squad,enemy_pit,enemy_waves,prologue_pilot,quest1_input`
(AI-16 adds quest_collect_call,arena_city,rivet_city_fight);
`node tools/mutate/mutate.mjs --file=<new .gd> --max=20` on each new behaviour file (quote killed/(killed+survived),
commit first); squad cost `node tools/dev/run.mjs squad_cost --enemy-brain=squad --seeds=5 --out=<abs.json>`;
after AI-02 and AI-04, n36's tell studio `node tools/dev/run.mjs tell_stills --windowed --out=<abs dir>` (every
row >= 300 px; add the three strike rows once 05's cells merge). Range dummies stay still: test_range_dummies.gd.
End of each Day: `node tools/gate/run.mjs --rev=HEAD` (about 30-40 min).

MEASURE with one tree and the flag as the arm: `node tools/gauntlet/kinds.mjs --out=<abs dir> --seeds=20
--waves=10 --game-flag=--foe-close=answer[,--bot-style=rush]` and the same with the before value;
`node tools/gauntlet/waiting.mjs --out=<abs dir> --profiles=average --seeds=20 --waves=4 --game-flag=...` for idle,
rounds/s and waves 1-4 HP. Evidence under evidence/wk49-ai/foes/<item>/; takes with tools/gauntlet/play_takes.mjs
(flags: arms) to C:\Users\kazda\kiro\gtai-masters\wk49\ai-foes\ with frames.json best first. Bars are the PLAN's,
number by number; a missed bar is reported with its numbers and the next cause, never shipped on.

PLAY before you report: res://boot/quest1.tscn and `node tools/dev/run.mjs gauntlet --windowed --pick-view
[--foe-close=answer]` (both arms), and say in two sentences how it FEELS.

REPORT: docs/week/2026-12-01/04-ai/foes/REPORT.md, updated each Day (if you cannot write it, put its full text in
your final message): per item what changed, the bar table before/after with commands and evidence paths, takes, the
feel line, re-pins, mutation scores, NEED director lines, the phase table sent to 05, Calls for the owner (C1, C5,
C6 numbers, and C8's build if picked). DECISION lines appended to docs/decisions.md in the repo format, e.g.
"- [2026-12-04] DECISION foes wk49 AI-02 close answer: ... measured ...; `--foe-close=run` is the before. Rejected: ...",
one per flip, one per re-pin, one per rejected lever.
Hard stop: the Day's items or 8 hours; then report and end.
```

### 8.2 Lane B: police

```text
You are the builder of lane B "police" of RTAI: Uprising (gtai), week of 2026-12-02, area 04 ai. Worktree
C:\Users\kazda\kiro\gtai-wt\wk49-ai-police, branch wk49-ai-police (from int-wk49, which holds main plus the n36
merge). Read AGENTS.md, STANDARDS.md sections 6 (NAT), 7 (SIM), 8 (WLD-09) and 20, docs/determinism.md,
native/README.md, and docs/week/2026-12-01/04-ai/PLAN.md: the n36 note, sections 2.2 and 2.6, and your items
AI-07..AI-10. The director tells you which Day this is; do only that Day's items (PLAN section 4), then report.
Since n36, CombatArena.damaged on Rivet drives the hit tone, the camera kick and the damage numbers, so AI-08's quest
1 hits go through CombatArena.damage and need no new event.

GOAL: a headless police probe (AI-07); city cop rounds that are told and stop at Rivet, with damage by owner call
(AI-08, --cop-fire=off|stop|on); police cars that see and pursue (AI-09, --cop-pursuit); traffic that pulls over
for sirens (AI-10, --siren-yield). The heat -1 path stays byte-identical. Every sim rule is native AND GDScript
reference, operation for operation (+ - * / sqrt floor on doubles, the sim LCG), new logic in new TUs of 200
lines or less (police.cpp is already 208).

WRITE SET: native/sim_core/src/{police,projectiles,body,flow,car_drive}.cpp and new pursuit.cpp;
native/binding/** (your entries); project/features/city/sim/{sim_police,sim_police_cars,sim_cops,sim_shots,
sim_body,sim_flow,sim_cars}.gd and new sim_pursuit.gd; project/features/police/** (new view/ subfolder ok);
project/data/tables/heat.json ("city" block only) + project/data/schemas/heat.schema.json;
project/dev/sim/{police_run,heat_clip,heat_cost}*.gd; tools/police/**; your unit/parity tests; one mount line in
project/boot/world.gd and one in project/boot/collect_call/quest1_session.gd (+ quest 1 city view) for CityCopFire
and the aim-line view (announce both as NEED to lane 01 in the report). SHARED, append-only in your own block marked
"// wk49 lane B (police)": native/sim_core/src/city_core.h, tools/gen_constants/sim_constants.json (group
police_wk49; regenerate with `node tools/gen_constants/gen.mjs`), sim_state.gd, city_sim_ref.gd,
city_sim_native.gd, city_sim_backend.gd, native/binding/city_sim.{h,cpp}. Modes: you own 5 (M_AIM) and the car
pursuit value. In car_route.cpp you add exactly one call in car() (Day 4); lane C edits car_reserve there after
your night-5 merge. Do not edit people.cpp, car_route.cpp beyond that line, car_pass.cpp or car_hit.cpp.
Day 2 FIRST, alone in one commit: the room-making move of PLAN section 4 (city_sim_ref.gd 200, sim_state.gd 199,
sim_cars.gd 199 cannot grow): move a self-contained group out of each into new files, add the empty holders
sim_state_police.gd and sim_state_street.gd (one member line each), net zero or negative lines, parity exact,
`node tools/debt/debt.mjs --update`. Your new state then lives only in sim_state_police.gd.

SETUP (once): copy C:\Users\kazda\kiro\gtai\native\godot-cpp into native\godot-cpp (never copy old DLLs);
`cd native && scons platform=windows arch=x86_64 target=template_debug`, template_release, and
`scons platform=windows arch=x86_64 tests && build/tests/sim_core_tests.exe`; then
`"$GODOT_BIN" --headless --path project --import`. Rebuild debug + release + tests after every native change and
re-import. GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe;
APPDATA=C:/Users/kazda/kiro/gtai-wt/wk49-appdata/police before every Godot run. One Godot of yours at a time.
Windowed films use --position 0,1440; delete raw .avi after encoding.

RULES: AGENTS.md top rules; pathspec commits only (`git commit -m "..." -- <paths>`, message ends with
"Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"); never add -A/./-u, stash, reset --hard, rebase,
amend, push, --no-verify. No global RNG: a new draw uses the sim's own LCG in slot order or a game-side
ctx.rng.stream(&"<name>"). Quest 1 runs heat 2 from its first beat: any rule active at heat >= 0 in quest mode
moves scenario_quest1_input.gd:92, so quest mode keeps every new rule off until the owner's call C2/C3 (the
flag's quest default is off; re-pin only with a DECISION line the director approves).

GATES per commit: `node tools/gate/quick.mjs --fix`, `node tools/lint/lint.mjs` (includes sim-constants drift),
`node tools/tests/run_unit.mjs --changed` plus --select= for test_city_police_parity, test_city_police_cars,
test_city_heat, test_city_cop_sees, test_quest1_city_heat and your new tests (native .cpp maps to no unit test by
itself). Per sim change: native core tests, `node tools/tests/run_parity.mjs` (exact + planted mutation caught),
a new parity unit test with the behaviour ON (>= 1200 ticks, exact, its own planted mutation),
`node tools/tests/run_scenarios.mjs --only=city_chase,city_replay,city_parity_ref,quest1_input,
quest_collect_call,vehicle_yield,traffic_yields_rivet`, cost with res://dev/sim/heat_cost.tscn at heat 3.
End of each Day: `node tools/gate/run.mjs --rev=HEAD`.

MEASURE with the probe (AI-07): `node tools/police/police_run.mjs --mode=foot|car --heat=1..3 --seeds=1-10
--out=<abs dir> [-- --cop-fire=stop]`, before and after on one tree by flag. Evidence under
evidence/wk49-ai/police/<item>/; films to C:\Users\kazda\kiro\gtai-masters\wk49\ai-police\ (frames.json).
Bars are the PLAN's, number by number; report misses with numbers.

PLAY before you report: res://boot/quest1.tscn through the hot walk (with --cop-fire=on on Days 3 and 7) and the
sandbox res://boot/main.tscn at heat 2 (drive on Days 5-7), and say how it FEELS.

REPORT: docs/week/2026-12-01/04-ai/police/REPORT.md, updated each Day (or full text in your final message):
per item the change, bar table with commands and paths, parity results, cost, films, feel line, re-pins, NEED lines
(01 mount lines, 07 car damage, 10 cues, 05 aim pose), Calls (C2, C3 numbers). DECISION lines per flip,
per new sim input/constant group, per re-pin, per rejected rule.
Hard stop: the Day's items or 8 hours; then report and end.
```

### 8.3 Lane C: street

```text
You are the builder of lane C "street" of RTAI: Uprising (gtai), week of 2026-12-02, area 04 ai. Worktree
C:\Users\kazda\kiro\gtai-wt\wk49-ai-street, branch wk49-ai-street (from int-wk49, which holds main plus the n36
merge). Read AGENTS.md, STANDARDS.md sections 6, 7, 8 (WLD-03/09) and 20, native/README.md, and
docs/week/2026-12-01/04-ai/PLAN.md: the n36 note, sections 2.3-2.6, and your items AI-11..AI-15 plus AI-06 step 1.
The director tells you which Day this is; do only that Day's items, then report.

GOAL: bot play styles that the other lanes measure with (AI-11, --bot-style=brawl|kite|rush|camp, brawl the
byte-identical default, needed by lane A on Day 3); probes for crowd fear, traffic gridlock and foes vs ghost
strikes (AI-12); pedestrian fear that lasts and spreads (AI-13, --crowd-fear); a don't-block-the-box gridlock
breaker (AI-14, --jam-break). On Day 7, first AI-06 step 1: dot tracks + dot clips for swat, patrol_cop and
contractor on int-wk49 at the week's defaults, tools only, into evidence/wk49-ai/street/ai06-dots/. Then witnesses who
call the police (AI-15, --witness, stretch). Sim rules are native AND GDScript reference, op for op, in new TUs
(fear.cpp, witness.cpp) of 200 lines or less; all-zero tune = before. Baselines are measured on the merged tree:
n36's --light-floor is on, which leaves the street waves identical to n35 and survival late waves 9 -> 12.

WRITE SET: project/features/gauntlet/bot/** (bot_brain.gd is at 200 lines: one call line at most, logic in
new bot_style.gd); project/data/tables/test_player.json + schema; tools/gauntlet/{commands,contract,batch,
test_bot}.mjs + tests; native/sim_core/src/{people,car_route,car_pass}.cpp, new fear.cpp, witness.cpp;
project/features/city/sim/{sim_people,sim_car_route,sim_car_pass}.gd (sim_people.gd is 202 lines: may not grow),
new sim_fear.gd, sim_witness.gd; project/features/crowd/**; new project/data/tables/city_street.json + schema;
project/features/city/city_system.gd (one set_street line); project/dev/sim/{crowd_fear_probe,traffic_jam_probe}.gd;
project/dev/foes_wk49/ghost_react_probe.gd; your tests. SHARED, append-only in your own block marked
"// wk49 lane C (street)": city_core.h, sim_constants.json (group street_wk49 + mode 6 M_SHAKEN + CN_CALLS;
regenerate with node tools/gen_constants/gen.mjs), sim_state.gd, city_sim_ref.gd, city_sim_native.gd,
city_sim_backend.gd, native/binding/city_sim.{h,cpp}. Do not edit police.cpp, projectiles.cpp, body.cpp,
flow.cpp, car_drive.cpp or car_hit.cpp (lane B and 07). car_route.cpp only from Day 6, after lane B's night-5
merge, and only car_reserve/car_plan. The gauntlet/probe KNOWN flag lists were set by lane A on Day 1: do not edit them.
AI-15 needs one public method in project/features/police/city_heat.gd: ask lane B through the director.
Your sim state lives only in sim_state_street.gd (the holder lane B adds on Day 2); city_sim_ref.gd, sim_state.gd,
sim_cars.gd and sim_flow.gd are at the 200-line edge, so any line you add there is offset by one you move out.

SETUP (once): copy C:\Users\kazda\kiro\gtai\native\godot-cpp into native\godot-cpp (never copy old DLLs); scons
template_debug, template_release and tests; `"$GODOT_BIN" --headless --path project --import`; rebuild + re-import
after every native change. GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe;
APPDATA=C:/Users/kazda/kiro/gtai-wt/wk49-appdata/street. One Godot of yours at a time; windowed runs use
--position 0,1440; delete raw .avi after encoding.

RULES: AGENTS.md top rules; pathspec commits only, message ends with
"Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"; never add -A/./-u, stash, reset --hard, rebase, amend,
push, --no-verify. Rioters (F_RIOTER) keep their riot path so the look goldens hold; check with
`node tools/evidence/run.mjs --no-bench --no-parity` (look goldens) when AI-13 is on.

GATES per commit: quick.mjs --fix, lint, run_unit --changed (+ --select= test_city_crowd_contact,
test_crowd_react, test_city_lane_grid, test_gauntlet_bot_brain, test_gauntlet_bot_profile and your tests). Per sim
change: native core tests, `node tools/tests/run_parity.mjs`, a behaviour-ON parity unit test (>= 1200 ticks, exact,
planted mutation caught), `node tools/tests/run_scenarios.mjs --only=city_scare,crowd_react,city_replay,
vehicle_yield,traffic_yields_rivet,city_chase,quest1_input`. AI-11: batch the brawl default twice on seeds 1-10
and diff the run results (byte-identical) before any style ships. End of each Day: `node tools/gate/run.mjs --rev=HEAD`.

MEASURE: AI-11 `node tools/gauntlet/batch.mjs --profile=average --pick=greedy --controls=wheel --seeds=20
--waves=10 --bot-style=<style> --out=<abs dir>`; AI-13/14 with your probes, before/after by flag on one tree,
10 seeds; the riot bench through lane 08's slot (Day 5); AI-06 step 1 with `node tools/gauntlet/kinds.mjs
--tracks-seeds=1-8 --seeds=8 --waves=10 --out=<abs dir>` then `node tools/gauntlet/dot_clips.mjs` (the n35 judges
protocol inputs: 8 s clips, 1 s trail, partners marked). Evidence under evidence/wk49-ai/street/<item>/; films to
C:\Users\kazda\kiro\gtai-masters\wk49\ai-street\ (frames.json). Bars are the PLAN's, number by number.

PLAY before you report: the gauntlet with each style watching the bot (`node tools/dev/run.mjs gauntlet --windowed
--pick-view --bot=average --bot-style=kite`), the arena city fight (`--arena=city`) with --crowd-fear=on/off, and
the sandbox res://boot/main.tscn driving through junctions with --jam-break=on/off; say how it FEELS.

REPORT: docs/week/2026-12-01/04-ai/street/REPORT.md, updated each Day (or full text in your final message): per
item the change, bar table with commands and paths, parity, cost, films, feel line, NEED lines, Calls (C4, C7
table). DECISION lines per flip, per new table/sim input, per re-pin, per rejected rule.
Hard stop: the Day's items or 8 hours; then report and end.
```

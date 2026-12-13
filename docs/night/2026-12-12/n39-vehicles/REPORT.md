# n39 vehicles: report (rounds 1 to 4; round 4 at the end)

Flag: `--cars-n39=on` (default off, sim; also on under `--n39=on`, an explicit `--cars-n39=off` wins).
Nobody has played any of this by hand: every statement about feel comes from a scripted stick, a seeded
test driver, numbers and filmed takes I looked at.

## Design note in three lines

- Base: the car was on rails until the handbrake and the handbrake un-swung itself; nothing on the car
  answered speed; the last crash was an explosion with no warning; no police car hunted a moving car.
- Round 1: keep the deterministic handling model and add optional preset fields (preset `n39`), motion
  cues, the crash (jolt, glass, a fuse), two cruisers that follow, ram and pin.
- Round 2: a chase that is a game with an end (cruisers that see, PIT, box, pin and let a crew out; Rivet's
  answers pay through the cruiser's behaviour), a burning car that counts down on its own body, what the
  car casts at dusk, and a test driver that escapes like a person so the cruisers are measured, not guessed.
- Round 3 (Opus, finish): the cut-off step committed (cruisers that stop burning themselves out in
  traffic), the car's fire in amber instead of vermilion, and a siren bed that follows the hunting cruiser.

## How it plays now against the base

- A corner, the handbrake, speed (round 1, unchanged): lift and turn holds a lane at 22 m/s where the base
  ran across the road; floor it and the tail steps out and is caught by lifting; the handbrake commits
  (keeps 46.5 of 50 degrees) and held swings past 90 into a bootleg turn; the camera pulls back to 26 px/m.
  New in round 2: under the brake the nose turns in 7 % further and the drawn body nods forward; off the
  line it sits back.
- A crash: the hit that would wreck the car lights it instead. It keeps its colour, a bright burn line
  crawls from the bonnet to the boot over the 4 s, the paint behind it is char with glowing coals, and in
  the last second what is left unburnt flashes amber. Glass is triangles on the road. Base: one explosion
  the tick it dies. Round 1: a black card with a flame on it ("a wreck that still drives").
- A chase, wanted level 2 and up. A cruiser that has Rivet in sight keeps the wanted level (before, two
  cruisers on his bumper let it cool). The first cruiser comes level with his rear quarter and turns in:
  his car comes round (the PIT). The second passes and pulls in front. A stopped car is pinned, the
  cruisers stop pushing, and after a second their crews get out and the cruisers stand there strobing.
  Rivet's answers: brake-check (the cruiser's nose loses 4.5 m/s in a tick: it stalls 1.8 s, steaming), a
  jink as it draws level, his own nose into a cruiser's rear quarter (it spins: the PIT works both ways),
  a handbrake turn (cruisers take bends at 12 m/s). The table of moves and answers is in
  `project/features/vehicles/README.md`.
- Round 3: the car's fire (the bonnet flame on the fuse, the wreck fire, its embers) is amber with a cream
  core, so it reads as fire and not as a danger mark; before it printed vermilion. The wanted siren is
  quiet while no cruiser is near, swells as one closes (to full within 20 m) and its pitch rises while it
  gains on him and falls as it drops back; in the base it is one level for the whole chase.
- Dusk and rain (`--sky-n39=dusk|rain`): Rivet's car and the hunting cruisers throw headlight cones, the
  brake lamps glow, a burning car flickers amber. A hunting cruiser strobes blue and paper by day too.
- Next to the other lanes under `--n39=on`: the squad lane's cordon and my cruisers work as one chase (its
  roadblock stops him, its cars and mine close in, my cruisers' crews get out beside its officers); they
  do not ram each other more than they ram him. Dent seizes cars on arena stages only and the fuse and the
  cruisers act in the free-roam city only, so the two never meet; the souls' tests pass. The impact
  layer's hit-stop and my 4-tick crash hold did not stack in the takes (one cooldown serves both).

## The chase in numbers (the escape driver, `--n39=on`, 10 seeds x 60 s, traffic on, wanted level 3)

| per chase | round 1 cruisers | round 2 (`fde8fa0aa`) | final, round 3 (`cac69a27b`) |
|---|---|---|---|
| ends: wrecked / caught (pinned 5 s) / still running / escaped | 8 / 1 / 1 / 0 | 4 / 5 / 1 / 0 | 7 / 3 / 0 / 0 |
| seconds until it ends (60 = still running) | 37 | 35 | 35 |
| Rivet's hp to: cruisers / the sim's police cars / traffic / walls | 20 / 17 / 50 / 4 | 15 / 10 / 44 / 2 | 16 / 13 / 45 / 14 |
| rams / spins of his car | 2.8 / 6.4 | 2.3 / 4.7 | 2.2 / 3.4 |
| a police car within 15 m, share of the time | 0.35 | 0.40 | 0.39 |
| officers let out of cruisers | 0 | 4.4 | 3.2 |
| cruisers sent / caught fire / hp they lost on their own / stalls | 3.6 / 1.1 / 170 / - | 3.5 / 0.9 / 160 / 3.9 | 3.4 / 0.1 / 103 / 4.1 |
| PITs begun | - | 0.2 | 0.1 |
| answers begun (paid): brake-check, dodge, ram | 1 (0), 20 (6), 3 (2) | 2 (1), 12 (2), 6 (4) | 3 (2), 9 (1), 6 (6) |

Round 1's "caught" counted only cruisers still hunting; round 2's also counts one parked with its crew out.
Round 3's column is the cut-off step finished (cruisers brake for a queue as early as their speed needs and
hold to his speed + 8 m/s): they no longer burn themselves out in traffic (0.9 -> 0.1 a chase, 160 -> 103 hp),
the pressure is the same, and the careless test driver, pinned less early, drives faster into walls
(2 -> 14 hp). The chases diverge in their first seconds, so 5 -> 3 caught on ten seeds is not a cause.

Open road (`--chase-traffic=off`, 4 seeds, before the last cruiser fixes): a cruiser within 15 m 37 % of the
time, 1.5 PITs and 3.2 rams a chase. One seed after them: PIT at 12.8 s (13 hp), the spin carries him into a
wall at 19 m/s (56 hp), pinned at 14.5 s, four officers out, caught at 19.6 s.

What the numbers say. The cruisers now catch instead of wreck: his hp goes to traffic, not to them. In
traffic the PIT almost never happens (he is rarely above 10 m/s on a straight with a cruiser beside him);
on an open road it is their main move and it is strong. Nobody escaped in 60 s in any run: with a cruiser's
sight keeping the heat, an escape needs a broken line for 20 s a level, and that was not reached.
The driver is a careless person: it loses 40 to 50 hp a chase to traffic on its own, and one chase in ten
it sits in a jam at the first junction. "paid" for an answer means only that the nearest police car was
6 m further off two seconds later.

## Handling, sedan: base -> round 1 -> final

| | base | round 1 | final |
|---|---|---|---|
| 0 to 20 m/s / 0 to top / braking from top | 2.62 s / 3.80 s / 21.5 m | unchanged | unchanged |
| turn radius at 12 / 20 / 28 m/s, full lock, speed held | 9.4 / 26.1 / 51.2 m | 5.5 / 15.3 / 30.0 m | same |
| slip angle in a held corner at 20 m/s | 0.7 deg | 1.2 deg (grip) | same |
| flat-out corner from 20 m/s, lock held 3 s | 28 m/s on a 51 m radius | a donut: 30 deg slip, 8.8 m, 13 m/s | same |
| handbrake tap 0.35 s at 20 m/s: swing -> heading kept after 2.5 s | 50.6 -> 25.8 deg | 49.9 -> 46.5 deg | same |
| handbrake held 0.8 s at 20 m/s: swing | 83.7 deg | 136.9 deg | same |
| slide after the handbrake release | 0.50 s | 0.45 s | 0.42 to 0.45 s |
| brake and full lock, 0.5 s from 24 m/s: nose turned | 37.0 deg | 37.0 deg | 39.7 deg (`brake_yaw` 1.1), tyres still holding |
| corner take, 22 m/s entry, same stick | wide, 52 hp on the parked car | lane held, 0 hp | same |
| handbrake take, 28 m/s entry, same stick | 52 hp, never makes the street | 0 hp, 25 m/s by the next junction | same |
| frame rate, 720p window, vsync off, the traffic take (single runs, machine at 80-90 % load from the other lanes) | 482, 713 (round 1), 791, 706 fps | 558, 517 fps | 645, 716 fps: at 1.4 to 1.6 ms a frame the cost does not show over the noise |

## First-minute list: base -> round 1 -> final

| a player would miss | base | round 1 | final |
|---|---|---|---|
| weight and grip | rails, wide arcs | tighter arcs, a drawn lean | plus weight on the nose under the brake (model) and a drawn nod and squat |
| slide | handbrake only, snaps back | throttle-on slide, a handbrake that commits, a bootleg turn | same |
| camera looking ahead at speed | fixed 48 px/m | the speed camera as default | same |
| skid marks | there | unchanged | unchanged |
| body roll or squash | none | lean only | lean, dive under the brake, squat off the line (the card moves on its shadow; no squash) |
| fire | a vermilion flame on the wreck | the same flame on the bonnet, staged over the fuse | amber (round 3): fire reads as fire, vermilion stays danger |
| sirens | one bed at one level while wanted | unchanged | the bed follows the nearest hunting cruiser: quiet when none is near, full within 20 m, its pitch bending with its closing speed (round 3) |
| headlights and brake lights | sim traffic at night only | brake lamps | brake lamps with a printed glow; headlight cones on Rivet's car and the cruisers at dusk and night |
| damage that shows | two damage cards + wreck | plus soot, glass (grit), a flame on a black card | glass as shards; the fuse as a burn line and coals on the body |
| sparks on a scrape | a spark per knock | a stream of amber sparks | same |
| smoke | wreck smoke | tyre smoke in slides and off the line | plus steam off a stalled cruiser |
| engine note following speed | there | unchanged | unchanged |
| the crash answering with a jolt | shake | a 4-tick hold, a spin off a clipped wall | plus the body's nod, and the `crash` cue on a spin that cost no hp |
| police that chase a car | none | two cruisers that follow, ram, pin | they see, PIT, box, pin, stall, let a crew out; a siren strobe by day |
| shooting from the car | none | none | none: Rivet's body (and its weapons) is switched off while he sits in a car |

## What landed

Round 3 (Opus, finish):

| commit | what the player gets |
|---|---|
| `cac69a27b` | the cut-off round-2 step: cruisers brake for a shut road as early as their speed needs and hold to his speed + 8 m/s; tests for the stall steam, the trail's corner cut and a chase replayed twice to the same state |
| `d213acee8` | the car's fire in amber (three recoloured sheets, no new generation); `VehicleSirenBed`, the siren that follows the hunting cruiser; tests for both and for round 2's spin cue and cruiser screech |
| `3b2e25398` and this report | the fire looked at, the siren heard through the movie writer's audio |

Round 2:

| commit | what the player gets |
|---|---|
| `742eb9901` | the chase as a game: sight keeps the heat, the PIT and its twist (both ways), the box, the pin that stops pushing, the stall, the crew that gets out (director's seam), 4 / 6 cruisers an episode; the escape driver and the chase probe |
| `6b4bd4c36` | the burn countdown on the card; glass as shards on the road; headlights, sirens and the fuse's flicker on the light layer; brake glow; the body's nod and squat; `brake_yaw`; cruisers that cut the trail's corners, brake for bends by speed, stay on Rivet's street, never T-bone |
| `8f4272196` | a pinned car's crew takes the far door (they stood in his bonnet); the ten-seed measurement |
| `fde8fa0aa`, `72483c9bb` | cruisers that pick a line through traffic instead of braking for it; a crew only for a car that is really stopped, after a second; this report |

Round 1 (still in force unless a line above replaces it): `3ee305350` the n39 handling preset, speed camera,
tyre smoke, brake lamps, lean, wall clip spin, hard-crash hold, the crash fuse and its blast; `f04c499ee`
cruisers that follow, ram and pin; `b6689127e` `slide_visc` 2.2, the pin round the flank, wheelspin smoke;
`e00576495` fuse and cruisers only in the free-roam city; `0d6047b12`, `82894c984` scripted drivers lift in
a corner, cruisers slow for a bend and ease off after a ram.

Tried and changed or reverted, round 2:

- The burn line at full speed over the whole cell with ink-black char: a black car again after one second.
  Now the line runs from +0.34 to -0.2 of the cell and the char is a warm dark grey with coals.
- The burn share in a new field of `vehicle_cards.gd`: it pushed the file past its cap. It rides in the
  wear's high bits instead; that file is untouched.
- Glass drawn above the cars: shards lay on the roof. Now on a ground layer under cars and shadows.
- The flank leaving the trail for a car it could not see: it drove through the block's corner (363 hp of
  cruiser lost in one open-road chase). It leaves the trail only on Rivet's street with a clear line.
- Bends at 9 m/s looked for 20 m ahead: either into the wall from 30 m/s or 100 m behind. Now 12 m/s, braked
  for as far ahead as the speed needs.
- Cruisers braking for every car ahead: within 15 m of him 18 % of the time in traffic. Now three lines
  rated by the seconds each stays free.
- A cruiser arriving at a car it had just spun: 49 hp in one hit. Full brake whenever the closing speed is
  over what the gap allows, and 45 ticks of dropping back after a PIT.
- Every cruiser unloading a squad and the next being sent at once: 21 officers in one chase. A parked cruiser
  holds its place in the pack while Rivet is within 45 m.
- "Stopped beside him" as the hold rule: the cruiser parked 6 m behind a stopped car and never rounded his
  nose. It holds only after standing jammed for 50 ticks.
- A crew out after 0.67 s beside a car under 5 m/s: a crawl in a jam counted as a pin. Now under 2.5 m/s
  for a second.
- Round 1's reverts stand (the drawn roof bar; `power_yaw` 1.12; `slide_visc` 1.6; a fuse that knocks
  shorten; the pin through his boot; closing at 32 m/s).
- Images: 0 of 8 used in all three rounds (the amber fire is a recolour of the shipped sheets). The burning state is a shader, so it covers all nine bodies at every
  rotation and it moves.

## See it in one command

```
node tools/dev/run.mjs project/dev/n39_vehicles/car_reel.tscn --windowed -- --car-reel=pit --n39=on
```

Takes: `pit` (the PIT, the pin, the crew), `crash` (the burn countdown), `handbrake`, `corner`, `power`,
`bootleg`, `chase`, `chase_slow`, `traffic`; add `--sky-n39=dusk` for the lights; `--n39=off` is the before
with the same stick. A seeded chase with the escape driver: `node tools/dev/run.mjs
project/dev/n39_vehicles/chase_probe.tscn --windowed -- --seed=3 --n39=on [--chase-traffic=off]`.
To drive it: the game with `--drive-start=toner_room --n39=on` (key 1 gets in).

## Shared edits (the whole night)

- `project/features/police/city_heat.gd` (squad lane's file): `also_seen`, a Callable the heat ORs into `seen`
  (3 lines). Unset or flag off: the heat as before.
- `project/boot/world.gd`: one line changed (the heat is built by `CityChase.heat`, which wires that Callable);
  round 3: the line that attaches `WorldAudio` hands its AudioService to `VehicleSirenBed.mount` (a no-op
  with the flag off).
- `project/boot/city_chase.gd` (new): the heat's wiring and the crew spawn (the sim's own `spawn`, the heat
  table's crew / squad counts and looks, `F_ENGAGED | F_CREW`).
- `project/boot/city_vehicle_world.gd`: `open_city()` (round 1) and `crew_out()` (4 lines).
- `project/core/render/car_camera.gd` (round 1): the speed camera as default under the flag.
- `project/data/tables/camera.json`, `fx_triggers.json` (round 1): hitstop `car_crash`, trigger `crash_hard`.
- `project/data/tables/launch_flags.json`: rows `cars_n39` (sim), `car_reel` (dev), family `--chase-` (dev).
- `tools/debt/accepted.jsonl`: `dev_loc` and `lane_named_dev_dirs` for `project/dev/n39_vehicles`.
- The light layer and `lights.json` (gfx lane) are used as they are (`headlight`, `siren`, `fire`): no edit.

## Digests and checks at the end (round 3 close, at `3b2e25398` + this report)

- `node tools/lint/lint.mjs`: all 22 checks pass. (The first run failed `tool-tests` on five
  `tools/lib/snapshot.test.mjs` tests, because the governor's env sets `GTAI_SNAPSHOT_KEEP_MIN=15` and the
  tests expect 0. That is the environment, not this lane: with the variable unset, everything passes.)
- `node tools/tests/run_unit.mjs --changed=main`: the diff to main reaches the `LaunchArgs` autoload, so it
  ran the FULL suite: 7049 passed, 0 failed, 2 skipped.
- `node tools/tests/run_scenarios.mjs --changed=main`: 67 of 67 passed. No digest moved with the flag off.
- Nothing of mine is left running. The tree is clean after this commit.

## Takes worth two minutes (`C:\Users\kazda\kiro\gtai-masters\n39\vehicles\`, `frames.json` has the order)

1. `r3_pit_siren_sound.mp4` (25 s, WITH SOUND, round 3): the PIT take at wanted level 2: the siren is
   low while the cruiser is far, swells and bends up as it draws level and turns in, stays with the parked
   cruiser and its crew.
2. `r3_fire_amber_before_after.png` (round 3): the same crash, round-2 fire (vermilion) | now (amber).
3. `r2_pit_pin_crew.mp4` (21 s): wanted level 2, a steady 16 m/s: the cruiser draws level in its strobe, turns
   in, the sedan comes round; a second PIT; the sedan stopped across the road, the cruiser beside it, two
   officers out. Stills: `r2_pit_still.png`, `r2_pin_crew_still.png`.
4. `r2_burn_before_after.mp4`: the same crash, `--n39=off` | `--n39=on`: one explosion against the burn line,
   the coals, the shards. Still: `r2_burn_still.png`.
5. `r2_dusk_lights_before_after.mp4`: the handbrake corner at dusk without and with what the car casts.
6. `r2_chase_before_after.mp4`: wanted level 2 in the base (nothing comes for a car) against the chase.
7. `handbrake_before_after.mp4`, `corner_before_after.mp4`, `bootleg_turn.mp4`, `power_slide.mp4` (round 1;
   the handling has not moved).

## Calls for the owner

1. **The PIT is strong on an open road.** From 10 m/s a cruiser that reaches his rear quarter brings the car
   round 90 to 180 degrees, and at 19 m/s that can mean a wall (56 hp in the one case I traced).
   Recommendation: play three chases; if it feels cheap, lower `VehicleTwist.GAIN` from 2.4 toward 1.8, or
   raise `PIT_FROM` so slow PITs stop.
2. **A chase now usually ends pinned with officers out, not in a wreck.** What happens then is the squad
   lane's and yours: today Rivet can reverse out, or get out and fight. Recommendation: decide whether a
   pinned car with a crew at the door is a fight on foot (my assumption) or a "busted" state.
3. **A cruiser in sight keeps the wanted level.** Escape means breaking the line (a corner and 45 m) and
   staying out of every cop's sight 20 s a level. Nobody escaped in ten one-minute chases at level 3.
   Recommendation: keep the rule, and if escapes are too rare by hand lower `SIGHT_M` from 45 to 30.
4. **Traffic decides a chase more than the police.** The test driver loses 40 to 50 hp a chase to traffic,
   and a head-on at 15 m/s costs half a car. Recommendation (scope, not mine to build): let the wanted level
   thin or part the traffic, or look at the car-to-car damage table with the weapon balance.
5. **At wanted level 3 two cruisers at one pin are eight officers** (the heat table's squad of four a car),
   on top of the cordon's. Recommendation: keep the table; the cap is `EPISODE_CARS` in `vehicle_pursuit.gd`.
6. **Flooring it through a corner slides the car** (round 1's call, unchanged), and now braking deep into a
   corner turns in harder. Recommendation: keep both for a week of play; `power_yaw` 1.3 -> 1.15 and
   `brake_yaw` 1.1 -> 1.0 are the dials.
7. **A blown car kills whoever stands by it and each death raises the heat** (round 1's call, unchanged).
8. **The car's fire is amber now** (round 3, under the flag); the impact lane's own fire sheet
   (`features/fx/art/fx_fire.png`) and other users of it still print vermilion. Recommendation: one amber
   fire for the whole game; `gtai-masters/n39/vehicles/art/amber_fire.py` does it to any sheet.
9. **The siren is quiet until a cruiser is near.** At wanted level 2-3 with no cruiser within 120 m the bed
   is 10 dB under the base. Recommendation: play a chase with sound; if the city feels too calm while
   wanted, raise `FAR_DB` from -10 toward -5 in `vehicle_siren_bed.gd`.

## What still feels wrong, and what I would do next

- Nobody has held the stick. The slide entry, the 0.45 s bite after a handbrake, the PIT's strength and the
  cruisers' pace are numbers and films.
- The escape driver is good enough to measure cruisers and not good enough to judge fairness: it loses
  half a car to traffic. A second profile (careful) would bracket a real player.
- Almost no PIT in traffic; the box (the flank in front) held for under a second in the runs I read. In
  traffic the cruisers catch by arriving at a car that traffic or a roadblock has already stopped.
- Cruisers still lose about 130 hp a chase on their own in traffic.
- The burn countdown exists on the tilted cards only: the flat top view falls back to the second damage card.
- Crews are spawned by the sim's rule and then belong to the sim: they do not open the door or drag him out.
- No shooting from the car (the body is off while seated). The siren is one bed that follows the nearest
  cruiser, not a positional sound per cruiser.
- Next: play it; a careful driver profile; a real box (two cruisers front and side); cruisers that come in
  ahead through the cordon's dispatch instead of only on his trail; the burn on the flat atlases.

## Round 4 (the owner's verdict; Claude Opus 5.5)

Flag unchanged: everything below is under `--cars-n39=on` / `--n39=on`; with both off the game is the
base (no digest moved). Nobody has held the stick; the feel statements come from a scripted stick, two
seeded drivers and films I looked at.

### Approved action 1: a pinned car with a crew at the door is a fight on foot

What I found, at `--n39=on` (new probe `dev/n39_vehicles/pin_probe.tscn`, the reel's PIT take until a
crew is out, then `--chase-pin=stay|out|reverse`):
- The crew of two cruisers (four officers at wanted 2) got out and stood 6-7 m off, firing at the car
  every ~1.6 s. In the free-roam World Rivet has no hp and no weapon: their rounds stop on his body when
  he is on foot and flew straight THROUGH the car while he sat in it. So sitting still in a pinned car was
  safe forever: 13 s of fire in the take, car hp unchanged. That was the stalemate.
- Getting out worked already (key 1, the same tick: car doors are off by default), and running into the
  crew knocks them down (24 knockdowns in 12 s; they get up and fire again).
- Driving out works on open road (pinned at 10 s, crew out at 12.6 s, away at 20 m/s by 18 s). Wedged
  nose-first into a kerb's solid cell with a parked cruiser on the tail, the car cannot move at all: a real
  pin, the answer is to get out.

Built (`ca24e2917`, scoped in `9d83cda81`): `VehicleRoundHits`. A police round inside the hull of his car,
while it is under 2.5 m/s AND a cruiser that let its crew out stands within 14 m, hits it once as the cop
pistol through the existing car rules (8 to 16 rounds a sedan), inside the service step, so the hit that
would wreck it lights the crash fuse: the burn line is the countdown. A small hit pings four amber sparks
at the mark. Before -> after (stay, same take): crew out at 17 s and nothing, ever -> the car lights at
~18 s, blows at ~23 s and throws him out beside the wreck (one officer dies in the blast, the level goes to
3). Films: `r4_pin_stay_burns.mp4`, `r4_pin_get_out_fight.mp4`.

A mistake caught by the numbers: the first build hit ANY still car. On ten seeds every chase ended wrecked
at 23 s (a car in a jam is still often, and the city's foot cops fire at it). That rewrote the whole chase,
not the pin; the crew-at-the-door condition went in before anything was measured or filmed for the report.

Still weak: in the free-roam World the tackle IS the fight on foot (no hp, no weapon there), so it looks
like a scrum; their rounds cannot hurt him on foot. A real fight there needs Rivet's combat in free roam,
which is not this lane.

### Approved action 2: the traffic thins at wanted 2+

The sim's traffic is native code, so no car can be told to pull over from this lane. Built instead
(`ca24e2917`): `VehicleTrafficThin`. At wanted 2+ while he drives, the city keeps 0.4 of its traffic: the
spawner's car target drops (120 -> 48 in the free-roam bubble) and the nearest surplus traffic car past
45 m (off screen at the speed camera), never a police car, leaves, one a tick. On foot or below level 2
the number comes back and the street refills from the bubble's edge. Deterministic (reads only the level
and the seat).

Ten seeds x 60 s, `--n39=on`, wanted 3, `--chase-thin=1.0` (the round-3 street) -> 0.4 (now):

| per chase | escape driver (careless) | careful driver (BotHand `average`) |
|---|---|---|
| Rivet's hp to traffic | 48.8 -> 22.8 | 59.9 -> 3.8 |
| to the police (cruisers + parked cruisers + the sim's police cars) | 45.7 -> 54.8 | 37.4 -> 69.2 |
| to walls (self-wrecks) | 4.6 -> 17.2 | 0.8 -> 22.4 |
| ends: wrecked / caught / still running | 8 / 0 / 2 -> 9 / 0 / 1 | 8 / 1 / 1 -> 8 / 2 / 0 |
| seconds until it ends (the ended ones) | 20.1 -> 33.4 | 31.5 -> 32.6 |
| his mean speed | 9.8 -> 14.9 m/s | 8.4 -> 12.2 m/s |
| PITs a chase | 0.0 -> 0.7 | 0.2 -> 0.7 |
| pins / round hits | 0.7 / 9.8 -> 0.0 / 1.6 | 0.4 / 9.2 -> 0.4 / 7.2 |
| the cruisers' own losses | 90 -> 182 hp | 154 -> 132 hp |

The police now decide the chase more than the traffic does, for both drivers, and the PIT finally happens
in traffic. The price: on an emptier street both drivers go faster and hit more kerbs, and the careless
driver's chases last longer (fewer jams to end them). "Caught" is rare because a pinned car with a crew by
it now burns: the bots never get out, a player would. Film: `r4_traffic_thin_before_after.mp4` (seed 2, the
same driver: the full street ends in a five-car knot and a wreck at 25.5 s; the thinned one is still
running at 29 s).

### Approved 3 and 4

3. One amber fire: the impact lane's; nothing asked of this lane, nothing done.
4. PIT strength, the sight rule, the crew cap, the slide, the siren: unchanged.

### The still-weak list

- A box that holds: tried and REVERTED. `box_s` was 0.0 in 45 of 46 runs (0.5 s once): the flank cruiser
  almost never gets in front of him at all, so its one-second brake-check was not the problem. A squeeze
  instead of the brake-check (1.5 m/s slower at 8 m, giving back 0.3 m/s per m) gave runs identical to
  the metre on six open-road seeds. The real gap is earlier: the flank never overtakes. Next round.
- The cruisers' own losses: the tally now names what they hit (`c671f9f86`): on the thinned street 218 hp
  a chase over five seeds, walls 141 (12-20 m/s mostly), traffic 54. One guess (the trail's bend look
  starting 20 m out) measured 219 and was reverted. Still weak, and worse on the thinned street (faster).
- The burn countdown on the flat top view: not done. The game's default view is `combo` (tilted cards),
  where the countdown shows; flat is only `--view=top`.
- A careful test driver on `BotHand`: done (`--chase-driver=careful`, dev): 20 m/s cap, brakes early,
  almost no handbrake or flat-out corners, reads the police on BotHand `average`'s reaction (21 ticks) and
  read chance (70 %). It brackets the careless driver in the table above.

### Round 4 commits

| commit | what |
|---|---|
| `ca24e2917` | the pin's rounds (first build), the thinned street, pin_probe, `--chase-thin`, the careful driver |
| `9d83cda81` | the rounds only at a pinned car with a crew at its door (tests), the numbers and films |
| `c671f9f86` | the tally names what a cruiser hit on its own; the bend guess reverted |
| this report | REPORT, journal, frames |

### See it

```
node tools/dev/run.mjs project/dev/n39_vehicles/pin_probe.tscn --windowed -- --n39=on --chase-pin=stay
node tools/dev/run.mjs project/dev/n39_vehicles/chase_probe.tscn --windowed -- --seed=2 --n39=on [--chase-thin=1.0]
```
In the game: `--drive-start=toner_room --n39=on --stance=on --warm-kills=on`, key 1 gets in.

### Shared edits (round 4)

- `project/boot/city_vehicle_world.gd`: two world hooks, `rounds_near` and `thin_traffic` (10 lines; debt
  accepted 201 -> 211).
- `project/boot/city_chase.gd` (this lane's glue from round 2): the snapshot's rounds, the thinning and
  the nearest surplus car.
- `project/data/tables/launch_flags.json`: the `--chase-` family note (`--chase-pin`, `--chase-stop`,
  `--chase-thin`, `--chase-driver`); no new row.
- `docs/decisions.md`: two DECISION lines. `tools/debt/accepted.jsonl`: four lines (the boot hooks and the
  dev probe's lines).

### Digests and checks at the round-4 close

- `node tools/lint/lint.mjs`: all 23 checks pass (debt-ratchet green after four accepted lines).
- `node tools/tests/run_unit.mjs --changed=int-n39`: the diff reaches widely, so it ran the full suite:
  7363 passed, 0 failed, 2 skipped (73 allowlisted leaking scripts, as before).
- `node tools/tests/run_scenarios.mjs --changed=int-n39`: 58 of 58 passed. No digest moved with the flags
  off.
- New tests: `test_cars_n39_round_hits` (7), `test_cars_n39_traffic_thin` (3).
- Nothing of mine is left running; the tree is clean after this commit.

### Takes (`C:\Users\kazda\kiro\gtai-masters\n39\vehicles\`, round 4 on top of `frames.json`)

1. `r4_pin_stay_burns.mp4`: sit in a pinned car and the crew sets it alight (still: `r4_pin_stay_sequence.png`).
2. `r4_traffic_thin_before_after.mp4`: the full street | the thinned one, same seed (`r4_traffic_thin_still.png`).
3. `r4_pin_get_out_fight.mp4`: or get out and take the crew on foot (`r4_pin_out_sequence.png`).

### Calls for the owner (round 4)

1. **How fast should a pinned car burn?** With four officers at the door a sedan lights within about a
   second and blows four seconds later: the fuse is the warning. Recommendation: play one pin; if it is too
   quick to read, give the rule a short grace (the crew's first second does not hit), not a damage change.
2. **The thinned street is faster and hits more kerbs** (walls 5 -> 17 hp for the careless driver, 1 -> 22
   for the careful one). Recommendation: keep 0.4 and play; `VehicleTrafficThin.SHARE` is the dial (0.6 is
   the halfway house).
3. **The free-roam fight on foot is a tackle.** Recommendation: if the pin should end in a real fight, the
   free-roam World needs Rivet's combat (the quest's), a scope call outside this lane.

### Next

The flank that overtakes (then a box can hold); where the cruisers' wall hits are (avoid swerve or the
off-trail run); a short grace on the pin's rounds if the owner finds it quick; play it.

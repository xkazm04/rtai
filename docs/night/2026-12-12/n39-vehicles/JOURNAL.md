# n39 vehicles: journal

## Design note (22:30)

What I saw driving the base (scripted stick, `dev/n39_vehicles/car_reel.tscn`, filmed at 720p, and the
numbers of `dev/n39_vehicles/car_numbers.gd` on the sedan):

- The car is on rails until the handbrake. Full lock at 20 m/s holds 0.7 degrees of slip on a 26 m radius
  (51 m at top speed) in a street with 12 m of asphalt: a 90 degree corner taken at 22 m/s runs across the
  oncoming lane into the far kerb's parked cars. There is no state between "grips" and "handbrake".
- The handbrake swings the tail and then the car un-swings it. A 0.35 s tap at 20 m/s turns the nose 51
  degrees, and 2.5 s later the car points 26 degrees: the slip-restoring yaw (2.2 rad/s) pulls the nose back
  to the velocity faster than the slide grip (10 m/s2) pulls the velocity to the nose. Held longer the swing
  dies at 84 degrees, because the steer rate follows the forward speed and a sideways car has none. At
  28 m/s into a junction the handbrake corner ends in the wall (83 hp lost).
- Nothing on the car answers speed: no lean, no smoke from a sliding tyre, no brake lights; the camera is
  fixed at 48 px/m with a 7 m lead (the speed camera exists behind `--car-cam=speed`, never judged).
  Already there and good: skid marks, crash sparks and shake, damage states, wreck fire and smoke.

Approaches weighed for handling: (a) flip the default to the existing `tight` preset (only a grip_yaw
number; it still snaps back and never swings past 84); (b) a slip-angle tyre model (pacejka-like; too much
to tune blind in one night, and trig in the state breaks the replay rule); (c) keep the model and add five
optional preset fields. Chosen (c), as preset `n39`, in force under `--cars-n39=on` / `--n39=on`:
`corner_grip` 1.5 (tighter arc while the tyres hold), `power_yaw` 1.3 (full lock with the throttle floored
asks for more than the tyres hold: the tail steps out, lifting catches it), `slide_visc` 1.6 (a slide bites
harder the faster it slips, so it ends in the street), `restore_slide` 0.7 (the nose stays where the
handbrake put it), `hb_spin` (the handbrake yaw follows the whole speed: a bootleg turn). Defaults of the
five reproduce the old model exactly, so `shipped` is bit-identical.

Then, in order: motion cues (speed camera, lean, tyre smoke, brake lights), the crash (jolt, spin, glass),
car combat as far as the night goes.

## Cycle 1 (22:00-22:40): the n39 handling preset

- `CarsN39.on()` (flag row `cars_n39`, sim), `VehicleTuning` optional fields, `VehicleBody.step/_turn`.
- Numbers, sedan, off -> on: radius at 12 / 20 / 28 m/s 9.4 / 26.1 / 51.2 m -> 5.5 / 15.3 / 30.0 m; slip in
  a held corner 0.7 -> 1.2 degrees (still grip); flat-out corner from 20 m/s: 0.7 degrees -> 20 degrees of
  slide after 90 degrees of turn, a 40 degree donut if held 3 s; handbrake tap 0.35 s: swing 51 -> 50, kept
  after 2.5 s 26 -> 45 degrees; handbrake held 0.8 s: 84 -> 137 degrees. 0-20 m/s 2.62 s, 0-top 3.8 s,
  braking 21.5 m: unchanged (no engine or brake change).
- Reel, same stick both arms: `corner` (22 m/s entry): off runs wide to x 902 and hits the parked car on
  the far kerb (52 hp), on stays in its lane (x 909, 0 hp, slip 1.8). `handbrake` (28 m/s entry): off slides
  into the wall (83 hp), on leaves the junction pointing south at 0 hp and is back at 28 m/s by the next
  junction. Looked at both pair sheets: the on car is visibly rotated further at the same frame and its
  skid marks curve into the new street.
- Not judged by hands: nobody drove it with a pad tonight. The risk is the flat-out slide on a keyboard
  (W + A held through a corner now slides); it is catchable by lifting (test) but may want a lower
  `power_yaw`.

## Cycle 2 (22:30-22:50): what the car shows at speed (render only)

- Worst thing after the handling: at 28 m/s the fixed camera shows 0.96 s of road and the car is a rigid
  sticker; a slide and a grip corner look the same apart from the skid marks.
- Cause checked: `CarCamera.block_id()` is "" without `--car-cam`; `VehicleView` draws `car_xf(pos, head)`
  with nothing reading `sliding`, `wheel` or the pedals.
- Built, all under `CarsN39.on()`, none of it sim: the speed camera is the default (36 px/m at rest to
  26 at top speed, 10 m lead; an explicit `--car-cam=fixed` wins); `VehicleMotion`: tyre smoke (flat paper
  puffs off both rear wheels while sliding above 5 m/s, a puff per 0.9 m of travel) and vermilion brake
  lamps while braking or on the handbrake; `VehicleAttitude`: the drawn heading leans up to 6 degrees into
  a gripping corner (wheel x speed share, eased), so the body shows weight; the hull keeps the true heading.
- Looked at `handbrake_on2` (12 frames across the handbrake corner): the wider view shows the whole
  junction and the next block; the lamps light as the handbrake goes on; the smoke trail follows the two
  skid lines round the corner and thins behind the car. The lean is small at this zoom: readable in motion,
  not in a still. DECISION colour: brake lamps are vermilion (hazard), smoke is paper, soot is the shadow ink.
- Tests: `test_cars_n39_motion.gd` (smoke only in a slide and it clears, the brake flag, the lean and its
  settle, nothing built without the flag).

## Cycle 3 (22:50-23:15): the crash

- Worst thing: a crash is a bounce, a spark and a shake, and the last one turns the car into an explosion
  with no warning. Checked in `VehicleContacts.hull` (bounce only, no yaw), `fx_triggers.json` `crash`
  (no hitstop) and `VehicleDamage.hurt` (state WRECK the tick hp runs out, `VehicleCues` fires `car_wreck`).
- Built under the flag:
  - sim: a hull corner that clips a wall is turned off it (`WALL_SPIN` 0.35 of the bounce through
    `VehicleBody.kick`; a head-on hit has no lever and is not turned); damage unchanged.
  - sim: `VehicleFuse`: a crash that would wreck a car lights it instead (held one knock from the wreck,
    still driving; knocks do not shorten the fuse) and it blows `blast.fuse_s` (4 s, the car combat table)
    later: the wreck and explosion as before, plus a blast that gives service cars within `chain_m`
    `chain_hp` and a shove (one pushed past its hp lights its own fuse: a ripple), books the same on sim
    traffic as a ram, and kills people within `blast_m`. Hashed only when the flag is on.
  - render: `crash_hard` (22+ hp in a tick) holds the clock 4 ticks (new hitstop `car_crash`) and smokes;
    `VehicleCrashFx`: a fan of paper glass off the end that hit (skids out, lies 5 s), amber sparks off a
    wall scrape above 6 m/s, dark soot off a D2 engine; `VehicleFuseLook.on()` now also under the flag, so
    the staged fuse flame (lick, bonnet flame, flare) and the wreck's shards show in the city.
- Looked at `crash_on` (16 crops, 0.4 s apart): the sedan hits the kerb furniture, goes to its D2 card,
  glass speckles lie by the nose, the lick on the bonnet grows to a full flame over the fuse while the car
  still pushes; `crash_off` at the same stick: one explosion the tick it dies. The glass is small at
  26 px/m: it reads as grit, not shards; kept, noted.
- A shared scratchpad: another lane overwrote my `film.sh`; my scripts and takes moved to a private folder.

## Cycle 4 (23:15-23:35): police cars that hunt

- Filmed the base chase (`chase_off`, heat forced to 3, the autopilot round the block): no police car ever
  comes for the car. Cause in `features/police/city_dispatch.gd`: dispatched cars drive to the last-seen
  point, stop within `car_stop_m` and let the crew out; nothing follows a moving car, and the native sim
  that drives them is not mine to change.
- Built `VehiclePursuit` (sim, flag): from wanted level 2, while Rivet drives, up to two cruisers join one
  by one on the trail he drove, 44 m behind (out of view), as service cars with the police card. They
  follow his trail (so no cutting through a block), and inside 14 m aim at his rear quarter, led by his
  speed, and ram (the pair contact's lever spins him); when he is under 5 m/s they drive for his nose and
  stop across it. They brake when he gets out or the heat is gone, and leave the street 110 m behind. They
  crash, burn on the fuse and blow like any car. `VehicleNight` bundles fuse + pursuit for the service.
- Looked at `chase_on` (30 s, 20 frames + a 12-frame close-up of the middle): one cruiser, then two, sit on
  the sedan's tail through three corners; with the sim's own dispatch cars it becomes a column of four at
  the roadblock. First version ploughed through the riot line there (blood, and each one raised Rivet's
  heat): cruisers now strike nobody (`_collide` skips `people` for them), with a test. The sedan lost 31 hp
  in 30 s and was still moving.
- Not good yet: the ram is a shunt from behind more often than a PIT (the autopilot Rivet barely steers
  away, so it is untested against a player who dodges); the pin was never reached in the take because the
  bot never slowed under 5 m/s; cruisers have no siren light or sound (gfx / audio lanes); no officer gets
  out of a stopped cruiser.

## Cycle 5 (23:35-00:00): the flat-out corner, the pin, pulling away

- The `power` take (brake to 19 m/s, then full lock with the throttle floored) ran wide into the far kerb
  with `slide_visc` 1.6: in the slide the car's centripetal grip is slide_grip + visc x slip = about 23
  m/s2 against 27 gripping, so flooring it opened the line by half. Raised `slide_visc` to 2.2: the slide
  now holds about the gripping line (flat-out from 20 m/s: 18 degrees of slip after 90 degrees of turn,
  a 30 degree donut on an 8.8 m radius if held 3 s). `power` now leaves the junction in its street with a
  13 degree slide; the handbrake tap keeps 46.5 of 50 degrees and the slide after it lasts 0.45 s.
- The scripted takes are sensitive to the turn-in point (a 28 m/s handbrake entry passes 2 m from the far
  kerb's parked ambulance): the handbrake and power turn-ins moved 4-6 m earlier so both arms film the same
  manoeuvre without the parked car deciding it. The base still ends in the wall at that entry.
- The pin: aiming straight at the nose from behind drove the cruiser through Rivet's boot. It now rounds
  his flank (2.9 m out, entry 6 m/s) until it is past his centre, then turns across the nose and stops;
  test `test_a_cruiser_pins_a_stopped_car_across_its_nose`.
- Pulling away: under 7 m/s and gaining 6 m/s2 or more the rear tyres smoke (a pair of puffs every 4
  frames, left behind), so the launch reads before the camera starts to pull back.
- A bug the long chase film showed: 33 000 "triangulation failed" errors in one take (and the film ran at
  a third of the speed). `draw_colored_polygon` cannot triangulate a 4 px chip at city coordinates (about
  60 000 px from the origin: the area sum loses it). The glass is now a short fat stroke, and the wreck
  shards of `VehicleFuseLook.debris` (on in the city since cycle 3) are drawn round the origin under a
  transform. Zero such errors after.
- The cruisers closed at 32 m/s on a braking car (the pin test's trace): they now hold their closing speed
  to 7 m/s at the bumper plus 0.35 per metre of gap, so a ram is a shunt of about 12 hp, not a wreck; the
  pinning cruiser stops once it is across the nose (it used to orbit).
- City only: the service also runs quest stages and arenas, where a wanted level from the quest's own
  meter would have sent cruisers into a scripted stage and the fuse would have delayed Dent's and the car
  combat lane's wrecks. `VehicleWorld.open_city()` (true only in `boot/city_vehicle_world.gd`) now gates
  both; tests for "no cruiser outside the city" and "a stage wrecks at once even at night".
- Frame time, 1280x720, vsync off, the `traffic` take, two runs each with nine other lanes loading the
  machine: off 482 and 713 fps, on 558 and 517 fps. No cost that shows over the noise (the wider speed
  camera draws about 3.4 times the street area and is the only real addition).

## Cycle 6 (00:10-00:45): close-out checks, scripted drivers, the roof bar

- `run_unit.mjs --changed=main` ran the whole suite (a boot file is in the diff): 6756 passed, 4 skipped,
  3 failed: `test_city_cop_fire` and two `test_city_police_run` tests, the three the brief names as known
  on every lane (the older native DLL: `flow_stats` has no index 6).
- Scripted drivers under the flag: `VehicleArrival` (the squad lane's car arrivals) and my cruisers steer
  with `VehicleAutopilot`, which floors it at full lock; under the n39 preset that is the power slide.
  The pilot now holds the throttle at 0.85 above 0.6 of wheel when the flag is on (off: unchanged, tested).
- A hunting cruiser's roof bar flashes police blue against paper, 2.5 swaps a second (under the
  three-a-second cap), drawn by `VehicleMotion`: it tells the cruisers that are after Rivet from the sim's
  parked police cars. The bar is the car's own light; no light-layer glow (that pool is the gfx lane's).
- Reverted the roof bar after looking at it: in three tight crops of a cruiser turning through a junction
  the police card already shows its own lit bar when it moves (blue and amber, per rotation), my paper half
  is invisible on the cream roof and the blue half adds a few pixels. Not better: removed.
- The refilmed chase (`chase_on2`: 4 cruisers sent, 4 fuses blown, Rivet's car at 36 hp lost and moving at
  the end) shows a cruiser nose to tail on the sedan and the sedan turned about 25 degrees by the shunt
  twelve frames later. I cannot tell on film whether that cruiser is one of mine or one of the sim's own
  dispatch cars (the same card): the base take never got that far because its bot wrecked at the first
  junction, so "the base has no ramming police car" is not proven; what is proven by the tests is that mine
  follow, close, hit and pin.
- Blast and bystanders: a burning cruiser that blows at the roadblock kills the officers standing by it
  (blood in the take), and each of those deaths goes through `pedestrian_struck`, which raises Rivet's heat.
  Left as is (a blast is a blast); written into the report as a call.

## Cycle 7 (00:40-01:00): a fair base chase, and cruisers that survive their own corners

- A slower take (`chase_slow`, the block at 8 / 10 m/s entries, which the shipped car makes) settles the
  open question: in the base, 30 s at heat 3, the sedan loses 0 hp and no police car touches it; two
  police cars park at the kerb in the last frames and officers walk. So nothing hunts a car in the base.
- The same take with the flag showed my cruisers were bad at it: 3 sent, 1 blown, 0 contact (and in the
  fast take 4 sent, 4 blown): they took the trail's corners flat out and wrecked themselves.
- Fix 1: a bend within 20 m of trail (5 points more than 0.3 off the nose) is entered at 9 m/s. Both takes:
  2 sent, 0 blown, and they catch him: the slow take then ended with Rivet's car at 100 hp lost in 30 s,
  rammed without pause.
- Fix 2: after a ram (gap under 5 m) a cruiser eases off for 80 ticks, then comes again. Slow take: 34 hp
  lost in 30 s, a 43 degree spin from one hit (the rear-quarter aim does turn him), still driving at
  12.5 m/s. Fast take: 51 hp lost, slowed to 1.6 m/s at the end.
- So the earlier sentence "the ram is a shunt, not a PIT" is half out of date: one hit in the slow take
  turned the sedan 43 degrees. It is still a bot that does not dodge.

## Close (00:55-01:05)

- Final tree: the seven car and city scenarios again (7 passed), the five n39 unit files (28 passed), the
  umbrella check (`--n39=on` puts the preset in force; `--n39=on --cars-n39=off` is the base: the handbrake
  take loses 52 hp again).
- Masters in `gtai-masters/n39/vehicles/` (103 MB): four before | after pairs (handbrake, chase, crash,
  corner), the bootleg and power-slide clips, the faster chase, five stills, the numbers table,
  `frames.json`. Superseded takes deleted from the scratch folder; no `.avi` left.
- `REPORT.md` written beside this journal.
- 01:00: two tests added for the rules cycle 7 left untested (a cruiser brakes for a bend 14 m ahead on
  the trail and stays on the throttle on a straight one; it lifts bumper to bumper, keeps dropping back
  for 80 ticks, then comes again), in their own file (the pursuit test file had passed the 200-line soft cap). The six n39 files: 30 passed.
- 01:08: the full lint on the final tree: all 22 checks pass. Nothing new started after this.

# Round 2 (01:25 - 09:00)

Fresh session; memory = this journal and the round-1 report. Base is the ten-lane merge `d71fe9fec`.
Order: (1) the cars next to the other nine lanes under `--n39=on`, (2) a test driver that escapes like a
person, (3) the chase as a game (overtake, box, PIT, a crew that gets out; Rivet's answers), (4) a burning
car that reads as burning, (5) what the car emits (headlights, lamp glow, a siren bar), (6) weight.

## R2 cycle 1 (01:25-02:00): the cars next to the other nine lanes

- First film under `--n39=on` died on 328 script errors: the worktree's class cache was older than the
  merge (ten lanes of new `class_name`s). A headless `--import` fixed it; not a clash.
- Filmed `chase_slow`, `chase` at dusk, `crash` in rain, `handbrake` at dusk, all `--n39=on`, 0 script errors.
  - **Cordon + cruisers: one chase, but a lethal one.** The slow chase that cost 34 hp in round 1 (my flag
    alone) now ends with Rivet's car burning at 24 s: the squad lane's dispatched cars come in ahead and
    behind (3 sent, 2 roadblocks in 30 s) while my two cruisers ram from behind, in a street full of
    traffic. On film it is a scrum of four police cars round the sedan. They do not hit each other more
    than they hit him; the look is one unit. What is wrong is that nothing ever ends it: no crew gets out,
    the cruisers keep pushing a pinned car (tyre smoke for 15 s in one take).
  - Dusk: the sim's police cars carry the gfx lane's headlight cones; Rivet's car and my cruisers carry
    none and read as dull tan / navy cards. Brake lamps and tyre smoke read well on the darker road.
  - Rain: paper smoke and the blast read; the fuse flame reads vermilion-red rather than amber (colour
    law: fire is amber) and the burning body is a black card: nothing counts down.
  - Dent seizes cars on arena stages only; the fuse and the cruisers are city only (`open_city()`), so the
    two never meet. His tests are run at each close.
  - The impact layer's hit-stop and my 4-tick crash hold did not stack visibly in the crash take.
- Wanted level and cruisers, read in `city_heat.gd`: heat drains unless a FOOT cop within 10 m sees Rivet.
  Two cruisers on his bumper do not count as sight, so a chase by car cools by itself after 20 s a level.
  Round 1 never saw it (heat was forced once, takes were 30 s).

## R2 cycle 2 (02:00-02:35): a test driver that escapes like a person, and the round-1 cruisers against it

- Built `dev/n39_vehicles/chase_probe.tscn` (flags `--chase-*`, one family row): the free-roam game, Rivet
  in the sedan, wanted level 3 at second 1, and `CarEscapeDriver`: it reads the streets off the sim's tile
  map and draws its way at every junction (a turn likelier with police close), flat out on straights,
  brakes late (its own late metres, a misjudged corner one in eight), cuts the corner, takes some corners on
  the handbrake and floors others, rates five lines across the road by the seconds each stays free (other
  cars carried forward on their own speed, a cruiser across the road shuts it; kerb strip and sidewalk only
  in a jam), backs out when stuck, and answers police cars it reads 9-16 ticks late and misses 15 % of the
  time: brake-check, a jink away, a ram. `CarChaseTally` books who took each hp, rams, spins, pins, what
  each answer paid, the cruisers' own losses, and how it ended. One `chase:` line and a JSON per run.
- Three bugs on the way, all in the bot, each found by a film or a trace, not by thought: it re-read the
  junction it had just turned in and turned again at 26 m/s; it judged a cruiser across the road as narrow
  as one along it and hit the roadblock at 27 m/s; it drove the kerb strip flat out.
- **Round-1 cruisers, `--n39=on`, 10 seeds x 60 s** (traffic on, the cordon on, heat left to the game):
  wrecked 8, caught (pinned 5 s) 1, still running 1, escaped 0; the chase lasts 37 s on average.
  Per chase: 2.8 rams, 6.4 spins of Rivet's car, 2.3 pins. His 100 hp go to traffic 50, cruisers 20, the
  sim's police cars 17, walls 4. **The cruisers lose 170 hp a chase on their own** (3.6 sent, 1.1 burn):
  they plough into the backs of traffic. Answers: brake-check 1 (paid 0), dodge 20 (6), ram 3 (2).
- Read honestly: the bot is a careless person (half its hp goes into traffic), and one chase in ten it sits
  in a jam at the first junction. It is far better than the autopilot of round 1 (which never met
  traffic, never dodged) and it is what the rest of the night is measured against.
- The pin, filmed for the first time (`bot1`, seed 1 of the first draft): the sedan boxed against a
  building corner by two cruisers that go on pushing it, wheels smoking, for 15 s. Nobody gets out.

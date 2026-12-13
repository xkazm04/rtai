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

## R2 cycle 3 (02:35-03:05): the chase as a game (commit `742eb9901`)

- Worst thing after cycle 2's numbers and film: a chase never ends except in a wreck, the cruisers push a
  pinned car for ever, and the wanted level cools by itself under their noses.
- Built (all sim, all under the flag, 42 unit tests in 8 files green, 64 of 64 scenarios unmoved with the
  flag off):
  - `VehiclePursuit.sees`: a cruiser within 45 m with no wall between keeps the heat (`CityHeat.also_seen`,
    one hook line in the squad lane's file, wired in a new boot file `city_chase.gd`).
  - `VehiclePursuitDrive`: the first cruiser is the tail (trail, then from 10 m/s the PIT: the slot 2 m
    behind his centre and 2.3 m out at his speed, then full lock into his tail for 26 ticks), the second
    the flank (passes 3 m out on the open side, pulls in 8 m ahead of his nose, drives 3.5 m/s slower).
    Both pin a slow car and stop pushing once they have stood jammed against it for 50 ticks.
  - `VehicleTwist`: a car doing 9 m/s or more that is struck on its tail circle from the side is turned
    2.4 times as far as the impulse turns it. In an empty world the tail's first PIT lands 8 s after it
    joins and brings a car that only holds the throttle right round, for 12 hp.
  - The stall: a cruiser whose nose loses 4.5 m/s in one tick stands 110 ticks.
  - `VehiclePursuitCrew`: stopped by a pinned Rivet for 40 ticks (or within 40 m of him on foot) the
    cruiser's crew gets out (the sim's own spawn, the heat table's crew / squad) and the cruiser is a parked
    car that holds its pack slot while he is within 45 m. An episode sends 4 cruisers (6 at level 3).
  - `VehiclePursuitAvoid`: a cruiser steers round and brakes for sim traffic in its way.
- First three seeds in traffic: no PIT at all (the bot is rarely above 10 m/s on a straight with a cruiser
  beside it; traffic decides), 5 stalls a chase, and 21 officers out a chase: every cruiser that came
  unloaded a squad of four and the next was sent at once. Fixed: a parked cruiser holds its place in the
  pack, so one stop is two crews at the most.
- Seed 3 on film (`g3`): the roadblock at the junction, the sedan into the kerb beside it, two cruisers
  across it, riot shields round the car from second 27. It is the first take in which a chase ends in
  something other than an explosion.

## R2 cycle 4 (03:05-03:30): what a car shows and casts; the cruisers on an open road

- The burning car (`VehicleBurnLook`, the card shader): a car on its fuse now draws the FIRST damage
  card (it keeps its colour) with a burn line that crawls from the nose to the tail over the fuse:
  behind the line the paint is char with breathing amber coals, the line itself is the fire, and in the
  last quarter the paint still unburnt flashes amber at 3 Hz (the flash cap). The fuse's share rides in
  the wear's high bits (63 steps), so `vehicle_cards.gd` is untouched and flag off is the same card.
  First version looked at in 12 close crops: the line ran twice too fast and the char was ink at 88 %: a
  black car again from the second second. Second version (line from +0.34 to -0.2 of the cell, char a warm
  dark grey with coals): on film the bonnet burns first, the tan tail is what is left of the count, the
  coals glow. It reads as burning. No image was generated: the shader does it for all nine bodies at
  every rotation, and it moves. Not done for the flat (top view) atlases: they fall back to the D2 card.
- Glass: 11 paper triangles with an ink edge, 0.26-0.56 m across, every third the dark tinted glass, a white
  glint in flight; drawn as primitives on a ground layer under the cars and their shadows (the first pass
  lay on top of the roof). In the crash take they read as shards from the car camera's zoom. Before: grit.
- What the car casts (`VehicleLamps`, the gfx lane's light layer and its own `headlight`, `siren`, `fire`
  kinds, so the look is the sim traffic's): Rivet's car and hunting cruisers carry headlight cones at dusk
  and at night; a hunting cruiser, and one parked with its crew out, carries the siren strobe on EVERY
  grade (by day too). The brake lamps got a printed glow (two flat vermilion discs behind each lamp).
  Looked at `open2` (dusk, 20 frames): the sedan throws a paper wedge down the street, the lamps read from
  the far zoom, the cruisers arrive in a blue wash. Rivet's car no longer reads as a dull card at dusk.
- The body rides its wheels (`VehicleAttitude.shift_for`): the card moves up to 0.2 m toward the nose under
  the brake and 0.12 m back off the line, eased, its shadow staying put; a crash is a full nod.
- A stalled cruiser steams off its bonnet; a spin of 1.5 rad/s gained in a tick fires the `crash` cue (a PIT
  costs no hp, so it used to be silent); a police cruiser's slide screeches like Rivet's.
- Weight transfer in the model: preset field `brake_yaw` 1.1 (n39 only): under the brake the yaw cap is
  10 % higher, so a braked turn-in is tighter; the tyres still hold after half a second of brake and full
  lock (test), and by the numbers they let go only after about 1.6 s of it.
- Open road, 4 seeds (`--chase-traffic=off`): the first build of the new cruisers lost 363 hp on their own in
  one chase (the flank left the trail for a car it could not see and drove through the block's corner).
  Fixed: a cruiser leaves the trail only for a car on its own street with a clear line. Then they were too
  slow: a cruiser was within 15 m of him 13 % of the time and no PIT landed in four chases (bends at
  9 m/s against his 10-17). Now: bends at 12 m/s, braked for as far ahead as the speed needs, and the
  trail's corners cut where a car's width of road is clear.

## R2 cycle 5 (03:30-04:00): the round-2 chase measured, the takes

- Scripted PIT take (`car_reel --car-reel=pit`, wanted level 2, a steady 16 m/s west), looked at in 20
  frames: the cruiser comes level with the sedan's boot in its siren wash, its nose swings in, the sedan
  comes round 180 degrees; it drives on, a second PIT turns it 90, it stops across the road, the cruiser
  stops beside it and two officers stand at its nose. 2 PITs, 2 officers out, 37 hp lost in 28 s.
  The siren strobe reads by day (a blue disc, then a hatched paper one). Kept as `r2_pit_pin_crew.mp4`.
- The crew stood inside the pinned car's bonnet (the sim's rule puts them on the side facing the target,
  and a pin is hull to hull): they now take the far door when that spot is within 3.2 m of Rivet's car.
- **Round 2, `--n39=on`, 10 seeds x 60 s, traffic on, against round 1 on the same driver:**
  wrecked 8 -> 5, caught 1 -> 1, still running 1 -> 4, escaped 0 -> 0; the chase lasts 37 -> 44 s.
  Rivet's hp to cruisers 20 -> 14, to the sim's police cars 17 -> 10, to traffic 50 -> 50, to walls 4 -> 2.
  Rams 2.8 -> 1.5, spins 6.4 -> 3.3. Officers out of cruisers 0 -> 3.6 a chase. Cruisers' own losses
  170 -> 161 hp, 1.1 -> 0.8 of them burn, 3.2 stalls. No PIT in ten chases; a cruiser within 15 m of him
  35 % -> 18 % of the time.
- **Open road (`--chase-traffic=off`), 4 seeds:** a cruiser within 15 m 37 % of the time, 1.5 PITs and 3.2
  rams a chase; then a cruiser arriving at a car it had just spun hit it at 12-17 m/s closing (49 hp in
  one hit). Fixed: full brake whenever the closing speed is over what the gap allows, in every mode, and
  45 ticks of dropping back after a PIT. Seed 3 after it: PIT at 12.8 s (7 + 6 hp), the spin takes him into
  a wall at 19 m/s (56 hp: the PIT's own price), pinned at 14.5 s, four officers out, caught at 19.6 s.
- Read honestly: on an open road the cruisers are now a game (PIT, spin, pin, crew). In traffic they are
  a lesser threat than the traffic: they brake for every car ahead where the escape driver swerves.
- Numbers tool re-run on the final preset: every round-1 line unchanged (the new `brake_yaw` does not touch
  them); a braked turn-in over 0.5 s from 24 m/s is 39.7 degrees against 37.0 without it.

## R2 cycle 6 (04:00-04:30): cruisers that drive through traffic; when a crew gets out

- Worst thing left by the ten-seed table: in traffic a cruiser was within 15 m of him 18 % of the time. Cause
  read in `vehicle_pursuit_avoid.gd`: any car within reach ahead meant a nudge of the wheel and, closing
  faster than 4 m/s, the brake: behind a lane of traffic doing 9 m/s a cruiser did 13.
- Built: the cruiser rates three lines (straight, 2.4 m to either side) by the seconds each stays free, with
  every other car carried forward on its own velocity and the room its turned hull takes (the escape
  driver's own rule, without its draws); solid cells shut a side line; it lifts under 1.2 s, brakes under
  0.7 s. Test: no reaction to a car ahead at its own speed, a swerve without the brake round a slow one,
  the brake for three abreast.
- Ten seeds again (`g3`): a police car within 15 m 18 % -> 41 % of the time; ends wrecked 4, caught 5,
  running 1; 34 s; Rivet's hp to cruisers 12, sim police 11, traffic 43, walls 3; 2.0 rams, 5.6 spins;
  5.2 officers out a chase; cruisers lose 133 hp on their own (161 before), 0.5 burn. ("Caught" also counts
  a parked cruiser with its crew out from this run on; the earlier table called those chases "running".)
- Half the chases end with officers at the door inside 25 s. Read in the rule: the crew got out 0.67 s
  after a cruiser stopped beside a car under 5 m/s, and a car crawling in a jam is under 5 m/s. Now the
  car must be under 2.5 m/s and the cruiser must have stood a full second. Measured again below.
- Ten seeds with the crew rule (`g4`, the final build): wrecked 4, caught 5, running 1, escaped 0; 35 s;
  Rivet's hp to cruisers 15, sim police 10, traffic 44, walls 2; 2.3 rams, 4.7 spins; a police car within
  15 m 40 % of the time; 4.4 officers out; cruisers: 3.5 sent, 0.9 burn, 160 hp lost on their own, 3.9
  stalls, 0.2 PITs. The same five chases end caught: they are chases in which traffic or the roadblock
  stopped him for good, so the stricter rule changed when the crew gets out, not whether.

## R2 cycle 7 (04:25-04:40): the crew on open ground, the takes, a first full report

- The final PIT take showed four officers standing on the second cruiser's roof (the far door of one was
  the other's hull). `VehiclePursuitCrew.door()`: Rivet's side, else the far side, else behind the car, the
  first that is open ground (no solid cell, no car's hull); test with a cruiser boxed on both sides.
  Refilmed: the officers stand behind the two cruisers, weapons toward the sedan.
- Base arm of the PIT take (`--n39=off`, wanted level 2, 28 s): no police car comes for a moving car, 0 hp.
- Frame rate, the traffic take, single runs on a machine at 80-90 % load: off 791 and 706, on 645 and 716.
- Masters rewritten (`frames.json`, 17 entries, round 2 first): `r2_pit_pin_crew.mp4`,
  `r2_burn_before_after.mp4`, `r2_dusk_lights_before_after.mp4`, `r2_chase_before_after.mp4`, four stills,
  `chase_numbers.txt`. Round 1's chase and crash clips and the fuse still are removed (superseded).
- REPORT.md rewritten for the whole night (the close checks are appended at the end of the run).

# Round 3 (Opus, finish)

- 13:05 Took over. Round 2 left six uncommitted files (cycle 8, not journalled): cruisers brake for a
  wall of traffic as early as their speed needs (`VehiclePursuitAvoid`: BRAKE_S 0.4 + 1 s per 14 m/s over
  8), a hunting cap of max(22, his speed + 8) m/s (`VehiclePursuitDrive`), and tests for round-2
  behaviour that had none (spin cue, cruiser screech, stall steam, corner cut, replay determinism).
  Decision: finish it (run the tests, measure on the ten seeds), not revert.
- Round 2's cut-off step measured (its run `g5` at 04:54, the same code: seed 1 to 4 rerun now give the
  same chase to the metre, so the ten seeds were not run again). Against the committed cycle-6 build
  (`g4`), 10 seeds x 60 s, `--n39=on`, traffic on: the cruisers' own losses 160 -> 103 hp a chase, burning
  cruisers 0.9 -> 0.1, stalls 3.9 -> 4.1, a police car within 15 m 40 % -> 39 % of the time, rams on
  Rivet 2.3 -> 2.2, his hp to cruisers 15 -> 16. Ends: caught 5 -> 3, wrecked 4 -> 7 (his hp to walls 2 ->
  14: with the cruisers no longer pinning him in the first 25 s, the careless test driver goes faster,
  10.2 m/s against 9.2, into walls). Per seed the chases diverge in the first seconds (chaos, not cause).
  Kept: a cruiser that does not burn itself out against the back of a queue is what a player sees; the
  catch rate on ten seeds of a careless bot is noise-level. 51 tests in the touched files green.

## R3 cycle 1 (13:10-): fire that is amber, a siren that follows the cruiser

- Round-2 list ticked from the journal: 1 (cycle 1), 2 (cycle 2, the pin filmed), 3 (cycles 3-7: PIT,
  flank, pin, crew on open ground; Rivet's answers brake-check / his own PIT / handbrake corner), 4 (burn
  line, glass), 6 (dive and squat; no shooting from the car: the body is off while seated) are done. Left
  of 5: "retimed existing cues for sirens" (crash and screech were done). And the report's own open colour
  call: the car fire prints vermilion (r - max(g, b) = 0.57 on the tongues; the palette gate is 0.31), and
  fire is amber.
- Fire: three recoloured sheets in the lane's art folder (`p55/`, `p70/fx_fire_amber.png` and a flat
  `fx_fire_amber.png` from the fx sheet), made by `gtai-masters/n39/vehicles/art/amber_fire.py` (green
  lifted toward 0.70 x red by how vermilion a pixel reads; cream core, ink, smoke, alpha untouched; the
  result reads 0.27 under the gate). `VehicleFire` picks them under CarsN39 only. Test: the base sheets
  have > 500 vermilion samples, the amber ones under 40. Looked at both sheets: amber tongues, the cream
  core still lighter than them, the embers amber. No image generated (0 of 8).
- Siren: `VehicleSirenBed` (new, mounted from `world.gd` on the AudioService WorldAudio returns, flag only):
  the wanted level's `siren_loop` keeps its star trim and adds 0 dB with a hunting or crewed cruiser
  within 20 m, falling to -10 dB at 120 m and with none hunting; its pitch rises up to 8 % while the
  nearest closes and falls while it drops back (0.4 % per m/s, smoothed). Render only. Tests: the trim
  and pitch curves, the nearest-hunter rule, nothing mounted with the flag off.
- Committed `d213acee8` (BC7 import like the folder's other art; the test holds the amber sheet to an
  eighth of the base's vermilion texels, as BC7 leaves a few ink-edge texels over the gate).
- Filmed `car_reel crash`, round-2 take against now, same frames (`r3_fire_amber_before_after.png`): the
  bonnet flame and the wreck fire are amber with the cream core, the ink outline holds on the paper
  pavement; the burn line and coals were amber already and now match the flame.
- The siren, heard through the movie writer's audio (`car_reel pit`, wanted level 2, 25 s, both arms),
  energy in the siren's band (700-1600 Hz) per second: with the flag 3-4 dB quieter in seconds 3-6 (no
  cruiser near yet: the far trim), 8-9 dB louder in seconds 12-14 (the cruiser alongside, the PIT), level
  after (the crewed cruiser parked beside him against the base's constant bed). Take with sound:
  `r3_pit_siren_sound.mp4`.
- The round-2 list is done. What is left is larger than a finish (a box that holds, cruisers that come in
  ahead through the cordon's dispatch): written as next steps, not started. Closing.

# Round 4 (verdict)

Approved for this lane (VERDICT.md, round4 brief): (1) a pinned car with a crew at the door is a fight on
foot, not "busted": make sure it happens and reads, film it; (2) traffic thins or parts at wanted 2+ near an
active chase, deterministic, behind the flag, measured on 10 seeds (hp to traffic, catches, self-wrecks);
(3) amber fire game-wide is the impact lane's (nothing here unless asked); (4) keep PIT strength, the sight
rule, the crew cap, the slide, the siren. Still weak: the box that holds; cruisers' own hp losses; the burn
countdown on the flat top view; a careful driver profile on `BotHand` if cheap.

## R4 cycle 1 (18:10-): the pin with a crew at the door

- New probe `dev/n39_vehicles/pin_probe.tscn` (`CarPinInput`): the reel's `pit` take until a crew has
  been out a second, then `--chase-pin=stay|out|reverse` (`--chase-stop=<x>`: where he stops; 800 = after
  the PIT threw him into the kerb, 920 = on open road). Logs seated or not, car hp, officers near by
  mode, knockdowns, rounds near.
- What happened (verified, `--n39=on`): the crew of two cruisers (4 officers, wanted 2) gets out at 17 s
  and stands 6-7 m off firing at the car every ~1.6 s (their t2 cycles; `cop_tell_s` is not in force, so
  no M_AIM tell). In the free-roam World Rivet has no hp and no weapon: the rounds stop on his body when
  he is on foot and fly THROUGH the car when he sits in it. So:
  - stay: nothing ever happens. The crew fires at the car for as long as he sits there (13 s in the take,
    car hp unchanged). That is the "busted" stalemate the call was about, with no card: it reads as
    nothing.
  - out: key 1 gets him out in the same tick (doors are off by default), and running at them knocks the
    crew down: 24 knockdowns in 12 s; they get up and fire again. That is the free-roam fight (the tackle).
  - reverse (wedged, stop 800): the car cannot move at all: its nose is in the kerb's solid cell (the hull
    reflects every forward tick, v 0.03 m/s) and a parked cruiser sits on its tail. A real pin: get out.
  - drive out on open road (stop 920): pinned at 10 s, crew out at 12.6 s, he drives off forward at 14 s
    (the cruisers were behind) and is away at 20 m/s.
- Built: `VehicleRoundHits` (sim, under the flag, free-roam only): a police round inside the hull of his
  car while it is under `PIN_MPS` (2.5 m/s) hits it once, as the cop pistol (`weapons.json` pistol at the
  fight's hp scale 0.01 -> 1.0 fighter hp, through `VehicleCombatRules`: 12.5 car hp a round typed damage
  off, 6.25 on), before the fuse settles, so a round that would wreck the car lights the fuse (the burn
  countdown). Rounds stay in the city's hands (the world only reads them: `rounds_near`, from the
  snapshot's projectile records). A small hp loss on a still car pings 4 amber sparks at the mark
  (`VehicleCrashFx`, render only).
- After: stay (stop 800): crew out 17 s, the car lights at ~18 s, blows at ~23 s and throws him out
  beside the wreck; one officer dies in the blast, the level goes to 3. Sitting in a pinned car is a 6 s
  countdown, not a stalemate: get out and fight, or drive out while you can.
- Tests: `test_cars_n39_round_hits` (6): a round in a still car's hull hits once; the round is the pistol
  at the hp scale; a moving car and a round outside the hull are missed; a round that would wreck lights
  the fuse and he is still seated; flag off has no night layer; the snapshot parse.

## R4 cycle 2: traffic that thins at wanted 2+

- The street's traffic is the native sim's (`native/` is not mine): no sim car can be told to pull over
  without native code. What the lane can reach: the spawner's car target (`CityTargets.cars`, 120 in the
  free-roam bubble) and `sim.kill(slot)` (the hijack's way to take a sim car away).
- Built: `VehicleTrafficThin` (sim, flag, free-roam only): at wanted 2+ while he drives, the world keeps
  0.4 of its traffic (`VehicleWorld.thin_traffic`; `CityChase.thin`): the target drops, and while more
  cars live than that, the nearest traffic car past 45 m (off screen at the speed camera; never a police
  car) leaves, one a tick. On foot or below 2: the target comes back once, the bubble refills from its
  edge. Tests: `test_cars_n39_traffic_thin` (3).
- The measurement: `chase_probe --chase-thin=<share>` (1.0 = the round-3 street) and a second driver
  profile, `--chase-driver=careful` (`CarEscapeDriver.careful` on BotHand `average`: 20 m/s cap, brakes
  early, almost no handbrake or flat-out corners, reads the police 21 ticks late and 30 % of the time not
  at all). The careful driver is the still-weak list's "careful profile on BotHand".
- Committed `ca24e2917` (lint 23/23, 41 tests in the touched files green; two debt accepts for the boot
  hook lines and the dev probe).
- Filmed (`--n39=on --stance=on --warm-kills=on`, 720p, from 14 s): `r4_pin_stay_burns.mp4`: two
  cruisers across the sedan on the pavement, four officers out round it; the sedan lights (amber flame on
  the bonnet, the burn line crawling) a second after they open fire and blows four seconds later: the
  wreck burning, a cruiser beside it charred by the chain, one officer dead in the blast, Rivet standing
  by the wreck. `r4_pin_get_out_fight.mp4`: key 1 a second after the crew is out, Rivet on the pavement
  among the four blue officers, running into them; they go down and get up. Stills:
  `r4_pin_stay_sequence.png`, `r4_pin_out_sequence.png` (3 frames each). What still reads weakly: the
  tackle is the whole of the free-roam fight (no hp, no weapon in that World), so "fight on foot" looks
  like a scrum, not a fight; their rounds are harmless to him on foot. That is the free-roam sandbox, not
  this lane's to give Rivet a weapon there.
- The first ten-seed arm caught a mistake: with the round rule as committed (any still car), all ten of
  the escape driver's chases ended wrecked at 23 s, 10 round hits a chase: a car in a jam or at a junction
  is still often, and the city's foot cops and the cordon fire at it. That is not the approved call (the
  pin with a crew at the door) and it would have rewritten the whole chase. Stopped the batch; the rule now
  also needs a cruiser that let its crew out within 14 m (`VehicleRoundHits.crew_at_door`); test added (a
  still car with no crew by it is missed).
- Ten seeds, the escape driver, `--n39=on`, wanted 3, traffic on, 60 s, round-4 build with the scoped
  round rule; `--chase-thin=1.0` (the round-3 street) | 0.4 (the default now):
  - Rivet's hp to traffic 48.8 | 22.8; to cruisers 14.0 | 29.5; to parked cruisers 18.5 | 11.6; to the
    sim's police cars 13.2 | 13.7; to walls 4.6 | 17.2. The police's share of his losses 46 | 55 hp
    against traffic's 49 | 23: the police now decide more than the traffic.
  - ends wrecked 8 | 9, still running 2 | 1; seconds until it ends (the ended ones) 20.1 | 33.4; the
    driver's mean speed 9.8 | 14.9 m/s; PITs 0.0 | 0.7 a chase (the PIT happens in traffic now); pins
    0.7 | 0.0, crews out 4.0 | 0.8, round hits 9.8 | 1.6 (with the street thinned he is pinned less).
  - the cruisers' own losses 90 | 182 hp a chase (72 hits alone at 9-22 m/s on ten seeds against 37):
    a faster chase, harder crashes of their own. Worse, and on the still-weak list.
  - live traffic cars at the end 120 | 48. Self-wrecks: walls 4.6 | 17.2 hp (the careless driver goes
    50 % faster on an emptier street and hits more kerbs).
  - With the round rule a pinned car with a crew by it is wrecked, not "caught": the bot never gets out.
    (Round 3's table: 7 wrecked, 3 caught, 35 s.)
- The same ten seeds with the careful driver (`--chase-driver=careful`), thin 1.0 | 0.4: his hp to
  traffic 59.9 | 3.8; to cruisers 16.4 | 39.4; parked 2.9 | 5.2; the sim's police cars 18.1 | 24.6;
  walls 0.8 | 22.4. Ends wrecked 8 | 8, caught 1 | 2, running 1 | 0; seconds (the ended) 31.5 | 32.6;
  mean speed 8.4 | 12.2 m/s; PITs 0.2 | 0.7; round hits 9.2 | 7.2; the cruisers' own losses 154 | 132.
  The careful driver loses more to traffic than the careless one on the full street (60 against 49: slow
  in traffic, it is struck from the side at junctions at 9-10 m/s) and almost nothing on the thinned one.
  Bracket: on the thinned street the police take 55 (careless) to 69 (careful) of the 100 hp, traffic 4
  to 23. Walls rise on both (faster on an emptier street).
- The box: `box_s` was 0.0 in 39 of the 40 runs (0.5 s once): in traffic the flank almost never gets in
  front of him at all, so its one-second brake-check was not even the problem there. Changed the box
  itself anyway (still-weak list: "a box that holds"): in front, the flank now squeezes, 1.5 m/s slower
  than him at 8 m, giving back 0.3 m/s per m he closes, so it settles on his bumper at about 0.5 m/s
  instead of braking 3.5 m/s under him (a brake-check he rammed or drove round). Measured on the open
  road (6 seeds, traffic off), new | old file.
- Open road, 6 seeds, new | old box: identical to the metre (box_s 0.0 in all twelve; the same ends at
  the same seconds). The flank never reaches the box branch in any bot chase (46 runs, 0.5 s once), so the
  squeeze changes nothing a run can show. Reverted (a reverted idea is a result). The real gap is earlier:
  the flank cruiser does not get past him (it trails, then pins a stopped car). A box that holds needs
  the flank to overtake on a free lane first: larger than this round, written as next.
- Filmed the thinned street, seed 2, `--n39=on --stance=on --warm-kills=on`, the same driver and seed,
  thin 1.0 | 0.4 side by side (`r4_traffic_thin_before_after.mp4`, still `r4_traffic_thin_still.png`):
  before, the sedan runs into a knot of five cars at the first junction, a cruiser arrives, the crew gets
  out by the jammed car and it is wrecked at 25.5 s (the tally books it to traffic); after, the same
  street has a car every block, he drives through at speed with the police in the side streets and is
  still running at 29 s. The headless run of the same seed matched the film to the tenth of a second.

## R4 cycle 3: the cruisers' own losses

- The tally now names what a cruiser hit away from him (dev: `cruiser_hits` carry the cause). Five seeds,
  thinned street, escape driver: 218 hp a chase of their own: walls 141 (25 hits at 5-26 m/s, most 12-20),
  traffic 54, other cruisers 14, parked cars 6.
- Guess tried: the trail's bend look starts 5 points (20 m) out, so a braked-for bend would drop out of
  sight before the corner. Wrong on reading it again: the points past the corner stay off the nose, so the
  bend is seen to the end. Measured anyway (look from 2 points): 219 hp, walls 168. Reverted, test too.
- So the wall hits are not the trail's corners; the likely places are the avoid swerve and the off-trail
  run at his car (`_aim` leaves the trail on his street), at speeds the emptier street now allows. Not
  found tonight: still weak, now with numbers that say where to look.

## R4 close

- lint 23/23; `run_unit --changed=int-n39` ran the full suite: 7363 passed, 0 failed, 2 skipped;
  `run_scenarios --changed=int-n39` 58/58, no digest moved. REPORT has a `## Round 4` section; round-4
  takes on top of `frames.json`. Closed.

# n39 bossart: journal

Lane: the boss's body tells the attack (look only). Flag `--boss-poses=on` (also on under `--n39=on`).

## Design note (22:40)

What I saw. I filmed the five duels with the floor zones off (`take.mjs`, humanduel bot, seed 1,
48 px/m, `--follow=boss`) and cut a sheet per boss with one row per blow: wind-up at tick 9, the
lock, the strike, the recovery (`tools/bossart/strip.mjs`). Then I built the n38 x-tells outline
measure for every boss (`tools/bossart/poses.mjs` + `project/dev/boss_poses/pose_meter.tscn`): the
boss's own body view alone on a clear canvas in the 55 degree boss view, 8 facings, the pixels in
only one of two wind-up outlines over their union.

Base, wind-up against wind-up at tick 9 (mean over pairs; closest pair):
- King 0.097; closest 0.014. On foot, every blow starts from ONE generated coil: slam / crush /
  sweep / coin toss share 87-96 % of their outline (pairs 0.04-0.15). On the car the car is the
  outline and the blows differ by 4-8 %.
- Servo 0.25; closest 0.10 (led dash against vault).
- Krump 0.35; but the jab and the shield charge share the cocked-fist cell (0.05).
- Kronk 0.46 (his claw, jib and magnet are big moving parts; the number is honest but he is 8 m tall
  and the fight camera shows his legs).
- Torque 0.56 (the n38 code poses).

The worst three things a player would notice:
1. King on foot: he coils the same way before every blow, so the plates on their pistons are the
   only tell, and they are thin at 32-48 px/m.
2. Krump's jab and charge start alike; Servo's dash and vault start alike.
3. Nobody but King and Krump LOOKS hurt when a parry lands or the stance breaks.

Approaches weighed. (a) A whole new sheet for Servo (approved follow-up): he is a procedural
top-down part rig with legs, pads, racks and drones, so a card sheet means replacing the rig and
its walk in one night; too big to finish and film. (b) Code poses everywhere (lean, limb offsets):
cheap, but King's body is a painted card and cannot bend. (c) Generated pose rows for the worst
boss with the proven n38 pipeline (5 facings in a row on green, keyed and cut to cells, drawn in
place of the bust card), then code poses on the rig bosses.

Chosen: (c). King first, because he measures worst by a factor of two and his pipeline is proven:
one generated row per blow family (slam, sweep, charge, crush, decree, coin toss wind-ups; slam,
sweep, decree strikes), then Krump's shared cell and Servo's shared start, then hurt poses.

## Cycle 1 (21:57-22:40): measure and film the base

- Takes of all five bosses in `build/n39/base/<boss>/` (not committed: build/), sheets looked at.
- The pose meter: three fixes before its numbers meant anything. (1) King's stalled car is drawn
  where the phase began, so the boss stands 60 m from the start point. (2) The combo view only
  eases to 55 degrees on `boss_engaged`; alone it is 70 degrees and King has no pose sheet there,
  so the meter runs `--view=tilt` (55 degrees, p55 art: what the fight shows). (3) A rig is built on
  sim ticks, so the idle stand steps ten brainless idle ticks; every cell starts from the same
  tick so Kronk's orbiting scrap is not counted as a tell.
- Art round `gtai-art/n39-bossart`: 9 King rows asked for (9 of 40 images).

## Cycle 2 (22:40-23:05): King, a body per blow

- Worst thing: King on foot coils the same way before every blow (base pairs 0.04-0.15).
- Cause checked in code: `KingPoseCard.pose_of` returns one WINDUP / STRIKE / RECOVER for every
  attack; only the code-drawn plates differ.
- Built: `king_bust_blows.png` (5 facings x 9 rows, 360 x 420 cells, hem anchor 180,400), generated
  with the n38 refs (bust card + the n38 wind-up and strike rows as style and scale anchors), one
  row per image, 9 images, all 9 kept at first try: slam wind-up (both arms straight up), slam
  strike (bent double, arms in the floor), sweep wind-up (twisted, both arms to one side), sweep
  strike (a spinning top, the cape a disc), charge wind-up (bull, head down), crush wind-up (a T),
  decree wind-up and strike (megaphone swung to the face), coin toss wind-up (one arm up).
  `KingBlowPoses.row_of` picks the row; `KingPoseCard.step` draws it in place of the n38 pose. The
  jab keeps the n38 coil. The slam's strike is held 60 % of its recovery (stuck in the floor = the
  opening). Packer `gtai-art/n39-bossart/pack.py`: the n38 crown-width measure fails when arms
  rise over the crown, so each row's scale is set from its crown width read off the image and
  checked on a contact sheet against the n38 wind-up row.
- Filmed off | on at seed 1 from phase 2 (`take.mjs -- --phase=2 --boss-poses=off|on`): the fights
  are tick for tick the same (hp 87 / Rivet 18 at 1371 ticks both), so the flag is render only.
  What I see: the slam is now unmistakable (a tall goalpost, then folded in half); the crush's T
  and the charge's bull hump read at 48 px/m from any side; the sweep's wind-up is the weakest of
  the new ones (arms to one side is a small change against the cape), its strike (the disc) is
  strong. The slam wind-up first drew 1.6x his standing height: too much, re-packed at 0.88
  (crown 12 % smaller for that row only).
- Meter, King on foot, the six pairs of four filmed blows: mean 0.112 -> 0.331; closest 0.041
  (toss / crush) -> 0.181.
- Tests: `test_king_blow_poses` (5), `test_king_pose_card` still green.

## Cycle 3 (23:05-23:25): Krump's shared cell, Servo's shared start, a parry shows

- Krump. Worst: the jab and the shield charge wind up in the same cocked-fist cell (pair 0.046);
  the cross (phase 2) uses it too; a blow has no recovery pose, he just walks again. One image
  (`gtai-art/n39-bossart-krump`, the n38 suit refs and layout, 5 facing bands x 3 poses, kept at
  first try, packed with the n38 packer and column factors): BRACE (crouched low behind a dropped
  shoulder: the charge), HAMMER (a fist straight up: the cross), SPENT (bent double, the fist stuck
  in the floor: the rest of a jab's, cross's, backhand's or charge's recovery after the held
  blow). `KrumpSuitSheet.cell` picks them under the flag. Meter: pairs 0.347 -> 0.409, closest
  0.027 -> 0.289; jab / charge 0.046 -> 0.412.
- A parry shows on the suit: `BossHurt` (new, `features/bosses/poses/`) reads the stance's last
  perfect parry; for 0.6 s after it the suit is drawn in its STAGGER cell. Before, only the cross
  and the backhand (KrumpReel -> DOWN) staggered him; a parried jab left him walking.
  Checked the other four in code: King (reel row on stagger and DOWN), Torque (reel), Servo
  (thrown back, the choked pad smoking, kneel on DOWN) and Kronk (reels back off the blow, kneels
  on DOWN) already draw it.
- Servo. Worst: the led dash and the vault both tuck the pads (pair 0.108 at tick 9), and every
  tell grows over the whole 0.9 s wind-up (sqrt easing), so at 150 ms a pose has hardly begun.
  Code poses (he is a rig; no image can help): the tell is struck in 12 ticks and held; the
  vault swings both pads back and out and crouches back; the dash leans further in; and the rack
  wings, his biggest shape, now sweep about their roots: back like a dart for the dash, cocked
  forward for the vault and the slam, one wing back with the drawn pad for the swipe, backhand
  and thrust, wound like a pinwheel for the spin. The docked drones ride the wing.
  Meter: pairs 0.252 -> 0.377, closest 0.133 -> 0.261; wind-up against idle 0.237 -> 0.401.
- Filmed off | on at seed 1: Krump and Servo fights are tick for tick the same with the flag on.
  What I see. Krump: the brace is the best new cell (he gets low and you know the charge is
  coming); the hammer reads; the spent cell makes the opening obvious. Servo: the dash's swept
  wings are the clearest change of the night on him; the vault's forward wings read; the thrust's
  single wing is small.
- King again: on the throne each car blow now has his gesture from the same sheet (arm up for
  the volley, the bull for the ram, the T for the shunt, the coil for the spin, the megaphone for
  the running-board swat), and the shrug throws both arms wide when it bursts.

## Cycle 4 (23:25-23:50): Krump's last three blows, Servo's parry, the meter's phases

- The meter over EVERY row of a boss's pools (no probe) showed what the humanduel takes had not
  thrown. Krump: the airstrike and the megaphone both wind up in the bellow cell (pair 0.014), and
  the stomp and the charge have no strike cell at all (he walks through them). Second Krump
  image (11 of 40): POINT (an arm stretched out, calling the strike in), STOMP DOWN (the foot
  driven in, crouched over it), CHARGE (sprinting shoulder first). Wired in `KrumpSuitSheet._own`.
  Filmed: the stomp now lands (the crouch over the planted foot is the frame you see at the
  shockwave) and the charge is a sprint, not a walk cycle sliding on jets.
  Flaw kept for now: POINT points to the picture's right in every facing, so facing the camera or
  away he points sideways, not at the mark. A retry that asks for the arm along his facing is
  running (12 of 40); it replaces the row only if it is right in all five facings.
- Meter bug found and fixed on the way: the idle cells of all phases were shot first on ONE
  fight, so Krump's phase 3 (out of the suit) leaked into the phase 1 cells of the no-probe run
  (every suit blow drew the general on foot). A fresh fight and body view per phase now. The
  probe-mode numbers above were not affected (their idle phases were 0 and 1 only, checked in
  cells.json: every blow reached wind-up, strike and recovery, states 1 2 3).
- Servo, reward body language: a perfect parry slaps both rack wings back (0.8 rad at the parry,
  easing home over 0.6 s, `BossHurt.parry_k`), on top of n38's throw-back and smoking pad.
- King: the shrug's burst shows the T row (filmed: arms wide as the ring goes out).
- Tests: `test_boss_pose_flag` (the umbrella rule: --n39=on switches it on, --boss-poses=off
  wins), Krump acts, Servo parry flop.
- The POINT retry came back right (the arm along his facing in all five bands; stomp and charge
  as before): it replaced the first acts image (kept in masters `art/` as a reject).
- The general on foot (Krump phase 3): the all-rows meter showed sabre_cut / sabre_back at 0.008:
  both cuts wind up with the blade over the right shoulder. One image (13 of 40,
  `gtai-art/n39-bossart-general`, the n38 general refs): WIND_BACK (the blade wrapped back over
  the LEFT shoulder), CUT_BACK (the arm flung out wide) and REEL (knocked back on his heels, both
  arms up, the cap in the air): a turned blow or a broken stance now shows on him too.
  Known flaw: the wide cut is placed off-centre in its cell (the packer shifts a figure that would
  leave the cell), so his body steps about half a metre for that pose.
- Final all-rows meter (fresh fight per phase), wind-up pairs mean / closest, off -> on:
  King 0.192 / 0 -> 0.302 / 0 (the 0 is coin_shot against coin_shot_b, the same cannon shot);
  Servo 0.280 / 0.056 -> 0.388 / 0.133; Krump 0.329 / 0 -> 0.370 / 0 (before the general's sheet:
  the 0 was his two sabre cuts); Kronk 0.463 / 0.082 and Torque 0.592 / 0.390 unchanged (no work
  on them). Reports kept in `docs/night/2026-12-12/n39-bossart/poses/`.

## Cycle 5 (23:50-00:20): Kronk looks broken, King's last gestures, game zoom

- Kronk, reward body language. In code he already dips on a broken stance and reels off a parried
  blow, but on a giant a dip of the same trunk card is a small change and his lamps stay lit. One
  image (14 of 40, `gtai-art/n39-bossart-kronk`, ref: the n37 trunk row): the same five views
  BROKEN (listing 20 degrees, the three lamps out, a shoulder plate hanging from one bolt, the
  chains slack and long, steam off the turret ring). `KronkTrunk.is_broken` (DOWN, the parry's
  long recovery, or a fresh parry) swaps the trunk texture. Cut: a fixed split into fifths clipped
  a plate, so figures are taken by connected islands (the King cutter's) and scaled so the body is
  as wide as the shipped trunk's. Filmed (seed 1, tick ~560): on a broken stance the whole upper
  body sags and goes dark; it is the clearest hurt read of the five.
- King on the throne: the cannon's single shots and the gang's leap get the volley's and the
  swat's gesture (one gesture per family: cannon, ram, shunt, spin, gang).
- Game zoom check (32 px/m, boss camera, zones off, poses on, whole duels of all five filmed;
  mosaics of the lock frame looked at half size): King's throne gestures and the slam read; the
  megaphone is the clearest; Servo's wing shapes separate the dash, the spin and the vault;
  Krump's cells are the biggest and clearest of all.
- Final all-rows meter after the general's sheet: Krump 0.329 -> 0.379, closest 0 -> 0.165, pairs
  under 0.25: 3 -> 0 of 21. King 0.192 -> 0.300, pairs under 0.25: 39 -> 13 of 56 (the 13 left are
  the cannon's three rows against each other, the jab's two hands, the car's spin / volley /
  leap and shunt / ram, and toss / decree at 0.238). Servo 0.280 -> 0.388, under 0.25: 13 -> 2 of 35.
- A test of mine failed to parse (`assert_eq(seen.get(...))`, an untyped Variant): fixed before the
  commit; the unit run that caught it is `build/n39/unit8.txt`.

## Close (00:20-)

- `run_unit.mjs --changed=main`: 305 passed, 0 failed (00:19). `run_scenarios.mjs --changed=main`:
  37 of 37 passed (00:33): no digest moved. Lint 22/22 in the hook of abce4c066.
- The machine sat at 94-100 % CPU from 00:17: every Godot launch waited minutes for the governor.
- Report written (`REPORT.md`); masters indexed in `gtai-masters/n39/bossart/frames.json` (20 files, 174 MB).
- 00:25-00:40, while the scenarios queued: Servo's four drone calls got one shared pose (both
  wings eased back 0.3 rad, the pads spread 1 m wide: "the racks are open"); the wing tables moved
  to `ServoWingPose` so `ServoStrike` stays under the size cap. Meter: Servo pairs 0.388 -> 0.406,
  closest 0.133 -> 0.174, wind-up against idle 0.339 -> 0.383; a call against the nearest rotor
  blow 0.33. Looked at the swarm call's cells off | on: arms wide, wings in a shallow V. Tests 19
  of 19 (Servo and King selects) at 00:37.
- King's pose placement takes its scale factor as a parameter (it was derived by a division that
  would be 0 / 0 for a card not yet placed).
- 00:40-00:46: the worst-ranked phase once more. On the throne King's gesture is drawn 18 %
  bigger from the hem up (`KingBlowPoses.RIDE_GROW`): he rises into it. Filmed from phase 1
  (700 ticks, seed 1): the megaphone, the T and the raised arm now clear the car's roof line.
  Meter: shunt / ram 0.156 -> 0.169, spin / volley 0.112 -> 0.142. Still the weakest phase.
- Final checks on the last code tree (c13e2742e): scenarios `--changed=main` 37 of 37 (00:57);
  unit `--changed=main` 307 passed (00:47); the full unit suite 6806 passed, 3 failed, 4 skipped
  (01:05; the 3 known old-DLL city tests and no others); full lint 22 of 22 (00:50).
- Takes and meter sheets deleted from `build/n39` (1.7 GB -> 0.3 GB); keepers are in masters.
- 01:06-01:12: the parry looks seen in film (they were only unit-tested and seen on DOWN before):
  Krump, Servo and Kronk against the perfect-parry bot (`take.mjs --bot=duel`, 900 ticks, flag on),
  a frame 8 ticks after each blow's window. Where the parry star shows: the suit is in its stagger
  cell, Servo's wings are slapped back into a V, Kronk's trunk is the listing, steaming one. No
  code change. Three stills added to masters (26 files indexed).
- 01:10-01:15: the general's known flaw fixed. His acts sheet re-packed in 420 px cells (the same
  image and scale; `--cw=420`): the wide backhand cut is placed by its torso again, so his body
  no longer steps half a metre for that pose. `KrumpGeneral.draw` takes the cell width from the
  sheet, so no code moved. Test 16 of 16; filmed from phase 3: the cut swings over planted boots.
- 01:14: `run_unit.mjs --changed=main` on the last tree (74a58c509): 307 passed, 0 failed. Done.

# Round 2 (01:25-09:00)

## Cycle r2-1 (01:25-02:20): the five duels under `--n39=on`, and the recoil in the body

- Filmed all five against the perfect-parry bot under `--n39=on` (`take.mjs --bot=duel`, seed 1,
  1200-1500 ticks, in `build/n39/r2/`), cut mosaics round every parry and counter, looked at them.
  What meets in the drawing: unify's stack (a perfect parry is answered by the boss's own reel on
  most blows, the shared knock-down on others), impact's flare, ring, focus lines and 9-tick held
  frame at the contact, the base's 1.9 m parry star. Nothing of mine is drawn at a wrong depth or
  scale next to Rivet's guard pose, and no pose is lost to another lane's code. What hides the
  body at the parry is the base star (it covers Torque whole: he is Rivet's size) and the ring;
  the director already gave the star to the impact lane (0.45 under `--impact`), so no edit here.
  The honest finding is the impact lane's: on the held frame the boss stands in the same cell as
  a tick before. Krump and Servo show their round-1 stagger, Kronk his broken trunk, King his
  n38 reel, Torque nothing but a shake. The answer was round him.
- Seam, verified in code: under the stack a boss that answers a perfect parry himself never
  moves `BossDefence.earned`, and `StanceTally.finished` only fires for the shared finisher. So
  "perfect" is read from unify's `BossDuelState.perfect_age` (one function of mine,
  `BossHurt.perfect_age`: the single definition reaches every body through that line), and
  "the counter-strike landed" has NO word in the duel: `BossHurtMark` watches for the first hit
  on an open boss (a broken stance, or up to 1.5 s after a perfect answer until his next tell).
  Note for unify: a `counter_tick` on BossDuelState would replace that watcher.
- Built (render only, `--boss-poses` / `--n39`): `BossHurt` now has three reads of one length
  on all five (parried 0.6 s; perfect: the recoil; counter: 0.7 s), `BossRecoilPose` turns them
  into one motion scaled by the boss's size and full on the very tick it happens (the tick the
  impact layer holds): the drawn body slides back off the guard and an upright card shears over
  its planted feet; the counter slides further along the blow, shears harder, squashes and
  shudders. Wired into all five: King's pose card (skew about the hem, the legs stay), Krump's
  suit and the general, Kronk's carriage (the trunk leans 70 px, 96 on the counter, and sinks),
  Torque's card (and his chest-open cell for the 0.6 s), Servo's rig (`ServoRecoil`: the pads
  flung back and wide, the head snapped back, wings slapped to 1.25 rad; struck, the whole rig
  twists with the blow, shrinks, the wings whip forward).
- Images 15-18 of 40 (King, kept at first try, packed with round 1's packer at hand-set
  scales): `hurt/recoil` (thrown back, arms in a V, the crown jumped off his head),
  `hurt/struck` (folded double, the crown flying upside down), and the two one-arm jab wind-ups
  (`jab_a` the megaphone's side for `press_jab_b`, `jab_b` the other for `press_jab`): item 3 of
  the round-1 ranking, the two hands were one shape.
- Filmed King on foot (`--phase=2 --n39=on`, duel bot): on the held frame he is leaning back
  off Rivet with his crown in the air over the impact flare, then folds with the crown spinning
  when the counter lands. It reads at 48 px/m through the ring and the lines.
- Krump (image 19 of 40, kept at first try, the n38 packer; two touching figures parted by a
  keyed 3 px gap first): a reels sheet. RECOIL (thrown back on his heels, both arms flung wide),
  STRUCK (folded over the belly on one knee), GUARD (covered up behind crossed forearms: shown
  for 14 ticks between blows when a hit glances off unify's brace, never through a tell).
  Filmed: the perfect parry on the jab throws the whole suit open; the frame after the counter
  he is on his knee. The clearest of the five.
- First pass shear (0.24 + 0.32, added) smeared the 8 m suit into a parallelogram: now 0.16 /
  0.22, the stronger wins, a gain per boss (Krump 1, King 1.5, Torque 2). The slide has a floor
  in metres: Torque is Rivet's size and a share of his radius was nothing.
- Servo filmed: the wings fold to a dart and the pads fly wide at the parry, the rig twists and
  shrinks at the counter. Kronk filmed: the dark trunk leans 70 px off Rivet, over the legs.
  Torque filmed and NOT judged: the base's parry star covers all of him for 16 ticks; his recoil
  can only be seen once the impact lane's small star is in. He has no recoil cell of his own.
- Lint found what the pose tests could not: the King sheet at 13 rows was 5460 px tall (AST-05,
  4096). Round 2's rows moved to a second sheet (`king_bust_blows_b.png`), the round-1 sheet is
  byte for byte the committed one.

## Cycle r2-2 (02:00-02:20): the throne phase

- Worst thing (round 1's own ranking): on the car a shunt, a ram, a spin and a volley are one
  outline with a small gesture on top. Verified in code: the gang riders are part rigs that
  `KingRigs` only places (no clip, no pose), so the swat, their own blow, was told by nobody; and
  the car has one spring (`KingCarSway`, 7 px at most) fed by the drive only.
- Built: `KingCarLean` adds a lean per blow family to that spring's output, struck in 12 ticks
  and held: ram back (and it trembles, and the tail pipes smoke), shunt nose down with a hop of
  the whole car, spin side to side then out of the turn, cannon back off its aim, the gang's
  blow toward Rivet. `KingRiderTells` poses the four riders: duck (ram, cannon), hands up
  (shunt), the two on the boards hang out and the pushers step back (spin), the swat's swing on
  the row's own timing, a deep crouch before the leap.
- Filmed twice at the same seed against the round's first take (the fight is tick for tick the
  same). First pass (14-16 px, riders 0.55 m): the spin changed, the rest could not be seen
  under King's bust. Second pass (20-24 px, riders 0.9-1.0 m): the spin is unmistakable (the
  gang scatters off the car), the volley pushes the whole body back off the barrel and the gang
  ducks, the shunt bounces. The swat is still mostly King's megaphone: the rider who swings is
  behind his card from most sides. Riders are small at 32 px/m; the car carries the read.

## Cycle r2-3 (02:15-02:50): the rest of the ranking, and the meter at three ticks

- The meter (item 5): `pose_meter` now samples the wind-up at ticks 9 and 18 and at its last
  tick; `poses.mjs` reports every pair at each and by its BEST tick (a pair is told apart when
  it differs at some moment the player sees), `pair_floor` and the count under 0.25. The single
  tick 9 hid what moves: Servo's swipe against the vault is 0.30 at tick 9 and 0.44 at the lock.
  `tools/bossart/floor.mjs` + `floors.json`: a floor per boss (the measured least pair minus
  0.03) and the pairs allowed under 0.25; `--run` measures the five first. It needs a window
  and ten minutes, so it is a tool with tests, not a lint check; one line in the evidence
  runner (the tooling lane's file) when the director wants it gated.
- What the meter itself taught: for King's swat, shots and leap its car stands still (the drive
  is off when the meter mounts him), and `KingCarLean` was only applied while the car rolled.
  The lean now applies whenever he rides. Honest note: the round-1 throne numbers and this
  round's are measured on a parked car for those rows.
- Servo's calls (ranking item 2): each call has its own wings and pads (`ServoWingPose`): the
  swarm a shallow V with the pads wide, the carpet run banked (left wing far back, right cocked
  forward, right pad out along the run), the dive both wings forward and the pads together, the
  spit folded back with the pads out ahead like a barrel. Carpet against spit 0.235 -> off the
  list; Servo has no pair under 0.25 at any tick; closest facing 0.174 -> 0.261.
- King (ranking items 1 and 3): the wide volley is no longer a single shot (both arms straight
  up where a shot raises one, a full kick of the car against half, the gang ducks only for the
  volley): shot against volley 0 -> 0.23. The coin toss got a new row (image 24, the round-1
  row is in masters `art/` as replaced): a javelin thrower at full draw, one long diagonal with
  the cape a flag. It is also the shot's gesture on the throne.
- Kronk (ranking item 4; images 20-23, all four kept at first try, cut with `cut_row.py` at the
  ref row's scale x 0.93 into the shipped 320 px cells): a trunk per blow family. REACH (pitched
  forward behind a leading shoulder), REAR (stretched tall, both shoulder plates raised like
  peaks), WIND (wound round and leaning, the cloth streaming), BRACE (squat, hunched). The jab
  coils low (brace) and lunges (reach); the pull throws the magnet out (reach) and hauls
  (brace); the slams and the stomp rear up and drop; the sweep and the backhand wind.
  Meter: pairs 0.463 -> 0.523, the worst facing of any pair 0.082 -> 0.214, jab against pull
  0.313 -> 0.454.
- Torque (ranking's last item; images 25-27): his kicks were drawn with the forearms only (the
  n38 x-tells art brief). Generated from his OWN attack cells as edit references, so the robot
  is the sheet's: per facing a RECOIL (arms flung up in an X), a SPIN KICK (one long straight
  shin), a DIVING KICK (arms over his head, one hoof pointed at the floor) and a STRUCK (folded,
  the pack the highest point). `TorqueActs` draws a cell in place of an attack cell (the same
  grid, so the attack sheet's foot point holds). The brief's third row (the spin BEFORE the
  plant) was left: the n38 code wind already shows the pack and measures 0.59.
- His own defence reads too: `BossHurt.guarding` (unify's brace up and a hit just glanced, 14
  ticks, never through a tell): Krump covers up (GUARD cell), Kronk hunches (the brace trunk),
  Torque's tuck comes up, Servo's racks swing forward. King has no cell for it (his answer to a
  stream is the shrug).
- Filmed (02:39-02:45, duel bot, `--n39=on`). Torque: the spin now has a leg in every frame
  of the whirl, and the parried jab throws his arms up in an X that stands out over the base
  star. Kronk against the round's first take, same ticks: the trunk winds for the sweep, rears
  into a tall goblet for the slam and drops squat as it lands, hunches for the jab and lunges.
  It is the biggest change to how he moves since his legs.
- Images 28-29: King's guard row (covered up behind crossed arms, a closed mound; the first
  pack at 0.42 drew him a third small, 0.54 matches the crown) and the general's reels (STRUCK,
  KNEEL for a broken stance after the first 20 ticks of the reel, COVER for the brace).
- On the throne a turned blow now shows too: King's recoil and struck rows in his seat, the
  whole car rocked 20 px off Rivet, the gang's hands up.

## Cycle r2-4 (02:55-03:25): the throne again, the leap, keepers, and a reverted idea

- The meter's cells showed two things. (1) The lean constants are px on the 48 px/m ink
  canvas, not 32: my 20-24 px was 10-16 px at game zoom. Now 22-36 (the ram 0.75 m of roof
  travel on a 1.45 m body); filmed against the round's first take, the volley, the spin and
  the shunt's nose-down pitch are plain. (2) The gang's leap never showed the megaphone row
  round 1 gave it: the row has no shape, and `KingPoseCard._riding` hid the pose card for a
  shapeless row. Fixed (81b9b6759) with a test that names the row.
- Keepers cut: same-tick pairs (the round's first take against the last, both under
  `--n39=on`: only the poses differ) and `--n39=off` | `--n39=on` reels aligned on the event
  (the fights differ, the blows are the same). A still of one tick, Krump's parried jab over
  King's parried swat, is the one picture of the round.
- Game zoom (32 px/m, the boss camera, `humanduel`, all five filmed under `--n39=on`): King's
  gestures carry across half the street (the volley's two arms, the megaphone, the crown in
  the air); Krump's cells are big and clear, but when he stands at the arena's top wall his
  dome is under the HUD bar (a camera matter, also Kronk's).
- REVERTED: a "lock catch" (the body dips 8 % for 8 ticks when the aim plants, read from
  `BossFight.locked`). Filmed on Krump against the take before: the frames are identical. A
  trace line showed why: his stomp locks at tick 1 and the charge at tick 0. Under the stack
  every boss owns his tell; the three with a lock inside it already show it (King's coil,
  Servo's visor, Torque's pose). No uniform moment exists, so nothing to draw. Code restored.

## Cycle r2-5 (03:20-03:50): is the guard ever seen, and Torque's flinch

- The guard poses had only been unit-tested. Filmed all five against the hit-stream bot
  (`hug`) with a trace line in `BossHurt.guarding`: it never fired, on any boss, in 13 s each.
  unify's report says why (the brace never builds on the hugger). Against the pressing bot
  (`press`) the trace on Torque showed the brace up in all four states with a glance every
  3-9 ticks, and my rule ("between blows only") threw away the recovery, where a braced boss's
  spent pose reads as an opening that is not one. Rule now: between blows and through a
  recovery, never a tell or a live blow. Filmed: Kronk sits hunched in the brace trunk beside
  unify's shield icon and still rears up for his slam; King is a closed mound with the crown
  low between his blows; Torque holds his tuck. **Not seen in film:** Krump's GUARD cell and
  the general's COVER: in 40 s of pressing his brace never came up (unify: once in 100 s).
- Torque's flinch (image 30). In the pressing takes he flickered between two robots: his hit
  sheet was drawn (n37) as a paler, thinner machine than his attack sheet. Regenerated from his
  own attack cells; it lives in `art/p70/n39/` and `TorqueWardrobe` wears it only under the
  flag (the file name is kept, so the cast's anchors hold; flag off the shipped sheet). First
  cut drew him a tenth bigger than he walks: 0.9. A changed png needs an import before a take
  (the first re-film showed the old cut): `run_unit --select` does it.
- Kronk's recoil and struck trunks (images 31-32, kept at first try, `cut_row.py`): he was the
  one painted body with a single hurt look for all three reads. RECOIL: flung back, both
  shoulder plates flown up like wings, the lamps blown white. STRUCK: caved in and folded
  forward, the turret ring knocked off-centre, lamps out, rivets in the air. They win over
  the broken trunk, which stays for a plain parry and a broken stance.
- Torque's third brief row (image 33, one image for all five facings, a fifth row of the acts
  sheet): the spin BEFORE the plant, a crane stance on one loaded leg with the other knee out
  and both elbows tucked. The n38 code pressed the wind to 0.76 of his height, which flattened
  the new cell (filmed); under the flag it is 0.93. In the meter's clean cells the wind is now
  a compact coil, the one tell of his that shows no arm.
- Final meter on the last tree, all five, three ticks (`poses/r2/`): King 0.340 at tick 9
  (0.416 by the best tick, 5 of 56 under 0.25, least pair 0.20), Servo 0.411, Krump 0.379,
  Kronk 0.523, Torque 0.618. `floors.json` tightened to it; `floor.mjs` passes all five.
- Later phases filmed with a strip per blow (Krump 2, Servo 3, Kronk 2, Torque 2 and 3,
  `humanduel`, `--n39=on`): every row draws, nothing broken. Servo's dive and carpet calls did
  not come up in those takes: their looks are tested and metered, not filmed.

## Cycle r2-6 (04:15-04:40): the swat gets a weapon

- The worst thing left by my own measure: the swat, King's weakest tell (0.18 against the idle
  car), thrown by riders too small to read. A generated rider pose is not possible tonight
  (the gang's card is a head; their bodies are part rigs). But `KingAccents` already draws the
  gang's gold chains in code, so the weapon can be code too: each rider on the boards whirls
  his chain over his head through the tell (a loop growing from 1 to 3 m across, an ink rim)
  and lashes it out round the car on the blow (`KingRiderTells`, now a node under `KingRigs`).
  First pass invisible (I gave `lift_px` pixels, it takes metres: drawn 90 m up); second pass a
  4 px gold line on a gold car; third pass 7 px pale gold with a 5 px ink rim and a weight on
  the end: two growing loops beside the car, plain in the frames. It is an FX on the body, in
  the air, never a shape on the floor.

## Cycle r2-7 (04:27-04:45): King's missing strikes; flag combinations; the full lint

- Images 34-36 (King, kept at first try): strike rows for the three blows that still threw the
  one n38 lunge. The crush CLAPS (both arms together ahead, a narrow wedge after the T), the
  charge is a COMET (crown leading, the cape a tail twice his length; packed with `fit` so the
  tail is never clipped: the figure gives way along his facing), the coin toss RELEASES (the
  javelin's diagonal tipped the other way). The generator painted coins beside the release;
  they were keyed out as small islands (the game throws its own, and they dragged the hem
  anchor). Filmed on foot: wind-up and release read as one throw; the clap lines up with the
  code-drawn plates on their pistons.
- Smoke runs, 300 ticks each, script errors 0 in all four: `--n39=on --boss-poses=off` (King,
  Torque), `--n39=off` (Kronk), `--n39=off --boss-poses=on` (Krump).
- Full lint under the governor's env: 21 of 22. The one failure is `tools/lib/snapshot.test.mjs`
  (the tooling lane's): 5 of its 8 tests fail when `GTAI_SNAPSHOT_KEEP_MIN=15` is inherited
  from the governor env, 8 of 8 pass without it. Not this lane's; noted for the tooling lane.

# Round 3 (Opus, finish)

## Start (13:03)

- Tree clean at `ed0e7877e`; no uncommitted step to finish or revert. The cut-off session's last
  words ("the Kronk trunk code, and look at the new King toss") were cycle r2-3's work, which
  landed (30bc116f6, 3e2511edb, ed0e7877e). Checked on disk: every image the generator made
  tonight (`gtai-art/n39-bossart*/out/`, 36 generated plus two derived cuts) is in a committed
  sheet; none is generated and unwired. Images: 36 of 40.
- Round 2's list against the journal: 1 (five duels under `--n39=on`) r2-1; 2 (one 0.6 s
  parried read, recoil and counter poses on every boss) r2-1, r2-3, r2-5; 3 (the throne) r2-2,
  r2-4, r2-6; 4 (King's jabs, toss / decree, Kronk's trunks, Torque's three rows, Servo's calls)
  r2-1, r2-3, r2-5, r2-7; 5 (meter at three ticks, floors) r2-3, r2-5 as a tool, not a lint
  check. Open: the swat was never re-measured after the chains; REPORT has a placeholder for
  the close status. Round 3: re-measure King, film the five under `--n39=on`, fix the single
  worst thing, close.

## Cycle r3-1 (13:05-13:50): filmed the five under `--n39=on`; the swat

- King meter re-run on the last tree (`build/n39/r3/poses_king`): swat against the idle car
  0.178, unchanged by round 2's chains. The meter's cells show why: the chains are thin loops
  lying over the car, and an outline measure counts a loop's stroke, not its area.
- Filmed all five, `humanduel` (a person-like bot), seed 3, 1500 ticks, `--n39=on`, a strip per
  take (`build/n39/r3/strip_*.png`), looked at every row. Krump, Servo and Kronk: every tell and
  reel draws, nothing hidden or broken. Torque goes pale in contact cells: traced in the probe,
  the redrawn hit sheet is the one worn (33 ticks, `art/p70/n39/`); the paleness is a contact
  flash on BOTH fighters (Rivet whitens with him), the impact layer's, not a sheet. Kronk's rust
  and Rivet's brown run together in a clinch (colour of Rivet / the look pass, not mine).
- The worst thing found, King: the board riders are shaken off as the car wears (`KingBeats.
  rider_on`, 35 % and 70 %), and the swat keeps coming. With both gone it had NO body: no rider,
  no chain, only King's megaphone row, which is also the decree's. In this take that was three
  of five swats.
- Built (render only, flag): (1) the whirl is a blur: a pale gold band round the inside of the
  loop and two fading trails behind the weight, from 0.9 m radius as it sets (was 0.5), 2.2 m up
  (was 1.9). First pass filled the whole disc: the far rider's disc lay over King's robe as a
  muddy smear; a band with a clear centre reads as a spinning chain. (2) `king_swings`: when no
  rider on the boards swings, King whirls his own chain from the throne, 1.5 m out on Rivet's
  side, a quarter bigger, at shoulder height, and lashes it round on the blow. First pass at
  0.9 m out sat on his belt like a ring; at 1.5 m it overhangs the street and Rivet's head.
- Filmed against the take before at the same seed (render only: positions and states equal on
  all 1382 ticks): the first swat's tell shows two spinning rings from tick 9 where there were
  thin lines; the stripped car's swats show King's chain whirling out at Rivet where there was
  nothing. Meter after: swat against idle 0.18 (the blur is translucent; outlines cannot see
  it). King's floor holds (least pair 0.20).
- Keepers: `r3_n39_on_king_swat_whirl_blur_and_king_swings_it_himself_before_LEFT_after_RIGHT_third_speed.mp4`
  and two same-tick stills. `king_rigs.gd` was 201 lines with the hook: the header doc rewrapped
  to 200 rather than a debt line.

## Close (r3)

- Lint 22 of 22; `run_unit --changed=main` 7052 passed, 0 failed, 2 skipped;
  `run_scenarios --changed=main` 63 of 63. REPORT.md rewritten for rounds 1-3, `frames.json`
  with round 3's clip and two stills near the top. Nothing of mine running; scratch takes in
  `build/n39/r3/` removed after the keepers were cut.

# Round 4 (verdict)

## Start (18:10)

- Tree clean at `79fecb14a` (int-n39). Approved calls for this lane were all "keep" (the crown,
  the throw, the cover-up, the hop, King's own chain): nothing of those changes.
- Round 4 list: (1) Torque's reel and stumble keyed on `BossDuelState.parried_age` / `opened`
  (unify builds a longer reel in parallel; keyed on `opened` it keeps showing when that lands),
  read over the parry effects with `--impact`'s small star; (2) King on the throne: the swat vs
  idle 0.18 and the shot vs leap 0.20; (3) Krump's general small under contact effects; (4)
  Kronk's head under the HUD bar. Images: 8 for round 4.

## Cycle r4-1 (18:10-): Torque's reel and stumble; the throne's swat and leap; the general

- Filmed Torque under `--n39=on --stance=on --warm-kills=on` (`take.mjs`, `duel` seed 1 and
  `humanduel` seed 3). Every perfect parry is countered 4-7 ticks later by both bots, so the
  RECOIL cell (arms flung up in an X) shows 4-7 ticks and STRUCK takes the rest; the duel holds
  him `opened` 39-56 ticks. The impact lane's star under `--impact` is the small one now: on the
  held frames his recoil (both arms, head and shoulders) stands clear above the white flare.
  What covers him is the souls' teal rings during the counter (ghosts lane, not mine).
- Found while reading the probe: the counter's STRUCK cell and the LOW row ran 42 ticks
  whatever the fight did, so twice in the `humanduel` take they stood over the first 6-8 ticks
  of his NEXT tell (states 0 -> 1 at ticks 965, 1115). The doctrine says a tell is never hidden.
- Built: images 1-3 of 8 (gtai-art/n39-bossart-r4-torque, one row of five facings each, edited
  from his own recovery cells; all three kept at first try): REEL_A (back on one leg, one gun
  up, one low behind, a long diagonal), REEL_B (sagging low and wide, knock-kneed, guns
  dangling to the floor), STUMBLE (a half step back, both guns swung out to one side, the chest
  open). Acts sheet 5 -> 8 rows (1900 x 2816). `TorqueActs.hurt_act`: through a tell or a blow
  nothing; counter STRUCK for 24 ticks; a perfect parry RECOIL for 12; then while the duel
  holds him open (`BossHurt.opened_age`, from `BossDuelState.opened`) or the counter is still
  on, the reel's two beats of 9 ticks; a plain parry (`BossHurt.turned_age`, from
  `BossDuelState.parried_age`) the stumble. Keyed on `opened`, not a length: unify's longer
  reel shows to its end.
- King on the throne: the swat's car now slews broadside (`KingCarLean.slew`, one hook in
  `KingBeats.car_dir`: up to 0.6 rad toward the heading that puts the boards' side on Rivet,
  struck in 12 ticks, home in the recovery). Meter: swat vs idle 0.18 -> 0.295. The leap gets
  the charge's comet row on the throne (`RIDE_ROW`), so it no longer shares King's bellow with
  the swat nor his raised arm's outline with a shot, and the car SINKS on its springs under
  the crouching gang (20 px, springs up as they go). Meter, shot vs leap: 0.183 -> 0.215 (the
  comet) -> 0.236 (the sink; 0.249 at its best tick; least facing 0.144, an away facing where
  the comet's cape is short). Swat vs idle 0.295. Pairs under 0.25 by best tick: 5 of 56 (the
  same shot twice, the shot / volley pair twice, and the shot / leap now 0.249).
- The general: `KrumpGeneral.hurt_row` (a turned blow or an `opened` hold is REEL; the
  counter's STRUCK and a broken stance win; never over a tell) and a 4 px brush-ink rim round
  his REEL, STRUCK, KNEEL and COVER cells so the man of Rivet's size stands out of the white
  contact flare (film pending).
- Torque filmed after, same seed (render only: the probe's ticks, states and positions match
  the base take), then again boss-centred at 48 px/m with `--boss-poses` off | on under
  `--n39=on`. What shows: on the held frame his RECOIL X stands over the small star where the
  base has the low cell; after the counter's fold he sprawls in REEL_B and leans in REEL_A
  where the base stood in an attack cell; the plain parry's stumble swings both guns off to
  one side; and at the tell after a counter his tell cell shows (the base had him folded).
  Honest: at this zoom Rivet stands in front of him in most contact frames (they are the same
  size and the camera looks down Rivet's back), so a good part of every reel is behind Rivet.
  The images are right; the framing of a clinch is the limit.
- Debt: the round-4 car test pushed `test_king_car_lean.gd` past 200 lines: moved to its own
  file (`test_king_car_slew.gd`), no debt line.
- The general filmed at game zoom (32 px/m, boss-centred, `humanduel` seed 3, `--phase=3`,
  `--n39=on`, poses off | on; render only, same ticks). One perfect parry in the take (tick
  525) and its counter. Off: a small green man under the flare. On: thrown back in his REEL
  inside a dark ink rim, then folded in STRUCK; the rim keeps his outline whole against the
  white flare and the souls' teal rings (still partly behind Rivet: same size, same clinch).
  No broken stance came up in the take, so the KNEEL's rim is seen only in tests. Scale left
  alone: a body that grows when hit reads as a size change, not a reel (DECISION below).
- King filmed on the throne (`humanduel` seed 3, 1500 ticks, the boss camera, `--n39=on`,
  poses off | on; same ticks). Three swats, two cannon shots, no leap in this take. Each swat:
  the car swings from square to a steep diagonal across the street as the chains start to
  whirl, so the tell has a body the size of the car from its first ticks; it slides home in
  the recovery. At speed it reads as the driver throwing the car into a drift. The leap's
  comet and sink are seen in the meter cells only (`poses/r4/`), not in a take.
- `tools/bossart/floors.json`: King's floor 0.17 -> 0.20 (least pair now 0.23, the shot /
  volley; the margin of 0.03 as before). `floor.mjs` passes.
- Kronk's head under the HUD bar (item 4): NOT reproduced on today's tree. Three takes looked at
  with a strip of the screen's top 200-260 px every 30 frames: the boss camera phase 1, and the
  owner's desktop arena (no boss camera: desktop's device row has `boss_cam` false, so the view
  follows Rivet) phase 1 and phase 2, 1500 ticks each, `humanduel` seed 3, `--n39=on`. His head
  never enters the bar's band; the closest is his crane arm's tip at the start of phase 2,
  about 10 px under it. Kronk keeps `headroom_m` 6.5 m below the floor's far edge and the boss
  camera holds `drawn_h_m` 8 m under the bar (`BossCam.hold_top`). The round-2 note came from
  Krump's suit standing at the top wall. No code change. If it comes back, the owners are
  unify (`features/bosses/boss_cam.gd`, `boss_body.json`'s `drawn_h_m`, `kronk_tuning.gd`'s
  `headroom_m`); this lane draws inside the height those give.

## Close (r4)

- Lint 23 of 23 (commit hook, full); `run_unit --changed=int-n39` 190 passed, 0 failed;
  `run_scenarios --changed=int-n39` 71 of 71. REPORT.md has a `## Round 4` section; round-4
  takes at the top of `frames.json`. Scratch takes in `build/n39/r4/` deleted; nothing running.

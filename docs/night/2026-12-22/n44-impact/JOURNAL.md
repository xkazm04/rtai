# n44 impact: journal

## 09:55 Design note

Seen in the running game (night 43 as launched normally):
1. Two policemen under Tonnage's press stand upright in their own blood until the bodies fade (gauntlet seed 1,
   wave 2, tick 2170; arena `--bot=ghosts`, both slams). The men the ring throws lie flat beside them.
2. A city car knocks Rivet over and he gets up as if nothing had happened: no health, no hurt edge, no sound.
3. The thrown man of the claw finisher lands at another enemy's feet and that enemy does not notice.
4. A parked sedan stands on the roof edge south of a downtown alley.

**Prediction.** Crushed men will be the plainest gain (visible in one still). A car hit will cost 15 to 40 of
100 health at city speeds, so two hits in a row can kill. The knock-over will be felt less than the drawing
suggests: with one man in reach, once in a few finishers. The roof car will turn out to be a drawing fault, not a
placement fault. How to tell: stills on the same seed and tick; health before and after a hit; the number of
men staggered per finisher over several seeds; a count of roof overlaps over many seeds.

## 10:12 Item 1, crushed enemies fall

- Cause: `KillCrushFx` widened the whole standing card (1.28 x 1.5). Right for a body seen straight down, wrong
  for a figure drawn upright.
- Now: under a card view his body copy carries his own fall sheet (`KillFallCells`), turned away from the press
  head, and goes down in 5 ticks, starting on the kill's own tick (the press covers him then). He lies pressed:
  8 % wider, 10 % lower, darkened as before. The straight-down view keeps the old spread.
- Robots in the street (`FinaleCue` family `crush`): flat on their own fall sheet; a bolted sentry keeps its own.
- Seen: gauntlet seed 1, tick 2170, off against on: two upright men -> two men flat, feet at the crater.
- `test_kill_crush_fall` (5), lint 23 of 23.

## 10:21 Item 2, a car hit costs health

- `RivetBody._knocked` had worked out the price since n9 and only put it in an event. `CarKnock.take` now takes it
  once, on the stage's tick after the city's, through `CombatArena.damage`; the stick is dead while he lies.
- View: `RivetKnockFeed` gives the stage's figure the knock-down strip the city figure already had (n43 hunt: "he
  slides on his feet"), and plays the crash. The hurt edge and the camera kick come with the damage.
- Found while testing: he never repaired afterwards. `holds_repair` waited for any officer who saw him, wanted or
  not. Now only while wanted.
- `dev/n40_roam/car_hits.tscn`: a car at 14 m/s from 11 m brakes to 10 and costs 18.7; five hits leave 6.3, the
  sixth kills; he wakes at home at full health after 59 ticks, with "Run down in traffic."; the next hit costs
  18.7 again. At 12 m/s without braking: 23.8.

## 10:50 Item 3, a thrown man knocks others off balance

- The hold was a picture: the view chose the landing spot and the moment of letting go. `ClawThrow`
  (`combat/duel/`, stepped by `Duel`, hashed) now decides both; `ClawHold` and `FinaleHold` read it. Same clock as
  before: overhead at 11 ticks, let go at 16 or at once for a new swing, a shot, a roll or a hit taken, down 13 later.
- He turns with Rivet until the release and goes to the nearest enemy still standing (a kneeling one only when
  nobody stands). Whoever the body passes or lands beside is held as a parried foe is (`foe_hold_ticks`, 24), his
  blow, burst and squad turn dropped, and shoved through `FightShove` with his own weight. No health, no stance.
- War machine, warden and turret do not reel. Only in the street's regular waves: nowhere else is a dead man held.
- Rival, same seeds 1 to 5, average duelling bot, waves 1 to 8: the target fixed at the kill (the old picture's way)
  met somebody in 6 of 46 throws; followed until the release, 16 of 48. In the rest nobody stood in front of him.
- Unit: `test_claw_throw` (4). `claw_yard` off and on, same case: he leaves the claw toward the next one and the burst
  is on that body as it lands. The yard's extras are held still, so the reel itself does not show there.

## 11:30 Item 4, the parked car on a roof

- Cause: the car stood on the alley's ground, flush to the house south of it. Under the tilt that house's roof is
  drawn over the strip along its wall (2.2 m for a 12 m house, the car is 2.15 m wide) and parked cars are drawn over
  roofs. `OpeningPainter` put every second alley prop on that wall.
- Fix: an alley car always goes to the north wall. `GENERATOR_VERSION` 40, re-baked, hashes in
  `city_chunks.sha256`. No flag: the bake is one map for everybody. Other alley props keep both walls.
- `test_city_cars_off_roofs`: 24 seeds, 775 parked cars: 26 under a drawn roof before, 0 after. Parity gate: bit for
  bit over 1200 steps, planted mutation caught.
- Seen on seed 1, same tick and camera: the burnt wreck is off the roof and stands in the alley.
- Rival, not built: hide the car behind the roof in the drawing. It would leave a solid car nobody can see.

## 12:10 Gates

- Item 3 in a real wave (gauntlet seed 1, wave 4, tick 3930 on, off against on): before, the body lands at the feet
  of the gunner by the kerb and he goes on aiming; now the burst is on him, he bends, and Rivet's next blow finds him.
- Unit `--changed=int-n44`: 4363 passed, 0 failed, 3 skipped. Scenarios `--changed=int-n44`: 60 of 60, flag off.
- Every line the scenarios print (digests, deaths, ticks) equals the integration tree's own run of 11:19, but for
  temp paths and timings: the new map moved no digest either, only the 256 chunk hashes.

## 13:41 Flag on, and is it harder

- Gauntlet seeds 1 to 20, waves 1 to 5, novice duelling bot, off and on: 14 deaths against 13, damage taken 3373
  against 3281, 44 of 168 throws met somebody.
- First flag-on pass void: the row was only `default: on`, which an `experiment` row ignores. Again with `kind: arm`
  and a control (a car costs 18.7 with no flag given): 22 of 22 pass, none moved. No scenario has traffic round
  a stage or a gauntlet wave, so this shows no side effect, not that the new rules are right.

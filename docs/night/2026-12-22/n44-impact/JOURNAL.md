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

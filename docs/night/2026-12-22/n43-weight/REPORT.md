# n43 weight: bosses and street machines carry their weight between drawings

Lane `weight`, branch `n43-weight`, base 968a9623c, flag `--weight-n43` (render only, off by default,
on with `--n43=on`, an explicit off wins). No drawing was generated.

## Against main

- On main a perfect parry puts the King, Torque or Krump into the finished recoil in one tick, and
  from there he slides back towards Rivet. Now he is caught off balance on the held frame, his feet
  are carried back about 0.75 m, a heel catches, he hangs there and then steps home.
- Between two drawings the limbs start from where they were and springs with the body's own mass
  pull them home, so recoveries and returns to the stand are travelled and not cut to.
- The robot thug's claw comes round from behind his back in a path. The winch, lobber, snapper,
  pouncer, door carrier and pile driver draw back during the tell and tip over their feet when they
  stop short. Every tell and every blow keeps its tick.

## Prediction: held in part

"The largest change of outline in one tick falls to half or less." True for the King's way into the
tell and back to the stand. Not true for any strike, parry or recovery, nor for Krump and Torque.
A strike's drawing has to change on its tick, so there the gain is next to nothing (Torque's is a
little worse).

## See it

`node tools/dev/run.mjs arena --windowed --boss=king --phase=3 --bot=boss --seed=3 --weight-n43=on`
(the first perfect parry comes after about four seconds; `=off` for main).

## What landed

- a3f138f22, 1c9f13fdd: limbs carried from one drawing to the next on the three bosses and the
  street machines, the marks table and the travel lab. The first of the two does not parse; the
  second repairs it.
- 2150261a0: the thug's claw comes round in a path.
- df85358cd: the door carrier and the pile driver.
- 42dd0cf39: machines draw back while they hold the tell.
- 20e39deca: a parried boss is thrown on the next tick.
- 7fcded600: a machine that stops short tips over its feet.
- 6e1d36767: bosses give away less of the blow before it lands.
- 547f5d9cd: the King is no longer drawn twice; Krump's suit is thrown by a parry.
- 099c47311: a dead machine is drawn as painted.
- 20fed9252: the throw (`features/bosses/poses/boss_throw.gd`), after the director found the King's
  first version too small to notice.
- e8501b92f: the King's press plates go with him.
- the last commit: the set-out before a blow halved, this report.

Lost: carrying the whole card as one stiff piece (King's strike 0.373 against 0.320 offline: a fist
that crosses the body still jumps), and free limbs with no stiff piece (tears the drawing).
Taken back: a set-out of half the way, then 0.3 (wind-ups grew alike); a shear for the King's lean
(it stretched his crown), now a stiff turn.

## Measured

Largest change of outline in one tick, mean / worst over all blows, facings 0 and 2, main then lane
(`node tools/bossart/travel.mjs --boss=<id> --facings=0,2`; the King on five blows):

| | King | Krump | Torque |
|---|---|---|---|
| into the tell | 0.299 / 0.401, 0.113 / 0.197 | see below | see below |
| strike | 0.426 / 0.586, 0.413 / 0.564 | 0.330 / 0.574, 0.319 / 0.570 | 0.397 / 0.758, 0.405 / 0.669 |
| into the recovery | 0.334 / 0.571, 0.246 / 0.412 | 0.366 / 0.798, 0.245 / 0.762 | 0.414 / 0.800, 0.285 / 0.591 |
| back to the stand | 0.289 / 0.381, 0.127 / 0.153 | 0.329 / 0.578, 0.283 / 0.451 | 0.530 / 0.614, 0.377 / 0.530 |
| a parry | 0.483 / 0.608, 0.415 / 0.586 | 0.551 / 0.830, 0.506 / 0.762 | 0.705 / 0.880, 0.665 / 0.801 |

For Krump and Torque the lab's first picture is one tick after the tell begins, so main's jump into
it is missed and that row would mislead.

Street machines, acting lab, mean of the six largest changes, main then lane: thug 0.572, 0.467; door
0.432, 0.349; winch 0.390, 0.312; lobber 0.485, 0.470; snapper 0.640, 0.535; pouncer 0.592, 0.535.
The strike is on frame 76 in both. Measured before the parry work, which does not touch them.

Wind-ups told apart (1 = nothing shared), pairs under 0.25, main then lane. Last tick: King 1, 1;
Krump 0, 1; Torque 4, 3. Tick 9: King 2, 3; Krump 1, 5; Torque 0, 0. So early in a tell a few pairs
are slightly closer than on main (the closest Krump pair 0.243, now 0.227).

Fights, seed 3, off against on: place, state, health, attack and facing identical over 824 ticks
(King, phase 3), 440 (Krump) and 428 (Torque). Pile driver with the whole night on: 17 of 17 beats
on the same tick.

## Gates

- `run_unit.mjs --changed=int-n43`: 445 passed, 0 failed (4 allowlisted leak scripts).
- `run_scenarios.mjs --changed=int-n43`: 5 passed, no digest moved. The flag row stays `sim: false`.
- `lint.mjs`: all 23 checks pass, with the accepted debt lines below.
- Hunt rounds 1 to 4: nothing for this lane. Round 4 had the throw in it (20fed9252), with bosses.
  Round 5 was still running when this was written. The hunt judges play, not looks.

Shared edits: `features/combat/squad/foe_cast_view.gd`, one line that attaches the street pass and
does nothing with the flag off. Debt lines signed: 7, for the travel lab (`dev/boss_poses`) and
three files a line or two over the soft size cap.

## Clips

In `gtai-masters/n43/weight/`, listed in `frames.json`. The bot counters within a few ticks of the
parry, so part of the throw in the parry clips is the counter's. They were filmed before the last
change (set-out halved), which only touches the three ticks before a blow.

## Calls for the owner

- Is the throw the right size? A perfect parry now moves the drawn boss about 0.75 m (1.1 m at most
  with the counter) from where the fight has him, against 0.5 and 0.75 m on main. Recommendation:
  keep it. If counters ever look as if they miss, bring it down to 0.6 m (`BossThrow.SHOVE_MIN_M`).

## Still weak

- Strikes still change drawing in one tick. More would need drawn in-betweens or a moved tick.
- The pile driver hardly shows the lane: the burst hides his stomp.
- The King on his throne-car (phases 1 and 2) is thrown in his seat, not off it; not filmed with
  the new throw.
- The throw was filmed on one seed a boss, always with a quick counter. A parry with no counter
  after it is covered by tests only.
- The lane was seen together with the other nine on the street only, not in a boss fight.

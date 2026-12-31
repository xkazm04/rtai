# n45 one-more-touch: his car survives one more touch after an arrest

Switch `--one-more-touch-n45`, off by default, free roam only. Owner's yes, 31 December.

## Now against before
1. **Before,** the officers stopped him with about a quarter of the car left, he got out, and the next hard touch wrecked it.
2. **Now** the first touch that would wreck it leaves a sliver (0.01 of 100). The next one counts in full.
3. **The escape lasts about twice as long, but it still ends in a wreck.** Fewer wrecks altogether: 199 instead of 204 in 240 chases.

## The rule, and where it differs from the brief
- It begins when they have stopped him (`VehiclePursuitHalt`) and he drives (2.5 m/s, the speed under which the halt takes him for standing).
  A car that is hit while it stands has nothing. If he leaves the car, it is gone.
- **A touch is one contact, 0.2 s, not one tick.** Taken word for word, the same collision used up the spared hit in 3 of 33 chases.
- **A car on its sliver gets no second one from a new stop.** Taken word for word ("once per halt"), one car was stopped 15 more times
  with nothing left and could not be wrecked. The brief forbids that.
- Health, damage, fuse and repair are untouched. It covers what hits the car in the street: cars, walls, police rounds, a blast beside it.

## Expected, and did it hold
- *The car lasts longer after a break-out:* yes, with every driver who breaks out.
- *More get away for good:* hardly. Still driving at the end of the 62 s: 1 before, 6 now, of 47 who broke out.
- *Arrests stay:* yes, 14 and 14; who sits still is caught as before.

## Measured, 62 s a chase, the same seeds off -> on
| | good, 1-60 | good, **new seeds 61-120** | average, 1-60 | plain, 1-60 | sits still, 1-40 |
|---|---|---|---|---|---|
| chases with a stop | 15 -> 15 | 14 -> 14 | 14 -> 14 | 15 -> 15 | 12 -> 12 |
| arrests | 1 -> 1 | 3 -> 3 | 5 -> 5 | 5 -> 5 | 10 -> 10 |
| break-outs (3 m) | 27 -> 32 | 21 -> 23 | 18 -> 19 | 25 -> 31 | 0 -> 0 |
| stops he got well away from | 17 -> 20 | 14 -> 16 | 15 -> 15 | 6 -> 10 | 0 -> 0 |
| car's life after the first break-out, median s | 4.8 -> 10.7 | 7.6 -> 13.5 | 11.7 -> 26.6 | 3.8 -> 7.1 | - |
| lasted 10 s or more, of those who broke out | 3 -> 7 of 14 | 5 -> 6 of 12 | 5 -> 8 of 9 | 1 -> 1 of 12 | - |
| still driving at the end | 0 -> 2 | 1 -> 1 | 0 -> 3 | 0 -> 0 | - |
| wrecks altogether | 53 -> 51 of 60 | 51 -> 51 of 60 | 51 -> 48 of 60 | 49 -> 49 of 60 | 24 -> 24 of 40 |

- Good starts after 0.5 s, average (the careful driver) after 1.25 s, plain after 0.75 s. "Life" runs to the wreck, the arrest or the end of the run.
- The touch was spared in 43 chases, once each. The car then lasted 3.2 s more (median); in 8 of the 43 less than 1 s, in 5 to the end.
- Every chase without a spared touch is the same as with the switch off: same stops, same hits, same end.
- I changed the rule after seeing seeds 1 to 60; 61 to 120 were run once, with the finished rule.

## State of the checks
- **Unit:** 10 new tests; with the rule taken out they fail (tried on the first version: 3 of 9).
  Beside them 509 passed, 0 failed: everything about cars, chases, knock-downs, roam, flags, `test_crowd_readback`, `test_night_umbrella_n45`.
- **With the switch on for real** (arm, default on, `NightUmbrella.comparison` false; a throw-away scenario printed that the switch was
  seen on): `quest1_input`, `vehicle_carnage`, `_doors`, `_drive`, `_yield`, `city_chase`, `car_knocks_rivet` green. `prologue_pilot`,
  `prologue_checkpoint` and `test_cast_prologue_tracks` red, as they are without it, with the same messages to the last byte. **None changes.**
  None of them has a halt by the officers, so they show that nothing else moved, not that the rule works.
- **Switch off:** the chases above are the baseline, run before the rule existed; the state is written only with the switch on.
- **Lint:** the full run was red for three lines that were too long (mended) and for the debt rises (signed); the commit hook ran again. Not run: the full suites.

## See it
`node tools/dev/run.mjs project/dev/chase_bites/chase_bites_probe.tscn --bites-out=C:/tmp/a.json --bites-seeds=14,18,30 --bites-knows=on --one-more-touch-n45=on`
(`after` in the file: each stop, `spared` the tick of the touch he survived). No film, and I did not look at it in a window.

## Earlier work used
chase-bites (the halt, the probe), chase-fair (the drivers), the crash fuse of n39.

## Outside my folders
One to four lines each in `vehicle_fuse.gd`, `vehicle_night.gd`, `vehicle_pursuit_halt.gd`, `chase_bites_probe.gd`; the flag row; the decisions file. Both
twins of the city sim are untouched.

## For the owner
**Turn it on for good?** I recommend yes. It does what was asked and spoils nothing I measured. It does not make the escape likely.

## Still weak
- **Nothing tells the player** that the car is on its last touch, apart from the damage it already shows. They will take it for luck.
- Good drivers in a chase without a stop wreck as before; most wrecks (39 of 53) are those.
- Not measured: a person at the wheel, and any car but the sedan.

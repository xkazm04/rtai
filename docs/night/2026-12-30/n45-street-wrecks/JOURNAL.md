# n45 street-wrecks: journal

**Seen (05:05, hunt seed 208, wave 5).** Torque stands inside a wrecked car for 63 ticks, later for 32 and 56 more.
**The worst thing:** once Dent has thrown a car, the wreck in the middle of the street is air: for Torque, for officers,
for Rivet, and for rounds.
**What will be different:** a car stops whoever comes to it, where it is drawn; no wall stays where no car is. One can
tell by the hunt's new `cars` block (it asks the drawn hulls, not the walls) and by the table scene.

## Why (05:05 to 05:08)
The guess in torque-walls' report was right, the brief's doubt was half right. `ArenaCarCombat.refresh` would write every
car into `walls.moving`, but it is never registered: `--car-combat` is an experiment, off in the shipped game. So the one
solid a car has is the kerb box `GauntletCars` parks it with. `DentCurbGap` takes that box away when Dent takes the car
(n40, so that nobody crouches behind air), and nothing gives the car another where it lands. The other way round, a car
that is cleared away (a wreck after 45 s) leaves its kerb box standing with nothing drawn on it.

## Two ways
1. Upright boxes in the stations, as the parked cars have: every reader sees them at once, but a car thrown at an angle is
   a staircase or a box up to twice as wide as the car. Dropped before it was built, on w07's own measurement (three
   upright boxes stopped a third of the rounds 0.3 m short of a car turned 45 degrees).
2. Kept: the exact turned hull in `walls.moving` for steps, leaps and rounds, and small upright pieces inside the hull
   only for those who plan (route map, resting ground, vault test).
Turning `--car-combat` on instead was not an option: it brings damage and fuses, which is tuning.

## Afterwards (05:41 to 06:40)
With the wrecks solid, the hangs at parked cars were left, off and on alike: a man who circles Rivet has a direction and no
route, and a car's flat end holds him. `StreetCarSlip` takes him along the hull to the nearer free corner.

# n45 collar-rest: journal

## Note (04:41)

What I saw, counted frame by frame over 2400 frames of a bot's fight with `--walk-collar-n45=on`
(`res://dev/rivet_motion/collar_census.tscn`, headless):

| Bare-handed, sheet on screen | Wave, street pitch | Wave, boss pitch |
|---|---|---|
| guard | 16.4 % | 16.4 % |
| roll | 5.1 % | 5.1 % |
| hold | 1.8 % | no such sheet |
| beat (hit, deflect, fall) | 1.4 % | 1.4 % |
| **old collar, all** | **24.7 %** | **22.9 %** |

In the arena against King the bot only rolls: 14.6 % of the frames, all with the old collar.

The worst thing: he raises his guard and the steel hoop turns into two soft tubes, several times a wave.
So the order is guard and beat (one picture), the roll, then hold and knock-down.

Different after this: the share of frames with the old collar is under one in twenty, in the same fights.

## Decided on the way

- The guard pose's twin is put on after the step is placed, not before: hip cuts, sizes and metal are looked
  up by the texture's path, and `rivet_halves.gd` belongs to another piece.
- Coming from an armed sheet, he keeps the shipped collar through a roll, guard, hold or knock-down: the armed sheets have it.

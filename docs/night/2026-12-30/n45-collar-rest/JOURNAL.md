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

## Cycle 1 (04:41 to 05:06): all of it from four images

- Four images, no retry: guard and beat of both pitches (80 close-ups), each pitch's roll (61 and 62), then hold, knock-down
  and the slam cells (70). The wording of walk-collar's claw image, with one line more: the pale bevel is on the edge next to the helmet,
  for the cells where he lies or stands on his head.
- The boss pitch's guard and hit cells are drawn small; they went into the picture 1.4 times larger, or the bolts would have been specks.
- A close-up is centred where it shows the most stripes. The middle of the stripes' box (claw's way) cut the collar off in profile cells.
- Fourteen of the 128 roll cells are as shipped: in five the search found no collar, in nine the painting left
  only a sliver of stripes behind a boot, a fist or the visor. Most are the tucked fourth pose, 3 ticks long.
- The first commit was refused by the lint: new `.import` files said `detect_3d/compress_to=1`.

## Cycle 2 (05:06 to 05:35): proof

- Same ticks and camera, off and on, a wave and King: every difference lies at his neck.
- The bots are never knocked down; the car clip (`dev/showcase/car_knock_clip.tscn`) showed it once, with its
  own flag check loosened for that run and put back.

# n43 street: journal

## 00:36 Design note

**What I saw** (gauntlet seed 1, average bot, 32 px/m; city, `--drive-start=toner_room`, seed 1):
1. The gauntlet street is an empty set. Two pavements, shop fronts with black windows, a payphone, and not one person. A gunfight changes nothing on either side of the parapet, so it could happen anywhere.
2. In the city, people only pass. Nobody stands, waits, buys, talks or looks at Rivet. Shops never open and never close.
3. Gunfire empties the city street, but the street does not say so: no shutter, no dropped paper, and nobody looking out afterwards.

**Plan.** A draw-only `features/street_life/`: *places* (one shop front each) read from the gauntlet block's dressing or from the city chunk's draw commands. A place holds its wall openings (from a table of the facade sheets' windows and doors), a strip of pavement and one or two *scenes* (vendor, argument, phone call, two people under an awning, window shopper). It hears shots and landed blows, lets the news travel outward, and then: people flinch, bolt for the nearest door, awnings roll in, shutters drop from the bang outward, faces duck. After quiet the order runs backwards: a face, a shutter lifted a third, then people.

**Prediction.** By morning a still of the gauntlet between waves shows 6 to 12 people doing readable things, and a still 2 s after the first shot shows none and closed shutters. Someone shown the clip without sound can point at the frame where the shooting starts and the frame where it is safe again. Told by: people drawn per tick and shut share per tick around the first shot and the last kill; a replay hash equal on and off.

**Main problem and two rivals:** bystanders must read as life and never as targets.
- A, *colour cards*: the crowd's coloured drawings on the actors canvas, greyed and dimmed, behind the fighters.
- B, *printed people*: the same drawings on the world canvas, under the print pass, so they come out in the page's ink like the shop fronts; only fighters keep colour.

## Cycle 1, 00:55: rival A stands (people in colour, behind the fighters)

- Table, plan, alarm, people, walls and wind are in; one mount line in `gauntlet_view.gd`.
- Seed 1, average bot, one wave, counted headless every second (people out / fronts shut):
  24/0 for six seconds of calm, 16/4 one second after the first round, 10/6 a second later, 9/6 held.
- Replay of 1500 ticks with a real wave (13 kills): no divergence with the street alive or absent.
- Known: nobody has come back 25 s in; to be looked at on film.

## Cycle 2, 01:25: rivals compared, the city mounted, recovery measured

- A (colour, behind the fighters) against B (the same people under the page's print), gauntlet seed 1,
  ticks 60 to 419, same camera. B lost: the print's grain and black fills turn a 50 px body into
  noise; an argument and a man with a paper look the same. A stays readable, and since only
  fighters carry the paper rim nobody takes them for targets. A kept.
- Window faces had B's fault, so they moved to the colour canvas behind dim glass.
- The recovery "missing" in cycle 1 was the test ending too early: the fight runs to tick 1403.
  Seed 1, people out / fronts shut by second: 24/0 calm, 9/6 in the fight, last kill at 23.4 s,
  first front opens at 25 s, all open at 27 s, 13 out at 28 s, 20 at 31 s.
- City: fronts are cut from the buildings ChunkLift stands up; the openings come from the same bay
  picks FacadeStrips draws. Not seen on film yet: the capture slot has five lanes waiting.

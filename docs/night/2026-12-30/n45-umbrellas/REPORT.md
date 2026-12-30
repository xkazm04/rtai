# n45 umbrellas: umbrellas in the rain keep their panels

## Now against before
- In the city's rain an umbrella no longer loses panels, or its whole cloth, from one tick to the next.
- The log's "Invalid polygon data, triangulation failed" lines: 5721 -> 0 (seed 1) and 1192 -> 0 (seed 2), 40 s of driving each.
- No switch (a plain fault). The sim is untouched: state hashes equal every second (42 of 42) on both seeds.

**Expected, and whether it held.** Expected: the errors go and nothing else changes for the worse. It held. The change to see is small: a panel is
one eighth of an umbrella, a shade lighter, so at normal size the flicker is faint.

## Earlier work used
`docs/decisions.md` (n43 street: what the umbrellas are; n45 city-cost: why they were taken back), the city-cost report and its stills,
2d62e6621, `street_ab.mjs`, `take.mjs`.

## What landed
8eda1b202 (the revert of a25a49166), dea978174 (journal, decision), and this report. Nothing taken back.

## See it
`node tools/perf/street_ab.mjs run --scene=city --secs=41 --headless --out=build/ab --arm=now --seeds=1,2 -- --sky-n39=rain`, then look for `triangulation` in `build/ab/now-*.log`.

## Measured
**What is still printed** in those drives, before and now alike, one of each per run: `WARNING: 198 ObjectDB instances were leaked at exit` and
`ERROR: 68 resources still in use at exit`. Both are the engine at shutdown; whose objects they are I did not look up.
All 6913 old lines came from the umbrella: 6734 from a panel, 179 from the whole cloth.

**Frame time,** one pair back to back, windowed 1080p, seed 1, 30 s, new first:

| | before | now |
|---|---|---|
| median frame | 6.60 ms | 6.58 ms |
| 95th of 100 frames | 10.8 ms | 10.65 ms |
| redraw, median | 2.18 ms | 1.65 ms |
| frames over 12 / 16.7 ms | 29 / 2 | 22 / 0 |
| draw calls, median | 618 | 617 |

One pair only, on a shared machine.

**The look** (films of seed 1, ticks 840..1439, strips of single umbrellas):
- Shape and place: the same outline, ribs and spot over the walker as before, at the screen's left edge and with two side by side too.
- Flicker: gone by the error count, and the frame strips show the same panels in every frame.
- Turning: an umbrella does **not** turn with its walker, neither before nor now. Its ribs are fixed by the walker's number.
- Draw order between umbrellas: as before (by the walker's number).
- I tried to count the flickering frames from the pixels and **dropped the figure**: the control on the re-compressed films showed noise alone trips
  it, and the first frames were already deleted.
- The films in the masters folder were re-compressed to 8 MB each for the page and not watched again after that. The stills are the clearer proof.

## Checks
- Unit, `--changed=int-n45`: 8960 passed, 0 failed, 3 skipped (the map chose the full suite), `test_street_life_city` among them.
- Scenarios, `--changed=aea0bb688` (my base; `int-n45` has moved on since): 5 passed.
- Lint: all 23 checks pass (full).

## Outside my folders
`docs/decisions.md`, this folder. No quest file. A probe in `street_life.gd` for the films, taken out again, never committed.

## Found, not mine
Both are the same before and now; neither is mended here.
- **Umbrellas stand with nobody under them** (on pavements and at road edges, many in one take). The umbrella is drawn from the crowd's snapshot;
  the walker's figure is not on the screen. Cause not looked for. It is the fault a player would notice most. Where the umbrella's code is, is my
  folder; why the figure is missing is probably the crowd or character view.
- **Some walkers are drawn over their umbrella,** head or whole figure on top of the canopy, so it reads as held behind them.

## For the owner
Nothing to decide. Recommended next: find why walkers under umbrellas are not drawn.

## Still weak
- The mend is subtle to the eye; its sure gain is the quiet log and the cheaper redraw.
- Frame time rests on one pair.

## Takes
`C:/Users/kazda/kiro/gtai-masters/n45/umbrellas/`: `before.png` / `now.png` (seed 1, tick 941), `before.mp4` / `now.mp4` (10 s, 720p),
`strip_slot241.png`, `frames.json`. No images generated.

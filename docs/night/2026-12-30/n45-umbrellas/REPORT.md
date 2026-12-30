# n45 umbrellas, second round: each umbrella lies over its own walker

## Now against before
- Before, most crowd umbrellas stood a body's length from their walker, so the street looked full of umbrellas with nobody under them.
  Now each lies over its walker.
- Near walkers are no longer drawn over their own umbrella. An umbrella shuts when a building hides its walker.
- While driving, walkers (and traffic cars) at the leading edge of the picture are no longer left undrawn.

## The cause, counted before the mend
**Nobody was missing from under an umbrella.** The crowd layer's figures are turned with the walker's heading, so a north- or south-bound
walker lies beside their spot and a west-bound one below it. The umbrella was always 50 px up, as over an upright rig.
"Over their umbrella": a rig's parts reach 31 z steps and the umbrella was 1 above the actors.
**A second, smaller fault was a person missing:** the crowd window allowed for the camera's kick and not its look ahead in a car.
The same without rain (602 ticks dry too); on foot nobody is ever missing. No cap, hidden rig or birth was involved.

40 s of rain each (`walker_seen.gd`, walker ticks in the picture; before -> now):

| | drive, seed 1 | drive, seed 2 | foot, seed 1 | foot, seed 2 |
|---|---|---|---|---|
| walker ticks | 12509 | 8636 | 14105 | 9496 |
| not drawn | 602 -> 0 | 272 -> 0 | 0 -> 0 | 0 -> 0 |
| umbrella not touching its crowd walker | 4060 of 4060 -> 0 | not run | 3779 of 3779 -> 0 | not run |
| rig drawn over its umbrella | 3989 -> 0 | 2316 -> 0 | 5781 -> 0 | 2632 -> 0 |
| umbrella over a walker behind a building | 359 -> 0 | 220 -> 27 | 0 -> 0 | 914 -> 68 |

- Not drawn: 76 spells in drive seed 1 (middle 8 ticks, longest 14), 37 in seed 2 (middle 7, longest 14).
- The 27 and 68 left are the five ticks of an umbrella shutting, and walkers mostly but not wholly covered; I did not split them.
- "Not touching" is the probe's own geometry, so the stills are the real check.

## The mend
- `street_umbrellas.gd`: over a full rig at head height, `z` = the rig's + 31; else 30 px along the crowd figure's heading.
- `street_roofs.gd` (new): the rule a rig is patched by, asked for the umbrella.
- `city_view.gd`, one line: the crowd window reaches to where the camera is, not only the car.
- `city_characters.gd`, one line: tells the umbrellas which walkers are rigs.
No switch (plain faults). No quest file, nothing of chase-clean's. State hashes equal every second (42 of 42) in drive 1, drive 2 and foot 1;
foot 2 has no "before" hash.

## Frame time
One pair back to back, windowed 1080p, seed 1, 30 s of rain driving (before first):
median 6.33 -> 6.56 ms, 95th of 100 10.88 -> 10.36, redraw 1.52 -> 1.56, draw calls 617 -> 617, over 12 ms 35 -> 15, over 16.7 ms 0 -> 0.

## Checks
- Unit, `--changed=int-n45` (ran the full suite), on the code of bdb894a6f: 8982 passed, 0 failed, 3 skipped.
- Scenarios, `--changed=int-n45` chose 57: **31 passed, 0 failed, 26 not run** (out of time; load gate full). Run: the city, traffic, vehicle and city-fight ones among them. Not run: quest1_*, prologue_pilot, quest_*, rig_stress, rifle_rack, vehicle_carnage, the other rivet_*, showcase_*, test_mode_pause.
- Lint: all 23 checks pass (full), at bdb894a6f.

## Outside my folders
`project/features/city/view/city_view.gd`, `project/boot/city_characters.gd`, `project/dev/bench/` (`city_frames.gd`: `--drive=foot`, `--seen=`;
`walker_seen.gd` new), `tools/debt/accepted.jsonl` (the probe's lines), `docs/decisions.md`, one unit test.

## See it
`node tools/dev/run.mjs project/dev/bench/city_frames.tscn -- --drive=foot --drive-seconds=41 --seed=1 --sky-n39=rain --seen=C:/some/seen.json`
(`dev/run` says FAIL for flags it does not list; the run and its file are good.)

## Found, not mine
**The crowd layer's walkers lie on their sides or stand on their heads.** Their drawings are upright figures turned with the heading
(`native/sim_core/src/render.cpp:95`, the GDScript twin `project/features/city/sim/sim_render.gd:63`; the bake is `crowd_atlas.gd`).
Only a walker heading east stands right. It is every walker past the 16 nearest or 14 m, and it is why some figures hang over a roof edge.
It is a bigger fault than the umbrellas were. **For the owner:** stand them upright (no turn under a tilted view, mirrored for westward)?
I recommend yes, as its own piece, because it changes the look of the whole crowd; the umbrella's offset then becomes the upright one.

## Still weak
- The umbrella over a crowd walker follows the heading, so it swings round them as they turn, as their drawing does.
- One umbrella covers most of a small crowd figure: head or legs show past it.
- The films were re-compressed for the page; frame time rests on one pair.

## Takes
`C:/Users/kazda/kiro/gtai-masters/n45/umbrellas/`: `walkers_before.png` / `walkers_now.png` (seed 1, tick 840), `walkers_before.mp4` /
`walkers_now.mp4` (8 s, 720p), `frames.json`. No images generated.

---

# First round: umbrellas in the rain keep their panels

### Now against before
- In the city's rain an umbrella no longer loses panels, or its whole cloth, from one tick to the next.
- The log's "Invalid polygon data, triangulation failed" lines: 5721 -> 0 (seed 1) and 1192 -> 0 (seed 2), 40 s of driving each.
- No switch (a plain fault). The sim is untouched: state hashes equal every second (42 of 42) on both seeds.

**Expected, and whether it held.** Expected: the errors go and nothing else changes for the worse. It held. The change to see is small: a panel is
one eighth of an umbrella, a shade lighter, so at normal size the flicker is faint.

### Earlier work used
`docs/decisions.md` (n43 street: what the umbrellas are; n45 city-cost: why they were taken back), the city-cost report and its stills,
2d62e6621, `street_ab.mjs`, `take.mjs`.

### What landed
8eda1b202 (the revert of a25a49166), dea978174 (journal, decision), and this report. Nothing taken back.

### See it
`node tools/perf/street_ab.mjs run --scene=city --secs=41 --headless --out=build/ab --arm=now --seeds=1,2 -- --sky-n39=rain`, then look for `triangulation` in `build/ab/now-*.log`.

### Measured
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

### Checks
- Unit, `--changed=int-n45`: 8960 passed, 0 failed, 3 skipped (the map chose the full suite), `test_street_life_city` among them.
- Scenarios, `--changed=aea0bb688` (my base; `int-n45` has moved on since): 5 passed.
- Lint: all 23 checks pass (full).

### Outside my folders
`docs/decisions.md`, this folder. No quest file. A probe in `street_life.gd` for the films, taken out again, never committed.

### Found, not mine
Both are the same before and now; neither is mended here.
- **Umbrellas stand with nobody under them** (on pavements and at road edges, many in one take). The umbrella is drawn from the crowd's snapshot;
  the walker's figure is not on the screen. Cause not looked for. It is the fault a player would notice most. Where the umbrella's code is, is my
  folder; why the figure is missing is probably the crowd or character view.
- **Some walkers are drawn over their umbrella,** head or whole figure on top of the canopy, so it reads as held behind them.

### For the owner
Nothing to decide. Recommended next: find why walkers under umbrellas are not drawn.

### Still weak
- The mend is subtle to the eye; its sure gain is the quiet log and the cheaper redraw.
- Frame time rests on one pair.

### Takes
`C:/Users/kazda/kiro/gtai-masters/n45/umbrellas/`: `before.png` / `now.png` (seed 1, tick 941), `before.mp4` / `now.mp4` (10 s, 720p),
`strip_slot241.png`, `frames.json`. No images generated.

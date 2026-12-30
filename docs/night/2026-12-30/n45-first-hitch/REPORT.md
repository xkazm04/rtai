# n45 first-hitch: no jolt the first time something is shown

Second round (30 Dec, 13:18 on): the last commit run in a window, the hashes, the start. The first round's report is in `c504f1ac0`.

## How it is now against before
- **The camera's turn to the boss** (tick 32) was one frame of 33 to 49 ms; now 8 to 15. Both pitches are ready at frame 1, in six of six runs.
- **Dent's first car** was 27 to 31 ms, **the first body behind a crate or a dumpster** 30 to 35; now 11 to 18 and 15 to 18.
- **The fight does not start later.** It starts 60 to 80 ms earlier on average, and the state hashes are equal on three seeds.

## What was expected, and whether it held
- Expected: each thing has a first use of its own. **Mostly it is one cause:** half a second after a boss engages, the camera's art changes from the 70-degree set
  to the 55-degree one, and everything had been warmed for 70 degrees only.
- Expected of `df7f33e0a`: ready before tick 32. **Held:** ready at frame 1 in all four of its fights, tick 32 at 9 to 14 ms. It is replaced all the same, because its load still waited 55 to 75 ms.

## What landed (`de90771ea`, `708d7c4a6`, `585449585`, `df7f33e0a`, `da16ebab8`)
- `features/arena/prop_ahead.gd` (new): the props of both pitches and a boss arena's dressing are asked for on a worker thread and collected within 1.5 ms a frame.
- `features/arena/prop_outlines.gd` (new, this round): the outlines that cut a hidden body are traced on a worker thread, from the strip's imported file instead of the graphics card.
- `features/city/view/prop_cards.gd`: a set is kept per pitch, where the swap threw one away and built the next.
- `ghost_deploy_warm.gd`: after the souls it draws Dent's driver once in each of his two views, at the same 1 % as the souls.
- `ghost_sheets_ahead.gd` (new): the souls' 55-degree sheets are asked as the camera starts to ease. A fight without a boss asks for nothing.

**Taken back:** three forms of the load's wait: all fifty props (92 to 131 ms); only the traced strips, one strip a frame (74 to 100 ms, and not ready at tick 32); by time (55 to 89 ms).
**Left alone:** `ghost_form_hud.gd`, 6 to 18 ms on the very first frame, which is the load's own and moves nothing.

## Measured
**Whole frames in ms, three alternating pairs, windowed, seed 1, on the final code** (before is `int-n45` at `aea0bb688`):

| what | tick | before | now |
|---|---|---|---|
| King: the camera turns | 32 | 33, 49, 42 | 9, 10, 12 |
| the frame after | 33 | 26, 33, 34 | 14, 15, 15 |
| King: Dent's first car | 968 | 28, 31, 30 | 18, 18, 14 |
| King: first body behind a crate, a dumpster | 989 | 35, 33, 32 | 18, 18, 17 |
| the same, the other prop | 1028 | 30, 33, 32 | 15, 17, 17 |
| Torque: the camera turns | 32 | 46, 41, 40 | 15, 8, 12 |
| the frame after, Dent's first car | 33 | 29, 27, 29 | 18, 11, 17 |
| Torque: first bodies behind props | 162 | 33, 32, 34 | 18, 17, 15 |
| the same | 230 | 33, 32, 33 | 17, 16, 17 |

Frames over 25 ms: King to tick 1100, 7, 7, 8 -> 0, 0, 2; Torque to tick 280, 6, 7, 9 -> 2, 3, 4. No frame over 100 ms after the first ones, on either side.

**Dearer than before:** Torque's frame at tick 64, 35, 31, 38 -> 38, 41, 46. Both sides load his walk sheet there on the spot (see "Found, not mine"); why mine waits about 7 ms longer for it I do not know.
Tick 8, where Dent's driver is drawn once, King: 12, 16, 16 -> 22, 22, 22.

**The start: not later.** The arena's own load, from its first line to its first frame, King and Torque three times a side in turn (ms):

| | before | now |
|---|---|---|
| King: first frame | 1106, 1155, 1161 (mean 1140) | 1033, 1002, 1158 (1064) |
| King: the frame after it | 1405, 1453, 1506 (1455) | 1342, 1287, 1494 (1374) |
| Torque: first frame | 1403, 1196, 1354 (1318) | 1277, 1323, 1163 (1255) |
| Torque: the frame after it | 1651, 1467, 1636 (1585) | 1538, 1588, 1452 (1526) |

The load now does 1.4 to 2.6 ms of this work itself (`props ahead` in the six pairs' logs; 11 to 16 in these start runs, made just before a last small edit). The base builds the play pitch's props inside its first frame, about 250 ms after the arena is ready; now that is
about 95 ms. So the start is 60 to 80 ms earlier on average; single runs of the two sides still overlap. The first round timed from the engine's own start, which swings by 2 s: that could not show it.

**A stall that is not explained.** One King run of `df7f33e0a` stood still for 2.4 s at tick 6 and 1.9 s at tick 9, all of it waiting to present, with the graphics card idle. In the day's logs a
frame over 100 ms after tick 3 is in 2 of 24 runs of the base and in 3 of 21 of mine, never twice at one tick. The 18 start runs of this round (6 base, 12 mine) had none over 60 ms in the first 40 frames, and the 12 runs above none over 100 ms.
I take it for the machine, but nothing here proves it.

**A soul's shape taken** (first round, King, seed 1, one run a side, worst whole frame): 60 -> 33 (Tonnage), 65 -> 25 (Kerf), 130 -> 22 (Ohm).
**What it costs:** about 100 MB more textures in a boss fight (King 782 -> 882 MB, Torque 703 -> 803), as both pitches are kept. The driver's first drawing is 5 to 6 ms at ticks 7 and 8.

## Same fight, same picture
**State hashes: equal on three seeds.** `tools/bosses/bar.mjs`, in a window, a hash of the whole state once a second for 40 s: King seed 1, Torque seed 2, Servo seed 7.
41 of 41 equal in each fight, base against the final code, and all 41 of a fight different from each other.
The street, seed 7, two waves in a window (`tools/night/same_fight.mjs`, a full trace a tick): the same fight, all 2670 ticks.

**Pictures: equal, from the first round** (code of `585449585`, not taken again): 42 stills a fight at the same ticks (4 to 1180) of the same three fights. 124 of 126 are the same file; in the still of tick 6
Servo differs by 4 pixels and King by none the compare counts. What changed since is when a strip is loaded and where an outline is traced; a unit test holds the traced shape equal to the one a first use makes.

## Earlier work found and used
- `tools/bosses/bar.mjs` (n45-bar-clear) for the hashes, `project/dev/play_watch/sim_trace.gd` (n45-same-fight) for the street.
- `n45-king-smooth` (the causes), `n45-frame-cost` and `n45-late-waves` (pairs in turn, counting without `--spans`), d40's `WarmArts`, `KingWarm`.

## See it
`node tools/dev/run.mjs project/dev/arena/arena.tscn --windowed --fixed-fps=60 --boss=torque --boss-brain=on --duel-kit=on --stance=on --bot=boss --seed=1 --frames=C:/tmp/t.json --frames-ticks=280`

## Checks
All on the final code (`da16ebab8`, on `int-n45` at `aea0bb688`; it also merges without conflict into `3966e5c4a`).
- **Unit:** the whole suite, 8966 passed, 0 failed, 3 skipped.
- **Scenarios** the change reaches: 6 of 6 passed.
- **Lint, full run:** 22 of 23. The red one is `tools/merge/step_guard.break.test.mjs` (a two-minute backstop, missed on the loaded machine); alone it passes, 15 of 15, in 7 s. Nothing under `tools/` is changed here.
- **My own fault, and it cost others:** from about 13:31 to 13:39 one of my batches held the only capture slot while it waited on a lock file of mine. Three other captures stood behind it.

## Written outside my own folders
`features/city/view/prop_cards.gd` (the cause at tick 32 sat there), `features/city/view/prop_card_polys.gd` (its tracing split so that a worker may call it),
`features/arena/prop_ahead.gd` and `prop_outlines.gd` (new), `tests/unit/test_first_hitch.gd` (new), `docs/decisions.md`.

## Found, not mine
The worst first uses left, by name:
- **Torque, ticks 64 and 76: 31 to 46 and 33 to 46 ms, now the worst frames of the start of his fight.** At 64 his walk sheet `p70/robot_thug_planted8_armed_walk.png` is loaded on the spot, under
  `bosses/torque/torque_body_view.gd:125`. At 76 it is most likely `bosses/torque/torque_acts.gd:92`, a plain `load()` of his acts sheet; I read that, I did not time it.
- **Street, seed 7:** a robot kind's first rig 15 ms (`arena_robot_rigs.gd`, tick 1292); the next block's floor 12 ms (`gauntlet_floor.gd`, tick 1553);
  `street_weight.gd` 7 ms (tick 1552); `hint_layer.gd` 42 ms on the first frame.
- **While the camera eases** (ticks 3 to about 60) the arena's whole floor is drawn again every frame, 2 to 8 ms: `arena_floor_view.gd:127`. Not a first use, but it is
  what makes the first second of a boss fight the dearest.
- **Street, seed 7, tick 662: 57 ms**, the worst of that run. Rivet's own blow sheet `p70/rivet_blows.png` is loaded on the spot (37 ms), under `character_rigs.gd`.
- **King, ticks 1908 and 3494:** cause not found. My King run had no slow frame there; the run with the night's other switches on was refused for a flag, and I did not get to it again.

## For the owner
Nothing to decide.

## Still weak
- One bot and one seed for the times, on a shared machine at 50 to 90 % load. Nobody has played it with a hand on the stick.
- The picture runs end at tick 1210; the rest of a fight was not compared.
- The street got one run, no before/after. I mended no street first use: the two worst there and in Torque's fight are outside my folders.

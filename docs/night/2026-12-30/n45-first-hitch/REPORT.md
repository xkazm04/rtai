# n45 first-hitch: no jolt the first time something is shown

## How it is now against before
- **The camera's turn to the boss** (tick 32) was one frame of 38 to 50 ms; 9 to 16 in three pairs. **Those pairs ran on my first form; the last form is not timed** (see "Still weak").
- **Dent's first car** was 29 to 38 ms, **the first body behind a crate or a dumpster** 23 to 36; now 12 to 21 and 15 to 19.
- **Taking a soul's shape in a boss fight** was a frame of 60, 65 and 130 ms (Tonnage, Kerf, Ohm). The loading that caused it is gone.

## What was expected, and whether it held
- The brief expected each thing to have a first use of its own. **Mostly it is one cause:** half a second after a boss engages, the camera's art
  changes from the 70-degree set to the 55-degree one, and everything had been warmed for 70 degrees only.
- The brief's 13 ms and two pipelines for Dent's driver: right. 11 to 12 ms of it is his 55-degree sheet, loaded on the spot.

## What landed (`de90771ea`, `708d7c4a6`, `585449585`, `df7f33e0a`)
- `features/arena/prop_ahead.gd` (new): the props of both pitches are decoded beside the load; the outlines that cut a hidden body are traced behind it.
  The strips are collected within 1.5 ms a frame.
  A boss arena's dressing (King, Servo) is asked along with them.
- `features/city/view/prop_cards.gd`: a set is kept per pitch, where the swap threw one away and built the next.
- `ghost_deploy_warm.gd`: after the souls it draws Dent's driver once in each of his two views, at the same 1 % as the souls.
- `ghost_sheets_ahead.gd` (new): the souls' 55-degree sheets are asked as the camera starts to ease. A fight without a boss asks for nothing.

**Taken back:** my first form waited behind the load for all fifty props of both pitches, 92 to 131 ms. The second form waited only for the strips it traces, but still
took 74 to 100 ms, and it collected one strip a frame: 82 strips, so the boss pitch was not ready at tick 32. One pair on it showed the turn at 25 ms (King) and
22 ms (Torque), against 55 and 37 before. `df7f33e0a` collects by time instead of by count, to be ready before the turn. That is reasoned, not measured.
**Left alone:** `ghost_form_hud.gd`, 6 to 18 ms on the very first frame, which is the load's own (77 to 138 ms) and moves nothing.

## Measured
**Whole frames in ms, three alternating pairs, windowed, seed 1, no probe** (before / now). These pairs ran on the first form, `de90771ea`.

| what | tick | before | now |
|---|---|---|---|
| King: the camera turns | 32 | 41, 39, 38 | 16, 15, 12 |
| King: Dent's first car | 968 | 29, 36, 30 | 17, 17, 15 |
| King: first body behind a crate, a dumpster | 989 | 31, 32, 32 | 16, 19, 15 |
| the same, the other prop | 1028 | 30, 23, 30 | 16, 17, 18 |
| Torque: the camera turns | 32 | 50, 44, 42 | 9, 14, 16 |
| Torque: Dent's first car | 33 | 38, 34, 32 | 12, 19, 21 |
| Torque: first bodies behind props | 162 | 32, 32, 33 | 16, 17, 17 |
| the same | 230 | 34, 36, 34 | 16, 17, 17 |

Frames over 25 ms: King to tick 1100, 5, 5, 7 -> 4, 2, 1; Torque to tick 280, 8, 6, 8 -> 3, 2, 5.

**The causes alone, in ms** (per-node probe, one run a side, seed 1):

| | King | Kronk | Torque | Servo |
|---|---|---|---|---|
| `prop_occlusion`, worst frame | 26.4 -> 1.2 | 22.0 -> 0.9 | 34.2 -> 0.8 | 30.8 -> 2.6 |
| `dent_ready_car_view`, worst frame | 11.9 -> 0.5 | 10.9 -> 0.6 | 12.5 -> 0.6 | 11.1 -> 2.4 |

The "now" runs of Kronk, Torque and Servo end at tick 700; Kronk's trace at 2413 and Servo's at 3168 were not run again.

**A soul's shape taken** (King, seed 1, `--servo-ghost=`, one run a side): the soul's own row 45.9 -> 5.8 (Tonnage), 55.8 -> 4.9 (Kerf), 112.4 -> 1.9 (Ohm).

**What it costs:** the load waits **74 to 100 ms** longer behind the loading (logged as `props ahead`; the last order of asking logged 74 and 89). About 21 ms is asking for the strips, 43 to 58 ms tracing.
Time to the first frame was 14.3 to 18.4 s for King against 13.6 to 15.0, and 13.5 to 14.9 s for Torque against 13.7 to 15.8: the machine swings by 2 s, so King's difference is not shown to be noise. About 100 MB more textures in a boss fight (King 784 -> 884 MB), as both pitches are kept.
The driver's first drawing is 5 to 6 ms at ticks 7 and 8.

## Same fight, same picture
**Pictures: equal, on the code before the last commit.** 42 stills a fight at the same ticks (4 to 1180): King seed 1, Torque seed 2, Servo seed 7. 124 of 126 are equal to the pixel;
the still of tick 6 differs by 4 pixels in Servo; in King the file differs but the compare counts 0 changed pixels.
The film probe's row for every tick (where each fighter stands, its health) is the same file, byte for byte, in all three.
**State hashes on three seeds: NOT proven.** The arena entry does not save a recording, which I found late. A probe then hashed my side for King seed 1 and Torque seed 2
(97 hashes each to tick 1200), but the base's runs were still waiting at the machine's gate when the time ended. What stands in for it is the probe's per-tick row above, which is less than the whole state.

## Earlier work found and used
- `n45-king-smooth` (the causes), `n45-frame-cost` and `n45-late-waves` (pairs in turn, counting without `--spans`).
- d40's `WarmArts` had met the same swap with Rivet's strips and knew the boss pitch's name; `KingWarm` for collecting a little each frame.

## See it
`node tools/dev/run.mjs project/dev/arena/arena.tscn --windowed --fixed-fps=60 --boss=torque --boss-brain=on --duel-kit=on --stance=on --bot=boss --seed=1 --frames=C:/tmp/t.json --frames-ticks=280`

## Checks
- Lint: the commit hook passed on `df7f33e0a` (22 checks, one staged file). The last full lint passed on `585449585`, all 23; the tool tests were not run again, as nothing under `tools/` changed.
  An earlier full lint failed `kill_reel_scout.break.test.mjs` once, under load; not seen again.
- Unit, `--changed` against the base: 1075 passed, 0 failed, 2 skipped on `708d7c4a6`; then the 36 tests `585449585` reaches, all passed.
- Scenarios, `--changed`: 6 of 6 on `708d7c4a6`.
- **Neither unit nor scenarios ran on `df7f33e0a`**: the machine's gate was closed for the last ten minutes. The merge's gates must cover it.

## Written outside my own folders
`features/city/view/prop_cards.gd` (the cause at tick 32 sat there), `features/arena/prop_ahead.gd` (new), `tests/unit/test_first_hitch.gd` (new), `docs/decisions.md`.

## Found, not mine
The worst first uses left, by name:
- **Torque, ticks 64 and 76: 25 to 32 and 33 to 35 ms.** At 64 his walk sheet `p70/robot_thug_planted8_armed_walk.png` is loaded on the spot, under
  `bosses/torque/torque_body_view.gd:125`. At 76 it is most likely `bosses/torque/torque_acts.gd:92`, a plain `load()` of his acts sheet; I read that, I did not time it.
- **Street, seed 7:** a robot kind's first rig 15 ms (`arena_robot_rigs.gd`, tick 1292); the next block's floor 12 ms (`gauntlet_floor.gd`, tick 1553);
  `street_weight.gd` 7 ms (tick 1552); `hint_layer.gd` 42 ms on the first frame.
- **While the camera eases** (ticks 3 to about 60) the arena's whole floor is drawn again every frame, 2 to 8 ms: `arena_floor_view.gd:127`. Not a first use, but it is
  what makes the first second of a boss fight the dearest.
- **Street, seed 7, tick 662: 57 ms**, the worst of that run. Rivet's own blow sheet `p70/rivet_blows.png` is loaded on the spot (37 ms), under `character_rigs.gd`.
- **King, ticks 1908 and 3494:** cause not found. My King run had no slow frame there; the run with the night's other switches on was refused for a flag, and I did not get to it again.
- Single frames of 114 to 650 ms came once each, in runs of both sides, and not again at the same tick.

## For the owner
Nothing to decide.

## Still weak
- One bot and one seed for the times, on a shared machine at 50 to 90 % load. Nobody has played it with a hand on the stick.
- The picture runs end at tick 1210; the rest of a fight was not compared.
- **The last commit has no windowed run.** To close it: run the command above and read `props ahead: both pitches ready at frame N` in the log. N must be under 32.
- The street got one run, no before/after. I mended no street first use: the two worst there and in Torque's fight are outside my folders.

# n45 king-smooth: King's fight with his whole gang stays smooth

## How it is now against before
- Frames over 25 ms in a minute of King's fight, everything on: 60, 17 and 33 before; **5, 7 and 5 now**. Everything off had 20, 50 and 19.
- His dust costs a fifth of what it did, the circles of a coin volley about a tenth. Beaten guards who have sunk away cost nothing any more.
- Nothing looks or plays differently. Not mended: the frames at the very start of the fight, and one hitch from Dent's car (below).

"Everything on" is `--n45=on` with walk-collar, collar-rest and armed-body off, as Athena asked at 09:45. "Off" is the plain launch.

## What was expected, and whether it held
- The brief guessed at a first use brought by one of the switches. **It did not hold.** Without the probe, off had more slow frames than on in
  the first pair (70 against 40). There was no surplus to share out, so I did not try the six switches one by one.
- 12 of the 22 slow frames of 07:20 were the measuring probe's own: `--spans` walks the whole tree every 30th frame.
- The rest was steady work. A frame of this fight takes 14 to 17 ms here; when the machine is busy, the dear moments go over 25.

## The dearest causes, by name
Per-node pair, windowed, seed 1, 1800 ticks, ms a frame. All script work together: 11.8 -> 9.6. 5 to 10 % of each row is the machine, not me.

| cause | mean | worst 1 % |
|---|---|---|
| `king_ground_fx.gd`: dust, up to 192 circles, each a shape of its own | 0.87 -> 0.18 | 2.6 -> 0.4 |
| `king_body_view.gd` drawing: a volley of 144 circles, smoke, the slam's coins | 1.04 -> 0.65 | 4.0 -> 1.1 |
| `king_body_view.gd` stepping: rigs of guards and riders nobody can see | 1.98 -> 1.68 | 2.9 -> 2.7 |

The three nodes named in the brief are not it: `prop_occlusion` (tick 32) and `ghost_deploy_warm` (first frame) belong to the load, `dent_ready_car_view`
is below. All three cost the same with everything off.

## Earlier work found and used
`n45-frame-cost/REPORT.md` (many small shapes as one; compare work, not time; pairs in turn), `test_contact_print.gd`, the d40 notes on `KingWarm`.
Nothing was added to `KingWarm`: I found no first use of King's own that it misses.

## What landed (ef9d46c0b)
- `king_discs.gd`: circles laid into one shape, same corners, order and inks. Used by the volley, the slam's coins, the smoke, the dust.
- `GangFade.gone`: a guard who sank away, or a rider once the first phase is over, is no longer stepped.
- `king_volley.gd`: the volley's drawing, moved out of `king_body_view.gd` unchanged (that file is now 200 lines, from 231).

Taken back: nothing. Not built: keeping the drawing of King's car while it stands (about 0.46 ms, measured headless).

## See it
`node tools/dev/run.mjs project/dev/arena/arena.tscn --windowed --fixed-fps=60 --quit-after=3600 --boss=king --boss-brain=on --duel-kit=on --stance=on --bot=boss --seed=1 --n45=on --walk-collar-n45=off --collar-rest-n45=off --armed-body-n45=off --hitch-log=C:/tmp/king.jsonl`,
then `node tools/perf/hitches.mjs C:/tmp/king.jsonl`. Count without `--spans`.
Takes: `C:/Users/kazda/kiro/gtai-masters/n45/king-smooth/`, a volley before and now. The two pictures are the same file to the byte, as they should be.

## Measured
Windowed, 3600 ticks (60 s), frames over 25 ms after the first second, in the order played:

| round | first | second | third | CPU of the machine |
|---|---|---|---|---|
| seed 1 | before 60 | now 5 | off 20 | 62 to 82 % |
| seed 2 | now 7 | off 50 | before 17 | 71 to 89 % |
| seed 1 again | off 19 | now 5 | before 33 | 62 to 76 % |

- The machine's speed swings these counts: in round 1 "before" ran on a slower machine than "now". Round 3 is the fair one (the sim's own step, the
  same work on both sides, took 1.31 and 1.32 ms), and in round 2 "now" had the slowest machine.
- Only ticks where that step took equally long: drawing work 4.8 -> 3.3, 5.5 -> 4.2, 5.3 -> 3.6 ms a frame; its worst 1 % 10.1 -> 6.4, 10.4 -> 6.6,
  12.0 -> 5.7. Draw calls 460 -> 400.
- "Off" is another fight (two switches change what the guards do), so off against on compares two fights, not one tape.
- 144 circles alone: 3.3 ms one by one, 0.36 ms as one shape.

**Same fight:** state hashes equal at every 30th tick, before against now, seeds 1 and 2 (3300 ticks) and 7 (from phase 2, 1500 ticks).
**Same picture:** 108 of 108 stills equal to the byte, 1280x720: seed 1 to tick 1470, seed 7 from phase 2 to about tick 1770. In 28 pictures of 144
random circles, one pixel of one picture differed. King on foot in his last phase was not compared by picture.
Seed 1's hashes, stills and first round are from just before the last tidying (a move between files, the same constants under another name);
seeds 2 and 7 and round 3 are the committed code.

## Checks
- Unit, `--changed=int-n45`: it took the whole suite: 8890 passed, 0 failed, 3 skipped.
- Scenarios, `--changed=int-n45`: 50 passed.
- Lint: all 23 pass (full run at the committed code).

## Written outside my own folders
`project/tests/unit/test_king_discs.gd` (new), one line in `docs/decisions.md`. `guard_room.gd` and `guard_rules.gd` are unchanged.

## Found, not mine
- **Dent's car driver** costs a frame of 30 to 41 ms the first time a car can be marked, with on and off alike (seed 1: tick 1021 or 968; seed 2: 935 or 930):
  `project/features/souls/dent_ready_car_view.gd:37` calls the driver's first `drive`, about 13 ms and two pipelines. It should be warmed with the
  souls (`GhostDeployWarm`). I left it, as the folder is not mine. It is the clearest single hitch left.
- `prop_occlusion.gd` takes 22 to 31 ms at tick 32, when the camera eases to the boss. On and off alike.
- `--spans` and a count of slow frames do not go together: `tools/night/play_pass.mjs --spans` reports its own rescans as stutter.
- For late-waves: `features/souls/ghost_form_hud.gd` draws for 0.36 ms every frame and 12 ms on the first one.

## For the owner
Nothing to decide.

## Still weak
- Two frames of 72 and 90 ms, one with on (before) and one with off, sat in the sim's own step. Neither came back on the same seed, so I
  take them for the machine; not proven. Frames of about 30 ms at ticks 1908 and 3494 of seed 1 did come back, and I did not find their cause.
- One bot, two seeds, a minute each, on a shared machine. Nobody has played it with a hand on the stick.
- King's rigs (1.7 ms a frame) are now the dearest single row, and all of it is bodies one can see.

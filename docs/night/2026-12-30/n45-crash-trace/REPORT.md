# n45 crash-trace: report

No switch: a plain fault. Worked 22:33 to 23:25 on 30 December 2026.

## Now against before
1. A read that can fell the engine (exit 3221225477) stood in the drawing of every car. It is gone, and lint refuses a new one.
2. Cars turn through all nine drawn angles in every launch. Before, two to four of the nine car kinds did, and which ones was luck.
3. An engine that dies now leaves its trace in one folder outside the worktree.

**Is it the crash of card-steady? Probable, not proven.** Its log went with its worktree, and the chase did not crash again for me, with the old code
either (16 runs of seed 5). What speaks for it: the same exit code, a run that draws cars, and a fault that depends on where things lie in memory.

## What was expected, and whether it held
- *The graphics driver:* no. The reports of 21:56 are old ones that Windows sends again every few hours; their dumps date from 14 November to 27 December.
  The driver's last own entry is of 27 December, 03:52. Both engines that crashed were headless.
- *The native city library or the threads:* nothing found. The native entry points I read check their bounds; not every line was read.
- There was a **second crash** tonight that nobody had reported: armed-walk's unit run at 08:49. Its backtrace led to the cause.

## The cause
`const X: Dictionary[String, PackedInt32Array] = {...}` read as `X[key]` with a variable key. Godot 4.7.2 keeps a plain Array there and reads it as a
packed one: foreign memory. Strings crash at once, numbers come back wrong and crash now and then. No warning, no script error. The smallest case (0.2 s)
and the table of safe and unsafe forms are in `JOURNAL.md`.

## Earlier work found and used
- `docs/decisions.md`, 2026-11-11 texture-threads: the headless texture race. Its guard is in place at every loader I found, so it was not this.
- A comment in `project/features/characters/rivet_gun_diag.gd` had noted the same subscript "reads as 0.0"; nobody had followed it.

## Landed (`3a4e7c997`)
- `project/features/vehicles/vehicle_views.gd`: `.get()`. The same mend in `project/dev/showcase/parts_board_run.gd` (parses; not run).
- `tools/lint/checks/const-packed-read.mjs`: refuses the read. It names the old line and finds no other in the project.
- `tools/lib/crash_log.mjs`, called by `runGodot`: code, scene, seed, tick, script line, last 25 lines and the whole log, in `%LOCALAPPDATA%/gtai/crashes`.
- Nothing was taken back.

## See it
`node tools/dev/run.mjs res://dev/showcase/vehicle_turn.tscn --windowed -- --view=tilt70 --ppm=64`; kept crashes: `node tools/lib/crash_log.mjs`.

## Measured
| | before | now |
|---|---|---|
| car kinds with in-between drawings, by launch (real project) | 2, 2, 4, 2 of 9 | 9, 9 of 9 |
| tiny project, the same read over up to 4000 memory layouts | 5 of 5 engines crashed within a second | the one engine that finished: 4000 of 4000 right |
| seed 5 on foot, 60 s: 150 logged lines (places, health, kills) | | the same lines |

| Runs without a crash | runs | game minutes |
|---|---|---|
| old code, seed 5 on foot, headless | 16 | 16.0 |
| new code, on foot, headless (seeds 5, 21 to 26) | 7 | 7.0 |
| new code, by car, headless (seeds 21 to 25) | 5 | 3.8 |
| new code, windowed (on foot seeds 2 to 5, by car seeds 1 to 4) | 8 | 5.3 |
| new code, ended early while the city loads or streams | 10 | 0.4 |

New code: 30 runs, 16.5 game minutes, 0 crashes. That is too little to prove a rare crash gone; the tiny case is the proof, not these runs.

## State
- Lint: 24 of 24. Unit: 29 passed, 0 failed (four car files and `test_crowd_readback`); the new test in `test_vehicle_views` failed before the mend.
- Scenarios: `car_combat`, `vehicle_drive`, `vehicle_yield` passed. Tool tests: 95 passed (launcher, crash record, plug-ins, smoke) and the 5 of the new check.
- Full suites not run, as the brief says.

## Written outside my own files
`vehicle_views.gd`, its test, `parts_board_run.gd`, the new lint check, one row in `tools/README.md`, two lines in `docs/decisions.md`.

## What a player will not notice
In fast traffic the finer turning is hardly seen; it shows on a car that turns slowly near the camera. The pair is a turntable, not a street.

## Found, not mine
- card-steady's seed 9 "without a log" was most likely no crash: its script cut each run off after 300 s, time at the load gate included.

## For the owner
Nothing to decide.

## Still weak
- The release engine was not tried: it refuses `--path`, and I did not build an export. The mend is right there too, since it avoids the read.
- The long frames of first-poses (747 and 970 ms, seed 2, tick 1741) were not looked into. Seed 2 ran windowed without a crash; its frames were not timed.
- The game itself still vanishes without a word if an engine dies. A note at the next start would need a marker file; not built.
- The check reads text: a const reached through a `preload` alias is not seen.
- Only runs through `runGodot` are recorded, not a game started by hand.

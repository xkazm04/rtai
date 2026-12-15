# n41 printworks

## How it plays now

The shuttered loading bay now has a working newspaper press. Two flywheels and their pinions turn in opposite directions, a striped platen comes down every two seconds and sheets pass along the right belt. The same stroke cuts the shop light across the paving. Rain breaks that light into short reflected strokes. Reduced motion holds the machinery and its reflections still.

The press lives on one retained quad per loading bay in the street window. The stage tick, sky and rain are shader inputs. No new prop, collision, CPU floor rebuild or simulation input is needed. It draws under furniture and cars. Branch n41-printworks started at 520f14771. The integrated version anchors the press in the same 48 px/m coordinates as its frontage. A new assertion checks the mounted position.

## Run it

Open the gauntlet with these user arguments.

```sh
--pick-view --bot=average --seed=11 --start-loadout=ghost_dent --pick-filter=ghost --n40=on --sky-n39=rain --printworks-n41=on
```

Look along the north edge of the road in wave 1. Turn off --printworks-n41 for the original loading doors. Use --sky-n39=day to compare the belt and plate contrast. Seed 3 also opens on this block.

## Evidence

- GUT passed 19 tests in three scripts including four new checks for bounds, mounting, held draws and retirement, tick timing and reduced motion. The initial runs caught unsafe Variant use in the tests and a reserved shader constant, both corrected.
- gdformat --check and gdlint passed for all three GDScript paths. The tracked diff passed git diff --check.
- D3D12 Godot 4.7.2, 1280 × 800 at fixed 60. I inspected the seed 11 street at daylight and in rain, including matched frames with the flag off. The local review folder holds bay_pair.png (same tick 400, off over on), stroke.png (ticks 300, 360 and 400) and day_rain.png (tick 500).
- The lower 464 rows of the full frames matched exactly at ticks 400 through 800 sampled every 100 ticks. At 300 the maximum grey difference was one level. At 900 there was a local difference at a wreck. Both rain logs show the same hit count, squad cover claim at tick 518 and the same exit warnings about outstanding resources. This compares the pictures and logged events, with no simulation hash claim.
- The test and capture commands below run in the printworks worktree. Replace ABS_DIR with an absolute output directory.

```sh
node tools/tests/run_unit.mjs --select=test_gauntlet_printworks,test_gauntlet_floor_blocks,test_rain_place
node tools/dev/run.mjs project/dev/n40_gfx/street_take.tscn --windowed --fixed-fps=60 --bot=average --seed=11 --n40=on --sky-n39=rain --street-take=200,900,20,ABS_DIR --printworks-n41=on --pick-view --start-loadout=ghost_dent --pick-filter=ghost
```

## Still weak

- Cars and the parapet occlude much of the reflection. The platen and wheels are clearer than the sheets on the short belt, especially in rain. Repeated loading bays can show two identical presses on the same beat.
- After integration review, the director filmed the corrected frontage in daylight, dusk and rain and confirmed wave eight in the seed 4 log. In two seed 11 pairs, 489 samples each from ticks 300 through 740, median draws rose from 939 to 941. Wall p99 went from 21.75 to 20.16 ms, then from 23.84 to 22.05 ms in reverse run order. Shared load rules out a speed claim. No hand play.

## Calls for the owner

- Keep the press on the loading bay only? I recommend keeping this placement for the trial. A second frontage should have a different silhouette.

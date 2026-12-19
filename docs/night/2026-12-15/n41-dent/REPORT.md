# n41 Dent — the driver takes his seat

## Design note and how it plays now

- Before, thin brackets marked one of two similar parked cars. The car left on the press and the eye had to find the start of the throw retrospectively.
- Now, the bracketed car has a teal driver gripping the wheel. The springs dip as Dent commits, he transfers into his full-sized apparition and a hubcap rolls back across four tyre scars.
- All timing follows the existing tick and target. The visual suspension offset reaches zero on landing. Reduced motion keeps the driver and tread marks while dropping the animated arrival, rocking, wheel dust, bouncing cap and suspension displacement.

## What landed

The experiment is off by default. `--n40=on --dent-n41=on` enables it on this branch. Toggle only the second argument to compare.

- `project/features/souls/dent_cab_view.gd` reuses the shipped crash-test dummy rig. The driver fades as the existing apparition appears over six ticks. An earlier take held the driver through the flight, showing Dent in two places.
- `project/features/souls/dent_bay_view.gd` paints the marks from the retained launch record even after the body reference clears. The last mark fades at tick 140 after the throw.
- `project/boot/collect_call/view/stage_view.gd` and `project/features/vehicles/vehicle_stage_cards.gd` place the plate at the same offset for flat and tilted views. The shadow, physics body, cooldown and damage stay on their original trajectories.

## Evidence

I inspected matched frames from two gauntlet bot captures at 1280 × 720, 60 fps. Run `node tools/film/take.mjs gauntlet --out=build/after.mp4 --unit=tick --from=150 --frames=215 --keep-frames -- --pick-view --bot=average --seed=3 --start-loadout=ghost_dent --pick-filter=ghost --n40=on --dent-n41=on`. The control used 165 frames, starting at the same tick, and omitted the final flag.

The review folder contains dent-compare.mp4 (same frames, before above and after below), dent.mp4 (uncropped) and dent-strip.png (six crops showing the driver, pickup and aftermath). In both takes, the same car leaves by frame 96 and the blast appears on frame 104 of the clip. This is a visual timing check, not a replay hash comparison.

`node tools/tests/run_unit.mjs --select=test_dent_cab_view,test_souls_n40_answer,test_souls_n40_curb,test_souls_n40_fling,test_vehicle_stage_cards,test_dent_spectral_top` passed 36/36. The existing top-view test in `project/tests/unit/test_vehicle_stage_cards.gd` logged one orphaned MultiMeshInstance2D at shutdown. The seven new tests in `project/tests/unit/test_dent_cab_view.gd` reported none. gdformat and gdlint passed on the touched scripts.

## Still weak

- The first two branch captures exposed a crate drawing under the car. Integration commit 4bb42c6d0 fixes the cached street furniture and its shadow. The new comparison in bay.mp4 and overhead.mp4 use that correction.
- The driver is a spectral projection over the roof. At play scale it can read as a badge. The cap is easiest to see on the six-frame strip.
- The first bot take forced the 70-degree camera. The director added overhead and street films, plus a staged pair of matching sedans where choosing Ohm cancels the ready opportunity. No human playtest or quiet-machine performance measurement.

## Calls for the owner

1. Keep the driver visible while Dent is unlocked and ready? I recommend yes. This identifies the car before the press even when its neighbour uses the same paint.
2. Keep the rolling cap? I recommend yes if it still reads against the corrected street. The wheel marks alone are the reduced-motion version.

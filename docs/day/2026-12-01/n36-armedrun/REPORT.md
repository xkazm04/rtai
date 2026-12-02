# RTAI armed run, 1 December 2026

## A1. Six matched takes

`M/` = `C:/Users/kazda/kiro/gtai-masters/n36/armedrun`. Start with the plasma rifle at 32 px/m.
Each movie puts `--armed-run=off` on the left and `on` on the right. The six n35 retakes use
seed 1, wheel controls and the same scripted sprint around the gauntlet street. Movie Maker
initially recorded its 1280 × 800 project viewport despite the 1920 × 1080 window request.
The replacement runner sets the project viewport before Movie Maker starts. It verifies
1920 × 1080 at 60 fps and the exact frame count on each raw before encoding the pair.
Clip frame numbers below start at zero after the trim. The review order and counts are in
`M/frames.json`. The untrimmed census counts every frame faster than walking speed with the
named gun out.

| Gun | Fast frames per arm | Standing frames, off → on | Drawing swaps, off → on | Shot frames without a measured muzzle, off → on | Film |
|---|---:|---:|---:|---:|---|
| Plasma rifle | 1,456 | 633 → 0 | 216 → 0 | 261 → 0 of 707 | `M/plasma_rifle_32ppm_off_left_on_right.mp4` |
| Pistol | 1,460 | 320 → 0 | 112 → 0 | 156 → 0 of 364 | `M/pistol_32ppm_off_left_on_right.mp4` |
| Gatling | 1,152 | 891 → 0 | 78 → 0 | 270 → 129 of 931 | `M/gatling_32ppm_off_left_on_right.mp4` |
| Flamethrower | 1,157 | 846 → 0 | 45 → 0 | 40 → 0 of 887 | `M/flamethrower_32ppm_off_left_on_right.mp4` |

With the pistol or rifle, the left-hand boots stay together and slide through the shot. On
the right the next foot extends while the round is still visible. The pistol and rifle went
from 29.0 and 29.5 px of glide per trigger-latch rise to zero. Holding the Gatling or flamer
on the left makes the slide last most of the burst. On the right the barrel and hose bob with
the step. The 129 remaining Gatling frames use the fallback origin for the hidden rear barrel.
Of those, 125 aim directly away and four are adjacent to that facing. Every measurable
muzzle on the four enabled takes published within
0.001 screen px of its frame's point.

The rifle turns its muzzle left on the down-left shot. Clip frame 48 catches the flash at
the barrel and frame 50 catches the bolt traveling down-left as his next foot extends.
The two camera-axis shots keep the owner's across-body hip-fire pose. Frame 24 shows the
toward-camera shot. At frame 108 the rifle flashes alongside the far hip and the shot
travels up-screen. See
`M/plasma_rifle_64ppm_flash_f48.png`, `M/plasma_rifle_64ppm_bolt_f50.png` and
`M/plasma_rifle_64ppm_hip_f24.png` and `M/plasma_rifle_64ppm_away_hip_f108.png`.
The pistol profile flash is in `M/pistol_64ppm_flash_f60.png`.
Both four-second source pairs are kept in `M/plasma_rifle_64ppm_off_left_on_right.mp4` and
`M/pistol_64ppm_off_left_on_right.mp4`.

The capture tool is `tools/armedrun_n35/take.mjs`. For example, run
`node tools/armedrun_n35/take.mjs --gun=plasma_rifle --ppm=32 --frames=1500 --from=300 --out=<masters>`.
The 32 px/m pistol and rifle use 1,500 frames trimmed from 300 (20 s). The Gatling and
flamethrower use 1,200 trimmed from 300 with `--tap=1` (15 s). The 64 px/m pairs use 480
trimmed from 240 and a 900 × 700 crop per arm. The published comparisons measure
1440 × 720 at 32 px/m and 1800 × 700 at 64 px/m.
An intermediate change to the census failed Godot's typed parse during the pistol retake.
The corrected probe passed the parse check and the complete pair was re-filmed. The take
tool now keeps its raws private until the replacement encode passes its frame-count check.

## A2. Mutation

The first run at `7099e4898` exercised all 16 generated faults with
`test_rivet_armed_run,test_rivet_walk`. Twelve of 13 compilable faults failed the tests
(92.3%). Three attempts to subtract strings failed compilation. There were zero timeouts.
The survivor cleared the loaded flag after reading the table. The coordinates remained
correct, but every frame rebuilt 1,588 points. The regression test retains a gun's parsed
frame map and checks its identity across a subsequent point lookup.

The sweep command was
`node tools/mutate/mutate.mjs --file=project/features/characters/rivet_armed_run.gd --max=20 --tests=test_rivet_armed_run,test_rivet_walk --scratch --json`.
The shared mutation slot stayed occupied until the lane's 20-minute cutoff for a second
full sweep. I rechecked the single survivor directly with both requested GUT suites in
an isolated, already-imported project. At `0ec7fd778` all 26 tests passed. Replacing
`_loaded = true` with `_loaded = false` at line 54 caused exactly the new cache test
to fail, with the other 25 green. Both revisions contain the same committed selector.
Across the complete sweep and this targeted recheck, the tests detected all 13 compilable
faults. The separate results are in `evidence/n36/armedrun/mutation-before.json` and
`evidence/n36/armedrun/survivor-recheck.json`.

## A3. Mini nuke and p55 guns

The base kept the stride for 12 of 14 arsenal guns at p70 and 4 of 14 at p55. Both pitches
now cover 14 of 14 for walking and running (56 gun, pitch and gait combinations, including
the shotgun's stand-in). The Molotov throw and the four melee weapons still take their
action poses. The existing `--armed-run` switch controls the change.

The p70 mini nuke adds 64 run and 28 walk points. Its back hides the tube in four walk cells.
At p55 the pistol and plasma rifle show a barrel in the rear run row. The Gatling shows
the barrel cluster to the left of the backpack on both gaits. Measuring those 28 cells
raises p55 coverage from 344 to 372 points. On the high-bobbing rows, measuring the visible
edge in each cell keeps the point on the cap when patch matching jumps to an ear or a boot.
The table now has 1,588 points, up from 1,468. See `M/mini_nuke_muzzles.png` and
`M/p55_rear_muzzles.png`.

The other ten p55 guns use the empty-hand stride plus the separate held sprite. That sprite
already supplies the barrel tip as its grip follows the animated claw. The shot now keeps
this drawing through the latch. This also covers the p70 shotgun. The player-facing decision
is recorded as `rivet/armed-run-coverage` in `docs/decisions.md`.

The selector and tests are in `project/features/characters/rivet_armed_run.gd`,
`project/features/characters/rivet_walk.gd` and `project/tests/unit/test_rivet_armed_run.gd`.
`tools/art/rivet_grid_muzzle.py` reproduces `project/data/tables/rivet_grid_muzzle.json`
with `--check`. The p55 take pins the combo boss pitch in
`project/dev/armedrun_n35/armed_run_take.gd` via the take tool's `--boss-pitch` option.

| Additional 32 px/m take | Fast frames per arm | Standing frames, off → on | Drawing swaps, off → on | Glide per latch rise, off → on | Shot frames without a measured muzzle, off → on |
|---|---:|---:|---:|---:|---:|
| Mini nuke, p70 | 1,151 | 32 → 0 | 10 → 0 | 30.3 → 0 px | 10 → 0 of 35 |
| Hand cannon, p55 | 1,160 | 102 → 0 | 34 → 0 | 27.7 → 0 px | 36 → 0 of 119 |

At mini nuke frame 216 the flash clears the painted end cap with Rivet's boots apart.
At hand cannon frame 36 the off arm pulls his boots together while the on arm carries
the gun through the next step. The held sprite supplies the measured muzzle on all
119 hand cannon shot frames. Compare `M/mini_nuke_32ppm_off_left_on_right.mp4` and
`M/hand_cannon_32ppm_p55_off_left_on_right.mp4`. The mini nuke close-up is
`M/mini_nuke_64ppm_flash_f36.png` from `M/mini_nuke_64ppm_off_left_on_right.mp4`.

## Verification

The film index contains nine paired movies (the six requested plus the three A3 proofs),
six frame-exact PNG stills and two annotated measurement sheets. All 18 raw recordings
passed the 1080p60 checks. Each of the six PNGs matched its decoded source frame
pixel for pixel. The masters directory contains zero raw AVIs.

The branch-base test map selected 354 GUT tests. All 354 passed, with zero skipped
(`node tools/tests/run_unit.mjs --changed=28ab137b1`). All 20 lint checks passed.
The muzzle generator reproduced the checked-in JSON, and the debt ratchet passed.

All 68 scenarios passed across the initial run and nine recovery groups. The single
suite process exited with status 1 after reporting 20 passes and stopped during
`corpse_horde` without a diagnostic. That case passed alone in 34.6 s. The remaining
47 passed in groups of up to six. City replay matched at all 20 checkpoints, and
the 60-second replay passed. No digest needed a new value.

The lane used zero generated images and the existing default-on `--armed-run` flag.
The decisions entry records the measured launcher and held-gun behaviour. Enemy
register waivers retired, director requests and open owner calls are all zero.
Next step is director integration of `n36-armedrun`. Lane time was about 98 minutes.

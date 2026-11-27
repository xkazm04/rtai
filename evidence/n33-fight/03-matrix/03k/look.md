# Hand-cannon kill at 64 px/m

The muzzle flash catches each target standing. By +6 all five are down, and each slides along the street in the same fallen drawing through +15, +30 and +50. The riot cop's shield and the rocket trooper's launcher are visible beside them.

Seed 1, tilt 70 degrees, one primary press per strip. The five PNGs in this directory are the fixed cells. The matching files under `before/` came from a temporary checkout of `20e25eb70ee354155d4a695b6c2109ab42e232e8` with the matrix pinned to that revision. The upper strips show wounds at +0, +2, +6, +12 and +24. The lower strips show kills at +0, +6, +15, +30 and +50. The lethal crop follows the visible bounds at native resolution so the longer lying cards fit.

| Human | Wound travel at +24 (m) | Kill travel at +50 (m) | Kill travel cosine | All pieces settled (ticks) |
|---|---:|---:|---:|---:|
| Patrol cop | 0.342 | 4.906 | 0.9997 | 102 |
| Riot cop | 0.342 | 4.906 | 0.9997 | 102 |
| SWAT | 0.342 | 4.906 | 0.9997 | 102 |
| Contractor | 0.342 | 4.906 | 0.9997 | 102 |
| Rocket trooper | 0.342 | 4.906 | 0.9997 | 102 |

Travel is measured in the street plane from the pre-contact position. For a survivor it includes the rig's reaction carry. For a blowback kill it uses the simulated body piece. The cap is excluded from travel and included in the all-pieces-rest check. The shipped knockdown's full authored travel is 0.90 m. Each kill exceeds even that full distance by +50.

## Matched gauntlet take

The fixed cells were rendered again with the matrix pinned to `ee73e5f10154c34aab28d8aaa78bf003f08d4197`. All five lethal strips reproduced the pre-commit look pixel for pixel. Only the first non-lethal riot-cop frame differed between captures. The five PNGs here are the pinned capture.

The side-by-side film is `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/hand_cannon_kill_before_after.mp4`. The average bot naturally drew the hand cannon in seed 29, wave 3. Both takes use movie frames 3420 through 4619 at 64 px/m. At 16.88 seconds the last shot kills on simulation tick 3949 (movie frame 4433). Both runs recorded 60 ticks to settle and opened the cards at frame 4508. The film uses the same native-resolution crop on each side. FFprobe measured 1920 x 1080, 60 fps, 1,200 frames and 20.000 seconds.

The reaction digest held at 1400046892. The brutality scenario report matched the starting revision byte for byte and the 3,600-tick replay retained its pinned final hash. All three scenarios passed on each revision.

## Checks

The three focused blowback tests passed. The changed suite passed 4,703 tests and skipped two. The radio-station test in `test_audio_driving.gd` passed on its isolated retry in both runs. Full lint passed all 19 checks, and all 13 fight-tool tests passed.

At `ee73e5f10`, mutation testing sampled 20 of 29 candidates in `kill_blowback.gd` with `test_kill_blowback` as the oracle. The score was 20 killed / (20 killed + 0 survived), 100%. No timeouts or invalid mutants.

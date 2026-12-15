# Rivet plants a foot

## How it plays now

On a reversal the claw carries on for a beat as the boots go the other way. The barefoot walk and run keep the existing painted contacts. Within a held drawing the foot moves against the ground travel, with a four world-pixel limit. The entire body pivots rigidly to keep the collar together. Both profiles and the two diagonals facing the camera use it. Other rows, weapons, flight contacts, rolls and guard poses keep their original treatment.

## Evidence

`project/features/characters/rivet_plant.gd` runs after the ordinary card placement. It reads the distance phase. It moves the print inside the cell and leaves the guard anchor, movement and hit checks alone. Reduced motion skips the effect.

From this worktree run `node tools/dev/run.mjs project/dev/rivet_motion/plant_course.tscn --windowed --fixed-fps=60 --rigs --clean --start=pad --ppm=64 --view=tilt70 --n40=on --rivet-n41=on`. For 55° use tilt. For the control turn the last switch off. The course uses recorded inputs for a figure eight, stop, reversals and a roll to guard. In paired headless 55° runs guard became active on tick 389 both times.

The same switches with `project/dev/rivet_motion/walk_slide.tscn`, --ppm=64 and --out=ABS_DIR (omit --rigs, --clean and --start) recorded 240 rendered frames per pitch per arm. `python -I tools/film/foot_slide.py ABS_DIR` measures the right profile. Numbers below are mean sole travel in pixels within one held drawing, followed by mean net drift across the stance.

| Pitch | Speed | Travel before | Travel now | Drift before | Drift now |
|---|---:|---:|---:|---:|---:|
| 55° | 1.8 m/s | 9.89 | 1.24 | 1.02 | 1.01 |
| 55° | 3.2 m/s | 44.46 | 30.42 | 1.22 | 1.34 |
| 70° | 1.8 m/s | 8.16 | 1.37 | 0.68 | 0.68 |
| 70° | 3.2 m/s | 45.04 | 30.33 | 0.94 | 0.41 |

GUT passed 29 tests across test_rivet_plant, test_rivet_walk, test_guard_view, test_stride_match and test_rivet_beat_guard. Both headless course arms logged the same kill effect sampler error and resource warnings at shutdown. The windowed footage completed at 60 fps fixed capture speed. No manual play.

## Still weak

The run saturates the cap early. Slide remains between drawings and across a full stance the drift can rise slightly. The pixel ruler measures the profile only. The mirrored diagonals have geometric tests and filmed turns. These are small corrections at normal zoom.

## Calls for the owner

- Keep the walk plant? I recommend yes. The measured hold is much steadier.
- Keep the same limit for a sprint? I recommend testing the turn by hand first. A larger correction could make the chassis bob.

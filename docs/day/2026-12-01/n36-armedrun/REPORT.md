# RTAI armed run, 1 December 2026

## A1. Six matched takes

`M/` = `C:/Users/kazda/kiro/gtai-masters/n36/armedrun`. Start with the plasma rifle at 32 px/m.
Each movie puts `--armed-run=off` on the left and `on` on the right. The six n35 retakes use
seed 1, wheel controls and the same scripted sprint around the gauntlet street. Movie Maker
captured at 1920 × 1080 and 60 fps. The comparisons crop around Rivet at native resolution.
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
the step. All 129 remaining Gatling frames use the fallback origin with the barrel hidden
behind Rivet's back. Every measurable muzzle on the four enabled takes published within
0.001 screen px of its frame's point.

The rifle turns its muzzle left on the down-left shot. Clip frame 48 catches the flash at
the barrel and frame 50 catches the bolt traveling down-left as his next foot extends.
The toward-camera shot keeps the owner's across-body hip-fire pose. See
`M/plasma_rifle_64ppm_flash_f48.png`, `M/plasma_rifle_64ppm_bolt_f50.png` and
`M/plasma_rifle_64ppm_hip_f24.png`. The pistol profile flash is in `M/pistol_64ppm_flash_f60.png`.
Both four-second source pairs are kept in `M/plasma_rifle_64ppm_off_left_on_right.mp4` and
`M/pistol_64ppm_off_left_on_right.mp4`.

The command was `node tools/armedrun_n35/take.mjs` with the weapon ID and the masters directory.
The 32 px/m pistol and rifle use 1,500 frames trimmed from 300 (20 s). The Gatling and
flamethrower use 1,200 trimmed from 300 with `--tap=1` (15 s). The 64 px/m pairs use 480
trimmed from 240 and a 900 × 700 crop per arm. ffprobe verified the frame counts and 60 fps.
An intermediate change to the census failed Godot's typed parse during the pistol retake.
The corrected probe passed the parse check and the complete pair was re-filmed. The take
tool now keeps its raws private until the replacement encode passes its frame-count check.

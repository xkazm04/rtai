# n32-g17: armed Rivet gauntlet take, before | after the rivet_bob rows - NO DIFFERENCE FOUND (identical frames)

Started 06:14, written 06:30.

## Setup
- Seed 7, `--pick-filter=ghost_`, bot average, wheel controls, 32 px/m, 1920x1080, `play_take.mjs`. Probe on `f09b42d73` (1500 ticks, `build/n32/g17/after_probe`): wave 1 cleared at about tick 560, wave 2 running by tick 1125; Rivet holds a small blade-like item in the right hand while running (zoom `build/n32/g17/zoom1125.png`). The card name is not logged; the only offer known from the director's find is +10 % Speed / Kerf (ghost) / Electro Baton, so with ghost skipped the held item is most likely the Electro Baton, but this was not confirmed from a log.
- Take: ticks 700-1900 (20 s) per arm, `--rev=d772bcb6b` (before) and `--rev=f09b42d73` (after); side film `build/n32/g17/rivet_armed_side.mp4` (20.0 s).

## Result
- Stills at ticks 1000, 1300, 1600 are byte-identical between arms (md5), the whole 20 s is the same sim.
- `take_crops.py` (box 835,385,240): frames 400-439 (running, Rivet roughly stationary in view): helmet top y 83-89, range 6 px, both arms. Frames 700-739: range 78 px, both arms (the camera/Rivet moved, a whole-body travel, not bob), identical a and b numbers.
- The two crop pairs I looked at (frame 420, 720) show the same pose, same arm, same held blade in both arms.

## Honest read
The bob rows did not change anything for this held item: either the item (starter or picked) has no `rivet_bob.json` row, or its row is neutral at this stance. This take does not show the 19 -> 3 px lab result; that result still stands only from the lab (g12). To see it, a seed whose bot takes one of the 26-row weapons (gloria, molotov ...) is still needed.

## Files
`build/n32/g17/{after_probe,d772bcb6b,f09b42d73,crops_400,crops_700,rivet_armed_side.mp4}`; masters `gtai-masters/n32/ground/item4/{rivet_armed_side.mp4,cops_w1_side.mp4,rivet_armed_pair_00420.png,rivet_armed_pair_00720.png}` plus 4 entries in `frames.json`.

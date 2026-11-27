# n32 ghost 07d: Dent shove at tick 4957, before (c81235e33) | HEAD, same tick in play

Seed 2, `--from=4837`, 420 frames, 1920x1080, 60 fps, 32 px/m. The Dent deploy fires at film frame 132.
Deploy logs: `build/n32/s07d/film/{before,head}.json` are identical apart from the `frame` field: deploy 8 press 4942,
tick 4957, wave 5, 1 hit, 0 kills, near 2, on both; deploys 1-7 identical. No divergence before 4957
(frame at ram -10 differs by pixel-mean 0.34 only, from 10 ticks later 22-43: the runs part at the ram).

Sheet `07d-sheet-4957.png`: columns ram -10, +10, +30, +60, +90 (5x2, not 3x2), before row over HEAD row,
crop 640x360 around Rivet. `07d-zoom-4957.png`: +30 and +60, 2x with a 1 m (64 px) grid, before left, HEAD right.

## What it shows
- -10 and +10: identical (the ram's blast and the walker in it are the same, the shove has not separated them yet).
- +30: the ram trail (debris line) is the ram line. Before: the surviving orange walker stands 85 px
  (1.3 m) under the line, directly against Rivet, who is on the line. HEAD: the walker is about 170 px
  (2.7 m) under the line, off to the right, and the line next to Rivet is empty (a dead cop lies on it).
- +60: before, the walker is on top of Rivet, about 0.8 m from the line. HEAD, the walker is about 200 px
  (3.1 m) below the line and Rivet about 2 m below it; the line itself is empty.
- +90: both sides have the walker back on Rivet (before: it is attacking in a red ring; HEAD: it is
  adjacent too, one hit-mark). Mean diff stays high (40) only because the camera and positions differ.

## Answers
- Shoved machine vs the ram line: before 1.3 m (+30) and 0.8 m (+60); HEAD 2.7 m and 3.1 m.
  So HEAD carries it about 1.4 to 2.3 m further off the line.
- Rivet's path along the ram: on HEAD it is clear at +30 and +60 (no machine on the line, only a corpse);
  on before the walker is on the line next to him, i.e. the path is not clear.
- Limits: one machine, one deploy, and it is back on Rivet within 90 frames on both, so the shove buys
  roughly 1 to 1.5 s of clear lane, not a lasting gap. Camera follows Rivet, so distances are measured
  against the debris line in each frame, not across frames. Measures are read off the zoom grid by eye
  (about +-0.2 m).

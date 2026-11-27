# n32 ghost 07d report

Same-tick before | HEAD of Dent's deploy at tick 4957 (seed 2): done. Read: `evidence/n32/ghost/07d-read.md`.
- Finding: deploy identical on both (tick 4957, 1 hit, 0 kills; runs identical before it). From +30 the survivor sits
  1.3 m (before) vs 2.7 m (HEAD) off the ram line, +60 0.8 vs 3.1 m; HEAD's lane next to Rivet is clear, before has the
  machine on him. Both have it back on Rivet by +90: a 1 to 1.5 s clear lane, not a lasting gap. One machine, one deploy.
- Files: `07d-sheet-4957.png` (5 columns x 2 rows, not 3x2), `07d-zoom-4957.png`, master
  `C:\Users\kazda\kiro\gtai-masters\n32\ghost\k3-dent-shove-same-tick-32ppm.mp4` (15.3 s, 1600x450 ffprobe), frames.json entry at the front.
- Commands: `node build/n32/s07d/film.mjs <head|before> <tree root> 4837 420` (runGodot, lane lock "07d <pid>", HEAD 64 s,
  before 79 s, no mem-budget wait); before tree = sparse `git worktree add build/n32/wt07d-before c81235e33` + project/override.cfg
  + native dlls from project/native/bin + one `--import`; crop `build/n32/s07d/crop.sh`. The film snapshot of tools/film was not tried (sparse tree was quicker).
- Deviation: the before tree's one `--import` ran with the raw GODOT_BIN (under the lock), not runGodot. Tree removed.
- Could not: separate shove from the machine's own walk beyond the debris-line reference; no second deploy pair exists.

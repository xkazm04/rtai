# n32 g15: wave 1 cop walk take, main | HEAD (item 4 cops)

- Commits: before `71ef7a745` (main), after `e658d412e` (HEAD, carries cop walk ship 4349a6b6a). Seed 7, `--from=0 --ticks=1500`, 32 px/m, gauntlet `--pick-view`, bot average, wheel controls, 1080p.
- Same sim both arms (identical cop positions and camera per tick), so crops are same-tick.
- Window: ticks 316-339 (wave 1 start, 4 cops closing from the right, walking down-screen/toward the camera and left). Crop box 1240,500,240 at x4.
- Pairs seen: 316, 322, 328, 334. Both arms show a stride (legs apart, boot lifted, contact shadow under the body); HEAD boot sits on the floor beside its shadow, no boot floating seen. The difference main vs HEAD is subtle at this size and these ticks; I could not call a clear skate-vs-step on the stills.
- Slide numbers: NOT measured. take_crops.py measures Rivet only (orange body mask); my cop boot tracker (cv2 phase-correlated camera) drifted and its output is unreliable, discarded. Rivet-box measure.json from the tool is meaningless for cops.
- 64 px/m pair: skipped.
- Files: build/n32/g15/{head32,main32,cops_w1_side.mp4,crops/}; masters n32/ground/item4/{cops_w1_side.mp4 (25 s), pair_00322.png, pair_00334.png, cops_w1_crop_strip.mp4}.

# n32 ghost 07b: Dent's path in gauntlet play, scan and take

Scan: HEAD `f41a2ef5a`, scene `res://dev/ghost_n31/ghost_n31_take.tscn --form=dent --bot=average --pick=greedy --controls=wheel --waves=6 --pick-view --fit=relaxed --seed=N --deploys=<json>`, headless, seeds 1-10 (raw `build/n32/s07b/dep-N.json`, not committed).

99 Dent deploys over 10 seeds, 26 with hits > kills (a survivor that gets shoved).

| seed | tick | wave | hits | kills |
|---|---|---|---|---|
| 1 | 4608 | 5 | 2 | 1 |
| 1 | 5354 | 5 | 2 | 1 |
| 1 | 6009 | 6 | 2 | 1 |
| 1 | 6490 | 6 | 6 | 5 |
| 2 | 4957 | 5 | 1 | 0 |
| 2 | 6057 | 6 | 1 | 0 |
| 2 | 6718 | 6 | 3 | 1 |
| 2 | 7254 | 6 | 2 | 0 |
| 3 | 4110 | 5 | 2 | 1 |
| 3 | 4591 | 5 | 2 | 1 |
| 5 | 4145 | 5 | 1 | 0 |
| 5 | 4660 | 5 | 2 | 1 |
| 5 | 5717 | 6 | 2 | 0 |
| 6 | 4284 | 5 | 2 | 1 |
| 6 | 4767 | 5 | 2 | 1 |
| 6 | 6324 | 6 | 3 | 2 |
| 7 | 4307 | 5 | 2 | 1 |
| 7 | 4788 | 5 | 2 | 1 |
| 7 | 6674 | 6 | 2 | 1 |
| 8 | 4490 | 5 | 2 | 1 |
| 9 | 3991 | 5 | 2 | 1 |
| 9 | 4502 | 5 | 2 | 1 |
| 9 | 5017 | 5 | 2 | 1 |
| 9 | 6833 | 6 | 2 | 1 |
| 10 | 4480 | 5 | 2 | 1 |
| 10 | 5700 | 6 | 3 | 2 |

All deploys, most hits first (top 10): s1 t6490 6/5, s9 t2782 5/5, s10 t1388 5/5, s2 t3047 4/4, s4 t3851 4/4, s5 t3048 4/4, s2 t2566 3/3, s2 t3832 3/3, s2 t6718 3/1, s4 t1360 3/3

Finding: survivors appear only from wave 5 on (every deploy in waves 1-4 has hits == kills); the shove shows on the wave 5-6 machines. Chosen for the film: seed 2, tick 6718, wave 6, 3 hits / 1 kill (2 survivors shoved). Window from tick 6598.

## Film (seed 2, from tick 6598, 1200 frames, 32 px/m, tilt 70, d3d12 1920x1080)

Master `C:\Users\kazda\kiro\gtai-masters\n32\ghost\k3-dent-path-before-vs-head-32ppm.mp4`, ffprobe 20.000 s, 3200x900, labelled "before c81235e" | "n32 ghost HEAD". Sheet `k3-dent-path-sheet.png` (6 frames, 116..206 step 18, top before, bottom HEAD). `frames.json` entry appended.

Caveat: the two sides are NOT the same deploy. The old lane shove changed the earlier run, so before's deploy is at tick 6888 (2 hits / 1 kill) and HEAD's at 6718 (3 / 1). The sheet frames (aimed at HEAD's tick) show on the before row a different moment.

What the sheet shows (read at a 640 px per frame size, small): HEAD row, a short cluster of machines and Dent's cyan ram at the plaza kerb, blood smears along the lane and no bodies standing in the lane afterwards; before row, an earlier approach, a blast and a dust ring. I cannot say from this sheet that the survivors leave the lane sideways and stay out, nor whether a player could walk the lane. I did not view the clip frame by frame.

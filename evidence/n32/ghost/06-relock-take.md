# n32 ghost 06: Kerf relocks in gauntlet play, headless scan (no film)

Builder 06, 2026-11-27, tree HEAD 2f145191f. Scene (uncommitted, ratchet: copies in 06-scene/*.txt) `res://dev/ghost_n32/kerf_take.tscn` (new: the n31 take plus the
strike's death log, so a row names who killed the old target and on which tick). Command per seed:
`--headless ... -- --seed=<n> --bot=average --pick=greedy --controls=wheel --waves=3 --pick-view --form=kerf --fit=relaxed --deploys=<abs json>`,
about 10 s a seed. Seeds 1-40, 208 Kerf drops, 18 broke a lock (`whiff_reason` != ""), 7 of those relocked (the cut found a second foe).
Rows of the six seeds with a relock: `evidence/n32/ghost/06-deploys/dep-<seed>.json`.

Death tick vs cut tick: `KerfLockJump` moves the brackets when the locked target dies, i.e. at "death tick", 4 to 13 ticks
(0.07 to 0.22 s) before the strike cuts at "cut tick". That is the window in which the jump is visible. "wall" breaks
have no death (the target is alive behind a wall), so no death tick or killer.

## Relocks (broke and relocked true)
| seed | wave | cut tick | death tick | reason | killed by | dist_m |
|---|---|---|---|---|---|---|
| 1 | 1 | 957 | 953 | dead | claw | 4.0 |
| 8 | 2 | 1706 | ? | wall | ? | 7.3 |
| 20 | 2 | 1609 | 1605 | dead | pistol | 4.4 |
| 28 | 3 | 2912 | ? | wall | ? | 7.6 |
| 29 | 1 | 973 | 964 | dead | claw | 1.3 |
| 29 | 2 | 1604 | 1591 | dead | claw | 1.0 |
| 32 | 1 | 1049 | 1037 | dead | claw | 0.8 |

Death to cut gaps: 4, 4, 9, 13, 12 ticks. Killers of the old target: claw 4 times (Rivet's own claw hit first), pistol once.
Dist_m = Rivet to the old target at the cut.

## Per seed (drops / broke / relocked)
| seed | drops | broke | relocked |
|---|---|---|---|
| 1 | 6 | 1 | 1 |
| 2 | 6 | 1 | 0 |
| 3 | 5 | 0 | 0 |
| 4 | 5 | 0 | 0 |
| 5 | 5 | 0 | 0 |
| 6 | 5 | 1 | 0 |
| 7 | 5 | 0 | 0 |
| 8 | 6 | 1 | 1 |
| 9 | 7 | 0 | 0 |
| 10 | 5 | 0 | 0 |
| 11 | 4 | 0 | 0 |
| 12 | 5 | 0 | 0 |
| 13 | 5 | 0 | 0 |
| 14 | 4 | 0 | 0 |
| 15 | 4 | 0 | 0 |
| 16 | 5 | 0 | 0 |
| 17 | 6 | 1 | 0 |
| 18 | 5 | 0 | 0 |
| 19 | 5 | 0 | 0 |
| 20 | 5 | 1 | 1 |
| 21 | 5 | 0 | 0 |
| 22 | 5 | 0 | 0 |
| 23 | 5 | 0 | 0 |
| 24 | 4 | 0 | 0 |
| 25 | 6 | 0 | 0 |
| 26 | 5 | 1 | 0 |
| 27 | 8 | 0 | 0 |
| 28 | 5 | 2 | 1 |
| 29 | 5 | 2 | 2 |
| 30 | 5 | 0 | 0 |
| 31 | 5 | 0 | 0 |
| 32 | 5 | 1 | 1 |
| 33 | 5 | 0 | 0 |
| 34 | 6 | 0 | 0 |
| 35 | 5 | 0 | 0 |
| 36 | 5 | 2 | 0 |
| 37 | 6 | 2 | 0 |
| 38 | 4 | 1 | 0 |
| 39 | 5 | 1 | 0 |
| 40 | 6 | 0 | 0 |

## Not done
- No film, no contact sheets, so "is the jump visible in the frames" is NOT answered here. 7 relocks in 40 seeds
  (about one per 6 seeds) means the 10-relock reel needs about 60 seeds of play and 3 s windows; this call had 50 minutes.
- Seeds with the most relocks: 29 (2 in waves 1 and 2, death to cut 9 and 13 ticks, both claw kills at 1 m); seeds 1, 8, 20, 28, 32 hold one.
  A filming call should start from seed 29 (`--from=900`, windows cut-90..cut+45 at ticks 973 and 1604) and add 1, 20, 32.
- main | HEAD and the 64 px/m clip: skipped (later call).

## Seeds 41-60 (builder 06b, same scene and flags, HEAD 9ce7d4cde)
Headless scan, about 10 s a seed. Rows of the seeds with a relock: `evidence/n32/ghost/06-deploys/dep-<seed>.json`.
Seven more relocks in 20 seeds (so 14 in 60 seeds, one per ~4.3 seeds).

| seed | wave | cut tick | death tick | reason | killed by | dist_m |
|---|---|---|---|---|---|---|
| 42 | 2 | 1609 | 1596 | dead | claw | 1.0 |
| 44 | 3 | 2801 | 2792 | dead | claw | 1.3 |
| 46 | 2 | 1821 | 1811 | dead | claw | 2.7 |
| 49 | 2 | 1080 | 1068 | dead | pistol | 8.8 |
| 51 | 1 | 940 | 935 | dead | claw | 1.5 |
| 53 | 3 | 2561 | ? | wall | ? | 7.5 |
| 58 | 3 | 2895 | 2884 | dead | claw | 0.6 |

| seed | drops | broke | relocked |
|---|---|---|---|
| 41 | 5 | 0 | 0 |
| 42 | 6 | 2 | 1 |
| 43 | 5 | 0 | 0 |
| 44 | 5 | 1 | 1 |
| 45 | 5 | 0 | 0 |
| 46 | 5 | 1 | 1 |
| 47 | 5 | 0 | 0 |
| 48 | 5 | 0 | 0 |
| 49 | 5 | 1 | 1 |
| 50 | 6 | 0 | 0 |
| 51 | 4 | 1 | 1 |
| 52 | 6 | 1 | 0 |
| 53 | 7 | 1 | 1 |
| 54 | 5 | 0 | 0 |
| 55 | 6 | 0 | 0 |
| 56 | 6 | 0 | 0 |
| 57 | 6 | 0 | 0 |
| 58 | 5 | 1 | 1 |
| 59 | 5 | 0 | 0 |
| 60 | 5 | 0 | 0 |


## Filmed windows (builder 06b, HEAD 9ce7d4cde, 32 px/m, tilt 70, wheel controls, 1920x1080 d3d12, 60 fps)
Reel `gtai-masters/n32/ghost/k2-kerf-relock-reel-head-32ppm.mp4` (14 windows, 32.5 s, 1280x720, half speed from death-8 to cut+8 ticks).
Each window starts at death tick - 90 (`--from`), the movie frame of the cut is the `frame` field of the deploy row (windowed run reproduces the headless cut tick exactly in all 14).
Sheets: `evidence/n32/ghost/06-sheets/<tag>-crop-sheet.png`, a 480x270 crop around Rivet scaled 2x (so 2 native px = 4 px in the sheet), six frames in the order death-1, +2, +4, +7, +11, cut (wall rows: cut-12, -9, -6, -3, -1, cut; where the cut comes before +11 the order is by frame number, which puts the cut frame last of the sorted list in the sheet).
I read every sheet myself. "Brackets" = the pale white open arcs (about 25-40 native px long, 1-2 px wide) round a target; "line" = the thin teal sight line from Rivet.

| window (tag) | death, cut | visible y/n and why |
|---|---|---|
| seed 29 w1 (s29a) | 964, 973 | brackets n, line n. Rivet fights at the street edge with a claw swing, cyan ghost slash and white claw arcs; the only white arcs are claw swings round Rivet and cops, I cannot tell a lock bracket from a swing arc, no teal line in any of the six frames. The jump is not readable. |
| seed 29 w2 (s29b) | 1591, 1604 | brackets partly y, line n. A white arc pair sits on a cop beside a dumpster in frames 4-6 but it overlaps the claw swing arcs and the blood; the short teal line at Rivet's feet (frames 2-3) is under his body. A crowd of 8 cops within 4 m: the bracket sits on the same cop Rivet is clawing. |
| seed 1 (s01) | 953, 957 | line y, brackets y (weak). Frames 1-2: a clean teal line across 6 m of empty tile to the old cop, an open white arc 40 px on its left. Frame 3 (+4): line gone, arc ring on the cop remains and the ghost already left the frame. The line vanishes in the same frame as the death, so the jump itself (line re-aiming) is not seen; one gets "line, then no line". |
| seed 20 (s20) | 1605, 1609 | line y, brackets y. Frame 1-2: teal line from Rivet to a cop 6 m away, white arc pair on that cop (about 30 px), clearly separate. Frame 3: line gone, arc stays on the cop group and the cut ghost shows at the bottom right. Brackets read, by colour (white on dark grey asphalt) and because only 2 cops are near. |
| seed 32 (s32) | 1037, 1049 | brackets partly y, line n. Claw fight at 0.8 m; white arcs under a cop in frames 3-6 are thin and share the cop with Rivet's claw arc; no teal line (target adjacent, the line is under Rivet and the body). The jump is hidden by the ghost sprite covering the cop. |
| seed 8, wall (s08) | cut 1706 | line y, brackets y. Teal line from Rivet to the far pair of cops, ends at an arc on the right cop in frame 3; frames 4-5 the line is re-aimed upward to the edge of the crop (a different target), then the cut lands. The line visibly swings from one target to another; this is the clearest jump so far, in an open sidewalk with 3 cops. |
| seed 28, wall (s28) | cut 2912 | line y, brackets y. Rivet rolls (ball); the teal line goes from the ball to a cop on the left in frames 2-5, white arc pair on the cop and on a second cop; frame 6 the cut ghost is on the left cop. Readable: dark asphalt, no overlapping bodies. |
| seed 42 (s42) | 1596, 1609 | brackets n, line n. Rivet at a pavement edge with a cop on him; frames 4-5 show a white ring round Rivet's body (a bracket on Rivet?, cannot tell) and the cyan ghost under him; no line. Hidden by: the old target is adjacent (within about 1 m) and under the claw sprite. |
| seed 44 (s44) | 2792, 2801 | line y, brackets partly y. Frames 3-4: teal line from Rivet 5 m to white arcs on a cop cluster on the right (shields and corpses lie there); frames 5-6 the ghost slash at the right reads clearly, but which of the 3-4 bodies carries the bracket is not clear. Crowd cost: arcs on 2 bodies. |
| seed 46 (s46) | 1811, 1821 | line y, brackets y. Frames 1-4: line from Rivet to a cop 2.5 m away, arc round the cop's feet; frame 5-6 the cut slash. Readable; the line is under Rivet's own claw for about 40 px. |
| seed 49 (s49) | 1068, 1080 | line y, brackets y (small). Frames 1-5: a long teal line (up to 900 px in the frame) to a lone cop at the upper right with a white arc on him, then a swing to the right; the clearest "line goes to a far target" window. The arc round the far cop is cut off by the crop edge, so the jump shows by the line moving and the ghost appearing there. |
| seed 51 (s51) | 935, 940 | brackets n, line n. Rivet in a pile with three bodies at 1.5 m; white claw arcs only; ghost slash at the bottom. Hidden by: bodies and the claw arcs, same cop. |
| seed 53, wall (s53) | cut 2561 | line y, brackets y. Frames 2-5: a teal line from Rivet (in ball form) to a cop at the right behind a pillar blast; arc visible at the right edge. A red dashed line on the left is a laser or sight from another unit, easy to confuse with the teal line (colour only). The jump is noted by the line pointing at the new cop. |
| seed 58 (s58) | 2884, 2895 | brackets n, line n. Rivet at 0.6 m of three bodies (a worker, a cop, a soldier); white arcs on the lower cop only appear at +4 together with the ghost slash. Hidden by: bodies on top of each other, the ghost sprite itself. |

Summary of why it does or does not read at 32 px/m:
- The teal sight line is about 2 native px wide and the brackets are 1-2 px white arcs. In open space (s08, s28, s49, s20, s53, s1) both read, the line on grey asphalt or tile; the line points to the old target and goes away at the death frame, so what one sees is "line, then ghost lands somewhere else" rather than the line moving.
- In melee range (old target within 1.5 m: s29a, s29b, s32, s42, s44, s51, s58, seven of the 11 dead-target rows; the others are s46 2.7 m, s1 4.0 m, s20 4.4 m, s49 8.8 m) the line has no length and the brackets share the cop with Rivet's claw arcs (also white, same width), so the jump is not readable. Hidden by the claw swing arc (white, same weight as the bracket), by the ghost sprite (cyan, drawn over the cop) and by bodies in the pile.
- Because the claw killed 9 of the 11 old targets (pistol: s20, s49), the old target is mostly at melee range (7 of 11), which is the case that does not read. The wall breaks (s08, s28, s53) read best, because the old target is 7 m away.
- The windows are 7-13 ticks (0.12-0.22 s) from death to cut; two of them (s1, s20) show only the death frame and the line gone.

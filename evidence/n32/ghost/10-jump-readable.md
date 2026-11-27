# n32 ghost 10b: Kerf lock jump after 10a, re-filmed (8 windows)

Tree `65f7653fa` (10a `03d9e3a96` + journal), temp worktree `build/n32/wt10-head`, 1920x1080 d3d12, 32 px/m, tilt 70,
wheel controls, 60 fps, same seeds, flags and `--from` ticks as 06b (wall window s08: `--from` = cut-100). Every window
reproduced 06b's cut tick (s29a 973, s20 1609, s08 1706, s32 1049, s42 1609, s51 940, s58 2895, s29b 1604).
Sheets: `evidence/n32/ghost/10-sheets/<tag>-crop-sheet.png` (3x2, 480x270 crop round Rivet at 2x; same six frames as 06b,
`06-sheets/`). I read all eight sheets. "Readable" = a viewer who never saw the code can point at the frame where the lock
moved and at the new target.

| window | readable before (06b) | readable now | why (what on the frame tells the viewer) |
|---|---|---|---|
| s29a (964, 973) | no | yes | Square white corner brackets (not arcs, clearly unlike the claw swing lines) sit on the old cop; a teal arrow streak with a chevron runs from it down to the next cop, and the brackets slide onto that cop (frames 3-6) while the ghost lands there. |
| s20 (1605, 1609) | yes (line vanishes at death) | yes, better | A thick teal arrow ends in a chevron at the new cop on the right, white corner brackets frame it, and it stays on screen to the cut (frames 3-6, the old "line, then no line" is gone). |
| s08 wall (cut 1706) | yes | partly | The teal line swings from the cop pair on the right up to the top-right edge, where a bracket and arrow sit; the new target is at the crop edge so it is not framed in the crop. Reads as a swing, but the 480x270 crop loses the target. |
| s32 (1037, 1049) | no | yes | Teal arrow from the clawed cop beside Rivet to the standing cop at lower right; square brackets frame that cop frame after frame and the ghost lands on it. |
| s42 (1596, 1609) | no | partly | Square brackets and a short teal arrow appear (frames 4-6) and move from Rivet's cop down to the ghost's spot; both cops are within 1 m and the ghost sprite covers the new one, so the new target is only readable from the bracket position, not from a long streak. |
| s51 (935, 940) | no | yes | Brackets with a teal arrow pointing down sit on the next cop from frame 1 and stay on it to the cut; the claw lines on the dead cop are white and thin, the brackets are square and bigger, so the two are not confused. |
| s58 (2884, 2895) | no | yes | Out of a pile of 4 bodies, one teal arrow with a chevron points to the lower-left target and the brackets move there (frames 3-6), then a teal line holds past the ghost landing. |
| s29b (1591, 1604) | no (partly) | yes | A long teal arrow from Rivet's cop to the cop at the upper left with square brackets round it (frames 3-6, 8 cops in view); it stays after the ghost lands. |

Result: 6 yes, 2 partly (s08 crop edge, s42 no streak length at <1 m). No window is "no". Strictly, 6/8 clear; the two
partials still show moving brackets on the new cop.

## What hides it, where partial
- s42: old and new target within about 1 m of Rivet; the arrow is 20 px long and the cyan ghost sprite is drawn over the new cop.
  One value to look at for a 10c: STREAK length has no minimum (`KerfRedirectMark` takes the real distance), so a min streak length of about 0.8 m would give the viewer more to see.
- s08: not a view fault, the 480x270 crop of Rivet cuts the target; the full frame shows it.

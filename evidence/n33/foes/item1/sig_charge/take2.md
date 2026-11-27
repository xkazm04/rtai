# Thug charge take 2 (b12c): seed 3, wave 7

## Pick
Per-wave rosters from `on2b/runs/average-<s>.result.json` (`waves[].enemies`; the `average-<s>.json` kinds files carry
no per-wave split) against `none/runs/`. Seeds with thugs: 1, 3, 5, 7, 9. No wave is majority thug and none has
>= 3 thugs with <= 3 others (the wave rule, waves 6-10, is unreachable: max is 3 of 13). Highest thug share both arms reach:
3 of 13 (23 %) at seed 3 wave 7 and seed 5 wave 9. Taken: **seed 3 wave 7** (contractor 3, patrol_cop 2, riot_cop 1,
robot_gunner 1, robot_thug 3, swat 3; seed 5 wave 9 adds two sentries). Both arms reach wave 7 on identical rosters
(none reached 9, on2b 10). Not the "Rivet alone" case: 10 other foes, so Rivet is in a crowd.

## Take
`node tools/gauntlet/play_takes.mjs --seed=3 --wave=7 --seconds=20 --follow=robot_thug --left=flags:--foe-sig=none
--right=flags:--foe-sig=robot_thug --out=C:/Users/kazda/kiro/gtai-masters/n33/foes --name=sig_charge_thug2`
(defaults 32 px/m, tilt 70, 1080p60). Wave 7 spawns at tick 6947 on both sides; take opens at tick 6887.

ffprobe `sig_charge_thug2_side.mp4`: 1920x1080 (two 960 px centre crops side by side), 60 fps, 20.000000 s, 1200 frames.
Files: `gtai-masters/n33/foes/sig_charge_thug2_{left,right,side}.mp4`; summary `evidence/n31/foes/takes/sig_charge_thug2.json`.

Followed thug distance to Rivet (take seconds 5-9): none 5.2, 4.5, 2.7, 1.6, 1.5 m; thug 4.8, 3.0, 2.0, 1.9, 1.9 m.
The wave is cleared at about 10 s on both sides (the next wave is at 15 s), so the window is s 5-10.

## Frames (`build/n33/b12c/t<t>.png`, left none | right thug)
- t6.5: left: the followed thug trails Rivet from behind, about 4 m, closing. Right: two thugs bunched at the upper
  left of Rivet's group about 3-4 m off, one behind the other. No wind-up visible on either side.
- t7.5: left: the thug stands next to Rivet (about 2 m) at the claw ring. Right: two thugs stacked on Rivet's flank,
  also about 2 m. Not distinguishable from left at this frame; no circling readable from one still.
- t8.5: left: the thug is at Rivet's shoulder, claws up; a pistol is firing. Right: two thugs at Rivet's shoulder, one
  slightly further out on the upper side. Same posture.
- t9.3: left: the thug is on Rivet in a clump, claws open. Right: one thug on Rivet, one a body-length away, taking
  fire. Same posture. No claw draw-back/lock/thrust frame caught on either side at these four instants.

## The sentence
In this take the right side does not clearly show circling: both arms look the same, a thug on Rivet's shoulder inside
the crowd. The Rivet bot kills thugs within 1.5 s of contact (followed distance reaches 1.5-1.9 m by s 8-9), so a thug
spends too little time token-less at the ring. If a circle exists it is in s 6-9 (ticks 6887 + 360..540), but it is
not readable from stills, so this take is NOT better evidence than take 1 for "a thug circles".

## 64 px/m still
`--ppm=64 --seconds=15 --name=sig_charge_thug64` (the tool's minimum is 15 s, not 8), same seed and wave; the sim is
identical to the 32 px/m take (same followed-thug distances). `gtai-masters/n33/foes/sig_charge_thug64_{left,right,side}.mp4`,
1920x1080 60 fps 15.0 s 900 frames; still `build/n33/b12c/p64_t7.5.png` (t = 7.5 s). Left: one thug about 2 m from Rivet,
claws open, Rivet's pistol firing. Right: two thugs 1-2 m from Rivet, one at the ring with claws open and a cop
between; no thrust or draw-back caught. A token-less thug at the ring is present on the right but a still cannot show
that it circles.

## Disposition
The old `sig_charge_thug_{left,right,side}.mp4` and their frames.json row are KEPT: take 2 has a fairer roster but
does not show the circle better. frames.json has the new thug2 and thug64 rows added.

## take 3 (stalk), b12d
`play_takes.mjs --seed=3 --wave=7 --stalk --follow=robot_thug --left=flags:--foe-sig=none --right=flags:--foe-sig=robot_thug`,
20 s at 32 px/m (`sig_charge_thug_stalk_*`: 1920x1080 60 fps 20.0 s 1200 frames, side 8.8 MB) and 15 s at 64 px/m
(`sig_charge_thug_stalk64_*`: 15.0 s 900 frames, side 8.3 MB). `--stalk` reached both sides. Rivet's health reads 0
at the last frame (about 16 s) on both sides, so both runs last past 12 s. Frame 0 (wave 6 still, no thug yet), the
middle and the last frame show Rivet; the followed thug (id 79) is in frame in the middle ones but sits in a clump of
2-3 thugs and cops, so it cannot be told apart by eye in every frame.

Followed-thug distance per second (left none | right robot_thug), s 3..6: 3.0 2.1 1.6 1.7 | 2.9 2.0 0.8 1.6; second
rush s 10..14: 4.0 2.3 1.8 1.5 3.1 | 5.3 2.7 2.2 2.1 2.6. Both arms hold at 2-3 m, then close; the right arm stays
about 0.5 m farther in the second rush.

Frames read (32 px/m at s 3, 5, 11, 13; 64 px/m at s 3, 5, 10): per frame, nearest thug stands / circles / strikes /
closes. Left: close 7 of 7, circle 0, strike 0 (claws open on Rivet). Right: close 5 of 7, stand 2 (32 px/m s 11 and
64 px/m s 10: Rivet alone, a stacked thug line 2-3 m off, claws not reaching), circle 0, strike 0. Sideways motion
between frames cannot be read from stills a second apart.

One sentence: right versus left, a player sees the thugs sometimes stop 2-3 m short in a line beside Rivet instead of
all sitting on him, but no circling round him is visible in these stills.

Disposition: the stalk take does NOT show circling, so its files and frames.json rows were deleted; thug, thug2 and
thug64 rows stay unchanged.

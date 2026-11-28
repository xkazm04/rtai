# Stomp ring ink (b31): FoeWalkerView.danger_ring

Change: ink under-stroke `7.0 -> 5.0` px (`RING_INK_PX`; vermilion core stays `RING_CORE_PX = 3.5`), so the dark rim is 0.75 px a side.

Stills: `ring_{before,after}_{32,64}.png`, made by `ring_still.gd.txt` (a `-s` script that calls the real `FoeWalkerView.danger_ring`, radius 3 m, over pale pavement #CFC3AE and asphalt #4A4650, canvas scaled to the px/m). Measured by `measure.py`: mean RGB of the core band (|r - R| <= 1.2 px at 48 px/m scale) in the still; `blur` = gaussian 0.8 px as a stand-in for the h264 soften. Vermilion #E8502A, blood #A30509 (`KillMarkArt.BLOOD`). Distances are RGB euclidean.

| still | px/m | read | mean RGB | to vermilion | to blood |
|---|---|---|---|---|---|
| before | 32 | raw | 207,73,40 | 26 | 87 |
| before | 32 | blur | 175,65,40 | 59 | 68 |
| before | 64 | blur | 211,74,41 | 22 | 90 |
| after | 32 | raw | 207,73,40 | 26 | 87 |
| after | 32 | blur | 182,72,46 | 51 | 79 |
| after | 64 | blur | 212,75,41 | 21 | 91 |

Caveats: not the in-game war machine still: `tell_stills` (war_stomp row, forced state) draws no ring on the card rig, so the ring was photographed alone. Real h264 darkens more than the blur stand-in; the margin to blood at 32 px/m went from 9 to 28. The alpha-0.6 fallback was not tried (time).

One sentence: at 32 px/m the ring's mean colour was nearly a tie between vermilion and blood red (59 vs 68) and is now clearly nearer vermilion (51 vs 79), and the 0.75 px dark rim still separates it from the pale pavement and the asphalt.

Line for docs/decisions.md (not appended, another builder owns the file):
`- [2026-11-28] DECISION foes n33 stomp ring: ink under-stroke 7.0 -> 5.0 so the war machine's stomp ring reads vermilion (danger) at 32 px/m, not blood red; numbers in evidence/n33/foes/item2/ring/ring.md.`

## Mutate (b38)

`mutate.mjs --file=project/features/combat/squad/foe_walker_view.gd --lines=66-75 --max=10 --tests=test_foe_walker`:
**killed 0 / (0 + 10 survived) = 0%**. `danger_ring` (the two `draw_arc` calls, lines 73-74) and the leg draws are canvas draw
calls inside `_draw`; no unit test observes them (GDScript cannot intercept `draw_arc`), so no cheap pin exists. A pin needs a
rendered-pixel check (a viewport render of `danger_ring` sampling the ink and vermilion rings), a showcase-tier test, not a
unit test. Survivors: delete of the ink arc (73), segment count 96->97, start angle 0->1, antialias flag (74), plus leg
lines 66-67.

## Mutate after the static (b43b)

`ring_strokes()` is now a static returning the two strokes; `danger_ring` loops over it. Pin:
`test_foe_ring_strokes.gd` (ink first, vermilion core second, widths 5.0/3.5, scaled centre and radius; a new file because
`test_foe_walker.gd` is past the soft cap and the debt ratchet forbids growth). Hand mutant: `RING_INK_PX` -> `RING_CORE_PX` in
`ring_strokes` fails it (`[3.5] expected to equal [5.0]`), reverted.
`mutate --file=foe_walker_view.gd --lines=70-86 --max=10 --tests=test_foe_ring_strokes,test_foe_walker`: 5 mutants,
**killed 1 / (1 + 3 survived) = 25%**, 1 invalid (delete of the draw_arc line). Killed: 82 `*`->`/` (radius scale).
Survivors, all in the `draw_arc` call at line 76: `0.0`->`1.0` (start angle), `96`->`97` (segments), `true`->`false`
(antialias). These are arguments to the canvas call itself, which no unit test can observe; only a rendered-pixel check would.

## In-game still (b47)

Gauntlet seed 1, wave 5, 32 px/m, `--follow=war_machine`, left `rev:e4927ff3c`, right `rev:52b52d84a`
(`tools/gauntlet/play_takes.mjs`, take summary `evidence/n31/foes/takes/stomp_ring_wave5.json`; mp4s in
`gtai-masters/n33/foes/stomp_ring_wave5_*`). Wave 5 spawns at tick 3682 (left) and 3161 (right), so the take timelines differ.
Stills: `ring_ingame_32_left.png` (take t 4.0 s, about tick 3862) and `ring_ingame_32_right.png` (take t 4.5 s, about tick 3371),
both while the war machine winds up its stomp; `ring_ingame_32_right_crop2x.png` is a 2x nearest-neighbour crop of the right ring.

- Left: a thin red ring, about 2 px, around the war machine, over old stomp cracks. Red reads against the dark asphalt but
  gets busy where it crosses the black crack lines. No dark rim is visible at this size. The white-helmeted figure and a
  hostile sit near or on the ring edge.
- Right: the same thin red ring, clean on bare asphalt and the road marking, easy to follow all the way round. Again no
  dark rim visible at 32 px/m (video crf 28 may swallow a 1 px rim). One white-helmeted figure stands inside the ring,
  lower right of the machine; the war machine's body is in the upper part of the ring, so Rivet is not on the stomp point.
- I did not identify Rivet by sprite; "white-helmeted figure" is what is on screen. No frames.json row added.

## In-game still (b50)

Same run as b47 (seed 1, profile average, wave 5, 32 px/m, `--follow=war_machine`; left `rev:e4927ff3c`, right `rev:52b52d84a`).
Observer: `project/dev/foes_n33/ring_ticks.gd` (+ `.tscn`, copied into rev trees via `PROBE_DEPS`) steps the same headless run and
writes `ring_ticks.json`. Wave 5 spawn tick matches the take summary on both sides (3682 left, 3161 right). The war machine (id 51)
has 8 WINDUP windows per side inside 20 s of take: left 1 cannon (ticks 3835-3906, ring 5 m at Rivet) then 7 stomps (47 ticks each,
last tick 4027, 4148, 4269, 4390, 4511, 4632, 4753, ring 3.5 m around the machine); right 1 cannon (3307-3378) then 6 full stomps
(last tick 3508, 3629, 3750, 3871, 3992, 4113) and a 7th stomp cut short at 4216 (28 ticks, ring 2.5 m).

**The b47 circle WAS the stomp ring.** The thin red circle with the machine's small walker body at its centre is the foot ring; the
"straight red line" was a road marking or blood. A burst follows the ring on the same spot (stomp blast, then dust ring), which is
how the frame was identified. Tick to frame: the naive `frame = tick - first_tick` is early by 19 (left) and 13 (right) frames:
the left blast is on video frame 424 (0-based, tick 4027), the right on frame 420 (tick 3508). Use the blast as the anchor.

Stills (replaced): `ring_ingame_32_left.png` = left mp4 frame 420 (tick about 4023, stomp 2, the ring at full 3.5 m width, one
frame before the blast), `ring_ingame_32_right.png` = right mp4 frame 416 (tick about 3504, stomp 1), plus
`ring_ingame_32_right_crop2x.png` (320x320 at 800,380, 2x nearest).

- Left: red ring about 2 px of red pixels at 1080p (radius about 107 px = 3.4 m) around the war machine, which sits at the centre
  of the frame (a small walker, blue and yellow, with a big brown foe overlapping its left). Red reads on the asphalt; over the old
  crack lines it gets busy. No dark rim is visible at 32 px/m. Rivet is outside the ring (ring_ticks: 6.2 m from the machine, ring 3.5 m),
  so this stomp misses.
- Right: the same ring around the war machine, clean on the asphalt, white road dashes crossing it. The big cyan Tonnage form (Rivet
  in the mech) overlaps the ring's left edge, so Rivet is inside the ring (ring_ticks: Rivet 2.6 m from the machine, ring 3.5 m)
  and is about to be hit. No dark rim visible.
- Why the ring looks thin: configured widths are 5 px ink and 3.5 px vermilion (7 and 3.5 on the left rev); on screen the core
  measures about 2 px after crf 28 / jpg, so the ink rim (about 0.75 px each side) is lost. Not a bug in the draw call.

## Width (b52)

Real gauntlet play, `play_takes` seed 1 wave 5, `--follow=war_machine`, left `rev:b5c66eefb` (ring 5.0/3.5 world px), right `rev:c61763667` (core 7.0, ink 11.0), name `stomp_ring_width` (32 px/m) and `stomp_ring_width64` (64 px/m). Both sides: wave 5 spawns at tick 3161, take first tick 3101, 1200 frames. Frame used: mp4 frame 416 (stomp 1, 4 frames before the blast) on every side; looked at both: the same scene (same machine pose, same cop, same blood, same dropped rifle), only the ring differs. Files: `width_32_{before,after}.png`, `width_32_{before,after}_crop2x.png` (320x320 at 800,380, 2x nearest), `width_64_{before,after}.png`. Zoom at 32 px/m is 0.5 (the old 3.5 px core measures about 1.75 px), so 7/11 world px give a 3.5 px core and 1.5 px rim each side as the brief asked; no scaling needed.

Measured on the delivered mp4 frames with `measure_width.py` (bilinear radial profile at 0.25 px steps at 4 angles of the ring, 0/25/50/75 deg from screen right of the player at (960,540), away from sprites; core = pixels with R-G >= 60 and R >= 150, so anti-aliased edges count and the numbers run a little wide; rim = samples within 4 px outside the core darker than the asphalt 9 px out by 8 luma). Vermilion `E8502A`; blood red = a blood decal pixel in the same frame, (161,7,9) before / (167,4,9) after at 32 px/m, (163,4,8) at 64 px/m.

| 32 px/m | before core px | after core px | before rim in/out px | after rim in/out px | before RGB dist vermilion / blood | after RGB dist vermilion / blood |
|---|---|---|---|---|---|---|
| 0 deg | 1.50 | 5.00 | 1.50 / 3.00 | 2.50 / 2.75 | 94 / 130 | 39 / 102 |
| 25 deg | 2.00 | 4.75 | 3.75 / 0.25 | 1.00 / 1.75 | 44 / 97 | 41 / 101 |
| 50 deg | 1.75 | 4.50 | 0.00 / 0.50 | 1.50 / 0.75 | 71 / 97 | 45 / 102 |
| 75 deg | 1.50 | 4.25 | 0.00 / 0.00 | 1.25 / 0.75 | 69 / 102 | 45 / 100 |

Rim darkness (minimum luma next to the core vs the asphalt, 32 px/m): before 35-72 vs asphalt 66-95 (no rim at 50 and 75 deg: min equals asphalt), after 22-45 vs 62-98 (darker than the asphalt on all 8 sides). The rim width counts are noisy (the video blur and asphalt hatching sit in the same 4 px window); 3 of the 8 sides in the after row read 0.75 px, the other 5 read 1.0 px or more. Bars at 32 px/m: core >= 3 px met (4.25-5.0), core nearer vermilion than blood met (distance about 41 vs 101), rim darker than the asphalt on both sides met on 8 of 8, rim >= 1 px on both sides met on 2 of 4 angles (25 deg is 1.0 / 1.75; 50 and 75 deg have one side at 0.75).

| 64 px/m | before core | after core | after dark rim in/out | after dist vermilion / blood |
|---|---|---|---|---|
| 0 / 30 / 60 / 100 deg | 4.0 / 3.5 / 3.5 / 3.5 | 9.75 / 9.25 / 9.0 / 8.5 | 2.0-2.75 / 2.0-3.0 (60 deg inner 0, asphalt there is already dark) | 19-20 / about 140 |

What a player now sees: at 32 px/m the stomp ring is a solid vermilion-orange band about 4.5 px wide with a dark edge, clearly a different red from the blood decal beside it (before: a 1.75 px red hairline), and at 64 px/m it is a bold band about 9 px wide.

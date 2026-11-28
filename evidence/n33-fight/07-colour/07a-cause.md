# 07a: the thin dark-red ring in sig_shift_contractor_right.mp4 (read only)

Frames: `f18.png` (18.0 s), `f204.png` (20.4 s), `f18_crop.png` / `f204_crop.png` (4x crops of the ring).

## What it is
The war machine's (Tonnage's) ground danger ring, not a Rivet or fight ring.
- Drawn by `project/features/combat/squad/foe_walker_view.gd:66-70` (`FoeWalkerView.danger_ring`): an `Ink.INK`
  circle 7.0 px wide under an `Ink.VERMILION` (`#E8502A`, `boot/collect_call/view/ink.gd:10`) circle 3.5 px wide.
- Called from `foe_walker_view.gd:14-16` (`draw_machine`) whenever `FoeWalker.ring_radius(e)` > 0
  (`foe_walker.gd:100-107`): only in `State.WINDUP`; a melee stomp grows `splash_radius_m * lerp(0.25, 1.0, progress)`.
  The same function is also called for a hostile war_cannon shell's target (`foe_ordnance_view.gd:28`, radius
  `splash_radius_m` 5 m, `data/tables/enemies.json:579`).
- Evidence in the film: the contact sheet showed the ring appear, grow, and then a rubble burst on the same spot
  (the stomp landing), repeating; Rivet and the cop inside it are just standing in the landing zone. The "~0.9 m"
  is the small early radius of the growing ring (0.25 of full), so the size is the windup phase, not a fixed ring.
- Colour: the sampled ~(140,40,40) is the 3.5 px vermilion core mixed with the 7 px near-black ink edge by
  antialiasing and the h264 downscale; on screen it reads red. No `Color(0.55,0.16,0.16)` constant exists anywhere
  in `project/` (grep for draw_arc/draw_circle/polyline, Color.RED and 0.5x/0.1x triples found none).
  Caveat: matched by code reading and the frames, Godot was not run.

## Lawful or breach
Lawful. Vermilion is the danger-marker colour and ink is the under-stroke. It is not blood and not a breach of
"red is blood only" (danger markers are vermilion).

## Whose
FOES (`features/combat/squad/**`). Fight owns none of it.

## Lever
If the ring should read less dark/thin: `foe_walker_view.gd:69-70` (widths 7.0 / 3.5, ink under-stroke) is the
only knob (foes). Nothing for fight to change.

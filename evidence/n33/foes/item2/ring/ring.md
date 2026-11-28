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

# n33 fight 02d: why the katana swoosh flies off the drawn blade (cause)

Source: 02c's raw frames (`build/n31/01d/raw/n33-02c/katana`, 64 px/m, label n33-02c; `_nw` twin = held view hidden,
so `k - k_nw` is the swoosh alone), `build/n33/02d/probe.png` (k4 and k7 at 0/45/90). Katana swing row
(`melee_weapons.json` katana.swing): windup 7 ticks (ph.x 0.117 s), active 4, recovery 16, style `cut`
(MeleeSwing.SHAPES cut = -1.18 / +1.04 of the arc), cone_dot 0.32 -> arc 71 deg.

Angles in screen degrees off the aim, + = clockwise (toward the camera at facing 0). "Swoosh lead" =
`_sweep(rig)` (MeleeSwing.angle) at that tick; "swoosh px" = the measured band's angle range on the frame.
"Drawn blade" = the blade in the strip cell RivetFrames shows (read off the frame: wind-up strip while
strike_t < ph.x, then the equipped strip's strike/facing cell, which does not move).

| facing | k | strike_t | cell shown | drawn blade | swoosh lead | swoosh px | gap lead - blade |
|---|---|---|---|---|---|---|---|
| 0 | 4 | 0.100 | thrust side (lunge) | ~0 | -42 | -32..-1 | -42 |
| 0 | 5 | 0.117 | thrust side | ~0 | 0 | -27..25 | 0 |
| 0 | 6 | 0.133 | thrust side | ~0 | +32 | 4..45 | +32 |
| 0 | 7 | 0.150 | thrust side | ~0 | +56 | 29..57 | +56 |
| 0 | 8 | 0.167 | thrust recover | ~0 | +70 | 44..62 | +70 |
| 0 | 9 | 0.183 | thrust recover | ~0 | +74 | (fading) | +74 |
| 45 | 4 | 0.100 | wind-up side | ~+165 (up-left, behind) | -42 | -35..-2 | ~150 |
| 45 | 5-9 | 0.117-0.183 | facing cell EQ 1 (needs_arc) | ~-25 (screen right) | 0 / +32 / +56 / +70 / +74 | -30..26 / 4..48 / 31..61 / 48..66 | +25 .. +99 |
| 90 | 4 | 0.100 | thrust camera | ~0 (straight down) | -42 | -31..1 | -42 |
| 90 | 5-9 | 0.117-0.183 | thrust / thrust recover camera | ~0 (straight down) | 0 / +32 / +56 / +70 / +74 | -30..30 / 7..51 / 32..63 / 50..67 | 0 .. +74 |

Radially: the band is an annulus about the rig root at gun height, inner edge IN_M 0.9 m at the lead but
MIN_BAND_M under the outer radius (hit reach + body, 2.70 m) at the trailing end, so its tail is a sliver
out at 2.4-2.7 m, past the drawn tip; its leading end is a straight radial cut.

## Cause
1. The drawn katana is a STATIC cell: the wind-up cell (blade cocked behind him) until strike_t reaches
   ph.x, then one strike/facing cell whose blade stays put (about the aim at 0/90, screen-right at 45)
   through active and recovery. The swoosh follows the sim's curve (MeleeSwing.angle), which keeps
   travelling on to the follow-through (+74 deg). From k6 on (the ticks a player sees: the still is k7)
   the band sits 30-75 deg past the drawn blade, on the side the blade is going to, not where it came from.
2. The sim's cut direction (wind-up at -42, i.e. counter-clockwise of the aim) is not the drawn one at
   45/90: the cells wind the blade up behind him on the up-left (clockwise side at 90).
3. The band's trailing end is pinned near the outer radius, away from the tip: a detached wedge.

DECISION swoosh: the band's angles come from the drawn blade, not the sim curve. A helper beside the view
(`rivet_swipe_tip.gd`) holds the blade tip of each strike/wind-up cell (cell px, measured from the art by
alpha: the farthest opaque pixel from the grip side), and the view maps it through the card's own
transform (as RivetMuzzle does) to the tip on screen each frame: the band's leading angle is the tip's
angle about the root, its inner edge starts on the blade's outer third, and it trails back over the
sim's swept span toward the wind-up cell's tip (the side the drawn blade came from). Leading end rounded.
Rejected: re-timing the sim curve to the cells (sim, forbidden; the cells do not move anyway) and
drawing a moving blade (02b's "one blade").

## Correction found in the fix's first run (debug log of the shown strip per tick)
At 0/90/180 (RivetSwipe.blade_drawn) the katana's swing row has a lunge (lunge_m 0.55, 4 ticks), so the
figure draws the drawn THRUST strip (RivetThrust: `rivet_eq_katana_thrust.png` from the lunge's first tick,
t >= 0.05 s, through contact; then `_thrust_recover.png`), not the slash strike cell: the blade is level on
the aim the whole cut. The wind-up cell shows only before t 0.05, before the cut's first tick (0.083), so
the band never sees a wind-up tip there and trails on the sim's own side (counter-clockwise of the aim,
the side the sim's blade comes from). The diagonals (45/135/225/315) show the wind-up cell then the static
facing cell. Same cause: a static drawn blade vs the sim's moving curve. Tip table covers both strips.

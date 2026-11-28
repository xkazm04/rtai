# n33 fight 02d: the swoosh on the drawn blade, measured (rig p95 reach, 64 px/m, 8 facings, label n33-02d)

Code `654a9a73a`. Metric `reach_rig_p95`; body 0.45 m; bar +-10 % of hit reach + body. Hit reach and damage unchanged.

| weapon | 0 | 45 | 90 | 135 | 180 | 225 | 270 | 315 | hit reach_m | min | max | spread | within +-10 % |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| katana | 2.73 | 2.67 | 2.68 | 2.98 | 2.73 | 2.99 | 2.73 | 2.66 | 2.25 (+0.45 = 2.70) | 2.66 | 2.99 | 12 % | 6/8 |
| electro_baton | 2.60 | 2.62 | 2.61 | 2.62 | 2.86 | 3.00 | 2.61 | 2.61 | 2.2 (+0.45 = 2.65) | 2.60 | 3.00 | 15 % | 7/8 |
| plasma_sword | 2.64 | 2.65 | 2.64 | 2.69 | 2.69 | 2.86 | 2.66 | 2.64 | 2.2 (+0.45 = 2.65) | 2.64 | 2.86 | 8 % | 8/8 |
| chainsaw | 2.11 | 2.15 | 2.05 | 2.23 | 2.23 | 2.25 | 2.13 | 2.11 | 1.65 (+0.45 = 2.10) | 2.05 | 2.25 | 10 % | 8/8 |
| hands | 1.85 | 1.86 | 1.86 | 2.27 | 2.04 | 2.29 | 2.58 | 1.91 | 1.4 (+0.45 = 1.85) | 1.85 | 2.58 | 39 % | 4/8 |

02c for comparison: katana 8/8 (2.69-2.72), baton 7/8 (225 3.04), plasma 7/8 (225 2.97), chainsaw 8/8, hands 4/8.

## Verdict
- katana 6/8: 135 (2.98, +10.4 %) and 225 (2.99, +10.7 %) now just over. The swoosh's share: on the
  left diagonals the band now trails from the drawn left blade back toward the left wind-up cell's tip
  (behind him, up-right), so it lies over the top of the figure, pointing up on screen. The band is a
  screen circle about the root at gun height (ShotLift, 0.36 m above the feet) while the metric is from
  the rig's ground point: a band pointing up reads lift-longer (02c's sim angles pointed down-left there).
  Not a cell share (the katana's left cells reach about 1.5 m). Next step: root the band on the rig's
  ground point (or shorten the radius by the lift's share along the band's direction), then re-run.
- chainsaw 8/8 (10 % spread). plasma_sword now 8/8 (225: 2.86, +8 %).
- electro_baton 180/225 and hands 135/180/225/270: no tip table for their cells yet, so their swoosh is the
  sim curve as in 02c and its outer edge is the same radius (hit reach + body) as in every facing. The extra
  is (a) the same gun-height root pointing up/back on those facings (swoosh share, same fix as katana) and
  (b) the baked cells' own pixels: the claw strike grid's lunging arm (hands) and the baton's drawn spark,
  not measured apart in this run (the split needs the swoosh-only `k - k_nw` mask about the ground root).
  Cell share = next step after the root fix.

## Look (`look_02d_katana.png`, katana 0/45/90/135/315, top row mid cut k7, bottom row late k8, 64 px/m)
The cream swoosh now starts on the drawn blade in every tile: at 0 it rises from the thrust blade's tip
(above it, the side the sim's blade comes from), at 45 it covers the blade's outer part and fans up
toward the wind-up, at 90 it hangs off the tip of the downward thrust and trails to the right, at 135 it
leaves the left blade's tip up-left, at 315 it wraps the up-right blade; every leading end is rounded.
At 90 the band runs past the short camera blade's tip (it ends at hit reach + body, 2.7 m; the blade at ~1.2 m).

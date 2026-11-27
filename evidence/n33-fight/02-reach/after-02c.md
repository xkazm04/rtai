# n33 fight 02c: the one-blade swoosh, measured (rig p95 reach, 64 px/m, 8 facings, label n33-02c)

Metric `reach_rig_p95`; body 0.45 m; bar: +-10 % of hit reach + body, 8/8 per weapon. Hit reach and damage unchanged.

| weapon | 0 | 45 | 90 | 135 | 180 | 225 | 270 | 315 | hit reach_m | min | max | spread | within +-10 % |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| katana | 2.72 | 2.70 | 2.69 | 2.72 | 2.70 | 2.72 | 2.69 | 2.70 | 2.25 (+0.45 = 2.70) | 2.69 | 2.72 | 1 % | 8/8 |
| electro_baton | 2.63 | 2.65 | 2.64 | 2.63 | 2.91 | 3.04 | 2.68 | 2.61 | 2.2 (+0.45 = 2.65) | 2.61 | 3.04 | 16 % | 7/8 |
| plasma_sword | 2.64 | 2.65 | 2.65 | 2.79 | 2.79 | 2.97 | 2.66 | 2.64 | 2.2 (+0.45 = 2.65) | 2.64 | 2.97 | 13 % | 7/8 |
| chainsaw | 2.11 | 2.15 | 2.09 | 2.23 | 2.23 | 2.25 | 2.13 | 2.11 | 1.65 (+0.45 = 2.10) | 2.09 | 2.25 | 8 % | 8/8 |
| hands | 1.85 | 1.87 | 1.86 | 2.30 | 2.09 | 2.29 | 2.58 | 1.93 | 1.4 (+0.45 = 1.85) | 1.85 | 2.58 | 39 % | 4/8 |

## Before
- n32 katana: 1.82-3.38 m, 86 % spread, 3/8 (`lever1.md`).
- 02a radial stroke: 8/8, 17 % spread, but a second ~2.7 m blade beside the held ~1 m katana (`after.md`).

## Verdict
- katana 8/8, 1 % spread. chainsaw 8/8, 8 %.
- electro_baton 7/8: 225 deg reads 3.04 m (+15 %), 180 deg 2.91 (+10 %). plasma_sword 7/8: 225 deg 2.97 (+12 %).
  hands 4/8: 135 (2.30), 180 (2.09), 225 (2.29), 270 (2.58) over. Cause not diagnosed in this run: these are
  the facings that draw baked weapon/claw cells whose own pixels (a lunging arm, plasma glow, baton spark) reach
  past the smear edge; the smear itself is at the hit reach + body in all facings (same code path).
- Look (`look_02c_katana.png`, katana 0/45/90/135/315): ONE blade per Rivet, no radial line. The swoosh is a
  tapered cream wedge/arc beyond the blade: but at the sampled tick it trails the baked blade rather than
  touching its tip (0 and 45 clearly apart), and its leading end is a straight cut edge. Partial pass.

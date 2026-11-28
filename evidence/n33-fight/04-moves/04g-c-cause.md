# 04g-c · Why claw overlaps remain with the graze on (read only)

Data: [04g-b scores](04g-b/score.json) and [traces](04g-b/raw.zip) measured at `ef9455cb6`, plus the [04g control](04g/score.json). No Godot was run. The scripts were under `build/n33/04g-c/` (`cause.py`, `per_swing.py`, `levers.py`; not committed). The lever model is the graze rule verified in [timing_floor.py](04g-b/timing_floor.py): previous-tick positions, the cut tick's span, nearest edge within the band, one graze per body, and no graze for a struck body. With the band at 2.0 m it reproduces **18 / 39** exactly. `r` is the frame tick minus the swing start. Cut ticks are r2-9.

## The 18 untouched swings

| Class | Swings | Detail (seed/start: value) |
|---|---:|---|
| (a) edge beyond 2.0 m | **10** | The smallest in-sector nearest edge: 2/727 2.03, 4/687 2.21, 4/1393 2.10, 4/2334 2.41, 5/840 2.16, 6/1104 2.08, 8/798 2.10, 9/2495 2.04, 10/720 2.01, 10/2363 2.13 m. Eight overlap only the crescent at r4-5, where the body's lifted torso meets the 1.85 m band. In 4/2334 and 9/2495 the cell overlaps by 0.01-0.03 m |
| (b) outside the graze sector | **5** | The smallest off-sector angle within 2 m: 2/2422 1.9°, 2/2487 10.9°, 9/3224 27°, 7/2993 44.5°, 6/3058 90°. The visible overlap is the wind-up cell at r0-2, the follow cell at r10-11, or the fading crescent linger at r12-15 |
| (c) outside the cut window only | **1** | 2/2396: the sim cancelled the combo at r2 (`combo_tick` 0, no cut tick) while the strike cell kept drawing at r3-11 |
| (d) already in a reaction | **1** | 2/2513: a shield block 21 ticks earlier. The body is also 3.8° outside the sector |
| (e) scorer artefact | **1** | 6/1660: the drawn crescent misses by 0.03 m, but the scorer's taper overlaps by 0.04 m. Its edge is 2.24 m, so it is also class (a) |

Of the 129 target-tick observations, 72 are outside the cut window, 39 outside the one-tick sector, 11 beyond 2.0 m, 4 after a prior event and 1 an artefact. Two more were inside both tests for a body grazed earlier. The per-tick sector count overstates (b), because the claw tests a near-zero-width sector each tick. The swing rows above use the whole swing.

## The other 21 no-event swings

Every overlapped body in these swings has a hit event in the same swing. None can graze, because a struck body is excluded.
- **7 swings**: the wind-up cell overlaps at r0, four ticks before the r4 hit (2/2601, 3/1761, 3/2099, 6/1729, 7/1130, 7/3383, 8/995).
- **14 swings**: the follow cell or crescent linger overlaps 4-6 ticks after the hit (ten at r8-9 after an r4 hit, four at r9-15 after an r2 or r5 hit). At r8-9 the sim sector is parked at the arc end, so the body hit at r4 is outside it. A re-flinch of struck bodies on later cut ticks changed nothing in the model, (8, 31) at 2.25 m.

## Levers, simulated on the paired traces

| Lever | Untouched (≤12) | No event within ±3 (≤25) |
|---|---:|---:|
| Measured, band 2.0 m | 18 | 39 |
| **Band 2.25 m** | **8** | 31 |
| Band 2.45 m (also 2.6 m and unlimited) | 7 | 30 |
| 2.0 m, graze also at r0-1 and r10-11 | 18 | 39 |
| 2.45 m, re-graze every 4-6 ticks | 7 | 30 |

**The lever is band 2.25 m in every octant: one constant, `ClawGraze.DRAWN_REACH_M`.** It meets the untouched bar at 8 and misses the no-event bar at 31. No graze lever goes below 30. The floor is the 21 struck-body swings, which are a timing-window effect. The second change belongs to the scorer or the bar, not the sim. Count an overlap as answered when it falls within the struck body's own reaction (four ticks before the hit through the end of the stagger) instead of a flat ±3. Estimate, not computed: 31 − 21 ≈ **10** no-event swings, under 25. Drawing the retraction from r8 would also fix it, but shortens the drawn follow-through. **DPS does not move** under either lever. A graze deals 0 damage and 0 sim metres, the band only adds grazes beyond the 1.4 m hit reach, and the scorer change does not run in the game. Claw damage, kills and the 219 damaging hits are unchanged.

In short, the graze misses bodies whose sim edge is 2.0-2.4 m, because the tilt-70 lift draws their torso onto the 1.85 m crescent (10 swings). Five more sit outside the sector the claw tests that tick. The single sim-side fix is a 2.25 m band (18 -> 8, verified on the traces with the same graze model). The remaining no-event count (31) is mostly bodies the claw did hit, with the overlap four to six ticks from the hit. Only a reaction-length answer window in the scorer, or an earlier retraction of the drawn claw, removes those.

# n32 g12: rivet_bob rows for the 13 armed p70 run and walk sheets

Cause (g10): `RivetBob._row` returns an empty row for a sheet missing from `rivet_bob.json` `grids`, and `fit` then
returns (1, 0): no damping. Fix: 26 rows from `evidence/n32-ground/g10_bob_rows.json` merged (52 grids now; every
existing grid and damp/stretch/lift value byte-equal in value). New test: every shipped p70 `rivet_run*`/`rivet_walk*`
sheet has a row and keeps its modelled travel under 5 px.

## Delivered frames (lift probe, p70, sprint, 32 px/m, 8 octants x 80 ticks, same sim, d3d12 windowed)
Helmet-top (whole-figure top) travel per octant, screen px; planted lift = mean sole-to-ground gap on planted frames.
Raw: `evidence/n32-ground/g12_lift_all.json` / `.md` (48 rows, 3840 frames).

| weapon | before worst / mean row | after worst / mean row | planted lift (after, worst) | flight lift max after |
|---|---|---|---|---|
| bare (control) | 3.0 / 2.25 | 3.0 / 2.25 | -0.09 | 1.06 |
| gloria | 19.0 / 13.38 | 3.0 / 2.12 | -0.14 | 1.31 |
| molotov | 19.0 / 13.75 | 3.0 / 2.25 | -0.10 | 1.40 |

Bar (worst row under 4 px for both weapons, planted lift 0): met. Bare unchanged, as it must be.

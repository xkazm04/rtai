# RTAI n34, package reach: report (2026-11-30)

Branch `n34-reach`, slot `gtai-wt/n23-moves`, base `main` = `2e64c1baf`. Builder: Claude sub-agent (Sonnet), about 2 h.
The builder could not write this file (the harness blocks sub-agent report writes); the director saved its final message here.

**In short:** three of the four blades now reach 8 of 8 facings within +-10 % of their hit reach; the claw reaches 7 of 8
(facing 225 stays 14.6 % over). Hit reach and DPS are untouched. In play only the baton's change is visible.

## Results
Drawn reach by facing in metres (0, 45, 90, 135, 180, 225, 270, 315), `blade_volume.mjs --facings=0,...,315` +
`reach_table.mjs` on this base (base counts differ from the brief: baton 3/8 and plasma 5/8 here, not 2/8 and 3/8).

| blade (target) | before | after | within +-10 % |
|---|---|---|---|
| baton (2.65) | 2.65 / 1.89 / 1.68 / 2.68 / 3.00 / 3.08 / 2.68 / 1.76 | 2.66 / 2.67 / 2.67 / 2.68 / 2.69 / 2.66 / 2.68 / 2.67 | 3/8 -> 8/8 |
| plasma sword (2.65) | 2.67 / 2.68 / 2.67 / 2.95 / 2.98 / 3.11 / 2.87 / 2.67 | 2.67 / 2.68 / 2.67 / 2.70 / 2.72 / 2.83 / 2.87 / 2.67 | 5/8 -> 8/8 |
| claw (1.85) | 1.88 / 1.88 / 1.88 / 2.36 / 2.17 / 2.29 / 2.58 / 1.97 | 1.88 / 1.88 / 1.88 / 2.01 / 1.98 / 2.12 / 1.95 / 1.97 | 4/8 -> 7/8 |
| chainsaw (2.10) | 2.11 / 2.15 / 1.73 / 2.23 / 2.23 / 2.25 / 2.13 / 2.11 | 2.11 / 2.15 / 2.09 / 2.23 / 2.23 / 2.25 / 2.13 / 2.11 | 7/8 -> 8/8 |

No facing of any blade is worse than on the base.

## What changed and how it feels
- **Baton:** the swipe crescent hung about a metre clear of the one-metre stick at 45/90/315. A pale zigzag arc
  (`BatonArc`, `--baton-arc=off` is the before) now runs from his front to the crescent and ends on the cop; the old grey
  smear fan is dropped and the left wind-up cell is 16 px shorter. In the tick-matched take the arc visibly reaches the
  cop where before the crescent sat beside him. It is not a longer baton: the stick is still short and the arc leaves his
  front, not the stick's head.
- **Chainsaw:** the camera cell had no room, so the sheet gets 43 transparent rows, cell 6's bar is 43 px longer, and
  `rivet_strips.gd` / `rivet_cell_feet.gd` seat every cell as before; the other seven facings are unchanged to the
  centimetre. The idle figure re-renders with edge-resampling noise only (no shift).
- **Plasma sword and claw:** pixel moves of the shipped cells (wind-up blade 14 px shorter; claw hand and forearm 8-46 px
  toward the shoulder, spike arm 8 px at 225), shown one to four ticks. Not distinguishable in the 32 px/m takes; only the
  lab measure moved. At 64 px/m the raised claw is blunter, and the 270 cell has a stray ink pixel.
- Edit method: pixel-move tools in `tools/melee/art/` (numpy, Pillow, scipy), not Codex edits: no image generated, no
  provenance lines.

## Checks
- Unit `--changed`: 4926 passed, 0 failed, 2 skipped (1 known flaky audio test). 68 scenarios pass, lint 19/19. No sim,
  parity or look digest moved; quest 1 untouched.
- Mutate: `baton_arc.gd` 15/20 first run, after splitting `points()` the logic lines 41-70 are 29/29 (the three-call draw
  function not mutated); `melee_smear_view.gd` 16/20; `rivet_swipe.gd` 16/20 (survivors not read); `blade_marks.gd` 1/20
  (almost all draw calls; needs a recording-canvas harness).
- Four DECISION lines (`n34 reach plasma`, `baton`, `claw`, `chainsaw`). Flag `--baton-arc` in `launch_args.gd` and the
  gauntlet's flag list; debt baseline moved with reasons.

## What did not work
- Subset facing runs are not comparable with full runs (the first facing renders differently): always measure all eight.
- A changed PNG must be re-imported before a measure.
- A large shift on the claw's spike hose cut it in half; rejected, kept -8 px.

## Calls for the owner
1. **The baton:** keep the reaching arc, or draw a long baton (a 2.2 m baton means new strike cells in every facing)?
2. **Claw at 225:** its far pixels are his stride foot and spike arm; fixing it means redrawing that strike cell, or
   accept +14.6 %.

## Next steps
- Redraw the five claw cells with Codex edits, the katana's way.
- `tools/melee/layer_split.mjs <label> <weapon>` names which layer owns each facing's reach.

Films and stills: `gtai-masters/n34/reach/` (`frames.json`, best first); tables in `evidence/n34-reach/`.

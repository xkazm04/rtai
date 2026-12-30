# n45 spread-in: report

**Now against before.** With `--walk-in-n45=on`, three men of a wave stood within 2 m of each other in 50 % of the 3 s after the
first of them was seen; now it is 20 % (switch off: 32 %). They start at both ends of the street and run in on their own lines.
Still nobody appears in the picture, and the wave is about as hard. Off, nothing changes.

**Expected, and whether it held.** I expected the shared spawn points to be the cause: a block has three to five for fifteen men.
Half of it was: the runners also all headed straight for Rivet, so their lines met. I did not expect that sending men round
behind him makes a wave open late: Rivet runs at those he sees, and whoever is behind needs 7 to 12 s to catch up.

**Earlier work used.** `SquadEntry` and `SquadApproach` of n39, walk-in's `SquadWalkIn` and its probe. No second run-in was written.

**Landed (all under `--walk-in-n45`)**
- `SquadWalkInBerths`: a place of his own for each man outside the picture, 2.6 m from any mate. Two in five of the quick
  gunmen start behind Rivet, if there is street; the first gun is always ahead. This replaces `SquadEntry.flank` there.
- He runs down his own line until his gun reaches. Slow kinds get the front row.
- In a window wider than the block, a man past its seam runs across before he does anything else.
- The probe counts all of this; `node tools/squad/crowd.mjs <rows.json>...` puts runs side by side.

**Taken back.** Five lanes instead of four (bunching rose to 27 %). Sending any kind round behind him (the only guns came late).

**See it**
`node tools/dev/run.mjs gauntlet --windowed --seed=1 --walk-in-n45=on`

Takes: `C:/Users/kazda/kiro/gtai-masters/n45/spread-in/` (seed 1 before and after, a slow wave after).

## Measured (average bot, seeds 1 to 10; "before" is the walk-in as merged)
| | Waves 1-3 off | before | now | Waves 6-8 off | before | now |
|---|---|---|---|---|---|---|
| Waves / men | 30 / 440 | 30 / 443 | 30 / 440 | 25 / 378 | 26 / 411 | 26 / 386 |
| Arrivals in the picture | 177 | 0 | 0 | 135 | 0 | 0 |
| Three within 2 m, first 3 s | 32.1 % | 53.9 % | 18.3 % | 35.7 % | 52.7 % | 24.4 % |
| The same, 3 s from first seen | 32.1 % | 50.4 % | 20.0 % | 35.7 % | 50.7 % | 26.0 % |
| Nearest comrade, first 3 s | 1.95 m | 1.73 m | 2.20 m | 1.93 m | 1.59 m | 2.10 m |
| Share from the bigger side | 0.77 | 0.77 | 0.63 | 0.71 | 0.72 | 0.68 |
| First shot, median | 1.02 s | 1.43 s | 1.37 s | 1.02 s | 1.47 s | 1.72 s |
| First shot later than 5 s | 0 | 0 | 0 | 0 | 5 waves | 2 waves |
| First man with Rivet in reach, latest | not counted | 1.32 s | 1.13 s | not counted | 3.37 s | 1.38 s |
| Health lost a wave, mean (sd) | 21.0 (22) | 17.4 (15) | 22.2 (22) | 35.6 (38) | 33.5 (38) | 25.4 (31) |

- Both directions were there before, with one side much bigger: 1.9 to 2.0 sides on average in all six columns.
- **Rivet's first blow by hand** hit 1.0 to 1.1 men on average and never three, off, before and now. The blow that sweeps five
  does not happen with this bot; I could not count it.
- The yard (survival, 20 waves): never three within 2 m, off, before or now. Health lost 29.1, 27.0, 27.6.
- A 32:9 window, ten seeds, wave 1: before 10 to 28 s a wave, now 9 to 15 s, nobody in the picture.

**State**
- Lint: all 23 checks pass.
- Unit `--changed=int-n45` (it chose the full suite): 8835 passed, 0 failed, 3 skipped.
- Scenarios `--changed=int-n45`, in three parts: 71 of 71 passed. No digest moved. Tapes replay, also at 32:9.

**Written outside my folders.** `squad_tactics.gd` (two lines: the way over the seam), the probe `project/dev/walk_in/`,
`tools/squad/crowd.mjs`, `test_walk_in_replay.gd` (says who is left), `docs/decisions.md`, two lines in the debt ledger.

**Found, not mine**
- `RouteOrders.OUT_M` (`route/route_orders.gd:13`) should be `23.4`, walk-in's `PICTURE_M.x + MARGIN_M.x`. At 21.5 m a runner can
  vanish 0.7 m inside a 16:9 picture. That folder is road-ahead's, so I left it. Read in the code, not seen.

**For the owner.** Nothing new; I recommend turning `--walk-in-n45` on, now more than before.

**Still weak**
- **In the first 3 s one still sees them come from one side.** In both films the men from behind reach the picture 3 to 4 s in,
  because Rivet runs away from them. What one sees at once is loose files instead of a clump, not a wave from two sides.
- Late waves are at half of before, not under it, counted from first seen (26.0 against 50.7 %). A good part is riot cops, who
  form a rank on purpose.
- Slow men have no shorter way than before: they start 26.0 m out on average in waves 6 to 8 (25.3 before), because they no
  longer stand on each other. Half of a late wave's first group has Rivet in reach after 2.7 s, against 1.6 s before.
- In two late waves the first shot still comes after 5 s, though a man has Rivet in reach by 1.4 s. In the one I looked at
  (seed 2, wave 7) the only gunner stood among eleven robots; I take it they blocked his line, but did not prove it.

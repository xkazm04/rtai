# n36 shapes C4: flat-black re-judge after the contractor shoulder carry, the gunner's long barrel and Mulroney's kit

- Pack fix first (`tools/art/silhouette_pack.py`, commit `4d9209219`): the body cut reads ink at 1 level off the paper
  (`BODY_THRESH`), not 12. The shadow-free twin's paper is an exact flat matte (every background pixel is the paper value, measured
  on `gtai-masters/n35/shapes2/lineup_after2`), so the contractor's white hat dome is figure, not a hole. Other kinds gain 1-6 %
  antialias fringe (front band, measured per column). Selftest case `selftest_white_hat`.
- Render: `node tools/art/cast_lineup.mjs` on branch `n36-shapes` at `3bf0fd81b` (all three kinds' art), 32 px/m, tilt 70,
  `audit_lineup_32ppm_tilt70_body.png` (`gtai-masters/n36/shapes/lineup_after`).
- Pack: `python -I tools/art/silhouette_pack.py --sheet=<..._body.png> --out=<dir> --seed=900 --judges=24` (seeds 901-924, cut body).
- Brief: `evidence/n35/judges/brief_silhouette.md` verbatim (the pack path filled in).
- Judges: fresh blind Claude sub-agents (read-only Explore agents, answers returned as text, written by the builder):
  j01-j12 claude sonnet, j13-j24 claude opus.
- `after_v1/` = **the pack for the register**: all 24 judges on the shipped art, merged onto the seed-901 names
  (`judge_rates.py --merge --key=<j01 key>`), all 12 kinds.

## Result (bar: 2/3 of judges)

| kind | before (n35 packs) | Sonnet 12 | Opus 12 | after, 24 |
|---|---|---|---|---|
| contractor | 6/30 judges; 9/24 shapes2 | 4/12 | 7/12 | 11/24 fail |
| robot_gunner | 15/24 shapes | 3/12 | 7/12 | 10/24 fail |
| sergeant_mulroney | 8/30 judges | 3/12 | 0/12 | 3/24 fail |
| rocket_trooper | 17/24 shapes, 21/30 judges | 9/12 | 0/12 | 9/24 **drop** |
| patrol_cop | 12/24 and 21/24 shapes | 11/12 | 12/12 | 23/24 |
| riot_cop | 18/24 shapes | 11/12 | 12/12 | 23/24 |
| swat | 17/24 shapes | 9/12 | 12/12 | 21/24 |
| shield_robot | 19/24 shapes | 10/12 | 12/12 | 22/24 |
| war_machine | 19/24 shapes | 4/12 | 12/12 | 16/24 |
| robot_thug | 26/30 judges | 4/12 | 12/12 | 16/24 |
| sentry_turret | 27/30 judges | 11/12 | 12/12 | 23/24 |
| appliance_warden | 30/30 judges | 10/12 | 12/12 | 22/24 |

The Sonnet judges answered in 10-25 s from one look and swapped robot_thug / war_machine half the time; every Opus judge named
those two (12/12). Read the Opus column for the four confusable kinds.

Misses: contractor -> sergeant_mulroney 9 (the shouldered rifle reads as a shotgun at port arms); robot_gunner -> rocket_trooper 6
(the tall barrel reads as a shoulder launcher); sergeant_mulroney -> rocket_trooper 8 / robot_gunner 7 (the long levelled shotgun
reads as a launcher); rocket_trooper -> sergeant_mulroney 8 / contractor 6. With Opus the four kinds form a closed swap: every
Opus judge told the four shapes apart and put a wrong name on each.

## Rejected and probes (Opus only, 12 or 6 judges)
- `rejected_mulroney_lowready/` (seeds 1013-1024, render `gtai-masters/n36/shapes/lineup_after2`): Mulroney's walk redrawn to a
  low-ready carry, muzzle down (2 more Codex plates, not shipped). Contractor 1/12, gunner 1/12, Mulroney 1/12, rocket trooper 0/12:
  the swap became a four-way cycle (contractor -> Mulroney -> gunner -> rocket trooper -> contractor). Worse than v1 (7, 7, 0, 0).
- `probe_mulroney_n35/` (seeds 1101-1106, render `gtai-masters/n36/shapes/lineup_probe_m0`): Mulroney's n35 walk put back, the
  contractor and gunner as shipped. Contractor 1/6, gunner 2/6, Mulroney 1/6, rocket trooper 1/6: the cycle stays, so the long
  gunner barrel and the shouldered rifle, not Mulroney's kit, carry it.
- Judge sheets: `judge_sheet_after_v1_s901.png`, `judge_sheet_rejected_mulroney_lowready_s1001.png`.

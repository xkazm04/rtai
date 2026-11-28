# n33 fight 02g-d: why katana 45 held and 90 fell after the 02g-c import (read only, head d5b03b014)

Metric: per facing, max over cut_ks 4..10 of reach_rig_p95 (`tools/melee/reach_table.mjs:27-28`; p95 off the rig's
pose that tick, `tools/melee/blade_volume_pixels.mjs:110`). k4 is a cut tick but shows the WIND-UP cell (no band,
`project/features/player/rivet_swipe_tip.gd:60`). Layer split = `evidence/n33-fight/02-reach/layer_split.mjs` with ROOT
on this worktree, raw `build/n31/01d/raw/n33-02g/katana` (band = k vs k_nw = the crescent; katana hides the held view).

1. The art diff is what the state file says (per-cell bbox, d45b6fae6~1 vs d45b6fae6): katana c1, c3, thrust c0, c2,
   left_windup c0 changed; katana c0/c2/c4-c7, thrust c1 and every windup/recover cell are byte-identical.
2. The "before" row is NOT the same code. 02e was measured on `0623c39af`; between it and d45b6fae6 landed 04b staging
   (93f7f8faf, c248c0860), 04e crescent trail/LEN_K 0.15->0.25 (eb3e6a3fc, `rivet_swipe_tip.gd:20`) and 04e-c: the
   crescent's centre lifted to gun height (`project/features/player/rivet_swipe_view.gd:171-172`) and the longest arc
   held through the cut (`_keep_peak`, `rivet_swipe_view.gd:137`). 02g-c's before/after is art + those three changes.

| facing | k4 (wind-up cell) | k5-7 all / band / cell | k8-10 all / band / cell | band px : cell px (k8) |
|---|---|---|---|---|
| 45 | **2.19** (cell only) | 2.19 / 2.20 / 1.85 | 2.19 / 2.20 / 1.85 | 2430 : 387 |
| 90 | 1.68 | 2.08 / 1.61 / 2.19 | **2.20** / 1.61 / **2.44** | 1721 : 983 |

(a) 45. Two drawings tie at 2.19: k4's wind-up cell (`rivet_eq_katana_windup.png` c0, unchanged) and the strike ticks,
whose p95 is the crescent (86 % of the px) riding c1's tip (`rivet_swipe_tip.gd:26`; frame 45_k7 shows the lead on
the new tip). c1's blade points screen up-right, 48..92 deg off the 45 aim (drawn_ticks deg_p5_p95), while he lunges
0.55 m along the aim (frames.json poses k5+ = (0.39, 0.49)), so the longer tip lifts the strike ticks only to the
k4 floor. A floor tie looks like "did not move". (02e's per-tick data is gone: n33f-02c's raw n33-02e has no bg frames,
so the strike ticks' 02e value is inferred lower, not measured.)
Fix 45: katana c1 blade +34 px along its chord (blade_warp EDITS c1, d = +34), tip 1: (354,161) -> (383,144)
(+0.5 m on the band radius, 1:1: the band is centred on the rig). c1 shows only at 45: oct 3 (135) is LEFT
(`project/features/characters/rivet_frames.gd:14-15`) and draws the katana_left strip. Expected ~2.70; k4 stays 2.19.

(b) 90. No drawing at 90 changed. The blade cell (thrust/recover c1, `rivet_swipe_tip.gd:40-42`) still reaches 2.44
at k8-10 = 02e's 2.44; the fall is the crescent: since 04e/04e-c it is 64 % of the px at p95 1.61 m (0.8 m inside the
blade), identical k5..k10 (the held `_peak` from k5), its bulk spread to +149 deg off the aim, and it pulls the mixed
p95 to 2.20. Why its radius is short at 90 is not pinned (candidates: the k5 peak frozen from the shorter k5-7 cell,
2.19; the lifted root at a straight-down tip). Not caused by thrust c0/c2 or any wind-up edit.
Fix 90: not an art edit. thrust c1's tip sits at y 251 of a 256-px cell (no room to draw it longer), and a tip-table
push past the blade breaks the 02e band bar (<= 0.3 m past the tip). Smallest edit: the 90 crescent riding the live
thrust tip (code, `rivet_swipe_view.gd:137` peak / `:171` root) -> ~2.44 (02e value, at the bar's edge); 2.70 then
needs +17 px (+0.26 m) on thrust c1 and recover c1, i.e. a 273-px-tall cell. No other facing uses thrust c1.

Scratch (git-ignored): `build/n33/02gd/ls.mjs`, `build/n33/02gd/frames.png` (45 k4/k7, 90 k4/k7/k10/k13), `z45.png`.

# n34 looks: report (branch `n34-looks`, slot n25-yard, base 2e64c1baf)

Commits: `ffbdd2f14` (dot probe options, aim line 3 px), `b6008cc21` (riot art + anchors), `86de84295` (SWAT art + anchors), `ce37c297b` (evidence + DECISION lines), plus this report.
Films and stills: `C:\Users\kazda\kiro\gtai-masters\n34\looks\` (`frames.json`, best first). Evidence in the repo: `evidence/n34/looks/`.
Raw .avi/.ogv deleted after encoding. About 3 h of work. Images: 15 of 40 (one Codex image per facing and sheet; 0 retries).

## What landed

**L1 SWAT and riot cop outlines (partly; strict flat-black bar MISSED).**
- Riot cop p70 walk (5 sheets): the shield is a larger flat slab (about 35 % wider, a head taller). Flat-black cutout at 32 px/m 39 x 51 -> 45 x 51 px.
- SWAT p70 walk and run (10 sheets): a long assault rifle replaces the pistol. Flat-black width 32 -> 44 px; the rifle now leaves the body outline.
- Pipeline: Codex 2x4 grids (the n26 method, refs and prompts from `gtai-art/foes-n26`, round `gtai-art/looks-n34`) -> `tools/art/cast_foe_eight.py` (new `--art --tag --pitches --scale`) -> `cast_foe_soles.py` (anchors regenerated). Per-column scale up x1.10 and up-right x1.04 for SWAT because the rifle adds height. p55 sheets are NOT redrawn (they show at tilt 55 only).
- Anchors moved (drawn stride measured from the new sheets): riot `WALK_STEP_M` 0.2180 -> 0.1852, SWAT walk 0.2437 -> 0.2525, run 0.4720 -> 0.4922.
- Judges (fresh, 3 per sheet, same protocol as n33 item 4, seed 33, no contact shadows):
  - flat sheet, before (n33 base3): SWAT 0/3, riot 1/3, 6 of 12 kinds pass. After: SWAT 0/3, riot 1/3, 5 of 12 pass (judge totals 6, 5, 5 of 12; before 6, 7, 7). **No change on the two kinds; MISS.** All three judges named the new SWAT figure "contractor": the rifle reads as "human with a long gun", but the flat contractor (white vest, holes) is so broken that the judges give the rifle to it. The riot slab is read by one judge out of three.
  - grey sheet (the n33 bar): 12 of 12 kinds named by all three judges, same as before. No regression.
- In play (take `aim_line_swat_riot_after_s3w6.mp4`, same seed/ticks as the before film): I looked at 1 s, 3 s, 5 s, 7 s frames. The long rifle on the SWAT is clearly readable beside the riot cops; the riot cops' bigger slabs stack into a visibly heavier wall than the old curved shield. How it feels: a SWAT now looks like he carries the weapon he fires; the riot wall looks like a wall. I would not claim it fixes the flat-black judge.
- Tests: `run_unit --changed` 348 passed, 0 failed (before and after both art commits). No test pins the sheets. No digest, golden or replay moved (the after take is the same fight frame for frame in layout; I did not run the scenarios or the parity gate: the change is art + view anchors only; the director's gate decides).

**L2 red ring and aim line: traced, both lawful vermilion.**
- Ring ("thin dark-red ring ~0.9 m beside Rivet"): `FoeWalkerView.danger_ring` (war machine stomp ring, foes n33; fight 07a already traced it; widened in n33 b52). Not blood.
- Aim line (gunner and rocket trooper dashed line): `FxView._tell` (`project/boot/collect_call/view/fx_view.gd`), `Ink.VERMILION` #E8502A. Delivered at 32 px/m 1080p: mean RGB 190,58,31, hue 10.6 deg; `PaletteTokens.classify` -> vermilion (r - max(g,b) = 0.52 >= 0.31; not blood: max(g,b)/r = 0.31 > 0.18).
- Change: dash 2 -> 3 px. The thin dash read dim and "red" on dark asphalt. After: dash pixels in the crop 904 -> 1457, RGB 198,61,39 hue 10.8, still vermilion (`aim_crop_before.png` | `aim_crop_after.png`). Quest 1's contractors draw the same line (render only).
- DECISION line written (decisions.md).

**L3 dot-path signatures: measured; the bar holds at HEAD, the probe change gave no gain.**
- Fresh tracks at the shipped default (8 seeds, `kinds.mjs --tracks-seeds=1-8`), 20 clips (10 kinds x 2), 8 s, same-kind partners marked, three fresh judges per pack (sheets only; none extracted video frames, like j3a).
  - 1 s trail (the j3 form): judges 8, 5, 10 of 20; kinds named by >= 2 of 3: **7 of 10** (contractor, riot_cop, robot_gunner, robot_thug, sentry_turret, shield_robot, war_machine) = 6 of the original 9. Bar >= 6 of 9: PASS.
  - 4 s trail + half-second ticks + partner trails (`dot_clips.mjs --trail=4 --marks`): judges 5, 6, 9 of 20; the same **7 of 10**. No gain from the longer trail.
  - Never named: SWAT (0-1 judge), patrol_cop (0-1), rocket_trooper (0). The n33 j3 flip result (3 of 9) used 3 seeds of older tracks and a different default; with fresh tracks it is 6 of 9. Per-judge spread 5-10 of 20: a weak proxy, as n33 said.
- The signatures that show in a path: riot rank (partners abreast), thug (on top of Rivet), gunner and turret (planted), contractor (arc). The SWAT pair run does not show: the judges mix it with thug. Making it show needs the path itself to change (see NEED).
- Tool: `tools/gauntlet/dot_clips.mjs` gains `--trail=<1..8 s>` and `--marks` (defaults reproduce old packs exactly; test added).

## Calls for the owner
- None that change how the game plays. (The aim line is thicker, nothing else about its timing or position moved.)

## What did NOT work
- The strict flat-black bar for SWAT and riot (see above). More outline change is not available from walk sheets alone: the figures stay 32-45 px at 32 px/m, so a rifle is 2 px thick in a flat cutout.
- The 4 s trail with ticks gave no gain over 1 s.
- A first take after the SWAT PNG change used a stale import cache (killed and rerun); the lineup must be re-imported after a sheet replace.

## NEED director
- `foes-shoot` (AI scope): the SWAT pair run shows in no path: if the pair signature should read as a dot path, the runner needs a longer, straighter leg to Rivet's side (`project/features/combat/squad/foe_sig_pair.gd`); not touched.
- The p55 SWAT/riot walk sheets and the other SWAT/riot sheets (hit, fall, attack, kill) still carry the old pistol and curved shield; matching them is a Codex round (about 30 images) and a look at the matrix at 64 px/m.
- `tools/debt` and gates: not run by me (art + tools only).

## Next steps
1. Decide whether the flat-black bar matters for these two kinds; if yes, the cheaper lever is a distinct cap/helmet shape, not a thin rifle (the judges read a thin rifle as the contractor).
2. Redraw the SWAT/riot p55 sheets and the hit/kill sheets to the new weapon and shield (see NEED).
3. A look golden for the new shield slab at 32 px/m.

## Mutation
No new `.gd` logic file; the changes are a draw constant (`fx_view.gd`), generated tables (`cast_*_anchors.gd`) and Node tooling. Not run.

## Minutes
About 170: setup and takes 45 (two 15-minute takes plus a restart), L3 packs and judges 25, L1 generation and packing 55, silhouette judging 15, evidence and report 30.

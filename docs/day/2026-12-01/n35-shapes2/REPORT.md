# RTAI n35, lane shapes2: report (2026-12-01)

Branch `n35-shapes2`, slot `gtai-wt/n35-deaths`, base `f0d17dbe1`, 04:21-05:25. Builder: Claude sub-agent (Opus). The builder could not write
this file (the harness blocks sub-agent report writes); the director saved its final message here, condensed. Commits `60eb570d1` (F1),
`30f57a54d` (F2), `b2b9286ef` (F3 + brim ink), `25c724ea3`, `80cabe915` (boot-line clip), `b7cf6e420`, `d080c00f1`. Images 18 of 22 (Codex
moderation blocked 2 plate jobs as "violence" first try; passed on retry). Working files `C:\Users\kazda\kiro\gtai-art\shapes2-n35`; films/stills
`C:\Users\kazda\kiro\gtai-masters\n35\shapes2\` (`frames.json`); answers `evidence/n35/shapes2/silhouette/`.

**In short:** the gunner keeps his shoulder mortar while running (F1). The contractor wears one kit on all 30 sheets the game draws (F2): a
wide-brim hard hat and a long rifle; in play he reads apart from patrol cops. Flat black: named about three times as often, but misses 2/3
(4 of 12 judges on the shipped art).

## F1 gunner runs
Both `robot_gunner_planted8_run.png` (p70, p55, 40 cells each), barrel on the image-left shoulder every facing; two p70 front cells' extra
barrel restored to shipped pixels; shipped boots pasted back (sole rows byte-exact, anchors unchanged). Before, a running gunner lost his
signature; now the mortar stays with him (survival take: 1,433 gunner run samples).

## F2 contractor kit
Full-brim hard hat (brim about shoulder-wide), long rifle in the same hands and angle with the muzzle past his outline; one Codex design as the
reference for every plate. All 30 sheets: both pitches of planted8 walk, run, armed walk, attack, cast hit, flinch, cast fall, quest fall, the
five drawn deaths, the quest card; p70 `contractor_hit.png`, `plan/dead_contractor.png`; flying and fallen hats get the brim. Quest 1's orange
contractor keeps an orange hat (recoloured). A 4 px ink outline on the brim edge (else it vanished into cream paving at 32 px/m). Boots byte-exact
(anchors unchanged); muzzle pixels below the sole row cleared (`test_human_flinch_size` had failed by 2.5 px). In play: a wide white disc with a
hard black rim and a long rifle line; he reads as a rifleman; on light ground the brim depends on its ink line.

## F3 re-judge (bar NOT met)
True-outline pack, 32 px/m, tilt 70, n35 brief; fresh blind judges on own shuffles, 6 Sonnet + 6 Opus per batch, 36 in all.
| kind | before (24) | shipped art (12) | before brim ink (12) | rejected hat tone (12) |
|---|---|---|---|---|
| contractor | 3/24 | 4/12 | 5/12 | 2/12 |
| patrol_cop | 12/24 | 11/12 | 10/12 | 10/12 |
| sergeant_mulroney | 8/24 | 4/12 | 2/12 | 1/12 |
| rocket_trooper | 17/24 | 8/12 | 5/12 | 4/12 |
| robot_gunner | 15/24 | 6/12 | 6/12 | 4/12 |
| shield_robot | 19/24 | 7/12 | 9/12 | 8/12 |
| swat | 17/24 | 10/12 | 11/12 | 8/12 |
Misses: before, 11 of 21 called him a patrol cop; now the long rifle held low reads in flat black as a riot baton, Mulroney's shotgun or the
warden's pole. Untouched art moved 2-4 judges between 12-judge batches (shield robot 9 then 7), so "no other kind drops" is noise on paper.

## Checks
Full unit (`80cabe915`) 5,169 passed, 0 failed; lint 19/19 incl. enemy-register; art only (no mutation, scenarios, flags, digests). 33 provenance
lines. 4 DECISION lines. Survival take seed 1 wave 6 (`take_survival_s1w6_p70_32ppm_before_left_after_right.mp4`): actor tracks byte-identical.

## NEED director
1. Register: `evidence/n35/shapes2/silhouette/after` covers all 12 kinds (contractor still fails). Director: keep the register on the 24-judge
   shapes pack (`evidence/n35/shapes/silhouette/after`), which is less noisy; the contractor stays waived either way.
2. `tools/art/silhouette_pack.py`: pixels within 12 levels of the paper count as background, so white art (the contractor's hat) turns into holes;
   a darker paper or the body twin's alpha would show the true outline.

## Call for the owner
How does the contractor carry his rifle while moving? (a) on his shoulder, muzzle up behind the brim; (b) slung across his back, unslung to fire;
(c) keep the low carry and let the hat carry him. (a)/(b) change walk, run and armed-walk (about 6 plates) but give him an outline no one else has.

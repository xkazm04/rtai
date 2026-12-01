# RTAI n35, lane shapes: report (2026-12-01)

Branch `n35-shapes`, slot `gtai-wt/n35-deaths`. Builder: Claude sub-agent (Opus), 03:07 to about 04:20. The builder could not write this file
(the harness blocks sub-agent report writes); the director saved its final message here, condensed. Commits `d724762d4` (G1 sheets), `a69ea3ac1`
(merge of int-n35 at `0b541c91c`), `7885954ae` (G3 judging, provenance, decisions), `938b8066b` (evidence for the rejected gunner v2).
Images 26 of 30 (4 designs, 16 shipped plates, 6 for the rejected gunner v2); working files `C:\Users\kazda\kiro\gtai-art\shapes-n35`;
films/stills `C:\Users\kazda\kiro\gtai-masters\n35\shapes\` (`frames.json`); answers `evidence/n35/shapes/silhouette/`.

**In short:** the shield robot and war machine now pass the flat-black test, and the riot cop too (its swap with the shield robot is solved by the
new slab). The gunner improved 4/30 -> 15/24 but misses by one judge. The contractor (G2) was not done.

## G1 one signature shape per robot (26 PNGs, both pitches, every sheet the game draws)
Swatriot plate edit (`tools/art/kit_redraw.py`) plus a step dropping stray pixels from neighbouring figures.
- Robot gunner: a short thick mortar barrel on the shoulder, past the box head (image-left); eight-drawing walk, attack, hit, fall. Codex drew a
  second barrel on some back views: original pixels restored there (13 cells). Short because the cells have only 24 px above the head.
- Shield robot: a bigger flat steel door slab, square corners, hazard-stripe edges, taller; the four-drawing walk the game draws, attack, hit, fall.
- War machine: two tall smokestacks on its back; eight-drawing walk, attack, hit, stomp, fall.
No new colours (gunmetal, soot greys). Walk anchors unchanged (bodies moved at most 3 px; the sole tools would read the new shapes as body). Not
drawn by the game, left alone: gunner and war machine four-drawing walks, shield robot eight-drawing walk. 26 provenance lines.

## G2 contractor (not done)
About 590 figures across 28 sheets, about 15 plates: does not fit the 4 images left, and a partial kit swaps between poses (the n34 lesson). His
run sheets belonged to lane sheets tonight.

## G3 re-judge (24 fresh blind judges, 12 Sonnet + 12 Opus, own shuffles; before = the 30-judge n35 judges pack)
| kind | before (30) | after (24) | result |
|---|---|---|---|
| shield_robot | 8/30 | 19/24 | pass |
| war_machine | 11/30 | 19/24 | pass |
| riot_cop | 13/30 | 18/24 | pass |
| robot_gunner | 4/30 | 15/24 | fail by one judge |
| rocket_trooper | 21/30 | 17/24 | no drop |
| swat | 23/30 | 17/24 | still pass |
Thug, turret, warden unchanged; untouched humans stay in their fail band. 3 of the gunner's 9 misses called it a rocket trooper (the tube reads as
a launcher). Gunner v2 (fatter barrel, square muzzle) rejected: 14/24, 8 judges said rocket trooper, and the rocket trooper fell to 14/24; never
committed. Noise: the untouched patrol cop scored 12/24 in one 24-judge run and 21/24 in the other.

## G4 in play
`lineup_64ppm_robots_before_over_after.png`; survival seed 1, expert bot, 32 px/m, 1080p60, before over after, same ticks: wave 9 (two gunners,
two shield robots, riot cops, rocket troopers) `take_survival_s1w9_32ppm_before_over_after.mp4`, wave 10, and wave 5's war machine
`take_survival_s1w5_warmachine_32ppm_before_over_after.mp4`. In a crowd the three robots read apart while moving; the slab is a hard rectangle
above the head with hazard edges; the stacks show from behind and the side while it stomps; the gunner's barrel is a small notch at 32 px/m,
the weakest of the three.

## Checks
Full unit 5126 passed, 0 failed, 2 skipped; lint 20/20; art only (no scenarios, digests, flags or mutation). Four DECISION lines. Raw AVIs deleted.

## NEED director
1. Conflict with lane coverage on `war_machine_attack.png` (both pitches): take this sheet, set `BASE` in `tools/fight_n33/war_cannon_tell.py:22`
   to `d724762d4`, re-run it (cannon brace and glow on top of the stacks).
2. Register: silhouette stage -> `evidence/n35/shapes/silhouette/after`, sync (shield robot, war machine, riot cop retire).
3. Gunner run sheets (`p70`/`p55` `robot_gunner_planted8_run.png`) need the shoulder barrel now that lane sheets landed; contractor run sheets go
   with the G2 follow-up.
4. More headroom for the gunner's barrel: taller cells need a change in `CastCardKinds` and the gunner card view's foot offset.

## Next steps
Contractor G2 (about 15 plates, all sheets incl. runs); a longer gunner barrel once its cells are taller; the shield robot's back view slab (4 px free).

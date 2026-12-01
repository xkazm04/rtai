# RTAI n36, lane shapes: report (2026-12-01)

Branch `n36-shapes`, slot `gtai-wt/n25-yard`, base `28ab137b1`. Builder: Claude sub-agent (Opus), about 2 h (10:30-12:30 UTC). Images 24 of 26.
The builder could not write this file; the director saved its final message here, condensed. Commits `4d9209219` (C4 pack fix), `ed611dc79`
(C2 taller cells, code), `ee693f005` (C3 Mulroney), `b82cd09fc` (C2 gunner art), `3bf0fd81b` (C1 contractor), `8da3e29dd` (C4 judging),
`9020826c1` (decisions), `235e6f44f` (Mulroney hit test band).

**In short:** the contractor carries his rifle on his right shoulder, muzzle up behind the brim, and unshoulders to fire; the gunner has 64 texels
more headroom and a long upright barrel with a muzzle brake; Mulroney wears a tall peaked cap and carries a longer shotgun across his body; the
silhouette pack's paper threshold is fixed. In play it reads (32 px/m: the gunner is the robot with a tall barrel above the crowd; a walking
contractor shows a rifle rising past his brim). The flat-black test does NOT pass for any of the three, and the rocket trooper dropped 17/24 ->
9/24: four long-gun kinds now take each other's names in flat black.

## C1 contractor shoulder carry
Walk, run, four-drawing armed walk, both pitches (6 plates, 1 design, 1 redo). Brim, scale, boots unchanged (boots pasted byte-exact); pixels under
the sole and the old low muzzle's tips cleared; a second rifle Codex drew on p70 run back views removed; one shoulder in every view (image-left
from the front, image-right from behind). Attack/fire cells unchanged (rifle level when firing). Hand-off at 64 px/m (frames 164-176): shoulder to
aim in one frame (f169, the tell cell), no body pop; it reads as "he brings it down to fire". `test_human_flinch_size` measures his walk crown at the hat.

## C2 gunner headroom and long barrel
`CastCardKinds.tall/foot_y/cell_ratio`: standing sheets (all but the fall) use 320-texel cells, boot 32 texels above the cell bottom, same texel
size; `CastFarCard` and `StreetWalkerCards` place by the new boot line; `SparkBody.height_of` excludes the barrel room. Padding alone renders
identically. Art: long upright barrel with a muzzle brake on walk, run, attack, hit, fall, both pitches (7 plates, 1 design); lineup 109 -> 143 px
at 64 px/m. Known flaw: the brake is clipped on the first fall frames (fall cells not made taller).

## C3 Mulroney
Tall peaked cap with a gold badge and visor, a longer pump shotgun; walk, attack, hit, fall, both pitches (5 plates, 1 design). Rejected: a
low-ready carry (12 Opus judges: contractor 1, gunner 1, Mulroney 1, rocket trooper 0 of 12).

## C4 re-judge
`silhouette_pack.py --cut=body` reads ink at 1 level off the paper (was 12): white art no longer turns into holes (selftest case). 24 fresh blind
judges (12 Sonnet, 12 Opus), own shuffles, `evidence/n36/shapes/silhouette/after_v1`:
| kind | before | Opus (12) | all 24 | bar 2/3 |
|---|---|---|---|---|
| contractor | 9/24 | 7/12 | 11/24 | fail |
| robot_gunner | 15/24 | 7/12 | 10/24 | fail |
| sergeant_mulroney | 8/30 | 0/12 | 3/24 | fail |
| rocket_trooper | 17/24 | 0/12 | 9/24 | drop |
Others steady or better: patrol, riot, turret 23; shield robot, warden 22; SWAT 21; thug and war machine 16 (Sonnet swaps only; every Opus judge
named both). Swaps: the shouldered rifle reads as Mulroney's shotgun; the gunner's tall barrel as a rocket launcher; Mulroney's level shotgun as
a launcher; the rocket trooper as Mulroney or the contractor. A probe with Mulroney's n35 art keeps the swap: the gunner barrel and the shouldered
rifle drive it. Builder's call: shipped anyway (reads in play, colour and scale separate the four); DECISION line.

## C5 films
`C:\Users\kazda\kiro\gtai-masters\n36\shapes\` (`frames.json`): `take_survival_s1w6_32ppm_before_over_after.mp4` (seed 1 wave 6, tick 6448),
`take_s1w6_t21_32ppm_x2_before_left_after_right.png` (open first), `lineup_64ppm_before_after_front_back.png`,
`contractor_carry_to_fire_64ppm_f164_f176.png`, `contractor_fight_64ppm_shoulder_to_fire.mp4`.

## Checks
Full unit 5249 passed, 1 failed (`test_cast_mulroney_hit`: the taller cap widened its sole band; now a fixed 8-texel band, `SOLE70/55` unchanged,
passes). Lint 20/20. Mutation `cast_card_kinds.gd` 11/11. Register check 0 issues. No flags, digests or scenarios (art + view code). 25 provenance lines.

## NEED director
1. Do not point the register's silhouette stage at `after_v1` (the rocket trooper would newly fail 9/24). Director: the register stays on the
   n35 shapes pack.
2. `tools/art/cast_foe_soles.py`, `cast_gunner_*` and other dev tools that regenerate the gunner's anchors still assume 256-texel cells (shipped
   anchors unchanged and valid).
3. Incident: `taskkill /IM` on Godot at about 11:45 UTC killed PIDs 35772 and 33456; one may have been another lane's run.
4. `gtai-art/shapes-n36/take/*/stage` and `build/film/contractor-*/project` contain junctions: remove with junction-safe commands, not `rm -rf`.

## Call for the owner
In flat black the four long-gun kinds swap names. (a) move the gunner's barrel to the other shoulder or straight up the middle (about 7 plates);
(b) make the contractor's shouldered rifle longer and thinner (about 6 plates); (c) accept that colour and scale separate them in play.

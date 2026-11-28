# n33 fight 07a: what draws a thin dark-red ring round a fighter? (read only, NEED from foes)

Foes lane NEED fight (low): a thin dark-red ring (~0.9 m radius, sampled RGB ~140,40,40) round a fighter beside Rivet
in `C:/Users/kazda/kiro/gtai-masters/n33/foes/sig_shift_contractor_right.mp4` at 18.0 s and 20.4 s (gauntlet, seed 4
wave 5, 32 px/m). Colour law: red is blood only; danger markers are vermilion; ink is near-black.
Goal: find the drawing code and its colour constant. NO Godot, NO edits to product files.
Steps: (1) extract the two frames with ffmpeg (`ffmpeg -ss 18.0 -i <mp4> -frames:v 1 <out>.png`, also 20.4, and
crops 4x around the ring) into `C:/Users/kazda/kiro/gtai-wt/n23-street/evidence/n33-fight/07-colour/` and Read them.
(2) grep the project (`project/features/**`, `project/dev/gauntlet/**`) for rings/arcs drawn round actors
(`draw_arc`, `draw_circle`, ring shaders, `Color(0.5`, `hurt`, `lock`, `target`, `aim`, `danger`, `telegraph`,
`blood pool`, `decal`) and match radius ~0.9 m and colour ~(0.55,0.16,0.16). Candidates to check: Rivet's lock/target
ring, hurt radius debug, melee hit ring, kill/wound marks, blood pools (a pool ring is blood: then it is lawful),
foe tell rings (then it is foes' and say so).
(3) Write `evidence/n33-fight/07-colour/07a-cause.md`: what it is (file:line, constant, when drawn), whether it is
lawful (blood) or a breach, whose file it is (fight owns `features/combat/react|kills|decay/**`, Rivet's swing/shot
views, `shot_draw.gd`; foes owns `features/combat/ai/**`, `squad/**`, enemy alive cells), and the one-line lever.
Commit that one file only: `git commit -m "n33 fight 07a: cause of the dark-red ring (read only)" -- evidence/n33-fight/07-colour/07a-cause.md`
plus the frame pngs you cite (stage per path). Never amend/rebase/stash/reset/add -A. Do not wait on the hook more than
12 min. Hard stop 25 minutes: report and END.

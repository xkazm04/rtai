# n33 fight 03y: cause of the weak rocket, chainsaw and flamethrower reads (read only, no Godot)

You are a read-only investigator in the RTAI game repo (Godot 4.7, `gtai`), worktree
`C:/Users/kazda/kiro/gtai-wt/n23-street` (branch `n33-fight`; Astra commits in this tree: do NOT edit any file except
the one output below, never run Godot, never stash/reset/switch). **Unattended: never ask.** Hard stop **04:30**; commit
by then.

## The complaint (matrix after-03n, 64 px/m, scored by eye; weapon means hit/reaction/death)
- rocket_launcher 1.00 / 1.50 / 2.40: the blast card hides the victim for 3 of 5 frames (hit 1 on all 10 kinds);
  robots reappear (read the note).
- chainsaw 2.00 / **0.90** / 2.00: a white star floats beside the victim (or on Rivet), sparks; on humans the kill grinds
  but the body never falls in the strip; robots: drawing switch, no motion; turret no motion.
- flamethrower 2.30 / 1.80 / 2.00: no flame drawn on metal; human kills are a charred statue that never falls.
Notes: `evidence/n33-fight/03-matrix/scores_after-03n_notes.md` (lines 15-30, 110-200); cells
`evidence/n33-fight/03-matrix/after-03n/cells/{rocket_launcher,chainsaw,flamethrower}_*.png` (look at them); the
tool's README `tools/fight_n33/README.md` (what the strip's columns are: which ticks; is the strip long enough to see a
fall: if a body falls after the last column, that is a harness limit, not a game fault: say so with the tick numbers).
Robot hit pops are known (03u, `MachineJolt` behind `--machine-jolt`); turret and war machine draw in foes' views.

## Answer, with file:line for every claim
For each of the three weapons: (1) what draws the hit, the reaction and the death on a human and on a robot, tick by
tick over the strip's columns (which family/kill style, `kills/**`, `react/**`, `decay/**`, the blast/saw/flame effect
files); (2) why it reads weak (an effect drawn over the victim and how long; a missing family; a death that does not
start or finish inside the strip; a colour or size wrong at 32 px/m); (3) the white star: what it is, who draws it, why
it sits off the victim (and on Rivet), and whether it obeys the colour law (cream/white ok, red is blood only, amber for
fire/heat/electric, teal souls only); (4) the smallest fight-owned levers to raise each weak axis to 2 (view first; name
start numbers and files; say which would move replay digests); name anything that is foes' (`ai/**`, `squad/**`, alive
cells, `*_card_view.gd`) or another owner's.

## Output
`evidence/n33-fight/03-matrix/03y-cause.md` (under 160 lines). Commit only it, by pathspec:
`git add evidence/n33-fight/03-matrix/03y-cause.md` then
`git commit -m "n33 fight 03y: cause of the weak rocket, chainsaw and flamethrower reads (read only)" -- evidence/n33-fight/03-matrix/03y-cause.md`
(the hook can take 12 min: wait; never skip it). Report the answers in short and END.

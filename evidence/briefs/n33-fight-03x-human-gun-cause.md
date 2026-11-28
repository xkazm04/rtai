# n33 fight 03x: cause of the weak human reaction under light guns (read only, no Godot)

You are a read-only investigator in the RTAI game repo (Godot 4.7, `gtai`), worktree
`C:/Users/kazda/kiro/gtai-wt/n23-street` (branch `n33-fight`; another builder (Astra) commits in this tree: do NOT edit
any file except the one output below, never run Godot, never stash/reset/switch). **Unattended: never ask.** Hard stop
**04:20**; commit by then.

## The complaint (matrix after-03n, scored by eye at 64 px/m)
Pistol, machine pistol, assault rifle, gatling and gloria on the four unarmoured humans (patrol_cop, swat, contractor,
rocket_trooper): hit 1-2, **reaction 1**: "clutch pose, then pops back to aim", "drift then aim-pose switch". 20 cells,
the bulk of the worst. (The black halo they also mention is fixed since `840ffc36b`; ignore it.) Notes:
`evidence/n33-fight/03-matrix/scores_after-03n_notes.md`; cells `evidence/n33-fight/03-matrix/after-03n/cells/
{pistol,gatling,assault-rifle,machine_pistol,gloria}_{patrol_cop,swat,contractor,rocket_trooper}.png` (look at them:
columns are contact +0, +2, +6, +12, +24 ticks or as the sheet labels say). Known facts: pistol/gatling shove the sim
body 0.20/0.19 m over 6 ticks (`FightShove`), the assault rifle shoves nothing (03w, being fixed separately); the matrix
crop re-centres on the victim each column for melee (`project/dev/.../matrix_crop.gd:35-40`, see `03v-cause.md`):
check whether it does so for guns too (it would hide the shove).

## Answer, with file:line for every claim
1. Tick by tick from contact to +24 for a pistol hit on a patrol cop at full hp (non-lethal): which code draws the
   human (`foe_cast_view.gd`? `street_walker_hit.gd`, `human_react.gd`, `react_table.gd`, the full-rig pool vs the far
   card path: which one renders in the gauntlet at 32 px/m and in the matrix at 64), which reaction is chosen (flinch?
   by what class), how long the reaction pose holds, and HOW it ends: is the return to aim eased or a snap (a pop)?
   Is any offset/lean along the hit direction drawn on top of the sim shove?
2. Does the shove reach the screen: sim metres -> px at 32 and at 64 px/m, against the crop.
3. Is it the same for the other four guns and the other three humans (one table: weapon x kind -> reaction id, hold
   ticks, return ease, shove m)? Where do they differ and why (same weapon reading differently = the owner's complaint).
4. The smallest lever(s) to reach reaction 2 ("a visible flinch: the body knocked back along the hit with a short
   stagger, eased back", scaled by weapon weight), view-only first, with start numbers (lean deg, offset px at 32,
   hold/ease ticks) and which files are fight's (`project/features/combat/react/**`, kills, decay, Rivet's views,
   weapons/combat tables) vs foes' (`features/combat/ai/**`, `squad/**`, the alive pose cells and `*_card_view.gd`
   pose code) vs another owner. Name what each lever would move (replay digests: yes/no).

## Output
`evidence/n33-fight/03-matrix/03x-cause.md` (under 150 lines). Commit only it, by pathspec:
`git add evidence/n33-fight/03-matrix/03x-cause.md` then
`git commit -m "n33 fight 03x: cause of the weak human reaction under light guns (read only)" -- evidence/n33-fight/03-matrix/03x-cause.md`
(the hook can take 12 min: wait for it; never skip it). Report the answers in short and END.

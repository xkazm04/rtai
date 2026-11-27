# n33 fight 04f: why the drawn claw passes through living bodies with no answer (CAUSE ONLY, no Godot, no product edits)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`), worktree `C:/Users/kazda/kiro/gtai-wt/n23-street`
(branch `n33-fight`). Read `AGENTS.md`. **Unattended: never ask.** Hard stop 30 minutes from your start. Run NO
Godot. Edit no product file. Write exactly one file `evidence/n33-fight/04-moves/04f-cause.md` (< 130 lines) and
commit it alone: `git add <it>` then `git commit -m "n33 fight 04f: cause of the claw passing through bodies (read only)" -- <it>`
(hook up to 12 min: wait; `index.lock`: wait 30 s, retry). Never amend/rebase/stash/reset/`add -A`. Other builders
(Astra) commit in this tree on other files: touch nothing else.

## The owner's complaint and the number
"Melee weapons are visible smashing through enemies and nothing happened." Measured in
`evidence/n33-fight/04-moves/pass_through.md` (+ `pass_through.json`, `raw/`, `score_geometry.py`, `phases.md`,
`phase_ticks.json`): gauntlet seeds 1-10, waves 1-3, claw only: **40 of 239 swings (16.7 %)** draw the claw inside a
living enemy's body circle while that enemy gets no contact or reaction in the whole swing; 18 of them during the
sim's cutting ticks; the deepest all in RECOVERY, 43-75 deg outside the sim's hit arc. Bar: 0.

## Questions (file:line for every claim; numbers from the json, computed with node or python)
1. Split the 40 untouched swings (and the 58 "no event +-3") by swing phase from `phases.md`/`phase_ticks.json`
   (wind-up / contact / follow-through / recovery) and by angle off the hit arc (<15, 15-45, >45 deg) and distance
   (inside reach / beyond). Which phase and which claw cells (cell index, facing) carry most of the overlap ticks?
2. The sim: where the claw's hit arc, reach and cut ticks are defined (`melee_hit.gd`, `melee_sweep.gd`,
   `melee_weapons.json` or `weapons.json` claw row, the quick-claw path for the wheel). The drawn: which cells and
   which transform draw the claw in follow-through and recovery (`rivet_strike.gd`, `rivet_frames.gd`, the claw grid,
   `RivetSwipe*`), and their angular sweep relative to his facing vs the sim arc.
3. The 18 cut-tick cases: is the body outside the arc, beyond reach, behind another target (one target per cut?),
   or i-frames / already-hit lists? Name the rule that leaves it untouched.
4. Levers, each with what moves, cost and risk: (a) DRAW: recovery/follow-through cells retract inside the hit arc
   (which cells, which angle); (b) SIM: arc or cut-window matched to the drawn sweep (+X deg, ticks; balance and digest
   moves, DPS change % estimate); (c) VIEW: a body the drawn blade crosses outside a cut takes a "graze" (a shove /
   flinch with no damage) through the existing react path (`features/combat/react/**`); (d) a mix. Recommend one, with
   the expected count after (from the json: how many of the 40 each lever removes), and which tests pin it.
5. The other melee weapons (katana, electro baton, plasma sword, chainsaw): the bot never swung them in this sample.
   From code alone: does the same drawn-vs-arc mismatch exist for each? (arc deg, drawn sweep deg if computable.)
Then report (file path, commit hash, answers in 12 lines) and END.

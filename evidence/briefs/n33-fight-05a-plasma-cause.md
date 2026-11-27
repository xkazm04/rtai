# n33 fight 05a: the plasma sword's wide sweep, measured from code and art (item 5), CAUSE ONLY, NO GODOT

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md` first. **Unattended: never ask.**
Hard stop **35 minutes** from your start: report and END. You run NO Godot process (the lane's two slots are busy)
and change NO product file. Work READ-ONLY in `C:/Users/kazda/kiro/gtai-wt/n23-street` (an Astra builder commits
there: never stage, never commit, never write inside its `project/` or `tools/`). Write your outputs ONLY under
`C:/Users/kazda/kiro/gtai-wt/n23-street/evidence/n33-fight/05-plasma/` (new dir: `05a-cause.md`, any helper
script `05a_measure.py`, its output PNGs/JSON). The director commits them.

## Known (verify each)
`--plasma-wide` (off; `MeleeHit.plasma_wide`, `project/features/player/melee_hit.gd:12-50`; drawing in
`project/features/characters/rivet_swipe.gd:86-125`, `rivet_windup.gd:83`, `RivetSwipeView`): the plasma sword
draws and hits its full swing arc. n32 (`docs/day/2026-11-27/n32-melee/REPORT.md`, read its plasma lines) found:
in play at 32 px/m the fan reads as a wide AMBER FLASH, not a clean crescent; only facing 0 was looked at; its drawn
arc (f0 -124..+36 deg) was never re-measured against the hit arc +-101 deg. 04a (`evidence/n33-fight/04-moves/phases.md`):
the plasma sword holds ONE baked strike drawing through follow-through (tip moves 1.06 px), contact tick 7.

## Do
1. From code: the hit arc with and without the flag (degrees, reach m, active ticks), per facing if it depends on
   facing; which cells (sheet path, row/col) and which smear/fan code draw the sweep in each of the 8 facings.
2. From the art files (Python/PIL on the PNGs, no Godot): for each facing's strike/fan cell, the drawn angular
   extent of the blade+fan about Rivet's pivot (state how you find the pivot: the view code's anchor), and the
   share of amber vs other hues in the fan pixels. Table: facing | hit arc | drawn arc | overlap % | amber share.
3. What makes it "a wide amber flash, not a clean crescent": name the lines (fill alpha, width, colour, lifetime).
4. Levers, smallest first (file:line, expected change in the table), and what an art round would need (which cells,
   one row per job). Your recommendation: ship on, keep off, or fix-then-on, with the reason in one sentence.
Report: the table, the levers, the recommendation. END.

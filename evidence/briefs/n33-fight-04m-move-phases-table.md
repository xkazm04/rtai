# n33 fight 04m: the phase table of every Rivet attack, from the data and the view code (read only, no Godot)

You are a read-only investigator in the RTAI game repo (Godot 4.7, `gtai`), worktree
`C:/Users/kazda/kiro/gtai-wt/n23-street` (branch `n33-fight`; Astra commits in this tree: do NOT edit any file except
the one output below, never run Godot, never stash/reset/switch). **Unattended: never ask.** Hard stop **05:02**;
commit by then.

## Goal (item 4, "measure first")
For every swing, shot and throw Rivet makes in the gauntlet (every melee weapon incl. bare claw/hands and finishers,
every gun, every throw), one row: anticipation (wind-up) ticks, contact/active ticks, follow-through ticks, recovery
ticks, as the SIM defines them (`project/data/tables/melee_weapons.json`, `rivet_melee.json`, `weapons.json`,
`combat.json`: windup/active/recover fields, fire interval, recoil/kick fields) AND as the VIEW draws them (which cell or
pose is drawn in each phase: `rivet_strike.gd`, `rivet_swipe_view.gd`, the gun views and kick code; is there a drawn
wind-up cell; does the drawing hold after the sim ends: 04h found the blades hold 4-21 ticks after the last cut; is there
a drawn recoil on each gun and how many px/ticks). At 60 Hz, flag every phase under 3 ticks as "unreadable at 32 px/m
(under 50 ms)" and every view phase that disagrees with the sim by more than 3 ticks.
Existing evidence to reuse: `evidence/n33-fight/04-moves/04h-cause.md`, `04-moves/*.md` (look for tables first).

## Output
`evidence/n33-fight/04-moves/04m-phases.md` (a table + a 10-line verdict: the worst 5 moves for a player, why).
Commit only it, by pathspec: `git add evidence/n33-fight/04-moves/04m-phases.md` then
`git commit -m "n33 fight 04m: phase table of Rivet's attacks (read only)" -- evidence/n33-fight/04-moves/04m-phases.md`
(the hook can take 12 min: wait; never skip it). Report the worst 5 and END.

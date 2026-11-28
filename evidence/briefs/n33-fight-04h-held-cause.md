# n33 fight 04h-cause: why the katana, baton, plasma sword and chainsaw hold the drawn weapon after the last cut (read only)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md`. **Unattended: never ask.** Hard stop
**25 minutes**. READ ONLY: no Godot, no product edits. Output ONE file
`evidence/n33-fight/04-moves/04h-cause.md` in `C:/Users/kazda/kiro/gtai-wt/n23-street`, committed with
`git commit -m "n33 fight 04h: cause of the blades held after the last cut (read only)" -- evidence/n33-fight/04-moves/04h-cause.md`
(stage that path only; the hook takes up to 12 min, wait). Never amend/stash/reset/`add -A`.

## Known
`evidence/n33-fight/04-moves/04f-cause.md` (read all): for the CLAW, the strike grid column 2 holds down the aim to
recovery r 23 while the sim stops cutting at r 9 (`MeleeSweep.window`), so enemies walk into a held claw. It also
says the other blades hold the drawn weapon after their window: katana 19 ticks, baton 11, plasma 21, chainsaw 4.
The claw fix (04g, Astra, about to run) eases the claw's strike column back to guard from r 10 in
`rivet_strike.gd:37-43` / `rig_clips.gd:143`. NOTE: branch `n33-fight-04b` (`git show n33-fight-04b:<path>`) changes
`rivet_strike.gd`, `rivet_thrust.gd`, `rivet_swipe_view.gd` (katana wind-up, thrust cells): read BOTH versions; the
04b one is what ships next.

## Answer, with file:line for each claim
1. For each of katana, baton, plasma sword (flag off and `--plasma-wide`), chainsaw: which code picks the drawn
   weapon/cell from the sim's swing tick to the end of recovery, and per tick (r 0 .. end) which cell or held angle
   is drawn and whether the sim cuts on that tick. A table per weapon.
2. Does the 04g claw change (`rivet_strike.gd` column back to guard from the window end) already cover any of them?
   Which need their own lever (thrust cells, held-sprite angle `MeleeSwing.angle` past FOLLOW, smear)?
3. Where does follow-through stop being follow-through: the 04b design (`evidence/n33-fight/04-moves/04b.md` on
   `n33-fight-04b`) wants anticipation, contact, follow-through and recovery readable. Name the smallest view-only
   lever per weapon that keeps a follow-through of <= 6 ticks after the last cut and then eases to guard, and which
   tests pin the current hold (they would move).
4. Which digests or goldens (if any) read these view paths (grep tests and scenarios); view-only must move none.

## Report: the file path, the commit, a 5-line summary. END.

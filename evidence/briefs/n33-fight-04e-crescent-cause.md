# n33 fight 04e-cause: why the 02c katana crescent flickers at 32 px/m (items 2 + 4), CAUSE ONLY, NO GODOT

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md` first. **Unattended: never ask.**
Hard stop **25 minutes** from your start: report and END. You run NO Godot process (the lane's slots are busy) and
change NO product file. Work in `C:/Users/kazda/kiro/gtai-wt/n33f-04b` (branch `n33-fight-04b` = the 02c/02e
crescent + the 04b katana wind-up). Commit only `evidence/n33-fight/04-moves/04e-cause.md` there with a pathspec
(`git commit -m "..." -- evidence/n33-fight/04-moves/04e-cause.md`; the pre-commit hook may take ~10 min: run it in
the background with a log under `build/n33/04e/`, poll it; never END with a commit in the hook; if the hook needs
Godot and fails on that, leave the file uncommitted and say so). Never amend/rebase/stash/reset/`add -A`.

## The finding (04d play take, `evidence/n33-fight/04-moves/04d.md` on that branch; film
`C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/katana_swing_32_before_after.mp4`, before left, after right)
The wind-up reads better. The crescent reads WORSE than the old swoosh at 32 px/m: a thin arc about 50 px long (old
about 100) shown for 3-4 frames (old 7), so it flickers; in swing 2 (film t 5.4-5.6 s) it is drawn on the opposite
side of Rivet from the cop who dies.

## Do (from code + the film; extract frames with ffmpeg, crop the right half around Rivet, Read them)
1. Lifetime: which code decides how many ticks the crescent draws (`rivet_swipe_view.gd`, `rivet_swipe_tip.gd`,
   `rivet_thrust.gd` stages after 04b)? Did 04b's wind-up shorten it (the cut window 5-7 is 3 ticks)? Old vs new.
2. Thickness/length: what sets its width in px and its arc length; is anything scaled by view (px/m) or fixed in
   screen px? What would make it >= 80 px long and >= 3 px thick at 32 px/m without the old paper-flag fan
   (02e's look bar: no band wider than the blade's swept tip path + ~0.14 m)?
3. Side: why swing 2 draws on the far side. Is the crescent anchored to the drawn blade tip of the strike CELL (which
   may face differently from the sim facing for one tick), or to the hit arc? Name the line.
4. Levers, smallest first, each with file:line and the expected number (frames shown, px long, px thick).
Write `04e-cause.md` (<= 60 lines). Report the levers and END.

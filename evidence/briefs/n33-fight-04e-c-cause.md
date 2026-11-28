# n33 fight 04e-c-cause: why the katana crescent lives 11 frames in the probe but about 2 in the fight (read only)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md`. **Unattended: never ask.** Hard stop
**25 minutes**. READ ONLY: no Godot, no product edits (other tools may be run: ffmpeg/ffprobe/python on existing films).
Output ONE file `evidence/n33-fight/04-moves/04e-c-cause.md` in `C:/Users/kazda/kiro/gtai-wt/n23-street`, committed
with `git commit -m "n33 fight 04e-c: cause of the short katana crescent in play (read only)" -- evidence/n33-fight/04-moves/04e-c-cause.md`
(stage that path only; another builder (Astra) commits in this tree; the hook takes up to 12 min, wait). Never
amend/stash/reset/`add -A`. Write scratch under `build/n33/04e-c/` only.

## Known
The 04e levers (on branch `n33-fight-04b`, worktree `C:/Users/kazda/kiro/gtai-wt/n33f-04b`, read files THERE:
`project/features/player/rivet_swipe_view.gd`, `rivet_swipe_tip.gd`, `project/features/player/melee_smear_view.gd`,
the probe `project/dev/fight_n33/moves/crescent_probe.gd`) give 11 visible frames per swing in an empty street at
32 px/m (`evidence/n33-fight/04-moves/04e.md` there). In the gauntlet take
(`C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/katana_swing_32_before_after.mp4`, right half = after, seed 15,
swing 1 at about 5.13 s) the crescent shows for about 2 frames at 30 fps and sits low round his feet while the cop
he cuts is to his right; a second swing at about 8.7 s showed none.

## Answer, with file:line for each claim
1. Count it: extract 60 fps frames 4.9-5.6 s and 8.5-9.2 s from the right half (ffmpeg), and say per frame whether a
   crescent is drawn (cream, outside his body). Visible frames per swing in play.
2. What differs between the probe and the fight that ends the crescent early: a second press restarting the clip or
   the trail, hitstop/time scale on a hit, the smear's fade keyed to something a hit changes, the swing being a
   combo stage with a shorter clip, the bot's aim moving, `RivetSwipeView` off on some octants (`RivetSwipe` CLAW_/
   BLADE_DRAWN), or else. Find the path that decides `visible` / alpha per frame and say which condition ends it in the
   fight. Why does swing 2 draw nothing?
3. Height: which point does the crescent ride (ground pivot? the drawn tip?) and why it reads at his feet in the tilt-70
   view while the blade is at chest height.
4. The smallest view-only lever for each (>= 6 visible frames per swing in play, the crescent at the blade's height),
   and the tests that pin the current behaviour.

## Report: the file path, the commit, a 5-line summary. END.

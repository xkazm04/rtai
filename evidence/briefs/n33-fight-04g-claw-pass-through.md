# n33 fight 04g: the claw stops passing through bodies (the owner's complaint, item 4; bar 0)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md`.
**Unattended: never ask, decide and go on.** Hard stop **55 minutes** from your start: report and END.
Commit each part as its checks pass (pathspec only, log `build/n33/04g/commit.log`; hook up to 12 min, wait; never END
with a commit in the hook). Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook.
Where: the director names the worktree and branch at launch (it runs on `n33-fight` AFTER `n33-fight-04b` is merged:
the crescent code there is 02c/02e/04e's, not the base's).

## Cause (read all of it): `evidence/n33-fight/04-moves/04f-cause.md`; the measure: `pass_through.md`
40 of 239 claw swings (gauntlet seeds 1-10, waves 1-3) draw the claw inside a living body that gets nothing. 151 of
190 untouched ticks are RECOVERY r 10-23: the follow-through cell (strike grid column 2, cells 8/5/20/2) stays pointed
down the aim for 14 ticks after the sim's last cut (r 9) and enemies walk into it. And the claw's drawn crescent
uses the style `rake` (-25 -> +39 deg, no side) while the sim sweeps the default shape by side: OPPOSITE directions in
158 of 239 swings.

## Do (view only: no sim, no digest; the decision is "the drawing follows the sim")
1. Retract: from the sim's last cut tick (`MeleeSweep.window`, r 10) the strike column eases back to guard (column 0
   or the facing cell) instead of holding column 2 to r 23 (`rivet_strike.gd:37-43`, `rig_clips.gd:143`). Keep the
   claw's anticipation/contact/follow-through (r 0-9) as is.
2. Direction: the claw's drawn crescent sweeps the sim's sector (the same `MeleeSwing.angle` call the sim makes in
   `MeleeSweep.drawn`, side included) instead of `rake` (`rivet_swipe_view.gd` crescent angle call). Keep its look.
3. Re-measure with the 04a probe exactly as `pass_through.md` "Measurement and reproduction" says (10 seeds, ONE
   Godot process, `--commit=<full hash>`), score with `python evidence/n33-fight/04-moves/score_streets.py`.
   Bars: untouched swings **40 -> <= 12**; no-event +-3 swings 58 -> <= 25; damaging hits with gap > 0.5 m <= 3.
   Write `evidence/n33-fight/04-moves/04g.md` (before | after table, what is left by rule: beyond reach / outside
   sector / sample order).
4. Only if the bar misses and time is left: a graze (04f lever c) on NON-cut ticks behind a launch flag
   `--claw-graze` (off; `KNOWN_FLAGS` line + `node tools/debt/debt.mjs --update --accept-regression="--claw-graze for n33 fight"`),
   re-measured with the flag on.
5. Tests: `test_rivet_strike.gd` (column returns to guard from `MeleeSweep.window` end), a test that the claw
   crescent's angle per r equals `MeleeSweep.drawn`'s sector for both sides. `run_unit --changed` green; lint clean
   (fix lint and format findings in your own edit and go on); mutate `rivet_strike.gd --max=15 --lines=<changed>
   --tests=test_rivet_strike`, quote it.
6. LOOK before the commit: a 64 px/m strip of one claw swing r 0-24 before|after (Read it: the claw comes back to guard
   by r ~14, the crescent sweeps toward the side the cop is cut on). Take in play: `node tools/fight_n33/gauntlet_take.mjs`
   seed 2 (the worst seed, 9 untouched swings), wave 1, before = the merge base build / after = your commit, same
   ticks, 15-25 s, halves cropped 2x around Rivet, to `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/claw_pass_through_before_after.mp4`;
   ffprobe; delete raw .avi. One sentence in `04g.md`: what a player now sees when an enemy walks into his claw.

## Owned files (allowlist)
`project/features/characters/rivet_strike.gd`, `project/features/characters/rig_clips.gd` (strike column hold only),
`project/features/player/rivet_swipe_view.gd`, `rivet_swipe_tip.gd`, `project/dev/fight_n33/**`, tests
`test_rivet_strike*.gd`, `test_rivet_swipe_*.gd`, `test_claw_*.gd` (+ `.uid`), `evidence/n33-fight/04-moves/04g*`,
`build/n33/04g/**`, `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/**`; step 4 only: `project/features/combat/react/**`,
`launch_args.gd` one KNOWN_FLAGS line, `tools/debt/baseline.json` (tool). Read-only: `melee_sweep.gd`, `melee_swing.gd`,
`rivet_melee.json` (sim). Forbidden: locomotion, `features/combat/ai/**`, `souls/**`, `boot/prologue/**`,
`docs/decisions.md` (the DECISION line goes into `04g.md`). Other path: stop, NEED.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at
a time, repo tools only; windowed at `--position 0,1440`; close what you start by PID.

## Report: commits, the before|after table, look sentence, film path + duration, tests, mutate, what is left. END.

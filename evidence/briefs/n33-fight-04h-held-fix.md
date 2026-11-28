# n33 fight 04h: the blades stop holding the drawn weapon after the cut (owner's "smashing through, nothing happened", item 4)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md`.
**Unattended: never ask, decide and go on.** Hard stop **45 minutes** from your start: report and END.
Commit each part as its checks pass (pathspec only, log `build/n33/04h/commit.log`; the hook takes up to 12 min, wait;
never END with a commit in the hook). Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook.
Where: the director names the worktree (on `n33-fight` AFTER the 04b merge; check `git log` shows
`merge n33-fight-04b`). ONE Godot at a time.

## Cause (read all): `evidence/n33-fight/04-moves/04h-cause.md` (and `04f-cause.md` for the claw)
One baked cell is drawn until the clip ends whatever the sim does (`RivetStrips.fire_latched`, `rivet_strips.gd:158`,
E/camera/W octants): after the last cut tick the drawn blade holds katana 19 / baton 11 / plasma 21 / chainsaw 4
ticks, and enemies walk into it with nothing happening. The claw is 04g's (do not touch `rivet_strike.gd`,
`rig_clips.gd`, `rivet_swipe_view.gd`, `rivet_swipe_tip.gd`).

## Do (view only: no sim, no digest; DECISION "the drawing follows the sim")
1. A `past_follow(rig)` (or the cause file's equivalent) true from last cut + `FOLLOW_KEEP` (6) ticks; gate
   `fire_latched` and the left-strike branch of `RivetWindup.path_or` (`rivet_windup.gd:74`) with it so the figure
   eases to the facing guard cell (baton, plasma flag-off, chainsaw early release). Leave `struck` alone.
2. Katana (04b): in `RivetThrust.stage`, the recover cell to last cut + 6, then the guard.
3. `--plasma-wide` (only if time is left): bound `plasma_held` (`rivet_swipe.gd:100`) the same way.
4. Bars, per weapon at facings 0/90/180 (a probe from the 04a/04b phase-tick tools, `project/dev/fight_n33/moves/`):
   ticks the drawn weapon stays out of guard after the last cut <= 6 for katana, baton, plasma, chainsaw (before
   19 / 11 / 21 / 4). Table into `evidence/n33-fight/04-moves/04h.md` with the DECISION line.
5. Tests: update the ones the cause file names (`test_rivet_left_strike`, `test_rivet_thrust`, `test_rivet_thrust_stages`,
   `test_plasma_wide`) to the new hold, add one per weapon for "guard by last cut + 7". `run_unit --changed` green
   (or the `--select` of those files if it times out, say so); `"$GODOT_BIN" --headless --path project -s
   res://tests/load_all.gd` 0 failed; mutate the main file `--max=15`, changed lines, that test subset, quote it.
6. LOOK before the commit: a 64 px/m strip of one katana and one baton swing r 0-24 before | after (Read it: a
   follow-through is still there, then he is back in guard). If time: a gauntlet take (`tools/fight_n33/gauntlet_take.mjs`)
   with a blade primary (`--blade-primary`), before = the merge commit, after = yours, same ticks, 15-25 s, halves 2x
   around Rivet, to `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/blades_recover_before_after.mp4`, ffprobe,
   delete raw .avi; one sentence in `04h.md` for a player.

## Owned files (allowlist)
`project/features/characters/rivet_strips.gd`, `rivet_windup.gd`, `rivet_thrust.gd`, `rivet_swipe.gd` (plasma_held
only), `project/dev/fight_n33/**`, the four tests above + new `test_rivet_follow*.gd` (+ `.uid`),
`evidence/n33-fight/04-moves/04h*`, `build/n33/04h/**`, `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/**`.
Forbidden: the claw files above, `docs/decisions.md`, locomotion (`rivet_motion.json`, walk/run cells),
`features/combat/ai/**`, `souls/**`, `boot/prologue/**`. Other path: stop, NEED.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. Repo tools only;
windowed at `--position 0,1440`; close what you start by PID. Fix lint and format findings in your own edit and go on.

## Report: commits, the before|after hold table, strip path + look sentence, tests, load_all, mutate, take or "not made",
what is left. END.

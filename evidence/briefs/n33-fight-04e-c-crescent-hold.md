# n33 fight 04e-c: the katana crescent holds through the linger at the blade's height (item 4)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md`.
**Unattended: never ask, decide and go on.** Hard stop **45 minutes** from your start: report and END.
Commit each part as its checks pass (pathspec only, log `build/n33/04e-c/commit.log`; the hook takes up to 12 min,
wait; never END with a commit in the hook). Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook.
Where: the director names the worktree (on `n33-fight` after 04g; `rivet_swipe_view.gd` carries 04e + 04g). ONE Godot.

## Cause (read all): `evidence/n33-fight/04-moves/04e-c-cause.md`
In play the katana's crescent is a 130-180 px arc for only 3 frames (t5-t7): its length is the span of the last 4
swing angles and the swing eases out after the hit, so it collapses by t9; the probe's "11 frames" counted a 28x7 px
stub. The arc is centred on his feet while the blade swings about 1.0 m up, so in the tilt-70 view it reads at
floor level while the cop he cuts is at chest height.

## Do (view only; DECISION in `04e-c.md`: the crescent holds its longest arc through the linger, at the blade's height)
1. Probe first (by +8): the crescent probe counts a frame as visible only at >= 60 px arc length. Re-run the before
   numbers at 32 px/m, facings 0/90/180/270, both swings if the probe can (fix its second press if it is quick).
2. Hold: remember the longest crescent during the cut and draw it through the linger frames, fading (the cause
   file's lever, `rivet_swipe_view.gd` / `rivet_swipe_tip.gd`). Bar: >= 6 frames at >= 60 px per swing in all 4
   facings, at most 12 (no lingering paper).
3. Height: lift the crescent's root from the feet to the blade's height (shoulder or the grip's drawn height; say which
   and why). Update `test_the_band_is_centred_on_his_feet` to the new rule (rename it). Bar: in a 64 px/m strip the arc
   passes through the drawn blade on the contact frame in 4/4 facings.
4. Tests for both; `run_unit --changed` green (or the `--select` of the swipe tests if it times out, say so);
   `"$GODOT_BIN" --headless --path project -s res://tests/load_all.gd` 0 failed; mutate `rivet_swipe_tip.gd` or the
   file you changed most `--max=15`, changed lines, the swipe tests; quote it.
5. LOOK before the commit: a 64 px/m strip of swing 1 facing 0 (Read it). Then the take: the same as 04e-b
   (`node tools/fight_n33/gauntlet_take.mjs --seed=15 --target-wave=1 --blade-primary --frames=3000 --from=1500 --ppm=32`),
   before = the 04g commit (a temp worktree or `--rev` if the tool has it), after = yours; halves 2x around Rivet,
   25 s, to `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/katana_crescent_hold_before_after.mp4`; ffprobe;
   delete raw .avi. Count arc frames per swing in the delivered film at 60 fps (ffmpeg), not in the probe. One sentence
   for a player in `04e-c.md`.

## Owned files (allowlist)
`project/features/player/rivet_swipe_view.gd`, `rivet_swipe_tip.gd`, `project/features/player/melee_smear_view.gd`
(katana trail only), `project/dev/fight_n33/**`, `test_rivet_swipe_*.gd` (+ `.uid`), `evidence/n33-fight/04-moves/04e-c*`,
`build/n33/04e-c/**`, `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/**`. Forbidden: `docs/decisions.md`,
locomotion, `features/combat/ai/**`, `souls/**`, `boot/prologue/**`, the sim (`melee_swing.gd`, `melee_sweep.gd`).
Other path: stop, NEED.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. Repo tools only;
windowed at `--position 0,1440`; close what you start by PID. Fix lint and format findings in your own edit and go on.

## Report: commits, the before|after frames table (probe and film), strip path + look sentence, tests, load_all,
mutate, film path + duration, what is left. END.

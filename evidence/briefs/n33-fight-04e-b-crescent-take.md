# n33 fight 04e-b: the katana crescent in play (take), mutate, full --changed (item 4)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md` first.
**Unattended: never ask, decide and go on.** Hard stop **55 minutes** from your start: report and END.
Commit each part as its checks pass (pathspec only, log `build/n33/04e-b/commit.log`; the hook takes up to 12 min, wait
for it; never END with a commit in the hook). Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook.

## Where
Worktree `C:/Users/kazda/kiro/gtai-wt/n33f-04b`, branch `n33-fight-04b` (HEAD `eb3dc7c7d`: the 04b wind-up + the 04e
crescent levers). Read `evidence/n33-fight/04-moves/04e.md` there first (design, bars, "Not done"). The BEFORE tree is
`C:/Users/kazda/kiro/gtai-wt/n33f-04e-before` (n33-fight `5a3d99b4f`, wt_init done): run the before arm FROM THAT
worktree with its own copy of the take tool. Never edit it; never touch any other worktree.

## Do (in this order; the take is the point of this call)
1. **Take (by +35):** `node tools/fight_n33/gauntlet_take.mjs` (read its header; `--blade-primary` exists) on the
   gauntlet, bot, default wheel controls, 32 px/m, tilt 70. 04e.md names seed 15 `--target-wave=1`; first make a short
   probe run if needed to find a window where Rivet swings the katana for 15+ s on screen. Before = n33f-04e-before,
   after = n33f-04b, same seed, same `--frames/--from`. Side by side 1920x1080 (before left, after right, a label on
   each), each half cropped around Rivet at 2x, 15-25 s, to
   `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/katana_swing_32_before_after.mp4` (replaces 04d's file of the
   same name). `ffprobe` the duration. Delete every raw `.avi` you made. One 64 px/m still
   `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/katana_crescent_64.png` (a swing frame, after; any repo still
   tool is fine, say which).
2. **Look yourself:** extract 6 frames around two swings (both halves) and read them: in the after half, is there one
   crescent per swing that follows the blade's sweep and reads as a cut (not a flag/fan, not on the wrong side)? Is the
   before half's crescent shorter/briefer? One honest sentence for a player ("a katana swing now ..."), into `04e.md`
   under `## Take`, with the frame paths. If the after half looks WORSE (paper flag, wrong side, flicker), say so
   plainly; do not tune in this call.
3. **Checks (by +45):** `node tools/tests/run_unit.mjs --changed` (let it run up to 15 min; if it times out, run
   `--select=` the swipe/strike/smear test files and say so). `"$GODOT_BIN" --headless --path project -s
   res://tests/load_all.gd` must report 0 failed. Commit the 04e.md take section + any probe fix.
4. **Mutate (only if time is left, by +52):** `node tools/mutate/mutate.mjs --file=project/features/characters/rivet_swipe_tip.gd --max=20 --tests=test_rivet_swipe_side,test_rivet_swipe_reach,test_rivet_swipe_frame`
   (find the real path of `rivet_swipe_tip.gd` first). Quote killed/(killed+survived) in 04e.md and commit.

## Owned files (allowlist)
`project/dev/fight_n33/**`, `tools/fight_n33/**` (only a bug fix the take needs, with its test), the swipe test files,
`evidence/n33-fight/04-moves/04e*`, `build/n33/04e-b/**`, `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/**`.
No product code changes in this call. Forbidden: locomotion (`rivet_motion.json`, walk/run cells),
`features/combat/ai/**`, `souls/**`, `boot/prologue/**`, `docs/decisions.md`, `features/gauntlet/bot/**`. Other path:
stop, NEED in your report.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at a
time (the lane gate runs beside you); repo tools only; windowed at `--position 0,1440`; close what you start by PID,
never by name. `mem-budget: waiting` = the machine is full, wait, note the minutes. Check
`git status --ignored project/` for a stray `project/override.cfg` after the take and delete it if you made it. Fix
lint and format findings in your own edit and go on.

## Report: commits, film path + ffprobe duration, still path, the 6 frame paths and your look sentence, tests run and
their counts, load_all count, mutate score or "not run", what is left. END.

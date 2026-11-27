# n33 fight 02f: the crescent in play (item 2), take only

You are a builder in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first.
**Unattended run: never ask a question, never wait for approval; decide and go on.** Hard stop **35 minutes**: report
and END. This call FILMS; it changes no product file. Commit (pathspec, background, log `build/n33/02f/commit.log`,
polled) only `evidence/n33-fight/02-reach/after-02f.md`. Never amend/rebase/stash/reset/`add -A`; never skip the hook.

## Where: worktree `C:/Users/kazda/kiro/gtai-wt/n33f-02c` (branch `n33-fight-02c`: the thin crescent, `0623c39af`).
Its base for "before" is `n33-fight` at `7234bea71` (old band): render it from a temp worktree
(`git -C C:/Users/kazda/kiro/gtai-wt/n23-street worktree add <Temp>/n33f-02f-base 7234bea71`, `tools/dev/wt_init.mjs`
with `--donor=C:/Users/kazda/kiro/gtai-wt/n23-street`; remove it at the end).

## Step 0 (new, after the first call failed on it)
The branch predates the take tool you need. First, in `n33f-02c`: `git merge --no-edit n33-fight` (the lane head:
01f take tool, 03i hit flash, 04a probe); a `tools/debt/baseline.json` conflict -> `node tools/debt/merge_baseline.mjs`
then commit the merge (background, hook up to 12 min; a debt-ratchet FAIL on dev_loc only -> `node tools/debt/debt.mjs
--update --accept-regression="merge n33-fight into 02c"`, stage the baseline, commit again). "Before" is then
`n33-fight` at the commit you merged (temp worktree at that sha), not `7234bea71`. `--scratch=` must be an ABSOLUTE path.
Do not edit the take tool; if it lacks something, say so in the report.

## Do
1. `node tools/fight_n33/gauntlet_take.mjs --blade-primary --seed=15 --target-wave=1 --ppm=32` (read its header: it
   is the 01f take tool; pick `--frames/--from` so the window holds at least 6 katana swings on cops, 15-25 s) in both
   trees, same seed and ticks; side by side 1920x1080 (before left, labelled) to
   `C:/Users/kazda/kiro/gtai-masters/n33/fight/02-reach/katana_crescent_32_before_after.mp4`; `ffprobe` 15-40 s.
   Same pair at `--ppm=64`, a 10-15 s clip or one still at a swing's contact tick:
   `.../02-reach/katana_crescent_64_before_after.{mp4|png}`. Delete raw .avi.
2. Measure on the delivered 32 px/m film: for 6 swings, the frames in which the swoosh is visible and its on-screen
   length in px, before and after. Look at frames yourself (extract PNGs with ffmpeg, Read them).
3. `after-02f.md`: the table, the paths + durations, and one honest sentence on what a player sees differently
   (also if the new trail reads WORSE: say so).
Add entries to `C:/Users/kazda/kiro/gtai-masters/n33/fight/frames.json` if it exists (keep its other entries).

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at a
time, through the repo tools; close what you start by PID; windows at `--position 0,1440`. `mem-budget: waiting` = wait.

## Report: paths, durations, the table, the sentence. END.

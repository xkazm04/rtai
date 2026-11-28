# n33 fight 04d: the katana cut in play, crescent + wind-up (items 2 and 4), TAKE ONLY

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md` first.
**Unattended: never ask, decide and go on.** Hard stop **40 minutes** from your start: report and END. This call FILMS;
it changes no product file. Commit only `evidence/n33-fight/04-moves/04d.md` (pathspec, background, log
`build/n33/04d/commit.log`, poll; never END with a commit in the hook). Never amend/rebase/stash/reset/`add -A`.

## Where
After: worktree `C:/Users/kazda/kiro/gtai-wt/n33f-04b` (branch `n33-fight-04b` = n33-fight + the 02c thin crescent +
the 04b katana wind-up/stages). Before: `n33-fight` at the commit `n33-fight-04b` last merged from (`git -C <n33f-04b>
log --merges -1`; its second parent... use `git merge-base n33-fight-04b n33-fight`), in a temp worktree
(`git -C C:/Users/kazda/kiro/gtai-wt/n33f-04b worktree add <Temp>/n33f-04d-base <sha>`, `node tools/dev/wt_init.mjs
<dir> --donor=C:/Users/kazda/kiro/gtai-wt/n33f-04b`); remove it at the end. Do NOT edit the take tool. `--scratch=`
must be an ABSOLUTE path. Never touch `n23-street` (Astra works there).

## Do
1. `node tools/fight_n33/gauntlet_take.mjs --blade-primary --seed=15 --target-wave=1 --ppm=32` (read its header) in
   both trees, same seed and ticks; pick `--frames/--from` so the window holds >= 6 katana swings on cops after the
   pick cards (look at a contact sheet of the window BEFORE the final cut: 02f's first try filmed the cards). 15-25 s,
   side by side 1920x1080 (before left, labelled) to
   `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/katana_swing_32_before_after.mp4`; `ffprobe`. Same pair at
   `--ppm=64`, 10-15 s or one still at a cut tick: `.../04-moves/katana_swing_64_before_after.{mp4|png}`. Delete raw .avi.
2. On the delivered 32 px/m film, for 6 swings: frames of visible wind-up before the cut, frames the crescent shows,
   its on-screen length px; does the cut land when the cop reacts (same frame +-1)? Extract the PNGs, Read them.
3. `04d.md`: table, paths + durations, one honest sentence on what a player sees differently (say it if anything
   reads worse: the 0.55 m slide under the wind-up cell, the crescent too small at 32 px/m).
Add 2 entries to `C:/Users/kazda/kiro/gtai-masters/n33/fight/frames.json` (keep the others).

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at a
time, repo tools only; windowed at `--position 0,1440`; close what you start by PID.

## Report: paths, durations, table, sentence, commit. END.

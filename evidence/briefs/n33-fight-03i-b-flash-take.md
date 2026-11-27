# n33 fight 03i-b: the hit flash in play (item 3), take + mutate pins

You are a builder in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first.
**Unattended run: never ask a question, never wait for approval; decide and go on.** Hard stop **50 minutes** from
your start: report and END. Commit each finished part at once (pathspec only, in the background, log
`build/n33/03i-b/commit.log`, poll it; the hook takes up to 12 min; never END with a commit in the hook).
Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook.

## Where
Worktree `C:/Users/kazda/kiro/gtai-wt/n33f-03i` (branch `n33-fight-03i`). First `git -C <it> merge --ff-only n33-fight`
(n33-fight now holds the 03i merge). "Before" = `48dc3b791` (n33-fight before the 03i merge): render it from a temp
worktree (`git -C C:/Users/kazda/kiro/gtai-wt/n33f-03i worktree add <Temp>/n33f-03ib-base 48dc3b791`,
`node tools/dev/wt_init.mjs <dir> --donor=C:/Users/kazda/kiro/gtai-wt/n33f-03i`); remove it at the end.
Astra works in `n23-street` (never touch it). You may run ONE Godot at a time, only through the repo tools.

## What 03i changed (read `evidence/n33-fight/03-matrix/03i-cause.md`, `03i/look_03i.png`)
A struck card used to snap to solid ink for ~5 ticks (robots: a black/white posterised cut-out; cops: a dark blob);
now the card's own drawing lifts toward cream (`InkHit.flash_material`), and below 48 px/m no black ring.

## Do
1. Take (first, by +25 min): `node tools/fight_n33/gauntlet_take.mjs` (read its header) at `--ppm=32`, a window of
   15-25 s where Rivet shoots a light gun (pistol / machine pistol: wave 1 or the first wave a gun is held; robot thugs
   on screen if any wave with a gun has them, else cops only and say so) in both trees, same seed and ticks;
   side by side 1920x1080 (before left, labelled "before 48dc3b791" / "after 03i") to
   `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/hit_flash_32_before_after.mp4`; `ffprobe` duration.
   One 64 px/m still pair at a hit tick +1: `.../03-reaction/hit_flash_64_before_after.png`. Delete raw .avi.
   Extract 6 hit frames (tick +1) from the delivered film, Read them, count how many show a black cut-out/blob before
   vs after. Add 2 entries to `C:/Users/kazda/kiro/gtai-masters/n33/fight/frames.json` (keep the others; fields
   `file,title,ppm,before,note`).
2. Mutate: `node tools/mutate/mutate.mjs --file=project/features/combat/hit_feel/ink_hit.gd --max=20
   --tests=test_ink_hit,test_cast_flash_cards,test_rig_head_card` (after step 1, no Godot beside it). Quote
   killed/(killed+survived). If under 60 %, add tests in `project/tests/unit/test_ink_hit.gd` that kill the survivors
   (assert behaviour, not line text), re-run mutate on those lines (`--lines=`), quote again. Lint + `run_unit --changed`
   green before the commit.
3. `evidence/n33-fight/03-matrix/03i-b.md`: film paths + durations, the 6-frame count, the mutate scores, one honest
   sentence on what a player now sees differently when he shoots a cop and a robot.

## Owned files (allowlist)
`project/tests/unit/test_ink_hit.gd`, `evidence/n33-fight/03-matrix/03i-b*`, `build/n33/03i-b/**`,
`C:/Users/kazda/kiro/gtai-masters/n33/fight/**`. Any other path: stop and report a NEED. Fix lint and format
findings in your own edit and go on.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` before every
Godot run. Windowed runs at `--position 0,1440`. Close what you start by PID; never by name. `mem-budget: waiting` = wait.

## Report: commits, film paths + durations, frame count, mutate before/after, the sentence, what you could not do. END.

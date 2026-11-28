# n33 fight 04g-d: the claw graze band to the drawn reach, both scores, the take, on or off (item 4)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md`. Unattended: never ask, decide, go on.
Hard stop **45 minutes** from your start: report and END. Commit each part as its checks pass (pathspec only; the
hook takes up to 12 min, wait; never END with a commit in the hook). Never amend/rebase/stash/reset/`add -A`/`commit -a`;
never skip the hook. ONE Godot at a time. The director names the worktree at launch.

## Read first: `evidence/n33-fight/04-moves/04g-b.md`, `04g-c-cause.md` (and `git show 423bd0bcd`)
With `--claw-graze` at the 2.0 m band, 18 of 239 claw swings still draw the claw over a body that gets nothing (bar 12),
39 have no same-target event within +-3 ticks (bar 25). 10 of the 18 are bodies 2.01-2.41 m away (the tilt-70 lift
draws the torso on the crescent). Simulated on the traces: band 2.25 m -> 8 / 31. The other 21 no-event swings are
bodies the claw DID hit in that swing, overlapped 4-6 ticks before/after the hit, i.e. while they react.

## Do
1. (by +12) `ClawGraze.DRAWN_REACH_M` 2.0 -> **2.25** (one constant; its test moves). `--select` of the graze tests,
   `tests/load_all.gd` 0 failed. Commit.
2. (by +25) Re-measure seeds 1-10 with the flag (the same one-process `move_measure` run 04g-b used, `--commit=<your
   commit>`), score with the original scorer: untouched / no-event-within-3. Then add a SECOND rule to the scorer
   (a flag, default off, so the old number stays reproducible): an overlap counts as answered while that body is in
   the reaction window of a hit or block it took from this swing (4 ticks before the hit to the end of its stagger or
   flinch as the trace records it; say which field). Report BOTH numbers. DECISION (director's, record it in
   `04g-d.md`): the bar is judged on the reaction-window rule, and the +-3 number is printed beside it, because a body
   reeling from the hit it just took is not "nothing happened".
3. (by +40) Take: the 04g-b take tool/seed (seed 2 wave 1, as 04g/04g-b did), `--claw-graze` off | on at the same ticks,
   halves 2x around Rivet, 15-25 s, 1080p60, to `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/claw_graze_off_on.mp4`;
   ffprobe; delete raw .avi. Extract the frames of 3 grazes (on arm) and the same ticks off; Read them: is the flinch
   or spark visible at 32 px/m where the claw passes the body? One honest sentence for a player in `04g-d.md`.
   If both bars pass on the reaction-window rule AND the flinch reads in the frames: write in `04g-d.md`
   "RECOMMEND ON" (the director flips the default in a later call); otherwise "KEEP OFF" and why.
4. Mutate the graze file `--max=15 --tests=<the graze tests>` if not yet done (quote killed/(killed+survived)).

## Owned files (allowlist)
The graze file(s) from `423bd0bcd` and their tests, `project/dev/fight_n33/**`, the scorer (wherever 04g-b's lives:
tools/melee/** or dev/fight_n33/**), `evidence/n33-fight/04-moves/04g-d*`, `build/n33/04g-d/**`,
`C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/**`. Forbidden: `docs/decisions.md`, `launch_args.gd`,
locomotion, `features/combat/ai/**`, `squad/**`, `souls/**`, `boot/prologue/**`, `enemies.json`. Other path: stop, NEED.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. Repo tools only;
windowed at `--position 0,1440`; close what you start by PID. Fix lint and format findings in your own edit and go on.

## Report: commits, the table (2.0 vs 2.25; +-3 rule vs reaction-window rule), film path + duration, frames read,
the sentence, RECOMMEND ON/KEEP OFF, mutate. END.

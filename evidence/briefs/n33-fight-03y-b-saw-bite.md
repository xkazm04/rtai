# n33 fight 03y-b: the chainsaw bites where the bar is and the victim is visibly held by it (item 3, reaction 0.9)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Worktree: the director names it, on a new branch off
`n33-fight` (or on top of `n33-fight-03y` if it is not merged yet: the director says which; `--import` once). Read
`AGENTS.md`, `tools/fight_n33/README.md`. **Unattended: never ask, decide and go on.** Hard stop 45 minutes from your
start; commit each part as its checks pass, the code by +20 (pathspec only; the hook takes up to 12 min, wait; never
END with a commit in the hook; never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook; when the hook
fails on `tools/film/kill_reel_*.break.test.mjs` run `--import` and commit again). Fix lint and format findings in your
own edit and go on. `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`;
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot of yours at
a time. Kill only your own PIDs. Windowed runs `--position 0,1440`.

## Cause (read all): `evidence/n33-fight/03-matrix/03y-cause.md` (chainsaw section)
The bite starburst (`SawMarks.burst`, `saw_marks.gd:30-41`) is drawn three gun-heights up (`claw_marks.gd:143`
`TORSO_K` 3.0) and 0.2 m toward Rivet (`blade_marks.gd:15,131`): chest height, off the bar, on Rivet's chest for the
short turret; refreshed every grind contact. The grind re-queues the melee `spin` reaction every 12 ticks
(`melee_wound.gd:11`) while spin is 27 ticks long, so it restarts before its peak (likely; confirm in a run first).

## Do (view only; no digest move)
1. Confirm the reaction cause in one run (a lab/matrix capture with a per-tick log of the victim's reaction family and
   its phase): write the numbers in `03y-b.md`. If the cause is different, fix that instead and say so.
2. Bite at the bar: for the chainsaw `TORSO_K` 1.0 on humans, 0.5 on machines; `burst_m` 0.42 -> 0.25; `GRIND_FRAC`
   0.6 -> 0.3; the star stays cream with its ink rim (colour law).
3. Held victim: the grind plays ONE held reaction for the grind's length instead of restarting `spin` every 12 ticks:
   a re-queue gap >= 28 ticks, or a held `stagger` family pinned for the grind (pick the one that reads better at 64 px/m
   in the cells; say which and why). The victim shakes along the bar (2 px at 32 px/m, a 4-tick period) while held.
4. Tests (GUT, `project/tests/unit/test_saw_bite.gd` + `.uid`): bite height per kind; burst size; one reaction per grind
   (no restart before the family's peak). `--changed`, load_all 0 failed, lint. COMMIT.
5. Bars: `react_matrix.mjs --rev=<commit>` on chainsaw x all kinds at 64 px/m, before | after into
   `build/n33/03y-b/{before,after}/`; read the cells; re-score with the rubric of
   `evidence/briefs/n33-fight-03s-score-before.md`: target chainsaw reaction >= 2 on the humans. `03y-b.md` (numbers,
   cells, scores, a DECISION line for the director) + a 64 px/m before | after still
   `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/saw_bite_64.png`. COMMIT. Then mutate
   `saw_marks.gd --max=12 --lines=<changed> --tests=test_saw_bite` (15 min budget).

## Owned files (allowlist)
`project/features/combat/react/**`, `project/features/combat/kills/**`, the melee marks files (`saw_marks.gd`,
`claw_marks.gd`, `blade_marks.gd`, wherever they live), `project/tests/unit/test_saw_bite.gd` (+ `.uid`), tests that pin
those (keep green), `project/dev/fight_n33/**` + `tools/fight_n33/**` (a log option only), `evidence/n33-fight/03-matrix/03y-b*`,
`build/n33/03y-b/**`, `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/**`.
Forbidden: every sim number (`gib_sim.gd`, `grind_ticks`, damage), `features/combat/ai/**`, `squad/**`, every
`*_card_view.gd`, `project/dev/gauntlet/**`, `souls/**`, `boot/prologue/**`, `docs/decisions.md`, JOURNAL/REPORT/briefs.
Any other path: stop and report a NEED.
Report: base, commits, the confirmed cause, the bars, cells and scores, tests, load_all, lint, mutate. END.

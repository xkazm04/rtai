# n33 fight 03n-b: import the redrawn SWAT hit sheet, look, commit (item 3)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md` first.
**Unattended: never ask, decide and go on.** Hard stop **35 minutes** from your start: report and END. Commit by +25
(pathspec only, background, log `build/n33/03n/commit.log`, poll; hook up to 12 min; never END with a commit in the
hook). Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook.

## Why
In the after matrix (`evidence/n33-fight/03-matrix/after-03h/cells/pistol_swat.png`) the SWAT's hit frames +0..+6
draw a thin, small-helmeted figure with a rifle (`swat_hit.png`) beside the chunky living SWAT: a player sees the
SWAT turn into a different, smaller man for a tenth of a second each time he is shot. 03n generated a new sheet that
matches the living SWAT (state + bars: `C:/Users/kazda/kiro/gtai-art/fight-n33/03n/state.md`, read it).

## Do
1. The 3 steps of the state file's "Import call must" section (copy the packed png over
   `project/features/characters/art/view/p70/swat_hit.png`; Godot `--import`; 64 px/m `tools/fight_n33/react_matrix.mjs`
   capture `--weapons=pistol --kinds=swat` (read `tools/fight_n33/README.md` for the real flags; `--rev=<sha>` if it
   needs one) + one 32 px/m glance; append the provenance lines with `accepted_by` set).
2. LOOK yourself (Read the PNGs) before the commit. Bars: frames +0..+6 helmet width within 10 % of frame +12/+24
   (measure on the capture, px); the sole y jumps <= 2 px between -1, +0 and +12; no rifle in the hit cells; the cell
   is not shorter than the living figure by more than 10 % (if it is, raise `FILL` for "swat_hit.png" in
   `street_walker_hit.gd` a few % and re-capture: that one value only). Copy the cells to
   `evidence/n33-fight/03-matrix/03n/` with `03n-b.md`: numbers before (after-03h cell) | after, one sentence on what
   a player sees.
3. `node tools/tests/run_unit.mjs --changed` green (look goldens that pin this sheet: re-pin deliberately and say which).

## Owned files (allowlist)
`project/features/characters/art/view/p70/swat_hit.png` (+ `.import`), `project/features/characters/street_walker_hit.gd`
(the swat FILL value only), `steam/ai-provenance/2026-11.jsonl` (append 5 lines), golden pins this sheet moves,
`evidence/n33-fight/03-matrix/03n*`, `build/n33/03n/**`. Any other path: stop, NEED. Never touch other worktrees.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at
a time, repo tools only; windowed at `--position 0,1440`; close what you start by PID.

## Report: commit, bars before|after, look sentence, tests, what is left. END.

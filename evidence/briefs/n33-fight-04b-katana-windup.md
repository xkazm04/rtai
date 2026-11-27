# n33 fight 04b: the katana cut has a wind-up and lands on the hit tick (item 4, Rivet's combat animations)

You are a builder in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first.
**Unattended run: never ask a question, never wait for approval; decide and go on.** Hard stop **21:38 wall clock**:
report and END. Commit each finished part at once (pathspec only, in the background, log `build/n33/04b/commit.log`,
poll it; the hook takes up to 12 min, so start the LAST commit by 21:22; never END with a commit in the hook).
Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook.

## Godot: NOT before the file `C:/Users/kazda/kiro/gtai-wt/n23-street/build/n33/s8/slot_04b.ok` exists
(another builder holds the lane's second Godot until ~21:00). Until then read code and write the cause; no Godot, no
`run_unit`, no `check.mjs`, no hook commit. After it exists: ONE Godot at a time, only through the repo tools.

## Where: your own worktree
`git -C C:/Users/kazda/kiro/gtai-wt/n23-street worktree add -b n33-fight-04b C:/Users/kazda/kiro/gtai-wt/n33f-04b n33-fight-02c`
(02c = the thin crescent swoosh, not merged yet; you build on it), `node tools/dev/wt_init.mjs C:/Users/kazda/kiro/gtai-wt/n33f-04b --donor=C:/Users/kazda/kiro/gtai-wt/n23-street`
(copies DLLs/godot-cpp; `--import` once when the slot opens). Never touch `n23-street` or `n33f-02c`.

## The measure (Astra 04a, `evidence/n33-fight/04-moves/phases.md` + `strip_katana.png` + `phase_ticks.json` in n23-street)
Katana, one east-facing press, 32 px/m: anticipation **0** ticks (the blade is horizontal and fully out AT the press,
tick 0), drawn contact tick 0 but sim contact tick **6** (the sweep is live ticks 4-11), follow 5, recovery 26: the
blade draws back at 8, HOLDS still through 30, then JUMPS to the upright guard at 31. A player sees the hit land
six frames after the blade was already out, with no swing into it, and a frozen pose afterwards. The claw by contrast:
3 ticks of wind-up, drawn contact 3, sim 4.

## Goal and bars (drawing only: no change to damage, reach, the sim sweep ticks, the combo timing or any digest)
1. Cause by 20:55 in `evidence/n33-fight/04-moves/04b-cause.md`: which code picks the katana's drawn cell per tick
   (`RivetThrust` / `rivet_strike.gd` `placed`/`col_of`, `RigClips` strike phases `strike_ph`, the katana row in
   `combat.json`/`weapons.json`), why tick 0 already shows the extended thrust, why 8-30 holds one cell. Name the cells
   the strip/grids already contain per facing (02e-b found a baked LEFT WIND-UP cell; `RivetStrike` has wind-up /
   strike / follow-through columns): the fix uses EXISTING cells, no new art.
2. Fix: the drawn phase follows the sim: wind-up cell(s) on ticks 0..(sim contact - 2), the extended cut from sim
   contact -1 (tick 5) for the follow, then a recovery that steps back through existing cells (follow-through -> wind-
   up/guard) instead of one held cell and a jump. Bars, measured with the 04a probe re-run on your commit
   (`node tools/dev/run.mjs res://dev/fight_n33/moves/move_measure.tscn --out=<abs dir> --commit=<sha>`; read
   `phases.md` "Reproduction" for flags; katana only if the probe allows a filter, else all): katana anticipation
   >= 3 ticks, drawn contact within +-1 tick of sim contact, no held identical cell longer than 10 ticks in recovery,
   first rest tick unchanged +-2 (31). Every other move's row unchanged. Put the before/after row in
   `evidence/n33-fight/04-moves/04b.md`.
3. LOOK before the commit: a strip of the katana move after (the probe's `--windowed --strips`, `--position 0,1440`),
   Read it yourself next to `strip_katana.png`; one sentence on what a player sees. Copy to
   `evidence/n33-fight/04-moves/04b/`.
4. Tests: a unit test that the katana's drawn column on tick 0 is the wind-up and on sim contact the cut;
   `run_unit --changed` green; lint clean (fix lint and format findings in your own edit and go on); mutate the main
   changed file `--max=15 --lines=<changed lines> --tests=<your test>` only if time is left before 21:22; quote it.
If the cut needs the 8 facings to differ (some facings have no wind-up cell), do the facings that have one, list
the rest in `04b.md` as art work (images), and go on.

## Owned files (allowlist)
`project/features/characters/rivet_strike.gd`, `rivet_thrust.gd` (or wherever the katana cell is chosen, in
`project/features/characters/rivet_*.gd` for the strike/thrust/swing views only: NOT walk/run/bob/stride/shadow
files), `project/features/combat/melee/**` view code, `project/dev/fight_n33/**`, tests
`project/tests/unit/test_rivet_strike*.gd`, `test_rivet_thrust*.gd`, `test_katana*.gd` (+ `.uid`),
`evidence/n33-fight/04-moves/04b*`, `build/n33/04b/**`, `tools/debt/baseline.json` (tool only).
Forbidden: locomotion (`rivet_motion.json`, walk/run cells, bob, stride, shadows), `features/combat/ai/**`,
`souls/**`, `boot/prologue/**`, `docs/decisions.md` (put a DECISION line in `04b.md`; the director appends it).
Any other path: stop, NEED.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` before every
Godot run. Windowed runs at `--position 0,1440`. Close what you start by PID; never by name. `mem-budget: waiting` = wait.

## Report: branch, commits, cause, fix, the before/after phase row, look sentence, tests, mutate, what is left. END.

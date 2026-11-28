# n33 fight 03m: a riot cop drawn as a card answers a blocked hit too (item 3, NEED fight from foes b18)

You are a builder in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first.
**Unattended run: never ask a question, never wait for approval; decide and go on.** Hard stop **45 minutes** from
your start: report and END. **Cause by +10 min, fix + tests committed by +35** (pathspec only, in the background, log
`build/n33/03m/commit.log`, poll it; the hook takes up to 12 min; never END with a commit in the hook).
Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook.

## Where: your own worktree
`git -C C:/Users/kazda/kiro/gtai-wt/n23-street worktree add -b n33-fight-03m C:/Users/kazda/kiro/gtai-wt/n33f-03m n33-fight`,
`node tools/dev/wt_init.mjs C:/Users/kazda/kiro/gtai-wt/n33f-03m --donor=C:/Users/kazda/kiro/gtai-wt/n23-street`,
one `--import`. Commit there. Never touch `n23-street`'s tree (Astra works in it). ONE Godot at a time, repo tools only.

## The complaint (foes lane, verbatim)
"`project/features/combat/react/react_link.gd:95`: a visible riot cop outside the full-rig pool skips the blocked
reaction; a frontal plate hit on that render path has no feedback." `ReactLink.apply` does `if rig == null: continue`,
so `_wound` (which emits `blocked`, which `ShieldSparks.spark` listens to) never runs for a cop drawn as a far/baked
card. In the gauntlet with many riot cops (and foes' `--foe-sig` riot wall), most of the wall is cards.

## Goal and bars
1. Cause in `evidence/n33-fight/03-matrix/03m-cause.md`: which render path such a cop uses (card view / baked crowd),
   what it shows today on a frontal blocked hit (nothing? the 03i flash?), and where the shield test (`shielded` /
   front test, `react_link.gd:140-160`) can run without a rig (from the fighter's facing + hit dir in the arena).
2. Fix, in `project/features/combat/react/**` only: for a struck, not-lethal, visible riot cop with no full rig whose
   hit comes from its shield front, emit the same `blocked(id, dir)` so the shield sparks play at its shield, and give
   the card a short flinch if the card path already has one (no new art, no AI change). A hit from behind/side keeps
   today's wound path. Bars: a unit test drives a frontal round into a rig-less riot cop and sees `blocked` once with
   the hit dir; a rear round does not; full-rig behaviour unchanged (existing tests green).
3. Count in play: one headless gauntlet run (seed 9, waves 1-3; plus `--foe-sig` if that flag exists on your base:
   `grep foe-sig project/boot/launch_args.gd`) logging per blocked frontal hit on a riot cop whether `blocked` fired,
   rig vs card: before/after table in `evidence/n33-fight/03-matrix/03m.md`. Bar: card cops 100 % after.
4. LOOK: one 64 px/m still of sparks on a card riot cop's shield (any dev scene or the matrix tool
   `tools/fight_n33/react_matrix.mjs`; read `tools/fight_n33/README.md`), Read it yourself; copy to
   `evidence/n33-fight/03-matrix/03m/`.
5. `run_unit --changed` green, lint clean (fix lint and format findings in your own edit and go on), mutate
   `react_link.gd --max=20 --lines=<your changed lines> --tests=<your test + test_react_link*>`; quote it.

## Owned files (allowlist)
`project/features/combat/react/**`, tests `project/tests/unit/test_react_*.gd`, `test_shield_*.gd` (+ `.uid`),
`evidence/n33-fight/03-matrix/03m*`, `build/n33/03m/**`, `tools/debt/baseline.json` (tool only).
Forbidden: `features/combat/ai/**`, `squad/**`, `enemies.json`, card view pose code, alive cells, `souls/**`,
`boot/prologue/**`. Any other path: stop, NEED.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` before every
Godot run. Windowed runs at `--position 0,1440`. Close what you start by PID. `mem-budget: waiting` = wait.

## Report: branch, commits, cause, fix, the count table, look sentence, tests, mutate, what you could not do. END.

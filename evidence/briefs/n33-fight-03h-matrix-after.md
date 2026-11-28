# n33 fight 03h: the reaction matrix on HEAD (the "after" sheet), melee-on-machine crops fixed

You are a builder in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first.
**Unattended run: never ask a question, never wait for approval; decide and go on.** Hard stop: **50 minutes** from
your start: report and END. **Crop fix committed by minute 20, the full run committed by minute 45.**
Never amend, rebase, push, stash, `reset --hard`, `git add -A/./-u`, `git commit -a`; never skip the hook.

## Step 0: your own worktree
`git -C C:/Users/kazda/kiro/gtai-wt/n23-street worktree add -b n33-fight-03h C:/Users/kazda/kiro/gtai-wt/n33f-03h n33-fight`,
`node tools/dev/wt_init.mjs C:/Users/kazda/kiro/gtai-wt/n33f-03h --donor=C:/Users/kazda/kiro/gtai-wt/n23-street`
(copy `project/.godot` if needed), one `--import`.

## Why
Item 3 (how every enemy kind takes every weapon) needs its "after" sheet for the owner: every gauntlet weapon x
every enemy kind at 64 px/m on the current branch, beside the base sheet `evidence/n33-fight/03-matrix/before/`.
Since `before`: gun hits shove (03d), hit frames keep the alive size (03e), the pick hold (01f). The harness is
`project/dev/fight_n33/matrix/**` + `tools/fight_n33/react_matrix.mjs` (read `tools/fight_n33/README.md`).

**Crop fault (director's look, `before/cells/chainsaw_robot_thug.png`):** for melee on machines the 3 m crop is
centred so that Rivet fills the frame and the robot is cut off at the edge (top strip: only the robot's arm shows).
The reader cannot score the robot's reaction. Same for katana/claw on robot_thug/robot_gunner/shield_robot (check).

## Goal and bars
1. Fix the crop (harness only, `project/dev/fight_n33/matrix/**` or the driver): the crop centre follows the VICTIM's
   body (its drawn centre, not Rivet, not the midpoint) for melee takes; the victim's whole body inside the crop in
   every frame of both strips. Re-run only `--weapons=chainsaw,katana --kinds=robot_thug,shield_robot` to a build dir,
   LOOK at them (Read the png), then commit the fix (`--rev` pinned run).
2. Full run on your branch HEAD: `node tools/fight_n33/react_matrix.mjs --label=after-03h --ppm=64 --rev=HEAD`
   (one Godot per weapon, about 18 minutes; start it by minute 22). Copy `scores_after-03c.json` to
   `scores_after-03h.json` with every score null (the director scores), compose the sheets.
3. `comparison.md` in `evidence/n33-fight/03-matrix/after-03h/`: per cell, before -> after for knockback_m,
   stagger_ticks, blocked, death_style, settle_ticks (from both `cells.json`), and a list of the cells where nothing
   moves on first contact now (bar: 0 except the assault rifle if 03f is not merged and the bolted sentry turret).
4. `node --test "tools/fight_n33/*.test.mjs"` green, `node tools/lint/lint.mjs` clean (fix lint and format findings
   in your own edit and go on). Commit with a pathspec in the background, log `build/n33/03h/commit.log`, polled. A
   `debt-ratchet` failure from dev lines: `node tools/debt/debt.mjs --update --accept-regression="n33 fight 03h matrix crop"`.

## Machine law
- Before every Godot run: `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
  `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot
  process at a time, close what you start (by PID). `mem-budget: waiting` = machine full, wait. No mutate.

## Owned files (allowlist)
`project/dev/fight_n33/matrix/**`, `tools/fight_n33/**`, `evidence/n33-fight/03-matrix/after-03h/**`,
`evidence/n33-fight/03-matrix/scores_after-03h.json`, `build/n33/03h/**`, `tools/debt/baseline.json` (tool only).
Edit nothing else; never touch `n23-street`'s tree or another `n33f-*` worktree. Other path: stop, `NEED`.

## Report
Branch, commits, the crop look sentence, the nothing-moves list, the comparison highlights. END.

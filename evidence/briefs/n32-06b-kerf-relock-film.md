# n32 ghost call 06b: film Kerf's lock jump in gauntlet play (item 2, the play take)

Worktree `C:\Users\kazda\kiro\gtai-wt\n25-yard` (branch `n32-ghost`). Launch 02:32, commit the
first part by 02:55, hard stop 03:30 (report and END by then, never uncommitted).

Call 06 (`evidence/n32/ghost/06-relock-take.md`, `06-report.md`) scanned seeds 1-40 headless and
found 7 relocks; its scene `project/dev/ghost_n32/kerf_take.{gd,tscn,gd.uid}` sits UNTRACKED.

## Parts, in order
1. **Commit the scene** (by 02:55): `node tools/debt/debt.mjs --update --accept-regression="kerf_take probe for n32 ghost"`,
   `node tools/lint/lint.mjs` clean for these files, commit the three files + `tools/debt/baseline.json`
   (`n32 ghost 06b: kerf_take probe (death log)`).
2. **Scan seeds 41-60** headless the same way 06 did (its command is in 06-relock-take.md), add the
   relocks to the table. Skip if it would run past 03:00.
3. **HEAD film** (the owner's view: `--pick-view`, wheel controls default, 32 px/m, tilt 70,
   1920x1080, d3d12, windowed `--position 0,1440`, `--fixed-fps 60 --write-movie`): one window
   per relock (death/break tick - 90 .. cut tick + 60, `--from=<tick-150>` style start; note wall
   clock != tick because pick cards pause: cut by the logged tick, check frame numbers), seeds
   29 (964/973 and 1591/1604), 1 (953/957), 20 (1605/1609), 32 (1037/1049), then 8 and 28 (wall
   breaks), then any new ones. Takes need a temp worktree at your committed HEAD in
   `build/n32/wt06-head` (DLLs from `project/native/bin/`, the git-ignored `project/override.cfg`
   with the 1920x1080 profile copied from where call 04 had it: `build/n32/film04*`/`run04.sh`
   show how, one `--import`; remove the worktree at the end). Concatenate with a label per window
   (seed, tick) at half speed for the jump (`setpts=2.0*PTS` on the 0.5 s around the death tick is
   fine, or the whole window) to
   `C:\Users\kazda\kiro\gtai-masters\n32\ghost\k2-kerf-relock-reel-head-32ppm.mp4` (15-40 s,
   ffprobe it).
4. **Contact sheet per window** (frames at death-1, +2, +4, +7, +11, cut), Read each PNG yourself
   and fill a column "visible y/n + why" in 06-relock-take.md. If the brackets or the sight line
   do not read at 32 px/m in a crowd, say exactly why (px width, colour against what, hidden by
   which body). Do not change product code.
5. If before 03:15: main | HEAD for seed 29 window 1 (main = temp worktree at `71ef7a745`,
   `build/n32/wt06-main`, scene `res://dev/ghost_n31/ghost_n31_take.tscn`, same flags: the sim is
   identical, the view differs) -> `k2-kerf-relock-main-vs-head-32ppm.mp4` hstack labelled
   "main 71ef7a7" | "n32 ghost <sha>".

Append entries to `C:\Users\kazda\kiro\gtai-masters\n32\ghost\frames.json` (keep it valid JSON:
`file, title, ppm, before, note`). Commit `evidence/n32/ghost/06-*` after each part.

## Rules
`export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ghost`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
Every Godot run through `node tools/dev/run.mjs` or the film tools (runGodot), never raw. Lane Godot
lock `build/n32/godot.lock` (exclusive create, content "06b <pid>"; poll 20 s while another tag
holds it; delete after EACH Godot run). Another builder (08) shares the lock tonight. Free only your
own PIDs, never kill by name. Allowlist: `project/dev/ghost_n32/kerf_take*`, `tools/debt/baseline.json`
(through the debt tool only), `evidence/n32/ghost/06-*`, the masters folder, `build/n32/wt06-*`,
`build/n32/s06b/**`. Any other path: stop and report a NEED. Other lanes' worktrees are forbidden.
Commit per path `git commit -m "..." -- <paths>`, prefix `n32 ghost 06b:`, end with
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. No stash, add -A/./-u, amend, rebase,
reset --hard, --no-verify (the pre-commit hook can take ~12 min; if it fails on
`kill_reel_*.break.test.mjs`, run one Godot `--import` and commit again). Fix lint and format
findings in your own edit and go on.

Report `evidence/n32/ghost/06b-report.md` (commits, commands, the table, what you saw in each
sheet, what you could not do), commit it, then END.

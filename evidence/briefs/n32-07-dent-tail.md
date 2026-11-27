# n32 ghost call 07: Dent's shove, the evidence tail (item 3)

Worktree `C:\Users\kazda\kiro\gtai-wt\n25-yard` (branch `n32-ghost`). Launch time and hard stop in
the director's prompt (about 40 min). Commit each part as soon as its check passes. Never end
uncommitted.

Call 03 shipped Dent's side shove (bf64624f5: `ghost_attacks.json` deploy.dent `shove_dir side`,
`shove_m 2.6`, `stagger_ticks 60`; `DentLane.side_dir/stagger`; lab `project/dev/ghost_n32/dent_path.tscn`;
read `evidence/n32/ghost/03-report.md`). Three things are open, in this order:

1. **Lab re-run on HEAD** (03 refactored `DentLane.stagger` after its numbers): run the lab exactly
   as 03 did (its report has the command), robot_thug and patrol_cop. If the numbers differ from
   `03-dent-path-head.md`, overwrite the head json/md and say so in the commit; if identical, write
   one line "re-run identical at <sha>" into `evidence/n32/ghost/07-dent-tail.md`.
2. **Mutate** `node tools/mutate/mutate.mjs --file=project/features/souls/dent_lane.gd --max=12
   --tests=test_dent_drop,test_ghost_deploy_attacks` (and the same for `ghost_deploy_strike.gd`
   with `--lines=<the lines bf64624f5 changed>` `--max=8`). Quote killed/(killed+survived). Pin
   each survivor with a test in `project/tests/unit/test_dent_drop.gd` (or a new
   `test_dent_lane_shove.gd`), re-run those tests, commit.
3. **Play take** (the owner judges by films): the gauntlet take scene
   `res://dev/ghost_n31/ghost_n31_take.tscn -- --form=dent ...` (recipe and the exact commands in
   `evidence/n32/ghost/04-takes.md`; takes need the git-ignored `project/override.cfg` 1920x1080 in
   a temp worktree; DLLs are in `project/native/bin/`). Before = temp worktree at `c81235e33`
   (item 1 rows, old lane shove), after = HEAD. Pick a seed where a Dent deploy hits a group with
   a SURVIVOR (a machine or heavy; cops die of the 1 hp jab, so the shove only shows on survivors):
   scan `--deploys` json headless for a deploy with hits > kills first. Window centred on that
   deploy tick (`--from=<tick-120>`, 15-25 s), hstack labelled "before c81235e" | "n32 ghost <sha>",
   to `C:\Users\kazda\kiro\gtai-masters\n32\ghost\k3-dent-path-before-vs-head-32ppm.mp4`, plus a
   64 px/m clip of the same deploy (closeup scene) `k3-dent-path-64ppm.mp4`. Contact sheet of the
   ram tick -10..+90, Read it, and write in `07-dent-tail.md` what is visible: do the bodies leave
   the lane sideways and stay out.

## Rules
`export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ghost`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
Lane Godot lock `build/n32/godot.lock` (exclusive create with tag + pid, poll 20 s, delete after
each Godot run, never across a whole mutate batch). Windowed only at `--position 0,1440`. Free only
your own PIDs. Allowlist: Dent tests under `project/tests/unit/`, `project/dev/ghost_n32/dent_*`,
`evidence/n32/ghost/07-*`, `evidence/n32/ghost/03-dent-path-head.*`, masters folder (append valid
entries to frames.json), `build/n32/**`. Any product code change: stop and report a NEED. Commit
per path `git commit -- <paths>`, prefix `n32 ghost 07:`, end with
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. No stash, add -A/./-u, amend, rebase,
reset --hard, --no-verify. Fix lint and format findings in your own edit and go on.
Report `evidence/n32/ghost/07-report.md`, then END.

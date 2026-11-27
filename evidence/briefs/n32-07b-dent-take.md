# n32 ghost call 07b: Dent's path in gauntlet play (item 3 play take)

Worktree `C:\Users\kazda\kiro\gtai-wt\n25-yard` (branch `n32-ghost`). Launch and hard stop in the
director's prompt (about 30 min). Commit each part as soon as it is done. Never end uncommitted.

Do part 3 of `evidence/briefs/n32-07-dent-tail.md` (the play take), with these exact steps:
1. Headless scan FIRST (no render, cheap): `res://dev/ghost_n31/ghost_n31_take.tscn` with
   `--form=dent --deploys=<abs json>` (read `evidence/n32/ghost/04-takes.md` for the exact flags of
   that scene; through `node tools/dev/run.mjs`) on HEAD for seeds 1-10, waves <= 6. Find deploys
   with hits > kills (a foe that SURVIVED the jab and so gets shoved). Write the list (seed, tick,
   wave, hits, kills) into `evidence/n32/ghost/07b-dent-take.md` and commit it. If NO deploy in 10
   seeds has a survivor, say so plainly (that itself is the finding: in the gauntlet the shove never
   shows, because every foe Dent meets dies of the jab) and scan seeds 11-20 once; if still none,
   film the best kill deploy instead (most hits) and write that the path shows as bodies flung out
   of the lane.
2. Film the chosen deploy: temp worktree `build/n32/wt07b-before` at `c81235e33` (old lane shove)
   and `build/n32/wt07b-head` at HEAD, DLLs from `project/native/bin/`, the git-ignored
   `project/override.cfg` (1920x1080) copied in, one `--import` each (04's recipe). Window
   `--from=<tick-120>`, 15-25 s at 32 px/m tilt 70, d3d12 windowed at `--position 0,1440`. Hstack
   labelled "before c81235e" | "n32 ghost HEAD" to
   `C:\Users\kazda\kiro\gtai-masters\n32\ghost\k3-dent-path-before-vs-head-32ppm.mp4` (check the
   duration with ffprobe). Contact sheet of ram tick -10..+90 (6 frames), Read it yourself and write
   in `07b-dent-take.md` what is visible: do the foes leave the lane sideways and stay out, could a
   player walk the lane. Append an entry to the masters folder's `frames.json` (keep existing ones).
3. If time: a 64 px/m clip of the same deploy (`k3-dent-path-64ppm.mp4`), the closeup scene 08 used
   (`evidence/n32/ghost/08-closeups.md`).
Remove both temp worktrees at the end (`git worktree remove --force`).

## Rules
`export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ghost`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
Lane Godot lock `build/n32/godot.lock` is SHARED with another builder: exclusive create "07b <pid>",
poll 20 s while another tag holds it, delete after each Godot run, never delete a lock not yours.
Godot only through runGodot (`tools/dev/run.mjs`, the film tools). Free only your own PIDs.
Allowlist: `evidence/n32/ghost/07b-*`, `build/n32/wt07b-*`, `build/n32/s07b/**`, the masters folder.
Any product code change: stop and report a NEED. Commit per path (`git add -- <new>` then
`git commit -m "n32 ghost 07b: ..." -- <paths>`), end with
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. No stash, add -A/./-u, amend, rebase,
reset --hard, --no-verify (hook ~12 min). Report `evidence/n32/ghost/07b-report.md`, commit, END.

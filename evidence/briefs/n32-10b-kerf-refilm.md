# n32 ghost call 10b: re-film the Kerf lock jump after 10a (item 2 proof)

Worktree `C:\Users\kazda\kiro\gtai-wt\n25-yard` (branch `n32-ghost`). Launch 03:56, commit the
table + sheets by 04:30, hard stop 04:50 (report and END). Never end uncommitted.

Do brief `evidence/briefs/n32-10-kerf-jump-readable.md` section **"Prove it"** only. The Change
landed in 10a (`03d9e3a96`, report `evidence/n32/ghost/10a-report.md`: KerfRedirectMark streak,
corner brackets, the beam held past the cut). Read 10a's report and 06b's report
(`evidence/n32/ghost/06b-report.md`, scratch scripts in `build/n32/s06b/`) first and reuse them.

Order (commit each part when done, prefix `n32 ghost 10b:`):
1. Temp worktree `build/n32/wt10-head` at `65f7653fa` (= 10a + journal commits), DLLs from
   `project/native/bin/`, copy the git-ignored `project/override.cfg` (1920x1080) like 06b, one
   `--import`. Render 1920x1080, 32 px/m, tilt 70 (06b's reel was 1280x720: fix that).
2. Windows in this order: s29a, s20, s08, s32, s42, s51, s58, s29b (same seeds and `--from` ticks as
   06b). Crop sheet per window, the same six frames 06b used. READ every sheet yourself and fill
   `evidence/n32/ghost/10-jump-readable.md`: window | readable before (06b) | readable now | why
   (what on the frame tells the viewer the lock jumped). Be strict: "readable" = a viewer who never
   saw the code can point at the frame where the lock moved and at the new target. Commit by 04:30.
3. Masters `C:\Users\kazda\kiro\gtai-masters\n32\ghost\`: `k2-kerf-relock-06b-vs-10-32ppm.mp4`
   (hstack 06b | now for s29a then s20, 15-40 s, check with ffprobe; the 06b side is 1280x720,
   scale both to 960x540 per side or pad: say which), `k2-kerf-relock-reel-10-32ppm.mp4` (all
   windows, 1920x1080, 15-40 s), one 64 px/m still of s29a near the cut. Append valid entries to
   that folder's `frames.json` (keep its existing entries; best first).
4. If a claw-range window is still NOT readable, write why from the frame (what hides it) in the
   table; do not change product code in this call (a NEED for call 10c with the one value to change).
5. If time before 04:40: `node tools/mutate/mutate.mjs --file=project/features/souls/kerf_redirect_mark.gd
   --max=8 --tests=test_kerf_redirect_mark` (outside the Godot lock windows of your films, it runs
   Godot itself: take the lane lock for it as tag 10b and give it a 12 min budget); quote the score.

Lane lock `build/n32/godot.lock` is SHARED with call 05 (Tonnage measure) running at the same time:
exclusive create "10b <pid>", poll 20 s while another tag holds it, delete after EACH Godot run
(never hold it across a batch of more than one take), never delete a lock that is not yours.
`export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ghost`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
Godot only through runGodot (`tools/dev/run.mjs`, the film tools). Windowed only `--position 0,1440`.
Free only your own PIDs. Remove `build/n32/wt10-head` (`git worktree remove --force`) at the end.

Allowlist: `evidence/n32/ghost/10-*`, `evidence/n32/ghost/10b-*`, `evidence/n32/ghost/10-sheets/**`,
`build/n32/wt10-*`, `build/n32/s10/**`, the masters folder. Any other path: stop, write a NEED in your
report. Forbidden: other lanes' files, product code, data tables. Commit per path
`git commit -m "..." -- <paths>`, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
No stash, add -A/./-u, amend, rebase, reset --hard, --no-verify (hook ~12 min; if it fails on
`kill_reel_*.break.test.mjs`, one Godot `--import` then commit again). Fix lint/format findings in your
own edit and go on. Report `evidence/n32/ghost/10b-report.md` (files, commits, commands run with last
lines, the table, what you could not do), commit it, then END.

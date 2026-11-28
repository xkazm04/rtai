# Brief b42b (foes n33): let play takes run at the base rev, then make the b42 owner films

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. **Hard stop 06:42 wall clock (check `date`): report and END.** Part A committed by 06:05.

## A. The fix (`tools/gauntlet/rev_tree.mjs`, ~10 min)

A previous call (b42) failed: `tools/gauntlet/play_takes.mjs` runs `res://dev/foes_n31/play_take.tscn` in a temp worktree
at `rev:e4927ff3c`; `inRevTreeAsync` copies only `project/dev/foes_n31` in, but `play_take.gd` now names `SwingLog` and
`DodgePilot` from `project/dev/foes_n33/` (`swing_log.gd`, `dodge_pilot.gd`), absent at the base, so the scout fails to
parse. Fix: `inRevTreeAsync` also copies the probe's foes_n33 dependencies (exactly `swing_log.gd`, `dodge_pilot.gd` and
their `.uid`; an exported constant list, not the whole dir, since other foes_n33 scripts may not parse at the base).
First confirm those two scripts only use classes that exist at `e4927ff3c` (`git show e4927ff3c:<path>` / grep their class
names there); if one does not, say which and stop. Add or extend a `node --test` case (`tools/gauntlet/play_takes.test.mjs`
or a new `tools/gauntlet/rev_tree.test.mjs`) that pins the list. Run `node --test tools/gauntlet/play_takes.test.mjs`
(and your new file). Then check the scene parses in a base tree: the take's scout is enough (step B). Commit A
(pathspec; message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`).

## B. The films: execute `evidence/briefs/b42-owner-film-six.md` steps 1-7

Right side `rev:fcc29e720` (the six-signature default). Shield take: seed 3 wave 9 was b42's pick (seed 3 reaches wave 9
at base and 10 in the six-signature runs); confirm a shield robot plus a contractor or gunner spawn in wave 9 from the
result/track files before filming, else pick another wave >= 9. Shield take first, its md section committed by 06:25;
rocket take after only if it fits. b42's rules apply (raw .avi deleted, frames.json at most 15 rows, read frames yourself,
never fake a frame).

## Rules

Pathspec commits only; a new file `git add -- <path>` only. No stash, amend, rebase, `add -A/./-u`, `add -N`, reset, push.
Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot of yours at a
time (an Astra builder runs one more in this tree: it writes `evidence/n33/foes/item5/final/**`, `tools/gauntlet/kind_ratio*`
and maybe `evidence/n33/foes/item1/sig_pair/**`; never stage those). If `git commit` waits on `index.lock`, wait and
retry; never delete it. Free only a PID you started.

Owned files: `tools/gauntlet/rev_tree.mjs`, `tools/gauntlet/play_takes.test.mjs` or a new `tools/gauntlet/rev_tree.test.mjs`,
plus b42's owned list (`evidence/n33/foes/item1/final/**`, `evidence/n31/foes/takes/final_*`,
`C:/Users/kazda/kiro/gtai-masters/n33/foes/final_*` + `frames.json` + files of rows you drop), `build/**`. Anything else:
stop and report a NEED.

Report: commits, the fix + test run, seed/waves/ticks, ffprobe lines, what you saw per side, what you could not do. END.

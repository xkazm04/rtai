# n32 ghost call 07d: Dent's shove, before | HEAD at the same tick in play (evidence only)

Worktree `C:\Users\kazda\kiro\gtai-wt\n25-yard` (branch `n32-ghost`). Launch 05:12. Commit by 06:00,
hard stop 06:08 (report and END). The lane's final gate needs the Godot lock from 06:15: release it,
remove your temp tree, END by 06:08 whatever state. NO product edits (no project/, docs/, tools/).

Why: item 3 (Dent opens a path) has no same-tick before|after play take. Call 07b
(`evidence/n32/ghost/07b-*`, scratch `build/n32/s07b/`) found that seed 2's gauntlet runs are identical
on before (`c81235e33`, the old shove) and HEAD up to tick 4957 (a Dent deploy: 1 hit, 0 kills in
both), so that deploy is the only same-tick pair. Call 07c (`evidence/n32/ghost/07c-report.md`,
`build/n32/s07c/`) made the crop recipe (ffmpeg crop around Rivet, 0.5x around the ram) from 07b's raw
avis; read both reports first.

## Do
1. Render seed 2 `--from=4837`, 420 frames, 1920x1080, `--fixed-fps 60`, d3d12, windowed `--position 0,1440`,
   scene `res://dev/ghost_n31/ghost_n31_take.tscn`, entry args exactly as `build/n32/s07b/film.sh`
   (`--seed=2 --bot=average --pick=greedy --controls=wheel --waves=6 --pick-view --form=dent --fit=relaxed --from=4837 --deploys=<abs>.json`)
   on BOTH: HEAD = this worktree's `project/`; before = a tree of `c81235e33`.
   - Godot ONLY through runGodot: `node tools/dev/run.mjs` (see `AGENTS.md`) or a node script under
     `build/n32/s07d/` importing `runGodot` from `tools/lib/godot.mjs`. 07b's raw `"$GODOT_BIN"` broke the rule.
   - The before tree: first try the film snapshot the kit already makes (`tools/film/film.mjs --rev=`
     uses `%TEMP%/gtai-film-<sha>`; read how `tools/film/compare.mjs` / its lib builds it and whether you
     can call that builder for `c81235e33`). If not usable in 10 min, `git worktree add --detach
     build/n32/wt07d-before c81235e33` with `git sparse-checkout set --cone project` (call 10b did this,
     see `evidence/n32/ghost/10b-report.md` "Commands": the full checkout of evidence/ took 30 min),
     native DLLs from this worktree's `project/native/bin/` and the git-ignored `project/override.cfg`
     (10b took it from `build/prologue-film/override.cfg`), one `--import`.
   - HEAD first (no tree to build), so at least one side exists if time runs out.
2. Check both `.json` deploy logs hold the Dent deploy at tick 4957 (same tick, same hits/kills on both:
   1 hit, 0 kills). Note any divergence before 4957.
3. Crop with 07c's recipe, hstack before | HEAD with a label, 15-25 s total (real speed + 0.5x around the
   ram), 1920x1080 or 1920x(any) with both halves the same scale, to
   `C:\Users\kazda\kiro\gtai-masters\n32\ghost\k3-dent-shove-same-tick-32ppm.mp4`; ffprobe it. A 3x2
   contact sheet (ram -10, +10, +30, +60, +90 ticks, before row over HEAD row) to
   `evidence/n32/ghost/07d-sheet-4957.png`. READ the sheet with the image reader: where does the shoved
   machine end on each side relative to the ram line (in px at 32 px/m -> m)? does Rivet's path along
   the ram stay clear on HEAD and not on before? Write it in `evidence/n32/ghost/07d-read.md`.
4. One entry at the front of that folder's `frames.json` (`file,title,ppm:32,before:"c81235e33",note`), valid JSON.
5. Remove the temp tree if you made one (`git worktree remove --force`; never touch another lane's or
   another tool's temp dir).

## Rules
`export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ghost`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
Lane Godot lock `build/n32/godot.lock` SHARED with call 10d (Kerf films): exclusive create
"07d <pid>" around each Godot run, poll 20 s while another tag holds it, delete yours after, never
delete one not yours. One Godot at a time. `mem-budget: waiting` = machine full: wait, note minutes.
Allowlist: `evidence/n32/ghost/07d-*`, `build/n32/s07d/**`, `build/n32/wt07d-*`, the masters file and
frames.json. Any other path: stop, NEED in the report. Other lanes' worktrees are forbidden. Commit per
path (`git add -- <new>`, `git commit -m "n32 ghost 07d: ..." -- <paths>`), message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Never stage JOURNAL.md / REPORT.md or
another call's files (10d writes `evidence/n32/ghost/10d-*`, `10-jump-readable.md`). No stash,
add -A/./-u, amend, rebase, reset --hard, --no-verify. Report `evidence/n32/ghost/07d-report.md`,
commit, END.

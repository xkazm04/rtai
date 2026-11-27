# n33 fight 03i: a shot cop stays readable on the hit frames at 32 px/m (item 3)

You are a builder in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first.
**Unattended run: never ask a question, never wait for approval; decide and go on.** Hard stop: **55 minutes**
from your start: report and END. **Cause written by minute 15, fix + look committed by minute 40.**
Never amend, rebase, push, stash, `reset --hard`, `git add -A/./-u`, `git commit -a`; never skip the hook
(up to 12 min here: commit with a pathspec in the background, log `build/n33/03i/commit.log`, poll it).

## Where: your own worktree
`git -C C:/Users/kazda/kiro/gtai-wt/n23-street worktree add -b n33-fight-03i C:/Users/kazda/kiro/gtai-wt/n33f-03i n33-fight`,
`node tools/dev/wt_init.mjs C:/Users/kazda/kiro/gtai-wt/n33f-03i --donor=C:/Users/kazda/kiro/gtai-wt/n23-street`
(copy `project/.godot` if needed), one `--import`. Commit there. Never touch `n23-street`'s tree.

## The complaint (director's look, `evidence/n33-fight/03-matrix/after-03g/gauntlet_32.png` and the strips)
At 32 px/m, tilt 70, a cop shot by the pistol turns into a **dark smudge for the first ~2 frames** of the hit
(+0, +2): the figure's shape is lost exactly when the player wants to see "I hit him". At 64 px/m it reads.
Candidates (unverified, read the code first, state the cause before any fix):
- `InkHit` (`project/features/combat/hit_feel/ink_hit.gd` + `ink_line.gdshader`): presses the card's ink line by
  `ink_edge_px` (`project/data/tables/hit_feel.json` classes: light 1, medium 1.5, heavy 2, blast 2.5) in SCREEN px,
  not scaled by px/m: at 32 px/m a 46 px figure gets the same extra line as a 92 px one, plus a wobble.
- the hit flash tint (`HitFeel.flash`, `flash_ticks` light 4 ... blast 10), if a view darkens rather than lightens;
- the hit cell itself (03g redrew the patrol cop's hit sheets) or a blood/wound overlay.

## Goal and bars
1. **Measure the complaint first**: the struck cop's figure at 32 px/m on hit ticks +0, +1, +2, +4 vs the tick before:
   mean luminance of its body pixels and the share of its silhouette pixels that are near-black (luma < 0.15), for
   pistol on patrol_cop and riot_cop (the matrix harness `project/dev/fight_n33/matrix/**` +
   `tools/fight_n33/react_matrix.mjs --ppm=32 --weapons=pistol --kinds=patrol_cop,riot_cop`, read
   `tools/fight_n33/README.md`; or a harness of your own under `project/dev/fight_n33/flash/**`). Toggle each
   candidate (`--feel=off` exists for InkHit) to attribute the darkening. Write the cause with numbers in
   `evidence/n33-fight/03-matrix/03i-cause.md`.
2. **Fix by the cause** (your call, `DECISION` line in `03i-cause.md` and one line appended to `docs/decisions.md`):
   e.g. scale `ink_edge_px` by px/m / 64 (so 64 px/m keeps today's look), or a light rim instead of a dark press
   for light/medium classes. Colour law: red is blood only, cops blue; a flash is white/cream, never red.
   Bar: at 32 px/m the near-black share on +0..+2 at most 1.3x the stand frame's, the silhouette still separable;
   at 64 px/m the hit still reads (a visible line press or flash on +0).
3. **LOOK before commit**: a before|after strip at 32 and 64 px/m (ticks -1, +0, +1, +2, +4), both cops, to
   `evidence/n33-fight/03-matrix/03i/look_03i.png`; Read it yourself; one sentence on what a player sees.
4. **Take in play**: `node tools/fight_n33/gauntlet_take.mjs` (wave 1 with the pistol, seed 1, 32 px/m, 15-25 s),
   base (`--rev` of `n33-fight` before your fix: render it from a temp worktree at that commit, remove it after)
   beside yours, side by side 1920x1080 (`tools/film/compare.mjs` if it fits, or ffmpeg hstack) to
   `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/hit_flash_32_before_after.mp4`; `ffprobe` its duration.
   Delete raw .avi after encoding.
5. Tests: a unit test pinning the fix (e.g. the ink level at 32 vs 64 px/m), `node tools/tests/run_unit.mjs --changed`
   green, lint clean (fix lint and format findings in your own edit and go on). Then
   `node tools/mutate/mutate.mjs --file=<your main changed file> --max=20 --tests=<your test basenames>`; quote it.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` before every
Godot run. ONE Godot process at a time, through the repo tools; close what you start (by PID); never kill by name.
`mem-budget: waiting` = the machine is full, wait. Windowed runs at `--position 0,1440`. No mutate while a take runs.

## Owned files (allowlist)
`project/features/combat/hit_feel/ink_hit.gd`, `ink_line.gdshader`, `hit_feel.gd`, `hit_link.gd`,
`project/data/tables/hit_feel.json` (classes' visual fields only, keep its schema valid),
`project/features/combat/react/**`, `project/dev/fight_n33/**`, `tools/fight_n33/**`,
`project/tests/unit/test_ink_hit*.gd`, `test_hit_feel*.gd` (+ new `.uid`), `evidence/n33-fight/03-matrix/03i*`,
`evidence/n33-fight/03-matrix/03i/**`, `build/n33/03i/**`, `docs/decisions.md` (append one line),
`tools/debt/baseline.json` (through the debt tool only). Forbidden: `features/combat/ai/**`, `squad/**`,
`enemies.json`, any alive enemy cell, `features/souls/**`, `boot/prologue/**`, `rivet_motion.json`.
Any other path: stop and report a NEED. A digest move (reaction digest `1400046892`, replays): say which and why.

## Report
Branch, commits, the cause with numbers, the fix, before/after numbers, look sentence + still path, film path +
duration, tests, mutate score, what is left. END.

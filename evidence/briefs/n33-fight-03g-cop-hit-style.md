# n33 fight 03g: the patrol cop's hit cells drawn like the living cop (item 3, art)

You are a builder (art direction + import) in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first.
**Unattended run: never ask a question, never wait for approval; decide and go on.** Hard stop: **60 minutes** from
your start: report and END. **First sheet in the game and looked at by minute 35, committed by minute 50.**
Never amend, rebase, push, stash, `reset --hard`, `git add -A/./-u`, `git commit -a`; never skip the hook.

## Step 0: your own worktree
`git -C C:/Users/kazda/kiro/gtai-wt/n23-street worktree add -b n33-fight-03g C:/Users/kazda/kiro/gtai-wt/n33f-03g n33-fight`,
`node tools/dev/wt_init.mjs C:/Users/kazda/kiro/gtai-wt/n33f-03g --donor=C:/Users/kazda/kiro/gtai-wt/n23-street`
(copy `project/.godot` if needed), one `--import`. Before sheets of LFS art come from `tools/film/blob.mjs` or the
worktree file, never `git show` (it writes the LFS pointer).

## The fault (director's look, `n23-street/evidence/n33-fight/03-matrix/after-03e/cells/gloria_patrol_cop.png`)
The height pop is fixed (03e). A STYLE pop remains: in the hit frames (+0..+6 ticks) the patrol cop is drawn from the
hit sheets `project/features/characters/art/view/p70/cop_patrol_shoulder_hit.png` (flinch) and
`cop_patrol_gut_hit.png` (stagger), wired in `street_walker_hit.gd:33-35` (`SITE_GRIDS`), and also `cop_patrol_hit.png`
(`GRIDS`). Those show a thin, small-headed figure in a finer line; the living cop around them (`cop_patrol_card.png`,
`cop_patrol_armed_walk.png`, the foes lane's p70 redraw, READ ONLY) is chunky, big-headed, heavier ink. A player sees
the cop switch drawings on every hit.

## Goal and bars
1. Measure first (minute 0-10): on one 64 px/m matrix capture of pistol and gloria on patrol_cop
   (`project/dev/fight_n33/matrix/**`, see its README / driver flags; capture only those two cells), per frame: head
   width px, shoulder width px, mean ink line width px, for stand and hit frames. That ratio table is the bar's base.
2. Redraw the hit sheets with Codex image generation through `C:\Users\kazda\kiro\gtai-art\gen.mjs` (read its header:
   `node gen.mjs <roundDir>` with `<roundDir>/jobs.json`); round dir `C:\Users\kazda\kiro\gtai-art\fight-n33\03g\`.
   An EDIT of the shipped hit sheet, with the living cop sheet as the style reference, **one row (one facing) per
   job**, same grid, same cell size, same pose (the shoulder clutch, the gut fold), same anchor (feet at the same pixel);
   cops blue, red only for blood, no new colours. Start with `cop_patrol_shoulder_hit.png` (the most seen), then
   `cop_patrol_gut_hit.png`, then `cop_patrol_hit.png` if time remains. Known fault: a job can stall copying to `./out`
   after the image exists under `~/.codex/generated_images/`: copy it by hand at once. At most **15 images** this call;
   count them, and append each to `steam/ai-provenance/2026-11.jsonl` (one line each, the existing line format).
   If the image tool answers with a usage limit: write `BLOCKED images`, report and END.
3. Assemble the sheet (keep grid and alpha; a script under `tools/melee/` is fine if needed), `--import`, then
   **LOOK at a 64 px/m capture in the game before commit**: bar head width and shoulder width in hit frames within
   +-10 % of the stand frame, line weight visibly matching, feet not jumping (feet y within 2 px between stand and hit).
   Also one 32 px/m frame from the gauntlet (`res://dev/gauntlet/gauntlet.tscn -- --pick-view`). Say in one sentence
   what a player sees when he shoots a cop now. Save before|after strips to `evidence/n33-fight/03-matrix/after-03g/`.
4. `node tools/tests/run_unit.mjs --changed` green, `node tools/lint/lint.mjs` clean (fix lint and format findings in
   your own edit and go on). Commit art + `.import` + evidence on `n33-fight-03g` with a pathspec, background, log
   `build/n33/03g/commit.log`, polled. A `DECISION` line in `evidence/n33-fight/03-matrix/after-03g/notes.md` (not
   docs/decisions.md). Write `IMAGES <n>` in your report.

## Machine law
- Before every Godot run: `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
  `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. Godot only
  through the repo tools, ONE Godot process at a time, close what you start (by PID, never by name). Windowed:
  `--position 0,1440`. `mem-budget: waiting` = machine full, wait.

## Owned files (allowlist)
`project/features/characters/art/view/p70/cop_patrol_{shoulder_hit,gut_hit,hit}.png` (+`.import`), the round dir
above, `steam/ai-provenance/2026-11.jsonl` (append only), `evidence/n33-fight/03-matrix/after-03g/**`,
`build/n33/03g/**`, a helper script under `tools/melee/`. Forbidden: every alive sheet (`*_card.png`, `*_walk*.png`,
`*_armed_walk.png`, pose cells: the foes lane's), any `.gd` except reading, `project/features/combat/**`,
other worktrees, `n23-street`. Other path: stop, `NEED`.

## Report
Branch, commits, IMAGES n, the ratio table before|after, look sentence + still paths, what is left. END.

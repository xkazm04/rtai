# n33 fight 03n: the SWAT's hit sheet drawn like the living SWAT (item 3, art, GENERATION ONLY)

You are an art builder for the RTAI game (Godot 4.7, internal id `gtai`). Read
`C:/Users/kazda/kiro/gtai-wt/n23-street/AGENTS.md` first. **Unattended run: never ask a question, never wait for
approval; decide and go on.** Hard stop **21:38 wall clock**: write the state file and report, END.
**This call runs NO Godot and makes NO commit in any repo** (the lane's two Godot slots are taken). It generates,
assembles and judges by eye from the image files; the next call imports and looks in game.

## The fault (director's look, `C:/Users/kazda/kiro/gtai-wt/n23-street/evidence/n33-fight/03-matrix/after-03h/cells/pistol_swat.png`)
Frames 1-3 of the top strip (hit +0..+6 ticks) draw the SWAT from `project/features/characters/art/view/p70/swat_hit.png`
(1720x256, wired in `street_walker_hit.gd` `GRIDS` "cop/head_swat"): a thin, small-headed figure in a fine line.
Frames 4-5 (alive again) are the living SWAT (`swat_head_card.png`, `swat_armed_walk.png`, `swat_planted8_armed_walk.png`:
READ ONLY, the foes lane's): chunky, big helmet, heavy ink. A player sees the SWAT switch drawings on every hit.
The same fault on the patrol cop was fixed in 03g by Codex edits: study that round first:
`C:/Users/kazda/kiro/gtai-art/fight-n33/03g/` (`jobs.json`, `refs/`, `pack.py`, `rear.py`, `packed/`) and its notes
`C:/Users/kazda/kiro/gtai-wt/n23-street/evidence/n33-fight/03-matrix/after-03g/notes.md`. Reuse its method and scripts.

## Do
1. Read `swat_hit.png` (from `C:/Users/kazda/kiro/gtai-wt/n23-street/project/...`; it is the real file, not an LFS
   pointer: check the size) and work out its grid (cells, facings/rows, the pose per cell) and the foot anchor per
   cell. Write it in the state file.
2. Generate with Codex through `C:/Users/kazda/kiro/gtai-art/gen.mjs` (read its header), round dir
   `C:/Users/kazda/kiro/gtai-art/fight-n33/03n/`: an EDIT of the shipped hit sheet's row/cells with the living SWAT
   sheet as the style reference, **one row (one facing or one pose group) per job**, same cell size, same pose (the
   thrown-back hit), same foot pixel; SWAT dark navy/blue as the living sheet, red only for blood, no new colours.
   Known fault: a job can stall on the copy to `./out` after the image exists under `~/.codex/generated_images/`:
   copy it by hand at once instead of waiting for the 900 s timeout. At most **12 images**; count them. Append each to
   `C:/Users/kazda/kiro/gtai-wt/n23-street/steam/ai-provenance/2026-11.jsonl`? NO: write the provenance lines into
   `03n/provenance.jsonl` in the round dir (same format as the 03g lines in that file); the next call appends them.
   Usage limit from the image tool: write `BLOCKED images` in the state file, report and END.
3. Assemble the new sheet at the shipped size and grid into `03n/packed/swat_hit.png` (keep alpha). Compose a
   comparison PNG `03n/compare.png`: per row, shipped hit cell | new hit cell | the living SWAT cell of that facing,
   at 1:1 and 2x; Read it yourself. Bars by measurement on the cells (a small Python script in the round dir is
   fine): helmet width and shoulder width of the new hit cells within +-10 % of the living cell of the same facing;
   foot y within 2 px of the shipped hit cell; ink line weight visibly matching. Table in the state file.
4. State file `03n/state.md`: grid, jobs done, IMAGES n, the bar table, which rows pass, what the import call must do
   (copy `packed/swat_hit.png` over the repo file, `--import`, 64 px/m matrix capture `pistol` x `swat` with
   `tools/fight_n33/react_matrix.mjs`, look, commit with `.import` + provenance lines).

## Allowed paths
`C:/Users/kazda/kiro/gtai-art/fight-n33/03n/**` only (write). Read anything. No edits in any git worktree.

## Report: IMAGES n, the bar table, compare.png path, rows passing, what is left. END.

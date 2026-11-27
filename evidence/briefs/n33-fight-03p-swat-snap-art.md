# n33 fight 03p: the SWAT's pistol death drawn as the same man (item 3, art, GENERATION ONLY)

You are an art builder for the RTAI game (Godot 4.7, internal id `gtai`). Read
`C:/Users/kazda/kiro/gtai-wt/n23-street/AGENTS.md` first. **Unattended run: never ask a question, never wait for
approval; decide and go on.** Hard stop **23:50 wall clock**: write the state file and report, END.
**This call runs NO Godot and makes NO commit in any repo.** It generates, assembles and judges from the image files;
the next call imports and looks in game.

## The fault (cause: `C:/Users/kazda/kiro/gtai-wt/n23-street/evidence/n33-fight/03-matrix/03o-cause.md`)
A pistol kill on a SWAT plays `project/features/characters/art/view/p70/swat_pistol_snap.png` (5 facings x 4 rows,
806x482 per cell per the cause file: verify) through `signature_kills.json` `pistol_snap` `cop/head_swat`. That sheet
draws a DIFFERENT man: bare-headed, brown hair, light blue clothes, grey vest, the helmet already off from frame 0.
The living SWAT (and his new hit sheet `swat_hit.png`, 03n) is steel-blue helmet, dark navy/blue uniform, plate
carrier, heavy ink. Look: `C:/Users/kazda/kiro/gtai-wt/n23-street/evidence/n33-fight/03-matrix/03n/pistol_swat_64.png`
(bottom strip). Rule: the same man from hit to rest. The helmet may fly off on the snap only if the head under it is
drawn as his (short dark hair, same face) in every later frame; or keep the helmet on: your call by what reads; write it.

## Method: study and reuse the 03n round (`C:/Users/kazda/kiro/gtai-art/fight-n33/03n/`: `state.md`, `jobs.json`,
`pack.py`, the feet anchor method, `compare.png`) and 03g (`../03g/`).
1. Work out the snap sheet's grid, the pose per cell and the foot/body anchor per cell (the lying rows: the body's
   lowest point and its centre). Write it in `03p/state.md`.
2. Codex EDITS through `C:/Users/kazda/kiro/gtai-art/gen.mjs`, round dir `C:/Users/kazda/kiro/gtai-art/fight-n33/03p/`:
   one facing column (its 4 frames) per job, or one row per job if that holds better: your call. Refs: the shipped
   snap cells (EDIT target: keep pose, framing, cell size, feet), `03n/packed/swat_hit.png` (his hit look),
   `swat_head_card.png`, `swat_planted8_armed_walk.png` (read only: the living look), `swat_long_fall.png`. Red only
   for blood; no new colours; no gun unless the shipped cell holds one. Known fault: a job can stall on the copy to
   `./out` after the image exists under `~/.codex/generated_images/`: copy it by hand at once. At most **12 images**;
   count them. Provenance lines into `03p/provenance.jsonl` (03n format). Usage limit: `BLOCKED images` in the state
   file, report, END.
3. Pack at the shipped size and grid into `03p/packed/swat_pistol_snap.png` (alpha kept, every cell's anchor within
   2 px of the shipped one). `03p/compare.png`: per facing, shipped column | new column | the living SWAT cell, 1:1;
   Read it yourself. Bars (measure with a small script): helmet (or head) and shoulder width within +-10 % of the
   living cell of the same facing on the standing frames; the uniform's mean colour within the living sheet's
   (blue/navy, not light blue/grey); ink weight visibly matching; the same hair/face in every frame of a column.
4. `03p/state.md`: grid, jobs, IMAGES n, the bar table, which columns pass, the import steps (copy over the repo file,
   `--import`, `react_matrix.mjs --weapons=pistol --kinds=swat --ppm=64` capture, look, commit png + `.import` +
   provenance).

## Allowed paths: `C:/Users/kazda/kiro/gtai-art/fight-n33/03p/**` only (write). Read anything. No edits in any git worktree.

## Report: IMAGES n, the bar table, compare.png path, columns passing, the helmet decision, what is left. END.

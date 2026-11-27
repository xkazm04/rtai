# n33 fight 03s: score the reaction matrix's BEFORE sheet (item 3), by eye, no Godot

You are a scorer in the RTAI game repo (Godot 4.7). **Unattended: never ask, decide and go on.** Hard stop
**45 minutes** from your start: commit what you have and END. No Godot, no builds: you only look at PNGs and write JSON.

## What
`evidence/n33-fight/03-matrix/before/cells/<weapon>_<kind>.png` (140 cells, 960x384, 64 px/m, base build). Each
cell has two strips of 5 frames: TOP = a non-lethal hit (frames from the hit on), BOTTOM = the killing hit (to rest).
Numbers per cell (knockback m, stagger ticks, block, metal spray, death style, settle) are in `before/table.md` and
`before/cells.json`: use them to check what you see, but score what is DRAWN. Rivet may stand in the frame; score
the victim only. If the victim is cut off so you cannot judge, write `null` and note "crop".

## Rubric (0-3 each; the owner's complaint: "melee visible smashing through enemies and nothing happened",
"some detailed and well thought, some on surface done without care")
- **hit** (the contact frame(s)): 0 nothing visible on the victim; 1 visible but the figure is lost or wrong
  (e.g. the whole figure turns into a black/white posterised smudge, the mark floats off the body, red blood on a
  robot); 2 a clear mark at the contact with the figure still readable; 3 clear AND material-right (blood on
  humans; sparks/dent/white flash on metal; a block spark on a shield) AND weapon-specific.
- **reaction** (top strip after contact): 0 nothing moves; 1 tiny, a pose pop/drawing switch, or wrong direction;
  2 a readable flinch/stagger/shove along the hit; 3 strong, weighted by the weapon (heavy > light), along the hit,
  with a clean return.
- **death** (bottom strip): 0 no death drawn / the body pops away; 1 a generic or cut death (one frame, slides,
  pieces float); 2 a readable fall or collapse that settles; 3 a death that says which weapon killed it at a glance
  (cut halves, shredded, burnt, shut down with arcs) and settles.
Calibration by the director: `pistol_robot_thug` = hit 1 (frame 2 is a black posterised smudge, figure lost),
reaction 1 (the next frames switch to a different, bigger drawing), death 2 (falls into a settled heap of parts);
`claw_patrol_cop` = hit 3, reaction 2, death 3.

## Output
1. Fill `evidence/n33-fight/03-matrix/scores_before.json` (same keys, `{"hit","reaction","death"}` ints or null).
2. `evidence/n33-fight/03-matrix/scores_before_notes.md`: one line per cell, `weapon/kind h r d: <= 15 words why`,
   then a summary: mean per weapon, mean per kind, the 15 worst cells (lowest sum), and the patterns you see
   (e.g. "every light gun on a robot: smudge on hit").
3. Recompose: `python tools/fight_n33/react_matrix_sheet.py evidence/n33-fight/03-matrix/before evidence/n33-fight/03-matrix/scores_before.json`.
4. Commit in `C:/Users/kazda/kiro/gtai-wt/n23-street` (branch `n33-fight`; another builder commits there too):
   `git add <your paths>` then `git commit -m "n33 fight 03s: score the before reaction matrix" -- <your paths>`
   (your paths: the two files above + whatever the sheet script rewrote under `before/`, check `git status --short`).
   The hook may take up to 12 min; if `index.lock` exists, wait 30 s and retry. Never amend/stash/reset/`add -A`.
Allowlist: only those paths. Never stage `JOURNAL.md`, `REPORT.md`, `evidence/briefs/**`.

## Report: the per-weapon and per-kind means, the 15 worst cells, the patterns, the commit. END.

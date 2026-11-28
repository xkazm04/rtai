# n33 fight 02g-b: redraw the two lengthened katana cells with a clean blade (item 2, art, GENERATION ONLY)

You are an art builder for the RTAI game. Read `C:/Users/kazda/kiro/gtai-wt/n23-street/AGENTS.md` and the round state
`C:/Users/kazda/kiro/gtai-art/fight-n33/02g/state.md` (02g-a: what was edited and why). **Unattended: never ask.**
Hard stop **00:05 wall clock** (check `date`): update the state file and report, END. **NO Godot, NO commit.** Write
only under `C:/Users/kazda/kiro/gtai-art/fight-n33/02g/` (put new work in `02g/b/`, keep 02g-a's files).

## Why
02g-a lengthened the blade of `rivet_eq_katana` c1 (facing 45, +34 px) and c3 (facing 315, +50 px) by stretching the
sheet's own pixels: in `02g/compare.png` both blades now have a serrated, stair-stepped edge: a saw, not a katana.
These are also his standing/guard cells at 45/315, on screen most of the time. The shortened cells (thrust c0/c2,
left_windup c0) are accepted as they are.

## Do
1. For c1 and c3 only: a Codex EDIT through `C:/Users/kazda/kiro/gtai-art/gen.mjs` with the SHIPPED cell
   (`02g/src/`) as the edit target and the instruction: keep Rivet, hands, hilt, pose, framing and every non-blade
   pixel; extend the katana blade along its own line to the 02g-a tip (`edits.json` new tip) with a smooth curved edge
   like the thrust cell's blade (give the thrust cell as the steel/line reference). One cell per job; at most **6
   images**; known stall: copy from `~/.codex/generated_images/` at once. Usage limit: `BLOCKED images`, report, END.
2. Fit the output back to the cell (same size, Rivet's pixels registered to the shipped cell within 1 px; if the model
   moved him, composite: shipped cell everywhere except the blade mask from the new image). Bars: non-blade diff < 1 %;
   new tip within 6 px of the 02g-a tip; the edge smooth (no stair-steps a viewer sees at 1:1).
3. Repack `02g/packed/` (the katana sheet with the new c1/c3; the other two sheets unchanged), `02g/b/compare.png`:
   shipped | 02g-a | 02g-b for both cells at 2x; Read it yourself. Provenance lines into `02g/provenance.jsonl`.
4. Update `02g/state.md` (which version of c1/c3 is packed, IMAGES n, bars).

## Report: IMAGES n, bars, compare path, look sentence. END.

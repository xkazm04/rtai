# n33 fight 02g-a: the katana's drawn blade as long as its cut in every facing (item 2, art, GENERATION ONLY)

You are an art builder for the RTAI game (Godot 4.7, internal id `gtai`). Read
`C:/Users/kazda/kiro/gtai-wt/n23-street/AGENTS.md`. **Unattended: never ask, decide and go on.** Hard stop **00:05
wall clock**: write the state file and report, END. **NO Godot, NO commit in any repo.** Write only under
`C:/Users/kazda/kiro/gtai-art/fight-n33/02g/`.

## The full goal is the brief `C:/Users/kazda/kiro/gtai-wt/n23-street/evidence/briefs/n33-fight-02g-katana-blade-art.md`
(read it: the per-facing numbers, the files, the bars). This call does its generation half only; the next call imports,
measures with `blade_volume.mjs` in game, looks and commits. The numbers live in
`C:/Users/kazda/kiro/gtai-wt/n33f-02c/evidence/n33-fight/02-reach/after-02e.md` (read only; also its json beside it).

## Do
1. From `rivet_res.gd` / `rivet_strike.gd` / `rivet_thrust.gd` / `rivet_swipe_tip.gd` (read in
   `C:/Users/kazda/kiro/gtai-wt/n33f-04b`, the branch that will carry it: it has the 04b wind-up), list which
   `rivet_eq_katana*.png` cells show in each of the 8 facings during a swing (wind-up, cut, follow, guard), each cell's
   drawn blade tip in cell pixels (the tip tables in `rivet_swipe_tip.gd`) and the cell's metres per pixel (from the
   card scale code), so you can turn "blade p95 reach X m, target ~2.7 m" into "this cell's blade must grow/shrink by
   N px". Table in `02g/state.md`. Only cells whose facing misses by > 10 % need an edit (after-02e: 0, 180 thrust
   cells too long; 135/225 left wind-up ~0.3 m over; 45, 90, 315 strike blades too short).
2. Edits: blade only. Shortening may be a careful pixel edit (erase the tip, redraw the point in the same ink/steel)
   by script; lengthening is a Codex edit through `C:/Users/kazda/kiro/gtai-art/gen.mjs` with the shipped cell as
   the EDIT target and an instruction to extend the blade only (one cell or one row per job), or a pixel edit that
   extends the blade along its own axis copying its own edge profile, your call per cell by what looks right. At most
   **12 images**; count them; known stall: copy from `~/.codex/generated_images/` at once. Provenance lines into
   `02g/provenance.jsonl` (the 03n format). Usage limit: `BLOCKED images`, go on with pixel edits.
3. Pack the edited sheets at the shipped size into `02g/packed/` (same file names). Bars on files: non-blade pixels
   changed < 1 % per cell (mask the blade by its own steel/edge colours); new tip within +-10 % of the target length per
   facing; line weight and colours identical. `02g/compare.png`: per edited cell shipped | new at 2x; Read it yourself.
4. `02g/state.md`: the cell table, edits done, IMAGES n, bars, the new tip coordinates for `rivet_swipe_tip.gd`, and the
   import steps for the next call (copy into `n33f-04b` or the lane head after the 04b merge, `--import`,
   `blade_volume.mjs --facings=0,45,90,135,180,225,270,315 --weapons=katana --label=n33-02g`, look strip, commit).

## Report: IMAGES n, the per-facing table (shipped px -> new px -> metres vs target), non-blade diff, compare.png, what is left. END.

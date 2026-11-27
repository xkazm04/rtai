# n33 fight 02g: the drawn katana is as long as its cut in every facing (item 2, art)

You are a builder in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first.
**Unattended run: never ask a question, never wait for approval; decide and go on.** Hard stop **70 minutes**: report
and END. **First edited sheet in game and looked at by +35, committed by +50.** Never amend/rebase/stash/reset/
`add -A`/`commit -a`; never skip the hook (commit with a pathspec in the background, log `build/n33/02g/commit.log`, poll).

## Where: worktree `C:/Users/kazda/kiro/gtai-wt/n33f-02c`, branch `n33-fight-02c`. Read `evidence/n33-fight/02-reach/after-02e.md`.

## Why (02e, measured, director-checked)
The swoosh now rides the drawn blade, so the drawn reach is the art's. Katana p95 reach off his ground point,
target = hit reach + body (in `after-02e.md`, about 2.7 m): facing 0 3.17 and 180 3.41 (the THRUST cells' tips
reach 3.1-3.3 m: too long), 135/225 2.98/2.99 (the LEFT WIND-UP cell, ~0.3 m over), 45 2.19, 90 2.44,
315 1.86 (strike blades too short). A player sees a sword whose length changes as he turns.

## Goal and bars
Edit the p70 katana cells (`project/features/characters/art/view/p70/rivet_eq_katana*.png`, the files the game reads:
confirm via `rivet_res.gd` / `rivet_swipe_tip.gd` first) so the drawn blade length matches the target: ONLY the blade
gets longer or shorter; Rivet's body, hands, the hilt, line weight and colours stay identical (diff the non-blade
pixels: bar < 1 % changed). Method, your call per cell: Codex image edit with the shipped sheet as reference
(`C:/Users/kazda/kiro/gtai-art/gen.mjs`, one row or one cell per job, cap **12 images**, log each in
`steam/ai-provenance/2026-11.jsonl`; a job stalled after the image exists under `~/.codex/generated_images/`: copy it at
once), or a careful pixel edit of the blade alone (shortening = erase the tip and redraw the point; that is a blade
edit, allowed). Update the tip tables in `rivet_swipe_tip.gd` to the new tips.
Bar: `node tools/melee/blade_volume.mjs --facings=0,45,90,135,180,225,270,315 --weapons=katana --label=n33-02g`
then `node tools/melee/reach_table.mjs --labels=n33-02g`: katana >= 6/8 within +-10 %, no facing worse than 02e.
LOOK before commit: re-make the 02e look strip (`look_02g_katana.png`, 64 px/m) and a 32 px/m still; Read them;
the blade must look like the same sword in every facing. One sentence on what a player sees.
Tests `run_unit --select=test_rivet_swipe_reach,test_rivet_swipe_frame,test_rivet_blade_left,test_rivet_thrust,test_rivet_frames`
green; Godot `--import` before committing art (commit `.import` files with it). Fix lint and format findings in your own
edit and go on.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at a
time, through the repo tools; close what you start by PID; windows at `--position 0,1440`. `mem-budget: waiting` = wait.

## Allowlist: `project/features/characters/art/view/p70/rivet_eq_katana*.png` (+ `.import`),
`project/features/player/rivet_swipe_tip.gd`, the five tests above, `evidence/n33-fight/02-reach/**`,
`steam/ai-provenance/2026-11.jsonl` (append), `C:/Users/kazda/kiro/gtai-art/fight-n33/02g/**`, `build/n33/02g/**`.
Never the walk/run cells, never p55 (say if p55 needs the same), never another weapon. Other path: stop, NEED.

## Report: images used, per-facing reach before/after, non-blade diff %, look sentence + paths, tests, commits. END.

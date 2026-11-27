# n33 fight 03p-b: import the redrawn SWAT pistol death and look in game (item 3)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`), worktree `C:/Users/kazda/kiro/gtai-wt/n23-street`,
branch `n33-fight`. Read `AGENTS.md`. **Unattended: never ask, decide and go on.** Hard stop **35 minutes** from your
start: report and END. Commit by pathspec only (`git add <paths>` then `git commit -m "n33 fight 03p-b: ..." -- <paths>`;
hook up to 12 min, wait; `index.lock`: wait 30 s, retry; never END with a commit in the hook). Never amend/rebase/
stash/reset/`add -A`. Never stage `JOURNAL.md`, `REPORT.md`, `evidence/briefs/**`. Others may commit other paths here.

## Do (the round's state file lists the steps: `C:/Users/kazda/kiro/gtai-art/fight-n33/03p/state.md`)
1. Copy `C:/Users/kazda/kiro/gtai-art/fight-n33/03p/packed/swat_pistol_snap.png` over
   `project/features/characters/art/view/p70/swat_pistol_snap.png` (check it is a real PNG, not an LFS pointer, after).
   `"$GODOT_BIN" --headless --path project --import` once.
2. `node tools/fight_n33/react_matrix.mjs --label=03p --ppm=64 --weapons=pistol --kinds=swat --out=build/fight_n33/03p`
   and the same at `--ppm=32` (`--out=build/fight_n33/03p32`). Read both cells yourself. Bar: from the killing hit to
   rest the SWAT is ONE man (helmet in flight is his steel-blue one, the head under it short dark hair, black plate
   carrier, mid-blue uniform, no grey vest / brown hair in any frame); the hand-off at tick 8 to the flying helmet
   sprite (`swat_headgear_tumble.png`) does not pop (two helmets or a colour jump: describe what you see).
   Copy the two cell PNGs to `evidence/n33-fight/03-matrix/03p/` and write `03p.md` (what changed, the look sentence,
   the hand-off finding, the round's bar table copied from state.md).
3. `node tools/tests/run_unit.mjs --changed` green (SWAT height/sheet tests); lint clean (fix your own findings).
4. Commit: the png, its `.import` (only if it changed), `evidence/n33-fight/03-matrix/03p/**`, and append the 03p
   round's `provenance.jsonl` lines to `steam/ai-provenance/2026-11.jsonl` (append only, one line each).

## Owned: `project/features/characters/art/view/p70/swat_pistol_snap.png` (+ `.import`),
`steam/ai-provenance/2026-11.jsonl` (append), `evidence/n33-fight/03-matrix/03p/**`, `build/fight_n33/03p*/**`.
Anything else: stop, NEED.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at a
time, repo tools only; close what you start by PID.

## Report: commit, the look sentence at 64 and 32 px/m, the hand-off finding, tests. END.

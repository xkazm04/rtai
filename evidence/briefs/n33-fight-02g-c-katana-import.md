# n33 fight 02g-c: import the katana blade cells, one reach in every facing (item 2)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md` first.
**Unattended: never ask, decide and go on.** Hard stop **45 minutes** from your start: report and END. Commit each part
as its checks pass, the import by +25 (pathspec only: `git add <paths>` then `git commit -m "..." -- <paths>`; the hook
takes up to 12 min, wait; never END with a commit in the hook; never amend/rebase/stash/reset/`add -A`/`commit -a`; never
skip the hook; when the hook fails on `tools/film/kill_reel_*.break.test.mjs` run `--import` and commit again). Fix lint
and format findings in your own edit and go on. `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`;
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at a
time, repo tools only. `mem-budget: waiting` = wait. Kill only your own PIDs. Windowed runs `--position 0,1440`.

## Where
Worktree `C:/Users/kazda/kiro/gtai-wt/n33f-04e-before` (detached, free). First: `git switch -c n33-fight-02g n33-fight`
(the lane head), then `"$GODOT_BIN" --headless --path project --import` once. Never touch another worktree.

## What is ready (read all): `C:/Users/kazda/kiro/gtai-art/fight-n33/02g/state.md`
The art is DONE: `02g/packed/rivet_eq_katana.png` (c1, c3 Codex edits: a longer clean blade at 45/315),
`rivet_eq_katana_thrust.png` (c0, c2 shortened 38 px), `rivet_eq_katana_left_windup.png` (c0 shortened 20 px).
The director checked at 05:10: the three shipped files in `project/features/characters/art/view/p70/` still match
`02g/src/sha256.txt` (8af7be..., cd06bb..., 366a15...). The 02e reach was 3.17/2.19/2.44/2.98/3.41/2.99/2.73/1.86 m at
facings 0..315 against a target of 2.70 m (hit reach 2.25 + body 0.45), bar +-10 % = 2.43..2.97: katana 2/8 inside.

## Do (the state file's "Import steps", in this order)
1. Copy the three packed PNGs over the shipped ones (same names). Edit `project/features/player/rivet_swipe_tip.gd`
   TIPS: `rivet_eq_katana.png` 1: (354, 161), 3: (330, 92) (the 02g-b measured tips); `left_windup` {0: (261, 15)};
   `thrust` {0: (402, 184), 1: unchanged, 2: (76, 180)}. `--import`, commit PNGs + `.import` + the tip table.
2. Measure: `node tools/melee/blade_volume.mjs --facings=0,45,90,135,180,225,270,315 --weapons=katana --label=n33-02g`
   (read its header for the exact flags; it runs Godot through runGodot), then
   `node tools/melee/reach_table.mjs --labels=n33-02g` if it exists (else the table from blade_volume's json).
   **Bar: >= 6 of 8 facings within 2.43..2.97 m and no facing worse than 02e.** If 90 lands under 2.43 or the
   thrust_recover cells look longer than the thrust (the state file's risks), say so with numbers; a fix of those is
   `python C:/Users/kazda/kiro/gtai-art/fight-n33/02g/work/blade_warp.py` (read its EDITS), only if under +30 min.
3. Tests: `node tools/tests/run_unit.mjs --select=test_rivet_swipe_reach,test_rivet_swipe_frame,test_rivet_blade_left,test_rivet_thrust,test_rivet_frames`
   then `--changed`; a test that pins an old tip: update it to the new table (say which). `res://tests/load_all.gd` 0 failed.
4. LOOK before the evidence commit: a 64 px/m strip of a katana swing in facings 0, 45, 180, 315 and a 32 px/m still
   (the kit: `project/dev/fight_n33/**` or `tools/film/`; read `tools/README.md`). Read them yourself: one sword, the
   same length look in every facing, clean edge, no ghost. Put them in `evidence/n33-fight/02-reach/02g-c/`.
5. Take (if >= 12 min left; its BEFORE arm is simplest recorded in your worktree right after the first `--import` and BEFORE step 1: the tool stages a copy of the project, so the arm is the head build. Probe the seed first with a short run): `node tools/fight_n33/gauntlet_take.mjs --blade-primary` (read its header), seed 1,
   wave 1, `--frames` <= 2500, `--scratch=build/n33/02g-c/take-<arm>`, before = `n33-fight` head build (a temp copy, or
   the tool's `--rev` if it has one), after = yours, same ticks; side by side 1920x1080, halves 2x round Rivet, 15-25 s,
   to `C:/Users/kazda/kiro/gtai-masters/n33/fight/02-reach/katana_reach_before_after.mp4`; ffprobe; delete raw .avi.
6. Provenance: append one line per edited sheet to `steam/ai-provenance/2026-11.jsonl` (copy the shape of the lines
   already there; c1/c3 = Codex image edit, thrust/left_windup = script pixel edit, no model; the 02g state file has
   the job facts). Append only, one line at a time.
7. `evidence/n33-fight/02-reach/02g-c.md`: the 8-facing table before (02e) | after, bar met or not, the look sentence,
   the take path or "not made", and the line
   `DECISION fight n33 02g-c: katana blades redrawn so the drawn reach matches the hit reach in every facing (n/8 within +-10 %); hit reach unchanged.`
   (do NOT edit `docs/decisions.md`). COMMIT.

## Owned files (allowlist)
The three p70 katana PNGs (+ `.import`), `project/features/player/rivet_swipe_tip.gd`, the five tests named in 3,
`project/dev/fight_n33/**`, `tools/melee/**` (only if a tool needs a flag fixed), `steam/ai-provenance/2026-11.jsonl`
(append), `evidence/n33-fight/02-reach/02g-c*`, `build/n33/02g-c/**`, `C:/Users/kazda/kiro/gtai-art/fight-n33/02g/**`,
`C:/Users/kazda/kiro/gtai-masters/n33/fight/02-reach/**`.
Forbidden: `rivet_strips.gd`, `rivet_windup.gd`, `rivet_thrust.gd`, `rivet_swipe.gd` (another builder's), weapons.json
reach values, locomotion (`rivet_motion.json`, walk/run cells), `features/combat/ai/**`, `souls/**`, `boot/prologue/**`,
`docs/decisions.md`, JOURNAL/REPORT/briefs. Other path: stop, NEED in your report.

## Report: commits, the before|after 8-facing table, bar met?, strip/still paths + look sentence, tests, load_all, take
path + ffprobe or "not made", what is left. END.

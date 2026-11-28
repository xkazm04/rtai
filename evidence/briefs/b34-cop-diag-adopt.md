# Brief b34 (foes n33, item 3): adopt the redrawn SE/NE patrol walk columns, step them, prove it on delivered frames

Builder: Astra, lane `foes`, run n33 of RTAI (Godot 4, internal id `gtai`). Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`,
branch `n33-foes`. Read `AGENTS.md` and `STANDARDS.md` first (they bind you). **Wall-clock: commit part A by 40 minutes
after launch; at 65 minutes stop, commit what passes, write the report and END.**

Rules: pathspec commits only (`git commit -m "..." -- <paths>`), message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`;
never `--no-verify`, `core.hooksPath`, amend, rebase, stash, `add -A/./-u`, `commit -a`, reset, push. The pre-commit hook can
take ~10 minutes on this shared machine: wait for it. If it fails on `tools/film/kill_reel_*.break.test.mjs`, the class cache
is stale: run a Godot `--import` and commit again. Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes`
and `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; Godot only through repo
tools (runGodot), one of yours at a time (a sub-agent may hold the lane's other slot); windowed runs `--position 0,1440`;
free only PIDs you started, never kill by name. `mem-budget: waiting` = the machine is full: wait. Delete raw .avi after
encoding. Fix lint and format findings in your own edit and go on. Films write their window size on the command line, never
into `project/override.cfg`. Never `git show` an LFS png to get a "before" (it writes the pointer): use `tools/film/blob.mjs`
or a detached worktree.

## Why

Owner (n31 verdict): "Cops walking toward the camera: Glide (built) until the walk is redrawn". S/N are redrawn and step
(n32 `4349a6b6a`: `StreetPatrolPose.STEP_COLUMNS = [0, 4]`, `STEP_SHARE = 0.25`, contact on the stance point; n33 b20a3:
drawn boots <= 4 px a stance at 32 px/m, `evidence/n33/foes/item3/cop_sn_film.md`). The diagonals (sheet columns 1 = SE,
3 = NE; read the code to learn how SW/NW are drawn: mirrored columns or not) still glide at `GLIDE_SHARE` 1.0, and the
diagonals are what a player sees while cops close in. Tonight's art call b33 redrew both columns, one Codex edit per drawing
(`evidence/n33/foes/item3/b33_cop_diag_lever3.md`, contact sheets `b33_contact.png`, `b33_contact_ne.png`; the director read
both: real alternating steps, planted boots stay in their rings, same cop). Candidate:
`C:\Users\kazda\kiro\gtai-art\foes-n33\walk\lever3\cand_b33_sheet.png` (SHA-256
`53d523e26964930bb6cca946c2c1f9f17a6929bd0984fab979761f9c2683331b`; columns 0, 2, 4 byte-identical to shipped). Note from b33:
`measure.py`'s hip-split finder cannot read a diagonal step (a perfect plant reads 25 px); the bar is read on delivered frames.

## Part A (commit by 40 min): adopt + step

1. Copy the candidate over `project/features/characters/art/view/p70/cop_patrol_planted8_armed_walk.png` (LFS; keep its
   `.import`), Godot `--import`. Check whether a p55 copy of this sheet exists and is used; if it is, leave it (say so).
2. Regenerate `project/features/characters/street_patrol_anchors.gd` with its generator (`tools/art/cast_patrol_soles.py`,
   named in the file header; DO NOT hand-edit). Check that the rows of columns 0, 2, 4 come out unchanged.
3. Step the diagonals: `STEP_COLUMNS` gets 1 and 3 (read `street_patrol_pose.gd` and `street_cop_walk.gd` first: what
   STEP_COLUMNS does, how mirrored facings map to columns). Share: measure part B at `STEP_SHARE` 0.25 (S/N's value) and at
   0.0; ship the lower boot slide unless the head bob or the disc offset gets worse than S/N's (n32: head 3.5, disc 9.7 px at
   32 px/m). If S/N and the diagonals need different shares, add a per-column share (one const), do not move S/N's.
4. Checks: `node tools/godot/check.mjs` on changed .gd, `node tools/lint/lint.mjs`, `node tools/tests/run_unit.mjs --changed`,
   `node tools/gate/quick.mjs` if it exists. A test that pins the sheet hash or anchors: update it with the new SHA in the same
   commit. A look golden or replay digest that moves: a view change must not move a sim digest (stop and report if one does);
   look goldens that show the patrol cop may move: re-pin with a one-line `docs/decisions.md` entry (below).
5. Commit A: sheet + .import + anchors + pose const(s) + any re-pinned test.

## Part B: prove it on delivered frames, before beside after

6. Film: `tools/art/cast_sn_film.mjs` + `project/dev/cast/cast_foot_film.gd` take `down|up` only. Add the four diagonal
   directions (or at least SE-down and NE-up: the cop walking toward camera-right and away camera-right) to
   `cast_foot_film.gd` and the film tool, and extend `tools/art/cast_sn_bootslide.py` (or a sibling `cast_diag_bootslide.py`)
   so the stance and slide are read along the diagonal walk axis, with boots tracked per blob by continuity (not split at
   the hip x: a diagonal step crosses it). Read the drawn-boot slide at 64 px/m halved to 32 (b20a3 found a direct 32 px/m
   reading untrustworthy).
   **Bar: drawn support-boot slide <= 4 px a stance at 32 px/m, every stance, both diagonals**; head bob and disc offset no
   worse than S/N's. Base (glide) numbers measured the same way on the before take.
7. Before | after: before from a detached worktree at `e4927ff3c` (copy the film scene and tool in, per `cast_sn_film.mjs`'s
   header; DLLs as needed), after from HEAD; same ticks; 32 and 64 px/m; 1080p60, 15-40 s (ffprobe). To
   `C:\Users\kazda\kiro\gtai-masters\n33\foes\cop_diag_walk{32,64}_{left,right,side}.mp4` (side = left | right). Read 8
   consecutive frames of the 64 px/m after take yourself: no jitter between drawings (each drawing is a separate redraw), no
   popping size, boots planted. Write what you saw.
8. Evidence: `evidence/n33/foes/item3/cop_diag_film.md` (table before | after per stance, the share chosen, the frames read,
   one honest sentence on what a player sees when a cop closes in diagonally), one row at the top of
   `C:\Users\kazda\kiro\gtai-masters\n33\foes\frames.json` for the 32 px/m side clip. One line appended at the end of
   `docs/decisions.md`:
   `- [2026-11-28] DECISION foes n33 item 3: patrol walk SE/NE columns redrawn (b33 lever 3, one Codex edit per drawing), stepped at share <x>; drawn boot slide <before> -> <after> px a stance at 32 px/m; <any re-pin>.`
9. If time is left: `node tools/mutate/mutate.mjs --file=project/features/characters/street_patrol_pose.gd --lines=<changed> --max=20 --tests=<the pose tests>`
   and quote the score.

## Owned files

`project/features/characters/art/view/p70/cop_patrol_planted8_armed_walk.png` (+ `.import`),
`project/features/characters/street_patrol_anchors.gd`, `project/features/characters/street_patrol_pose.gd`,
`project/features/characters/street_cop_walk.gd`, tests that pin these (`project/tests/**` files naming them),
`project/dev/cast/**`, `tools/art/cast_*`, `evidence/n33/foes/item3/**`, `docs/decisions.md` (one appended line),
`tools/debt/baseline.json` only via `node tools/debt/debt.mjs --update` (`--accept-regression="cast diag film for n33 foes"`
if a dev metric rises), `build/**`, `C:\Users\kazda\kiro\gtai-masters\n33\foes\cop_diag_walk*` + frames.json row.
Forbidden: Rivet's locomotion (`rivet_motion.json`, Rivet's walk cells), `project/boot/prologue/**`, ghosts, the other lane's
files (`project/features/combat/react/**`, `kills/**`, `decay/**`, `weapons.json`, `combat.json`), any other path: stop and
report a NEED. A sub-agent may work in this tree on `project/dev/foes_n33/kind_probe*.gd` and `evidence/n33/foes/item1/**`:
never stage or revert those.

## End

Report: commits (A, B), the share chosen and why, the before | after slide table (per stance, both diagonals) with head and
disc, re-pinned tests or goldens, the film paths + ffprobe, what you saw in the 8 frames, mutate score, what you could not do. END.

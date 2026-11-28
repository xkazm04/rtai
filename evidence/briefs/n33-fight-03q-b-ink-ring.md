# n33 fight 03q-b: the black halo round a struck human at >= 48 px/m (probe, then fix) (item 3)

Worktree `C:/Users/kazda/kiro/gtai-wt/n23-street`, branch `n33-fight`. Read `AGENTS.md`, `tools/fight_n33/README.md`
and the cause `evidence/n33-fight/03-matrix/03q-cause.md` (all of it: the code path, the measured excess, levers 1-4).
Unattended: never ask, decide and go on. Hard stop 60 minutes from your start; commit each part as its checks pass
(pathspec only: `git add <paths>` then `git commit -m "..." -- <paths>`; the hook takes up to 12 min, wait; never END
with a commit in the hook; never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook). Other builders may
commit JOURNAL/REPORT/briefs/evidence in this tree: never stage those you did not write.
Machine: `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`;
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at a time
(a sub-agent of the director may hold the lane's other one). `mem-budget: waiting` = wait. Kill only your own PIDs.
Fix lint and format findings in your own edit and go on.

## The symptom
`evidence/n33-fight/03-matrix/after-03n/cells/gatling_patrol_cop.png` and `pistol_swat` (Read them): on the hit frame and
the next one a thick black blob wraps the struck human (8-12 px in the gaps at 64 px/m) where the code says a ~2 px line.
The matrix scorer marks it on every light gun x human ("black halo"). Only >= 48 px/m (`RING_FROM`).

## Do
1. (by +20) PROBE the real width: a dev probe under `project/dev/fight_n33/` that strikes a patrol cop and a SWAT at
   64 px/m and records, at +0/+1/+2, the shader's `hit_edge`, the card's `uvp` (screen px per texel: the card's scale
   x camera zoom), the card atlas alpha histogram (share of 0 < a < 0.5 texels), and the measured ink band width
   outside the silhouette in the frame (px, median and max). Then the same with `hit_edge` forced to 0 (is the blob
   the ring or something else: candidate 3, a second layer). Write `evidence/n33-fight/03-matrix/03q-b.md` with the
   table and the cause in one line. Commit the probe + the file.
2. (by +40) FIX, decided by the probe:
   - if the band is wider than coded (uvp or alpha fringe): fix that (a bug), so the ring draws the coded width;
   - in any case cap the RING (not the lifted flash) to the first tick of a pulse (+0 only; lever 4 of the cause, with
     the ring capped separately so `flash_ticks` and the flash length stay);
   - bars at 64 px/m on patrol cop, contractor, SWAT under pistol, gatling, assault-rifle: band outside the silhouette
     <= 3 px median and <= 4 px max at +0, 0 px at +1 and +2. 32 px/m unchanged (frames identical at 32: prove it with a
     pixel diff of one cell at 32 px/m before | after).
   - Tests: `test_ink_hit.gd` to the new rule (the cause file names the lines), one new test "the ring is drawn on +0 only".
     `node tools/tests/run_unit.mjs --changed` green (if over 15 min, `--select` of the ink/flash tests and say so);
     `"$GODOT_BIN" --headless --path project -s res://tests/load_all.gd` 0 failed; `node tools/lint/lint.mjs`.
   - Commit ("n33 fight 03q-b: ...").
3. (by +55) Evidence: the 5 cells re-captured after the fix with `node tools/fight_n33/react_matrix.mjs` restricted to
   those weapons and kinds (read its README for the filter flags; if it has none, capture all 140 with
   `--label=after-03q --ppm=64 --rev=<your fix commit>` only if it fits in the time), a 64 px/m still pair before | after
   of `gatling_patrol_cop` copied to `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/ink_ring_64_before_after.png`
   (side by side), and READ it yourself: is the black blob gone, does the hit still read as a hit? One honest sentence in
   `03q-b.md` for a player at 64 px/m. `node tools/mutate/mutate.mjs --file=project/features/combat/hit_feel/ink_hit.gd
   --max=12 --lines=<your changed lines> --tests=test_ink_hit` and quote killed/(killed+survived). Commit the evidence.

## Owned files (allowlist)
`project/features/combat/hit_feel/ink_hit.gd`, `ink_line.gdshader`, `project/data/tables/hit_feel.json` (+ its schema only
if a key is added), `project/tests/unit/test_ink_hit.gd` (+ a new `test_ink_ring*.gd` + `.uid`),
`project/dev/fight_n33/**`, `evidence/n33-fight/03-matrix/03q-b*`, `evidence/n33-fight/03-matrix/after-03q/**`,
`build/n33/03q-b/**`, `C:/Users/kazda/kiro/gtai-masters/n33/fight/03-reaction/**`. Forbidden: the claw/graze files,
`features/combat/ai/**`, `souls/**`, `boot/prologue/**`, `docs/decisions.md` (put the DECISION line in `03q-b.md`; the
director copies it). Any other path: stop and report a NEED.

Report: the probe table and cause, the fix, the bars, tests, load_all, lint, mutate, the still, the sentence, commits. END.

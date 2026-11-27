# Brief b11a (foes n33, item 4): the silhouette pack tool (no Godot)

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`.
Read `AGENTS.md` first. **Hard stop 15:45 local (check `date`): report and END. Start your commit by 15:35.**
No Godot run in this call (the lane's two Godot slots are taken).

This is step 2 of `evidence/briefs/b11-silhouette-base.md` (read it all: the why, the 12 kinds, the pack format,
the scorer, "do not judge them yourself"). Steps 1 (render) and 3-4 with the fresh render come in a later call.

## Do

1. Read `project/dev/cast/cast_lineup.gd` and `project/dev/cast/cast_plate.gd` for the sheet layout (portrait cells,
   labels, which kinds in which order, the ground/shadow drawn under each figure).
2. Write `tools/art/silhouette_pack.py` (stdlib + Pillow/numpy, run as `python -I`), as b11 step 2 says: crop each
   portrait, `flat` (alpha/ink -> black on white, ground and shadow excluded: say how, e.g. the background and shadow
   colours the plate draws) and `grey`, shuffled `s01..sNN` with a seeded shuffle, `key.json`, `judge_sheet.png`
   (flat silhouettes at native size, x3 nearest, numbered, no labels), and `--score=answers.json --key=key.json`.
   Labels printed on the sheet must not leak into any crop. `--selftest` on a synthetic sheet (exit 0/1).
   Keep it <= 250 lines; `python -I tools/art/silhouette_pack.py --selftest` must pass.
3. Dry run on the newest OLD render you can find (`build/cast/gl/audit_lineup_32ppm_tilt70.png`, Nov 24: stale art,
   for the tool only) into `build/n33/silhouette/dryrun/` (git-ignored). Check that each crop holds exactly one
   figure (open the crops, NOT the judge sheet) and list the kinds present/missing on that sheet.
4. Commit only `tools/art/silhouette_pack.py` (pathspec commit; message ends with
   `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`). The hook runs tool-tests; if the ONLY failure is
   `tools/merge/morning_run.break.test.mjs` (a load-timing flake), retry the commit once; if it fails twice, leave the
   file staged and report. Never `--no-verify`.

## Owned files

`tools/art/silhouette_pack.py`, `build/**`. Everything else forbidden (read-only: `project/dev/cast/**`). No stash,
amend, rebase, `add -A/./-u`, reset; never push.

## End

Report: the commit, selftest line, how the crop and the shadow cut work, kinds present/missing on the old sheet, what
the fresh-render call must do differently. END by 15:45.

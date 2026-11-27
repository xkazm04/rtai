# n32-g02 (ground lane, item 1 part 2): pin prop_base.gd with a test that reads what it draws

You are a builder in the RTAI repo worktree `C:\Users\kazda\kiro\gtai-wt\n23-controls` (branch `n32-ground`). Work ONLY there.
Read `AGENTS.md` first. Note the time. **Commit by +25 min. Hard stop: report and END 40 min after you start.** Never end uncommitted.

## Why
`project/features/gauntlet/prop_base.gd` (49 lines) draws the blocking cue under every solid prop (the soft shade that shows the collision box). Mutate scored it **0 % (0/12)** in n31 (`evidence/n31-ground/mutate.md`): it only issues canvas polygons and no test reads them.

## Do
1. Read `prop_base.gd` and its callers. Write `project/tests/unit/test_prop_base.gd` (GUT 9.7.1, typed) that reads the geometry it draws: either refactor the drawing into a pure static that returns the polygons/colours (e.g. `PropBase.shapes(box) -> Array` of points + colour) which `draw` then issues, or record the draw calls through a small recording seam. Pin: the south and north edge positions in px for a known box, the rim/fill alpha (`TINT` and any soft-rim values), the tiny-box path, and that the shade covers the box (not the art). Keep the drawing output byte-for-byte the same (view only; no digest may move).
2. Run `node tools/tests/run_unit.mjs --select=test_prop_base` then `node tools/gate/quick.mjs`; commit (`n32 ground g02: prop_base pinned by a canvas test`).
3. Mutate: `node tools/mutate/mutate.mjs --file=features/gauntlet/prop_base.gd --max=20 --tests=test_prop_base` (project-relative path; check its README for the exact form). **Bar: score > 60 %.** Pin survivors that are real (add asserts), re-run once, commit, and write `evidence/n32-ground/g02_mutate.md` with killed/(killed+survived) before and after and the survivor lines.
4. Report: files, commits, scores, what you could not do.

## Repo law (binding)
- Before EVERY Godot run (tests and mutate run Godot): `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ground`; hold the lane lock `build/n31-godot.lock` (create exclusively with `g02 <pid>`, wait 30 s and retry while it exists, delete only your own; another builder of this lane shares it, so hold it only for the run itself). Godot only through repo tools.
- Stage per path. No `git add -A/./-u`, no `git stash`, no amend, no rebase, no `reset --hard`. Fix lint and format findings in your own edit and go on. Pre-commit hook may take ~12 min; never skip it.
- Allowlist: `project/features/gauntlet/prop_base.gd` (+ `.uid`), `project/tests/unit/test_prop_base.gd` (+ `.uid`), `evidence/n32-ground/g02_*`. Any other path: stop and report a NEED. Do not touch `gauntlet_prop_art.gd`, `gauntlet.json` or any art (another builder works there).

# Brief b38 (foes n33, item 3): pin the four street_patrol_pose mutate survivors; mutate the stomp ring

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. Hard stop 35 minutes after launch: report and END; the pins committed by 25 minutes in. Pathspec commits
(`git commit -m "..." -- <paths>`; message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never
`--no-verify`; a new file `git add -- <path>` only). No stash, amend, rebase, `add -A/./-u`, `add -N`, reset, push. Before
every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at a
time (Astra runs one more in this tree, it edits `enemies.json` and rocket tests: never stage those); free only a PID you
started, never kill by name. Fix lint and format findings in your own edit and go on. The pre-commit hook can take ~12 min.

## Why

`d19e795cc` mutate on `project/features/characters/street_patrol_pose.gd` killed 15 of 19; the four survivors
(`evidence/n33/foes/item3/cop_diag_film.md` last paragraph): the stance index subtraction at line 122
(`draw - posmod(draw, half) + half - 1`), a boolean in the diagonal guard at line 192
(`steps(face) and glides(face) and face in [1, 3]`), the tilt subtraction at line 195 (`cap - placed * local`) and the
limit multiplication at line 196 (`Vector2(MAX_LEAN, MAX_STRETCH) * texel.abs()`). A survivor list is work.

## Do

1. Read those lines and `project/tests/unit/test_street_patrol_step.gd`. For each survivor, write the smallest test that
   fails on the mutant and passes on HEAD (apply the mutant by hand in a scratch edit, run the test, revert: show both).
   Typical shapes: a diagonal face where the stance's last mark differs from the first (line 122); a non-diagonal face or a
   non-gliding face must NOT get the cap shear (line 192: check both `steps` and `glides` halves); a known cap offset gives
   a known tilt sign and size (195); a texel scale != 1 or a negative texel makes the clamp limit scale with |texel| (196).
   If a survivor is an equivalent mutant (no behaviour can tell it apart), say why in one sentence instead.
2. `node tools/tests/run_unit.mjs --select=test_street_patrol_step` green, then commit the tests.
3. `node tools/mutate/mutate.mjs --file=project/features/characters/street_patrol_pose.gd --lines=116-124,186-198 --max=20
   --tests=test_street_patrol_step` and quote killed/(killed+survived).
4. `node tools/mutate/mutate.mjs --file=project/features/combat/squad/foe_walker_view.gd --lines=66-75 --max=10
   --tests=test_foe_walker` (the stomp ring ink change `c40d3886d`); quote the score. If survivors there are cheap to pin in
   `test_foe_walker.gd`, pin them and re-run once; otherwise list them.
5. Append a "Mutate" section to `evidence/n33/foes/item3/cop_diag_film.md` (pose score after pins) and to
   `evidence/n33/foes/item2/ring/ring.md` (ring score). Commit.

## Owned files

`project/tests/unit/test_street_patrol_step.gd`, `project/tests/unit/test_foe_walker.gd`, the two evidence md files above,
`build/**`. Forbidden: everything else (all product code, data, `docs/decisions.md`, JOURNAL, REPORT, `evidence/n33/foes/item1/**`,
`evidence/n33/foes/item3/play_take*`, other worktrees). Any other path: stop and report a NEED.

## End

Report: commits, per survivor the test and the by-hand kill (or the equivalence reason), both mutate scores. END.

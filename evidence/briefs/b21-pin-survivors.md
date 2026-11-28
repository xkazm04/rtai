# Brief b21 (foes n33, items 1-2): pin the mutate survivors of the thug claw view and the riot wall

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`.
Read `AGENTS.md` first. Hard stop 35 minutes after launch: report and END; commit each file's pins as soon as they
pass (pathspec commits `git commit -m ... -- <paths>`, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`;
never `--no-verify`). Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of
yours at a time. Fix lint and format findings in your own edit and go on. Tests only: no product code change (if a
survivor is equivalent, say why in one line and skip it).

## Survivors

1. `project/features/combat/squad/foe_thug_card_view.gd` (b19c, `evidence/n33/foes/item2/tells/claw_tell.md`):
   l.69 `and -> or`, l.69 `0 -> 1`, l.71 `- -> +` (the `shot_tick` fallback for a thug that never swung). Pin in
   `project/tests/unit/test_foe_thug_tell_row.gd`.
2. `project/features/combat/squad/foe_sig_wall.gd` (b18, `evidence/n33/foes/item1/sig_wall/mutation.json`): the
   initial in-line flag, the behind-target sight suppression widened to non-token holders, formation walking marked as
   strafing. Pin in `project/tests/unit/test_foe_sig_wall.gd`.

For each: write the test, prove it fails on the mutant (apply the mutant by hand, run the one test, revert with
`git checkout -- <that file>` only for the product file you mutated, never anything else), passes on HEAD. Then
`node tools/mutate/mutate.mjs --file=<file> --max=8 --lines=<the survivor lines> --tests=<test basename>` and quote
killed/(killed+survived). Write `evidence/n33/foes/item2/tells/claw_pins.md` and
`evidence/n33/foes/item1/sig_wall/pins.md` (survivor -> test name -> killed; never edit `sig_wall.md`: Astra b18b appends to it). Commit.

## Owned files

`project/tests/unit/test_foe_thug_tell_row.gd`, `project/tests/unit/test_foe_sig_wall.gd` (Astra b18b may edit
`test_foe_sig_plate.gd`, `foe_armor.gd`, `foe_sig_row.gd`, `enemies.json`: never touch those),
`evidence/n33/foes/item2/tells/claw_pins.md`, `evidence/n33/foes/item1/sig_wall/pins.md`,
`build/**`. Forbidden: everything else. Stage only your paths; on `index.lock exists` wait and retry, never delete it.
No stash, amend, rebase, `add -A/./-u`, reset, push.

## End

Report: commits, per survivor the test and killed yes/no, the two mutate scores, what you could not do. END.

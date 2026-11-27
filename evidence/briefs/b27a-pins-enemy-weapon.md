# Brief b27a (foes n33, item 5): pin the two n32 squad survivors, mutate `enemy_weapon.gd`

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. Hard stop 40 minutes after launch: report and END; commit each part as soon as it passes (pathspec
commits `git commit -m "..." -- <paths>`, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never
`--no-verify`; a hook can take 12 min). Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes`
and `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of
yours at a time (Astra holds the lane's other slot). Astra edits code in this tree: never stage, edit or revert its files.
**Tests only: no product code change.** Fix lint and format findings in your own edit and go on. Never `taskkill /IM`,
never `Stop-Process -Name`: free only a PID you started.

## Do

1. `project/features/combat/ai/squad_fire_flags.gd:22`: n32's survivor `dmg[0]` -> `dmg[1]` in the `is_valid_float`
   guard (`evidence/n32/foes/mutate.md`). Add a test (in the file that already tests the flag, `test_foe_shooters_flag`
   or its neighbour) that `apply(r, "", "abc:1.3")` (read the real signature first) leaves `own_damage` unchanged and one
   where only the second field is bad. Prove it fails on the mutant by hand (edit the line, run the one test with
   `node tools/tests/run_unit.mjs --select=<basename>`, restore with `git checkout -- <that product file>` only), passes
   on HEAD.
2. `project/features/combat/squad/squad_cover_hold.gd:27`: `var events: int = 0` -> 1 survives; pin `events == 0` on a
   fresh hold (in `test_squad_cover_hold.gd`), same proof.
3. `node tools/mutate/mutate.mjs --file=project/features/combat/ai/squad_fire_flags.gd --max=8 --lines=22
   --tests=<basename>` and the same for `squad_cover_hold.gd --lines=27`; quote killed/(killed+survived).
4. `node tools/mutate/mutate.mjs --file=project/features/combat/ai/enemy_weapon.gd --max=20 --tests=<the tests that name
   EnemyWeapon: find them with node tools/tests/test_map.mjs project/features/combat/ai/enemy_weapon.gd>`, time budget 15
   min (cut `--max` if needed). Quote the score; for each survivor, one line: gap (and pin it if a 5-minute test does)
   or equivalent (why).
5. Write `evidence/n33/foes/item5/pins.md` (survivor -> test -> killed; the enemy_weapon score and survivors). Commit.

## Owned files

The test files named above (tests only), `evidence/n33/foes/item5/**`, `build/**`. Forbidden: every product file, data,
`docs/decisions.md`, JOURNAL, REPORT, other worktrees. Any other path: stop and report a NEED. No stash, amend, rebase,
`add -A/./-u`, reset, push.

## End

Report: commits, per survivor the test and killed yes/no, the three mutate scores, what you could not do. END.

## Addendum (23:16): this call is steps 1-2 only (b27a1)

Write the two pins now; **no Godot until `C:/Users/kazda/kiro/gtai-n33/logs/foes/gate-2.log` has a `gate exit` line**
(the lane gate holds the slot). Then the by-hand mutant proof and the one-test runs. **Hard stop 23:48 local time**
(check `date`); commit each pin as it passes (by 23:45). Steps 3-5 (mutate runs, pins.md) are the next call: write what
you proved into `evidence/n33/foes/item5/pins.md` only if there is time.

## Addendum (00:20): this call is steps 3-5 only (b27a2)

Steps 1-2 landed in `899b4cc79` (both pins proven by hand). Run steps 3, 4 and 5 now. **Hard stop 00:58 local time**
(check `date`); commit `evidence/n33/foes/item5/pins.md` + the mutate json(s) by 00:55. Astra runs the lane's other Godot
(b25 shield screen): one Godot of yours at a time; mutate runs its own Godot in a temp worktree, so run the three mutate
calls one after another, never in parallel. Step 4 budget 15 min: if `test_map` names more than ~6 test files, pass the 3-4
that name `EnemyWeapon` directly. If you pin a survivor (step 4), check the test file with `node tools/godot/check.mjs`
before its commit. Never `core.hooksPath` tricks or `--no-verify`.

# Brief b41 (foes n33, item 1): the shield screen joins the gauntlet's default signatures

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. Hard stop 45 minutes after launch: report and END; the switch committed by 30 minutes in. Pathspec
commits (`git commit -m "..." -- <paths>`; message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never
`--no-verify`). No stash, amend, rebase, `add -A/./-u`, `add -N`, reset, push. Before every Godot run
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at a
time; free only a PID you started, never kill by name. Fix lint and format findings in your own edit and go on. The
pre-commit hook can take ~12 min: wait for it.

## Why

Round 2 of the shield screen passed (`evidence/n33/foes/item1/sig_screen/sig_screen.md`: screen share 39 -> 67 %, late
waves -8 % for the average bot, a readable take). Director's decision: it joins the default. Shields spawn from wave 9,
so waves 1-4 (the rail) do not change.

## Do

1. Mirror `a8114c6f7` (read it: `git show a8114c6f7`): in `project/data/tables/enemies.json` `squad.signature` append
   `+shield_robot` to the current list (read it first; do not change any other key, the rocket damage values are another
   call's); add the new list string to the enum in `project/data/schemas/enemies.schema.json` (keep the old one);
   update `project/tests/unit/test_foe_sig.gd` (and any test that pins the default list: grep the old string under
   `project/tests`). Check that the prologue and pit still force `signature = "none"` (`enemy_roster.gd`).
2. `node tools/tests/run_unit.mjs --changed`, then `"$GODOT_BIN" --headless --path project -s res://tests/run_scenarios.gd`
   (through `node tools/dev/run.mjs` or the documented runner). If a gauntlet replay / tape digest moves, re-pin it in the
   same commit. `node tools/tests/run_parity.mjs` must stay bit-exact; quest 1 and the prologue must not move (if one does,
   revert and report).
3. Commit the switch. Then append ONE line at the end of `docs/decisions.md`:
   `- [2026-11-28] DECISION foes n33 shield screen: shield_robot joins the gauntlet's default signatures (six: robot_thug, riot_cop, swat, robot_gunner, contractor, shield_robot). Round 2: screen share 39 -> 67 %, average bot -8 % HP per late wave (waves 9-14, 47 paired seeds, inside noise), take sig_screen_shield2 (seed 3 wave 9) reads; its own damage a minute halves because it screens instead of attacking. Digests re-pinned: <list or none>. Rejected: keeping it an off arm.`
   Commit it.
4. A 20-seed check that the default is sane: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/flip/on6
   --seeds=20 --waves=10` at the switch commit (`--rev=<sha>`): report waves reached (median), the bot's waves 1-4 and
   waves 9-14 damage, and that every run ended (no endless wave). Append a short "Six signatures" section to
   `evidence/n33/foes/item1/flip/flip.md`. Commit.

## Owned files

`project/data/tables/enemies.json` (`squad.signature` only), `project/data/schemas/enemies.schema.json` (that enum),
`project/features/combat/ai/enemy_roster.gd` (only if the prologue guard needs it), the tests and digest pins the switch
forces (name each), `docs/decisions.md` (one line), `evidence/n33/foes/item1/flip/**`, `build/**`, `tools/debt/baseline.json`
through the debt tool. Forbidden: everything else (combat react/kills/decay, weapons.json, combat.json, prologue, the
gauntlet scene, JOURNAL, REPORT, other worktrees). Any other path: stop and report a NEED.

## End

Report: commits, the tests and digests changed, scenario + parity lines, the 20-seed table. END.

# Brief b12b (foes n33, item 1): the robot thug never stands: token-less thugs circle at claw range

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`.
Read `AGENTS.md` first. Hard stop 45 minutes after launch: report and END; commit the code by 25 minutes in
(pathspec commit, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`).
Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.

## Why

Owner: robot thugs "charge straight and do not flinch"; enemies near Rivet's size must be "dangerous to a moving
player". The charge (`project/features/combat/squad/foe_sig_charge.gd`, `d62be8ac7`) was measured
(`evidence/n33/foes/item1/sig_charge/sig_charge.md`): back 7 -> 2 %, but hold 2 -> 9 %, close 77 -> 74 %, dmg/min
-27 %, because a token-less thug inside `attack_m` returns `Vector2.ZERO` (line 13) and stands there waiting.

## Build

In `foe_sig_charge.gd` only: a token-less thug inside `attack_m + 0.5` circles Rivet at `attack_m + 0.3`
(tangent at `e.arch.speed_mps * 0.6`, direction from `e.id` parity, radial correction toward the ring), so it keeps
pressure and is in place the tick it gets the token; a thug with the token keeps today's straight line. No new row
fields unless needed (then schema + `foe_sig_row.gd`, keys sorted). Unit test in
`project/tests/unit/test_foe_sig_charge_pins.gd` (exists or create; check `git log`): a token-less thug at
attack_m has a non-zero velocity mostly tangent; a token thug heads straight at Rivet.

## Measure

`node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_charge/on2 --seeds=10 --waves=10
--game-flag=--foe-sig=robot_thug` (lane lock; queueing is normal). Compare with `sig_charge/none` (same seeds).
Bars, robot_thug: hold <= 3 %, back <= 3 %, close+side >= 85 %, dmg/min within +-25 % of none, life p50 within
+-30 %; bot damage paired diff and sd as in sig_charge.md. Append the table to `sig_charge.md` as "round 2". Commit.
`run_unit.mjs --changed` green, lint + `tools/godot/check.mjs` clean (fix lint and format findings in your own edit
and go on), `--foe-sig=none` unaffected (the file only runs with the flag; say so). Mutate
`--file=project/features/combat/squad/foe_sig_charge.gd --max=12 --tests=test_foe_sig,test_foe_sig_charge_pins`, score.

## Owned files

`project/features/combat/squad/foe_sig_charge.gd`, `foe_sig_row.gd` and `enemies.schema.json` / the robot_thug row
of `enemies.json` only if a field is needed, `project/tests/unit/test_foe_sig_charge_pins.gd` (+ `.uid`),
`evidence/n33/foes/item1/sig_charge/**`, `build/**`. Forbidden: everything else (docs/decisions.md, JOURNAL,
REPORT, `project/dev/gauntlet/**`, react/kills/decay, card views). No stash, amend, rebase, `add -A/./-u`, reset.

## End

Report: commits, the round 2 table with PASS/MISS, mutate score, what you could not do. END.

## Launch notes (director, 15:45)

- `project/tests/unit/test_foe_sig_charge_pins.gd.uid` is staged but not committed: include it in your first commit.
- After the round 2 evidence commit, the take: add `"--foe-sig"` to the declared flag list of
  `project/dev/foes_n31/play_take.gd` (l.15-26; yours for this one line, commit alone), then
  `node tools/gauntlet/play_takes.mjs --seed=5 --wave=8 --seconds=20 --follow=robot_thug --left=flags:--foe-sig=none
  --right=flags:--foe-sig=robot_thug --out=C:/Users/kazda/kiro/gtai-masters/n33/foes --name=sig_charge_thug`;
  ffprobe; look at 3 frames; say what the thug does each side.
- 15:50: Astra b7 (patrol peek) works in the same tree on `foe_sig_peek*.gd`, `foe_sig.gd`, `foe_sig_row.gd`,
  `enemies.json`, `enemies.schema.json`, `test_foe_sig.gd`: do NOT touch any of those (no new row fields: keep the
  ring numbers as consts in `foe_sig_charge.gd`). Stage per path, `git commit -- <paths>`.
- Hard stop: code commit by 16:15, evidence by 16:40, take + report and END by 16:55.

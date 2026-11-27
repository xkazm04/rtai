# Brief b15d (foes n33, item 1): the SWAT pair mover really runs (motor allowed)

This is brief b15c (`evidence/briefs/b15c-swat-pair-run.md`) with ONE change: your b15c call stopped at a NEED for
`project/features/combat/ai/enemy_motor.gd`. That file is in this lane's ownership (`project/features/combat/ai/**`):
the director grants it, plus `project/features/combat/ai/enemy_agent.gd`. Read b15c in full and do everything it says
(build, measure round 3, take only if run-pair moments pass, report), with these additions:

## The motor change (minimal, byte-identical when off)

- `EnemyAgent` gets `var run_k: float = 1.0` (one line, a comment says: "a signature's run factor; 1.0 = walk top").
- `EnemyMotor.steer` (`enemy_motor.gd:27`): `var top: float = arch.speed_mps * (1.6 if e.state == EnemyAgent.State.PANIC
  else e.run_k)`. Do not add a parameter (steer is at the 5-parameter limit).
- The pair gait sets `e.run_k = row.run_k` only while the mover's run is live and back to 1.0 the tick it ends (arrival,
  swap, danger_m, no cover line, role change, death). Nothing else writes it. Say the file:line of both writes.
- Proof it is inert when off: a parity run of seed 1, `--foe-sig=none`, before (`--rev=24d92860c`) vs after: identical
  digest. And `node tools/tests/run_unit.mjs --changed` green. If the replay/scenario digests move with the sig OFF, stop:
  revert the motor lines and report.
- Unit test (in `test_foe_sig_pair.gd`): a running mover's `run_k` is the row's; steer with `run_k` 1.6 reaches
  `1.6 * speed_mps` after enough ticks; a holder's `run_k` stays 1.0; the run ending resets it.

## Owned files (b15c's list plus)

`project/features/combat/ai/enemy_motor.gd` (the `top` line only), `project/features/combat/ai/enemy_agent.gd` (one
field). Everything b15c forbids stays forbidden. No other builder edits `foe_sig_row.gd`, `enemies.json` or the schema
during your call.

Times: hard stop 60 minutes after launch; code + tests committed by 25 minutes in, evidence by 50. Report and END.

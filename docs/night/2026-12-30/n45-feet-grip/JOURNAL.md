# n45 feet-grip

Seen in the running engine (boss camera, `walk_slide`, pistol in hand, 1.2 to 2.4 m/s): the foot on the
ground creeps forward 13.6 cm a step, against 2 cm bare. Worst thing: the drawn legs step slower than
the ground moves, because the redrawn gun sheets (`stand/..._body.png`) have no step length of their
own. Different after: the pistol walk creeps about as little as the bare walk.

- 14:33 the brief's run claim does not hold: a run takes its length from `rivet_motion.json`
  (`bare_run`, `run_cycle_cell`), looked up by the unpainted path; only walks read `StrideMatch`.
- 14:41 test red on the missing sheets; 14:42 green with the rows.
- 14:51 before and after filmed at both cameras. 15:05 state hashes equal.

Looked up first: `grep` of `docs/decisions.md` and `docs/night/` for the stride table. Used: n9
`rivet/armed-cycle` (older armed grids keep their own measured length), n41-rivet (`walk_slide` and
`foot_slide.py`), n45-neck-stand's note on the missing row.

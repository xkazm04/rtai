# n36 soften: light guns lose less against armoured robot fronts

The owner's n35 verdict "soften-all". Mechanism: `DamageResist.light_floor` (`--light-floor`): an `enemies.json`
robot row's `light_floor` is the least whole factor (front plate x resist) a light round takes on that robot.
Light round = `weapons.json` `hit_class: light` (pistol, machine pistol, Gloria, shotgun) or the quest assault
rifle (`DamageResist.QUEST_LIGHT`). Sentry 0.32, shield robot 0.42, war machine 1.0. Every other weapon, face and
kind keeps its n35 figure (the counters, the Gatling, the homing shard, humans).

- `base-ttk.json` / `.md`: `type_ttk` on `int-n36` (= n35, identical medians), rows = types on, rows_off = types off.
- `ttk.json` / `.md` (`gtai.ttk/1`, for the register): rows = types on + light floor (n36), rows_off = types off.
  Re-make: `node tools/dev/run.mjs type_ttk --out=<abs>/ttk.json --seeds=5 --floor=on`.
- `bars.mjs`: the S2 bars and the types-off / n35 / n36 table: `node evidence/n36/soften/bars.mjs ttk.json base-ttk.json --md=bars.md`.
- `waves.mjs` (named arms) + `waves_table.py`: the waves batch, average bot, greedy picks, wheel controls, seeds 1-20,
  `--waves=10`, arms `off` (`--damage-types=off`), `n35` (types on, no floor), `n36` (types on + `--light-floor=on`).
  `waves/table-<entry>.json` per entry.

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

## S3 waves table (int-n36 tree, 20 paired seeds, waves 6-10 = "late")

| | street off | street n35 | street n36 | survival off | survival n35 | survival n36 |
|---|---:|---:|---:|---:|---:|---:|
| late waves cleared | 16 | 13 | 13 | 18 | 9 | 12 |
| seeds clearing a late wave | 6 | 4 | 4 | 5 | 4 | 5 |
| HP taken per cleared late wave | 39.5 | 43.3 | 43.3 | 38.2 | 23.1 | 23.9 |
| HP taken per cleared early wave | 20.7 | 21.3 | 21.3 | 25.4 | 24.6 | 25.3 |
| deaths / 20 | 19 | 20 | 20 | 20 | 20 | 20 |

Street n36 = n35 in every wave of every seed (the average bot holds a light gun in 4 of 20 street seeds; in seed 3
its pistol took the war machine to 24.5 of 26 hp instead of 16.0, then Rivet died on the same tick). Survival: seed 3
(pistol from wave 2) clears wave 5 and dies at 9 (n35: 5, off: 10); seeds 13 and 15 diverge after light hits and die
at 9 instead of 10. `--light-floor=off` reproduces the n35 runs byte for byte (street seeds 1-3, `build/` check).

## S4 takes (`C:\Users\kazda\kiro\gtai-masters\n36\soften\`, `frames.json`)

`node evidence/n36/soften/take.mjs <out.mp4> --seed=3 --wave=5 --gun=pistol --frames=1800 --ppm=32 -- --light-floor=off|on`
(`project/dev/survival/light_gun_take.tscn`; `--gun=` for natural play). Pistol held, seed 3 wave 5: the war machine
dies to the pistol at tick 6018 (24.8 s into the wave) n35, tick 5510 (16.4 s) n36.

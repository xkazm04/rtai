# n35 types: damage types, resistances, the weapon-switching matrix

- `ttk.json` (`gtai.ttk/1`) / `ttk.md`: every playable gun + claw + the four carried blades x every
  enemy kind, front and rear, median seconds over 5 paired seeds, `rows` = `--damage-types=on`
  (shipped), `rows_off` = the before. Re-make: `node tools/dev/run.mjs type_ttk --out=<abs>/ttk.json --seeds=5`
  (`project/dev/enemy_ai/type_ttk*.gd`, FoeTtkTrial: guns at 8 m, melee at its shortest reach, held trigger).
- `waves/`: the gauntlet, average bot, greedy picks, wheel controls, seeds 1-20, `--waves=10`, paired
  arms off / on / on + `--bot-switch=on` (`runs.json`; summaries per wave band). Re-make:
  `node evidence/n35/types/waves.mjs run --out=<abs dir> --seeds=1-20 --bot=average --arms=off,on`
  then `... sum ... --from=6 --to=10`. The `on` and `sw2` arms ran with thug plasma 0.8 (final row: 1.0;
  the average bot never carried a plasma weapon into a thug wave in those seeds).

## Counter per robot (on, front, seconds; off in brackets)

| robot | counter | TTK | the claw | pistol |
|---|---|---:|---:|---:|
| robot_thug | chainsaw (rend 3) | 0.92 (2.52) | 2.25 (2.25) | 1.88 (1.38) |
| robot_gunner | katana (slash 1.5) | 0.57 (1.02) | 0.95 (1.38) | 1.13 (0.88) |
| sentry_turret | chainsaw (rend 3, skips plate) | 1.18 (12.78) | 16.98 (13.52) | 20.12 (9.57) |
| shield_robot | plasma sword (plasma 2.5, skips plate) | 0.68 (8.93) | timeout (21.75) | 26.00 (16.03) |
| war_machine | chainsaw (rend 3, skips plate) | 3.58 (20.52) | 22.18 (22.18) | 21.63 (16.28) |

The plasma sword keeps its base on the thug (0.68 s) and the gunner; ray gun and plasma rifle gain on
the shield robot (front 6.98 -> 0.38 s) the way the sword does. Humans: identical off and on.

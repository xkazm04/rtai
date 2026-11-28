# Gauntlet reaction matrix

after-03v · 64 px/m · tilt 70° · revision `12ee8085f37faf98dc9046755190b05e6e685ed4`

The first rows have zero measured knockback and stagger, no sim block, and no observed metal spray. Flame panic travel is separate from knockback. An instant kill has no non-lethal sample. Settle measures physical rest in the sim.

| Weapon | Enemy | Hit outcome | HP before → after | Damage | Knockback m | Along-hit cos | Stagger ticks | Block | Metal spray¹ | Death style | Settle ticks |
|---|---|---|---:|---:|---:|---:|---:|---|---|---|---:|
| electro_baton | robot_gunner | nothing moved (instant kill) | 8 → 0 | 8 | 0 | — | 0 | False | False | shutdown electric_shutdown_robot_gunner | 12 |
| electro_baton | robot_thug | nothing moved (instant kill) | 8 → 0 | 8 | 0 | — | 0 | False | False | shutdown electric_shutdown_robot_thug | 12 |
| chainsaw | contractor | ok | 8 → 8 | 0 | 1.711 | 1 | 15 | False | False | split chainsaw_grind_contractor | 154 |
| chainsaw | patrol_cop | ok | 8 → 8 | 0 | 1.711 | 1 | 15 | False | False | split chainsaw_grind_patrol_cop | 136 |
| chainsaw | riot_cop | ok | 8 → 8 | 0 | 1.711 | 1 | 15 | False | True | split chainsaw_grind_riot_cop | 155 |
| chainsaw | robot_gunner | ok | 8 → 7.66 | 0.34 | 1.711 | 1 | 15 | False | True | generic  | 6 |
| chainsaw | robot_thug | ok | 8 → 7.66 | 0.34 | 1.711 | 1 | 15 | False | True | generic  | 6 |
| chainsaw | rocket_trooper | ok | 8 → 8 | 0 | 1.711 | 1 | 15 | False | False | split chainsaw_grind_rocket_trooper | 145 |
| chainsaw | sentry_turret | ok | 8 → 7.915 | 0.085 | 0.1111 | 1 | 36 | False | True | generic  | 6 |
| chainsaw | shield_robot | ok | 10 → 9.932 | 0.068 | 0.1111 | 1 | 36 | True | True | generic  | 6 |
| chainsaw | swat | ok | 8 → 8 | 0 | 1.711 | 1 | 15 | False | False | split chainsaw_grind_swat | 144 |
| chainsaw | war_machine | ok | 26 → 25.83 | 0.17 | 0.1111 | 1 | 36 | False | True | generic  | 6 |
| claw | contractor | instant kill | 8 → 0 | 8 | 0.3905 | 1 | 0 | False | False | rake claw_rake_kill_contractor | 53 |
| claw | patrol_cop | instant kill | 8 → 0 | 8 | 0.3905 | 1 | 0 | False | False | rake claw_rake_kill_patrol_cop | 61 |
| claw | riot_cop | ok | 8 → 8 | 0 | 0.3905 | 1 | 0 | True | True | rake claw_rake_kill_riot_cop | 50 |
| claw | robot_gunner | ok | 8 → 7 | 1 | 0.3905 | 1 | 0 | False | True | generic  | 13 |
| claw | robot_thug | ok | 8 → 7 | 1 | 0.3905 | 1 | 0 | False | True | generic  | 13 |
| claw | rocket_trooper | instant kill | 8 → 0 | 8 | 0.3905 | 1 | 0 | False | False | rake claw_rake_kill_rocket_trooper | 72 |
| claw | sentry_turret | ok | 8 → 7.75 | 0.25 | 0.3905 | 1 | 0 | False | True | generic  | 13 |
| claw | shield_robot | ok | 10 → 9.8 | 0.2 | 0.3905 | 1 | 0 | True | True | generic  | 13 |
| claw | swat | instant kill | 8 → 0 | 8 | 0.3905 | 1 | 0 | False | False | rake claw_rake_kill_swat | 44 |
| claw | war_machine | ok | 26 → 25.5 | 0.5 | 0.3905 | 1 | 0 | False | True | generic  | 13 |
| electro_baton | contractor | instant kill | 8 → 0 | 8 | 0.2905 | 1 | 0 | False | False | cook baton_overload_contractor | 37 |
| electro_baton | patrol_cop | instant kill | 8 → 0 | 8 | 0.2905 | 1 | 0 | False | False | cook baton_overload_patrol_cop | 33 |
| electro_baton | riot_cop | instant kill | 8 → 0 | 8 | 0.2905 | 1 | 0 | False | False | cook baton_overload_riot_cop | 30 |
| electro_baton | rocket_trooper | instant kill | 8 → 0 | 8 | 0.2905 | 1 | 0 | False | False | cook baton_overload_rocket_trooper | 32 |
| electro_baton | sentry_turret | ok | 8 → 8 | 0 | 0 | — | 149 | False | False | shutdown electric_shutdown_sentry_turret | 12 |
| electro_baton | shield_robot | ok | 10 → 10 | 0 | 0 | — | 149 | False | False | shutdown electric_shutdown_shield_robot | 12 |
| electro_baton | swat | instant kill | 8 → 0 | 8 | 0.2905 | 1 | 0 | False | False | cook baton_overload_swat | 29 |
| electro_baton | war_machine | ok | 26 → 25.75 | 0.25 | 0 | — | 29 | False | True | generic  | 0 |
| katana | contractor | instant kill | 8 → 0 | 8 | 0.3905 | 1 | 0 | False | False | split katana_split_contractor | 123 |
| katana | patrol_cop | instant kill | 8 → 0 | 8 | 0.3905 | 1 | 0 | False | False | split katana_split_patrol_cop | 110 |
| katana | riot_cop | ok | 8 → 8 | 0 | 2.023 | 1 | 0 | True | True | split katana_split_riot_cop | 103 |
| katana | robot_gunner | ok | 8 → 6.5 | 1.5 | 2.023 | 1 | 0 | False | True | generic  | 13 |
| katana | robot_thug | ok | 8 → 6.5 | 1.5 | 2.023 | 1 | 0 | False | True | generic  | 13 |
| katana | rocket_trooper | instant kill | 8 → 0 | 8 | 0.3905 | 1 | 0 | False | False | split katana_split_rocket_trooper | 107 |
| katana | sentry_turret | ok | 8 → 7.625 | 0.375 | 0.3905 | 1 | 0 | False | True | generic  | 13 |
| katana | shield_robot | ok | 10 → 9.7 | 0.3 | 0.3905 | 1 | 0 | True | True | generic  | 13 |
| katana | swat | instant kill | 8 → 0 | 8 | 0.3905 | 1 | 0 | False | False | split katana_split_swat | 99 |
| katana | war_machine | ok | 26 → 25.25 | 0.75 | 0.3905 | 1 | 0 | False | True | generic  | 13 |
| plasma_sword | contractor | instant kill | 8 → 0 | 8 | 0.4911 | 1 | 0 | False | False | split plasma_sword_split_contractor | 123 |
| plasma_sword | patrol_cop | instant kill | 8 → 0 | 8 | 0.4911 | 1 | 0 | False | False | split plasma_sword_split_patrol_cop | 110 |
| plasma_sword | riot_cop | instant kill | 8 → 0 | 8 | 0.4911 | 1 | 0 | False | False | split plasma_sword_split_riot_cop | 103 |
| plasma_sword | robot_gunner | ok | 8 → 5 | 3 | 0.4911 | 1 | 0 | False | True | generic  | 14 |
| plasma_sword | robot_thug | ok | 8 → 5 | 3 | 0.4911 | 1 | 0 | False | True | generic  | 14 |
| plasma_sword | rocket_trooper | instant kill | 8 → 0 | 8 | 0.4911 | 1 | 0 | False | False | split plasma_sword_split_rocket_trooper | 107 |
| plasma_sword | sentry_turret | ok | 8 → 7.25 | 0.75 | 0.4911 | 1 | 0 | False | True | generic  | 14 |
| plasma_sword | shield_robot | ok | 10 → 9.4 | 0.6 | 0.4911 | 1 | 0 | True | True | generic  | 14 |
| plasma_sword | swat | instant kill | 8 → 0 | 8 | 0.4911 | 1 | 0 | False | False | split plasma_sword_split_swat | 99 |
| plasma_sword | war_machine | ok | 26 → 24.5 | 1.5 | 0.4911 | 1 | 0 | False | True | generic  | 14 |

¹ Metal spray is a separately observed rendering effect. See the field guide in the tool README.

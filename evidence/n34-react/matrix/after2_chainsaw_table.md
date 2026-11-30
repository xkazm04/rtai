# Gauntlet reaction matrix

after2 · 64 px/m · tilt 70° · revision `7cb59fb106c5ea0e2e064f44d81ff01a5bb59c74`

The first rows have zero measured knockback and stagger, no sim block, and no observed metal spray. Flame panic travel is separate from knockback. An instant kill has no non-lethal sample. Settle measures physical rest in the sim.

| Weapon | Enemy | Hit outcome | HP before → after | Damage | Knockback m | Along-hit cos | Stagger ticks | Block | Metal spray¹ | Death style | Settle ticks |
|---|---|---|---:|---:|---:|---:|---:|---|---|---|---:|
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

¹ Metal spray is a separately observed rendering effect. See the field guide in the tool README.

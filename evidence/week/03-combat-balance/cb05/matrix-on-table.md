# Gauntlet reaction matrix

cb05-on · 64 px/m · tilt 70° · revision `6d0ee18f07d01da3ef331d483302c43065bbb9b3`

The first rows have zero measured knockback and stagger, no sim block, and no observed metal spray. Flame panic travel is separate from knockback. An instant kill has no non-lethal sample. Settle measures physical rest in the sim.

| Weapon | Enemy | Hit outcome | HP before → after | Damage | Knockback m | Along-hit cos | Stagger ticks | Block | Metal spray¹ | Death style | Settle ticks |
|---|---|---|---:|---:|---:|---:|---:|---|---|---|---:|
| electro_baton | robot_gunner | nothing moved (instant kill) | 8 → 0 | 8 | 0 | — | 0 | False | False | shutdown electric_shutdown_robot_gunner | 12 |
| electro_baton | robot_thug | nothing moved (instant kill) | 8 → 0 | 8 | 0 | — | 0 | False | False | shutdown electric_shutdown_robot_thug | 12 |
| electro_baton | appliance_warden | instant kill | 8 → 0 | 8 | 0.2905 | 1 | 0 | False | False | cook baton_overload | 18 |
| electro_baton | contractor | instant kill | 8 → 0 | 8 | 0.2905 | 1 | 0 | False | False | cook baton_overload_contractor | 37 |
| electro_baton | patrol_cop | instant kill | 8 → 0 | 8 | 0.2905 | 1 | 0 | False | False | cook baton_overload_patrol_cop | 33 |
| electro_baton | riot_cop | instant kill | 8 → 0 | 8 | 0.2905 | 1 | 0 | False | False | cook baton_overload_riot_cop | 30 |
| electro_baton | rocket_trooper | instant kill | 8 → 0 | 8 | 0.2905 | 1 | 0 | False | False | cook baton_overload_rocket_trooper | 32 |
| electro_baton | swat | instant kill | 8 → 0 | 8 | 0.2905 | 1 | 0 | False | False | cook baton_overload_swat | 29 |
| katana | appliance_warden | instant kill | 8 → 0 | 8 | 0.3905 | 1 | 0 | False | False | split katana_split_appliance_warden | 73 |
| katana | contractor | instant kill | 8 → 0 | 8 | 0.3905 | 1 | 0 | False | False | split katana_split_contractor | 123 |
| katana | patrol_cop | instant kill | 8 → 0 | 8 | 0.3905 | 1 | 0 | False | False | split katana_split_patrol_cop | 110 |
| katana | riot_cop | ok | 8 → 8 | 0 | 2.023 | 1 | 0 | True | True | split katana_split_riot_cop | 103 |
| katana | robot_gunner | ok | 8 → 5.75 | 2.25 | 2.023 | 1 | 11 | False | True | generic  | 13 |
| katana | robot_thug | ok | 8 → 6.5 | 1.5 | 2.023 | 1 | 0 | False | True | generic  | 13 |
| katana | rocket_trooper | instant kill | 8 → 0 | 8 | 0.3905 | 1 | 0 | False | False | split katana_split_rocket_trooper | 107 |
| katana | swat | instant kill | 8 → 0 | 8 | 0.3905 | 1 | 0 | False | False | split katana_split_swat | 99 |
| plasma_sword | appliance_warden | instant kill | 8 → 0 | 8 | 0.4911 | 1 | 0 | False | False | split plasma_sword_split_appliance_warden | 73 |
| plasma_sword | contractor | instant kill | 8 → 0 | 8 | 0.4911 | 1 | 0 | False | False | split plasma_sword_split_contractor | 119 |
| plasma_sword | patrol_cop | instant kill | 8 → 0 | 8 | 0.4911 | 1 | 0 | False | False | split plasma_sword_split_patrol_cop | 110 |
| plasma_sword | riot_cop | instant kill | 8 → 0 | 8 | 0.4911 | 1 | 0 | False | False | split plasma_sword_split_riot_cop | 103 |
| plasma_sword | robot_gunner | ok | 8 → 4.4 | 3.6 | 0.4911 | 1 | 0 | False | True | generic  | 14 |
| plasma_sword | robot_thug | ok | 8 → 5 | 3 | 0.4911 | 1 | 0 | False | True | generic  | 14 |
| plasma_sword | rocket_trooper | instant kill | 8 → 0 | 8 | 0.4911 | 1 | 0 | False | False | split plasma_sword_split_rocket_trooper | 107 |
| plasma_sword | swat | instant kill | 8 → 0 | 8 | 0.4911 | 1 | 0 | False | False | split plasma_sword_split_swat | 99 |

¹ Metal spray is a separately observed rendering effect. See the field guide in the tool README.

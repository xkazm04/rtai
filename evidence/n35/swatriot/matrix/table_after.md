# Gauntlet reaction matrix

after2 · 64 px/m · tilt 70° · revision `f8c5d45fa369810a192bcea3c173d9527f8a290c`

The first rows have zero measured knockback and stagger, no sim block, and no observed metal spray. Flame panic travel is separate from knockback. An instant kill has no non-lethal sample. Settle measures physical rest in the sim.

| Weapon | Enemy | Hit outcome | HP before → after | Damage | Knockback m | Along-hit cos | Stagger ticks | Block | Metal spray¹ | Death style | Settle ticks |
|---|---|---|---:|---:|---:|---:|---:|---|---|---|---:|
| assault-rifle | riot_cop | ok | 8 → 7.5 | 0.5 | 0.1998 | 1 | 6 | False | True | generic  | 0 |
| assault-rifle | swat | ok | 8 → 7 | 1 | 0.1998 | 1 | 6 | False | False | generic  | 0 |
| chainsaw | riot_cop | ok | 8 → 8 | 0 | 1.711 | 1 | 15 | False | True | split chainsaw_grind_riot_cop | 155 |
| chainsaw | swat | ok | 8 → 8 | 0 | 1.711 | 1 | 15 | False | False | split chainsaw_grind_swat | 144 |
| claw | riot_cop | ok | 8 → 8 | 0 | 0.3905 | 1 | 0 | True | True | rake claw_rake_kill_riot_cop | 50 |
| claw | swat | instant kill | 8 → 0 | 8 | 0.3905 | 1 | 0 | False | False | rake claw_rake_kill_swat | 44 |
| electro_baton | riot_cop | instant kill | 8 → 0 | 8 | 0.2905 | 1 | 0 | False | False | cook baton_overload_riot_cop | 30 |
| electro_baton | swat | instant kill | 8 → 0 | 8 | 0.2905 | 1 | 0 | False | False | cook baton_overload_swat | 29 |
| flamethrower | riot_cop | ok | 8 → 7.957 | 0.0425 | 0.1998 | 1 | 6 | False | False | burn burn_char | 21 |
| flamethrower | swat | ok | 8 → 7.915 | 0.085 | 0.1998 | 1 | 6 | False | False | burn burn_char | 21 |
| gatling | riot_cop | ok | 8 → 7.75 | 0.25 | 0.1865 | 1 | 6 | False | True | shred gatling_shred | 15 |
| gatling | swat | ok | 8 → 7.5 | 0.5 | 0.1865 | 1 | 6 | False | False | shred gatling_shred | 15 |
| gloria | riot_cop | ok | 8 → 7.5 | 0.5 | 0.3197 | 1 | 10 | False | True | pin nail_pin | 17 |
| gloria | swat | ok | 8 → 7 | 1 | 0.3197 | 1 | 10 | False | False | pin nail_pin | 17 |
| hand_cannon | riot_cop | ok | 8 → 6 | 2 | 0 | — | 82 | False | True | blowback hand_cannon_blowback | 102 |
| hand_cannon | swat | ok | 8 → 4 | 4 | 0 | — | 82 | False | False | blowback hand_cannon_blowback | 102 |
| katana | riot_cop | ok | 8 → 8 | 0 | 2.023 | 1 | 0 | True | True | split katana_split_riot_cop | 103 |
| katana | swat | instant kill | 8 → 0 | 8 | 0.3905 | 1 | 0 | False | False | split katana_split_swat | 99 |
| machine_pistol | riot_cop | ok | 8 → 7.75 | 0.25 | 0.1598 | 1 | 6 | False | True | stitch smg_stitch | 16 |
| machine_pistol | swat | ok | 8 → 7.5 | 0.5 | 0.1598 | 1 | 6 | False | False | stitch smg_stitch | 16 |
| pistol | riot_cop | ok | 8 → 7.5 | 0.5 | 0.1998 | 1 | 6 | False | True | snap pistol_snap | 17 |
| pistol | swat | ok | 8 → 7 | 1 | 0.1998 | 1 | 6 | False | False | snap pistol_snap | 17 |
| plasma_rifle | riot_cop | ok | 8 → 7.25 | 0.75 | 0.2664 | 1 | 10 | False | True | hole plasma_hole | 34 |
| plasma_rifle | swat | ok | 8 → 6.5 | 1.5 | 0.2664 | 1 | 10 | False | False | hole plasma_hole | 34 |
| plasma_sword | riot_cop | instant kill | 8 → 0 | 8 | 0.4911 | 1 | 0 | False | False | split plasma_sword_split_riot_cop | 103 |
| plasma_sword | swat | instant kill | 8 → 0 | 8 | 0.4911 | 1 | 0 | False | False | split plasma_sword_split_swat | 99 |
| rocket_launcher | riot_cop | ok | 8 → 5 | 3 | 0 | — | 82 | False | False | gib rocket_gib | 87 |
| rocket_launcher | swat | ok | 8 → 5 | 3 | 0 | — | 82 | False | False | gib rocket_gib | 87 |

¹ Metal spray is a separately observed rendering effect. See the field guide in the tool README.

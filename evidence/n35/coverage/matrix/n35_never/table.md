# Gauntlet reaction matrix

n35_never · 64 px/m · tilt 70° · revision `c13e74120dc427c03edb60053fbf2e861fd2b98f`

The first rows have zero measured knockback and stagger, no sim block, and no observed metal spray. Flame panic travel is separate from knockback. An instant kill has no non-lethal sample. Settle measures physical rest in the sim.

| Weapon | Enemy | Hit outcome | HP before → after | Damage | Knockback m | Along-hit cos | Stagger ticks | Block | Metal spray¹ | Death style | Settle ticks |
|---|---|---|---:|---:|---:|---:|---:|---|---|---|---:|
| assault-rifle | appliance_warden | ok | 8 → 7 | 1 | 0.04795 | 1 | 6 | False | False | generic  | 0 |
| assault-rifle | sergeant_mulroney | ok | 8 → 7 | 1 | 0.04795 | 1 | 6 | False | False | generic  | 0 |
| chainsaw | appliance_warden | ok | 8 → 8 | 0 | 1.711 | 1 | 15 | False | False | split chainsaw_grind | 117 |
| chainsaw | sergeant_mulroney | ok | 8 → 7.66 | 0.34 | 1.711 | 1 | 15 | False | False | split chainsaw_grind | 117 |
| claw | appliance_warden | instant kill | 8 → 0 | 8 | 0.3905 | 1 | 0 | False | False | rake claw_rake_kill | 17 |
| claw | sergeant_mulroney | ok | 8 → 7 | 1 | 0.3905 | 1 | 0 | False | False | rake claw_rake_kill | 17 |
| electro_baton | appliance_warden | instant kill | 8 → 0 | 8 | 0.2905 | 1 | 0 | False | False | cook baton_overload | 18 |
| electro_baton | sergeant_mulroney | ok | 8 → 7.5 | 0.5 | 0.2905 | 1 | 89 | False | False | cook baton_overload | 18 |
| flamethrower | appliance_warden | ok | 8 → 7.915 | 0.085 | 0.04795 | 1 | 6 | False | False | burn burn_char | 21 |
| flamethrower | sergeant_mulroney | ok | 8 → 7.915 | 0.085 | 0.04795 | 1 | 6 | False | False | burn burn_char | 21 |
| gatling | appliance_warden | ok | 8 → 7.5 | 0.5 | 0.04476 | 1 | 6 | False | False | shred gatling_shred | 15 |
| gatling | sergeant_mulroney | ok | 8 → 7.5 | 0.5 | 0.04476 | 1 | 6 | False | False | shred gatling_shred | 15 |
| gloria | appliance_warden | ok | 8 → 7 | 1 | 0.07673 | 1 | 10 | False | False | pin nail_pin | 17 |
| gloria | sergeant_mulroney | ok | 8 → 7 | 1 | 0.07673 | 1 | 10 | False | False | pin nail_pin | 17 |
| hand_cannon | appliance_warden | ok | 8 → 4 | 4 | 0 | — | 82 | False | False | blowback hand_cannon_blowback | 102 |
| hand_cannon | sergeant_mulroney | ok | 8 → 4 | 4 | 0 | — | 82 | False | False | blowback hand_cannon_blowback | 102 |
| katana | appliance_warden | instant kill | 8 → 0 | 8 | 0.3905 | 1 | 0 | False | False | split katana_split | 73 |
| katana | sergeant_mulroney | ok | 8 → 6.5 | 1.5 | 2.023 | 1 | 0 | False | False | split katana_split | 73 |
| machine_pistol | appliance_warden | ok | 8 → 7.5 | 0.5 | 0.03836 | 1 | 6 | False | False | stitch smg_stitch | 16 |
| machine_pistol | sergeant_mulroney | ok | 8 → 7.5 | 0.5 | 0.03836 | 1 | 6 | False | False | stitch smg_stitch | 16 |
| pistol | appliance_warden | ok | 8 → 7 | 1 | 0.04795 | 1 | 6 | False | False | snap pistol_snap | 17 |
| pistol | sergeant_mulroney | ok | 8 → 7 | 1 | 0.04795 | 1 | 6 | False | False | snap pistol_snap | 17 |
| plasma_rifle | appliance_warden | ok | 8 → 6.5 | 1.5 | 0.06394 | 1 | 10 | False | False | hole plasma_hole | 34 |
| plasma_rifle | sergeant_mulroney | ok | 8 → 6.5 | 1.5 | 0.06394 | 1 | 10 | False | False | hole plasma_hole | 34 |
| plasma_sword | appliance_warden | instant kill | 8 → 0 | 8 | 0.4911 | 1 | 0 | False | False | split plasma_sword_split | 73 |
| plasma_sword | sergeant_mulroney | ok | 8 → 5 | 3 | 0.4911 | 1 | 0 | False | False | split plasma_sword_split | 73 |
| rocket_launcher | appliance_warden | ok | 8 → 5 | 3 | 0 | — | 82 | False | False | gib rocket_gib | 87 |
| rocket_launcher | sergeant_mulroney | ok | 8 → 5 | 3 | 0 | — | 82 | False | False | gib rocket_gib | 87 |

¹ Metal spray is a separately observed rendering effect. See the field guide in the tool README.

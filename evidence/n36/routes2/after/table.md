# Gauntlet reaction matrix

after · 64 px/m · tilt 70° · revision `f574ac774203cc8732fc20406d2a4781b01e82f5`

The first rows have zero measured knockback and stagger, no sim block, and no observed metal spray. Flame panic travel is separate from knockback. An instant kill has no non-lethal sample. Settle measures physical rest in the sim.

| Weapon | Enemy | Hit outcome | HP before → after | Damage | Knockback m | Along-hit cos | Stagger ticks | Block | Metal spray¹ | Death style | Settle ticks |
|---|---|---|---:|---:|---:|---:|---:|---|---|---|---:|
| electro_baton | robot_gunner | nothing moved (instant kill) | 8 → 0 | 8 | 0 | — | 0 | False | False | shutdown electric_shutdown_robot_gunner | 12 |
| electro_baton | robot_thug | nothing moved (instant kill) | 8 → 0 | 8 | 0 | — | 0 | False | False | shutdown electric_shutdown_robot_thug | 12 |
| assault-rifle | robot_gunner | ok | 8 → 7.1 | 0.9 | 0.1299 | 1 | 6 | False | True | generic  | 0 |
| assault-rifle | robot_thug | ok | 8 → 7.15 | 0.85 | 0.1299 | 1 | 6 | False | True | generic  | 0 |
| assault-rifle | sentry_turret | ok | 8 → 7.875 | 0.125 | 0 | — | 0 | False | True | generic  | 0 |
| assault-rifle | shield_robot | ok | 10 → 9.88 | 0.12 | 0.08991 | 1 | 6 | True | True | generic  | 0 |
| assault-rifle | war_machine | ok | 26 → 25.62 | 0.375 | 0.04795 | 1 | 7 | False | True | generic  | 0 |
| chainsaw | robot_gunner | ok | 8 → 7.49 | 0.51 | 1.711 | 1 | 15 | False | True | generic  | 6 |
| chainsaw | robot_thug | ok | 8 → 6.98 | 1.02 | 1.711 | 1 | 15 | False | True | generic  | 6 |
| chainsaw | sentry_turret | ok | 8 → 6.98 | 1.02 | 0.1111 | 1 | 36 | False | True | generic  | 6 |
| chainsaw | shield_robot | ok | 10 → 9.83 | 0.17 | 0.1111 | 1 | 36 | True | True | generic  | 6 |
| chainsaw | war_machine | ok | 26 → 24.98 | 1.02 | 0.1111 | 1 | 36 | False | True | generic  | 6 |
| claw | robot_gunner | ok | 8 → 6.5 | 1.5 | 0.3905 | 1 | 11 | False | True | generic  | 13 |
| claw | robot_thug | ok | 8 → 7 | 1 | 0.3905 | 1 | 0 | False | True | generic  | 13 |
| claw | sentry_turret | ok | 8 → 7.8 | 0.2 | 0.3905 | 1 | 0 | False | True | generic  | 13 |
| claw | shield_robot | ok | 10 → 9.86 | 0.14 | 0.3905 | 1 | 0 | True | True | generic  | 13 |
| claw | war_machine | ok | 26 → 25.5 | 0.5 | 0.3905 | 1 | 0 | False | True | generic  | 13 |
| electro_baton | sentry_turret | ok | 8 → 8 | 0 | 0 | — | 149 | False | False | shutdown electric_shutdown_sentry_turret | 12 |
| electro_baton | shield_robot | ok | 10 → 10 | 0 | 0 | — | 149 | False | False | shutdown electric_shutdown_shield_robot | 12 |
| electro_baton | war_machine | ok | 26 → 25.75 | 0.25 | 0 | — | 29 | False | True | generic  | 0 |
| flamethrower | robot_gunner | ok | 8 → 7.941 | 0.0595 | 0.1299 | 1 | 6 | False | True | generic  | 0 |
| flamethrower | robot_thug | ok | 8 → 7.949 | 0.051 | 0.1299 | 1 | 6 | False | True | generic  | 0 |
| flamethrower | sentry_turret | ok | 8 → 7.989 | 0.01063 | 0 | — | 0 | False | True | generic  | 0 |
| flamethrower | shield_robot | ok | 10 → 9.992 | 0.0085 | 0.08991 | 1 | 6 | False | True | generic  | 0 |
| flamethrower | war_machine | ok | 26 → 25.98 | 0.02125 | 0.04795 | 1 | 7 | False | True | generic  | 0 |
| gatling | robot_gunner | ok | 8 → 7.55 | 0.45 | 0.1212 | 1 | 6 | False | True | generic  | 0 |
| gatling | robot_thug | ok | 8 → 7.575 | 0.425 | 0.1212 | 1 | 6 | False | True | generic  | 0 |
| gatling | sentry_turret | ok | 8 → 7.938 | 0.0625 | 0 | — | 0 | False | True | generic  | 0 |
| gatling | shield_robot | ok | 10 → 9.94 | 0.06 | 0.08392 | 1 | 6 | True | True | generic  | 0 |
| gatling | war_machine | ok | 26 → 25.81 | 0.1875 | 0.04476 | 1 | 7 | False | True | generic  | 0 |
| gloria | robot_gunner | ok | 8 → 7.1 | 0.9 | 0.2078 | 1 | 10 | False | True | generic  | 0 |
| gloria | robot_thug | ok | 8 → 7.15 | 0.85 | 0.2078 | 1 | 10 | False | True | generic  | 0 |
| gloria | sentry_turret | ok | 8 → 7.875 | 0.125 | 0 | — | 0 | False | True | generic  | 0 |
| gloria | shield_robot | ok | 10 → 9.88 | 0.12 | 0.1439 | 1 | 10 | True | True | generic  | 0 |
| gloria | war_machine | ok | 26 → 25.62 | 0.375 | 0.07673 | 1 | 11 | False | True | generic  | 0 |
| hand_cannon | robot_gunner | ok | 8 → 4 | 4 | 0 | — | 82 | False | True | generic  | 0 |
| hand_cannon | robot_thug | ok | 8 → 2.8 | 5.2 | 0 | — | 82 | False | True | generic  | 0 |
| hand_cannon | sentry_turret | ok | 8 → 7 | 1 | 0 | — | 82 | False | True | generic  | 0 |
| hand_cannon | shield_robot | ok | 10 → 9.2 | 0.8 | 0 | — | 82 | True | True | generic  | 0 |
| hand_cannon | war_machine | ok | 26 → 24 | 2 | 0 | — | 82 | False | True | generic  | 0 |
| katana | robot_gunner | ok | 8 → 5.75 | 2.25 | 2.023 | 1 | 11 | False | True | generic  | 13 |
| katana | robot_thug | ok | 8 → 6.5 | 1.5 | 2.023 | 1 | 0 | False | True | generic  | 13 |
| katana | sentry_turret | ok | 8 → 7.7 | 0.3 | 0.3905 | 1 | 0 | False | True | generic  | 13 |
| katana | shield_robot | ok | 10 → 9.79 | 0.21 | 0.3905 | 1 | 0 | True | True | generic  | 13 |
| katana | war_machine | ok | 26 → 25.25 | 0.75 | 0.3905 | 1 | 0 | False | True | generic  | 13 |
| machine_pistol | robot_gunner | ok | 8 → 7.55 | 0.45 | 0.1039 | 1 | 6 | False | True | generic  | 0 |
| machine_pistol | robot_thug | ok | 8 → 7.575 | 0.425 | 0.1039 | 1 | 6 | False | True | generic  | 0 |
| machine_pistol | sentry_turret | ok | 8 → 7.938 | 0.0625 | 0 | — | 0 | False | True | generic  | 0 |
| machine_pistol | shield_robot | ok | 10 → 9.94 | 0.06 | 0.07193 | 1 | 6 | True | True | generic  | 0 |
| machine_pistol | war_machine | ok | 26 → 25.81 | 0.1875 | 0.03836 | 1 | 7 | False | True | generic  | 0 |
| pistol | robot_gunner | ok | 8 → 7.1 | 0.9 | 0.1299 | 1 | 6 | False | True | generic  | 0 |
| pistol | robot_thug | ok | 8 → 7.15 | 0.85 | 0.1299 | 1 | 6 | False | True | generic  | 0 |
| pistol | sentry_turret | ok | 8 → 7.875 | 0.125 | 0 | — | 0 | False | True | generic  | 0 |
| pistol | shield_robot | ok | 10 → 9.88 | 0.12 | 0.08991 | 1 | 6 | True | True | generic  | 0 |
| pistol | war_machine | ok | 26 → 25.62 | 0.375 | 0.04795 | 1 | 7 | False | True | generic  | 0 |
| plasma_rifle | robot_gunner | ok | 8 → 6.2 | 1.8 | 0.1732 | 1 | 10 | False | True | generic  | 0 |
| plasma_rifle | robot_thug | ok | 8 → 6.5 | 1.5 | 0.1732 | 1 | 10 | False | True | generic  | 0 |
| plasma_rifle | sentry_turret | ok | 8 → 7.438 | 0.5625 | 0 | — | 11 | False | True | generic  | 0 |
| plasma_rifle | shield_robot | ok | 10 → 6.25 | 3.75 | 0.1199 | 1 | 11 | False | True | generic  | 0 |
| plasma_rifle | war_machine | ok | 26 → 25.1 | 0.9 | 0.06394 | 1 | 11 | False | True | generic  | 0 |
| plasma_sword | robot_gunner | ok | 8 → 4.4 | 3.6 | 0.4911 | 1 | 0 | False | True | generic  | 14 |
| plasma_sword | robot_thug | ok | 8 → 5 | 3 | 0.4911 | 1 | 0 | False | True | generic  | 14 |
| plasma_sword | sentry_turret | ok | 8 → 6.875 | 1.125 | 0.4911 | 1 | 11 | False | True | generic  | 14 |
| plasma_sword | shield_robot | ok | 10 → 2.5 | 7.5 | 0.4911 | 1 | 11 | False | True | generic  | 14 |
| plasma_sword | war_machine | ok | 26 → 24.2 | 1.8 | 0.4911 | 1 | 0 | False | True | generic  | 14 |
| rocket_launcher | robot_gunner | ok | 8 → 3.5 | 4.5 | 0 | — | 82 | False | True | generic  | 0 |
| rocket_launcher | robot_thug | ok | 8 → 3.5 | 4.5 | 0 | — | 82 | False | True | generic  | 0 |
| rocket_launcher | sentry_turret | ok | 8 → 2 | 6 | 0 | — | 82 | False | True | generic  | 0 |
| rocket_launcher | shield_robot | ok | 10 → 5.5 | 4.5 | 0 | — | 82 | False | True | generic  | 0 |
| rocket_launcher | war_machine | ok | 26 → 20 | 6 | 0 | — | 82 | False | True | generic  | 0 |

¹ Metal spray is a separately observed rendering effect. See the field guide in the tool README.

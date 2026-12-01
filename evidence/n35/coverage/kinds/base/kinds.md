# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n35/coverage/kinds/base --seeds=20 --waves=10` at rev `live tree`, 2026-12-01T00:51:17.351Z to 2026-12-01T00:59:05.147Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 20. Waves reached (seeds reaching wave n): 1: 20, 2: 20, 3: 20, 4: 19, 5: 17, 6: 9, 7: 7, 8: 5, 9: 4, 10: 4.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 694 | 6371 | 6 ±1 | 0 ±0 | 11 ±1 | 1 ±2 | 0 ±0 | 47 ±5 | 31 ±3 | 3 ±1 | 9 | 4.3/8.8/18.3 | 2.02 (615 of 694) | 0.48 | 7.63 | 8.6 | claw 414, pistol 180, ghost 52, deploy_dent 14, rifle 11, machine_pistol 6, burn 4, gatling 4, deploy_ohm 3, flamethrower 1, rocket_launcher 1 | 1.3 |
| contractor | 145 | 1278 | 1 ±2 | 0 ±0 | 8 ±2 | 6 ±12 | 17 ±10 | 35 ±11 | 16 ±7 | 15 ±9 | 14 | 4.3/9.3/19.8 | 1.80 (130 of 145) | 0.81 | 12.74 | 6.5 | ghost 41, claw 37, rifle 23, pistol 12, gatling 6, deploy_dent 5, deploy_ohm 4, machine_pistol 3, gloria 3, flamethrower 1, burn 1 | 5.4 |
| riot_cop | 156 | 1248 | 0 ±1 | 11 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 66 ±13 | 20 ±11 | 3 ±2 | 12 | 1.3/5.3/19.8 | 5.75 (91 of 156) | 0.17 | 11.63 | 5.8 | claw 55, ghost 30, pistol 14, rifle 9, deploy_dent 9, deploy_ohm 5, rocket_launcher 3, machine_pistol 2, burn 2, gatling 2, ohm_bolt 2, flamethrower 1, gloria 1 | 1.7 |
| rocket_trooper | 123 | 1143 | 0 ±0 | 26 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 21 ±10 | 30 ±8 | 22 ±7 | 12 | 5.8/11.3/19.3 | 2.12 (86 of 123) | 0.21 | 22.70 | 7.7 | claw 51, ghost 29, pistol 10, machine_pistol 6, deploy_ohm 5, deploy_dent 4, burn 3, gloria 3, gatling 2, rifle 2, flamethrower 1 | 4.4 |
| swat | 144 | 1130 | 1 ±2 | 0 ±0 | 8 ±1 | 1 ±3 | 15 ±5 | 29 ±12 | 22 ±8 | 23 ±8 | 7 | 4.3/10.8/19.8 | 1.07 (114 of 144) | 0.77 | 13.41 | 6.1 | claw 51, ghost 38, rifle 15, pistol 14, machine_pistol 6, deploy_dent 4, burn 2, gatling 2, deploy_ohm 2 | 4.6 |
| sentry_turret | 40 | 658 | 0 ±0 | 38 ±15 | 14 ±13 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 46 ±24 | 0 | 1.3/12.8/21.8 | 5.45 (32 of 40) | 1.60 | 58.81 | 15.7 | claw 23, machine_pistol 2, burn 2, ghost 1, gatling 1, pistol 1, turret_gun 1, deploy_ohm 1 | 1.0 |
| robot_gunner | 39 | 507 | 0 ±0 | 19 ±7 | 8 ±6 | 0 ±0 | 0 ±0 | 30 ±15 | 11 ±6 | 32 ±7 | 8 | 5.3/11.8/18.8 | 3.55 (30 of 39) | 0.57 | 12.34 | 13.7 | ghost 8, claw 6, pistol 5, deploy_ohm 3, gatling 3, rocket_launcher 3, machine_pistol 2, deploy_kerf 1, ohm_bolt 1, gloria 1, burn 1 | 7.1 |
| robot_thug | 44 | 441 | 0 ±0 | 14 ±8 | 0 ±0 | 0 ±0 | 0 ±0 | 69 ±14 | 10 ±7 | 7 ±6 | 8 | 1.8/5.8/19.8 | 7.12 (32 of 44) | 0.12 | 9.11 | 9.5 | claw 18, ghost 9, turret_gun 2, machine_pistol 2, deploy_ohm 2, gatling 2, pistol 2, gloria 2, burn 1, rifle 1, deploy_kerf 1 | 1.5 |
| war_machine | 21 | 434 | 0 ±0 | 35 ±2 | 1 ±0 | 0 ±0 | 0 ±0 | 12 ±3 | 8 ±4 | 45 ±4 | 0 | 1.3/4.3/14.3 | 3.83 (21 of 21) | 0.39 | 232.16 | 24.1 | claw 6, ghost 2, machine_pistol 1, burn 1, pistol 1 | 1.3 |
| shield_robot | 6 | 127 | 0 ±0 | 3 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 72 ±16 | 8 ±18 | 17 ±2 | 6 | 2.3/7.8/15.3 | - (0 of 6) | 0.00 | 0.00 | 17.4 | gatling 2, machine_pistol 1, deploy_kerf 1, gloria 1, ghost 1 | 2.0 |

Unattributed damage to Rivet (no foe kind could be named): 3.005.

# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/flip/on2 --seeds=20 --waves=10` at rev `live tree`, 2026-11-28T00:18:33.883Z to 2026-11-28T00:25:26.178Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 20. Waves reached (seeds reaching wave n): 1: 20, 2: 20, 3: 20, 4: 19, 5: 19, 6: 12, 7: 10, 8: 8, 9: 6, 10: 3.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 723 | 6335 | 12 ±2 | 0 ±0 | 8 ±2 | 1 ±1 | 0 ±0 | 47 ±4 | 29 ±4 | 3 ±1 | 9 | 4.3/8.8/19.3 | 2.25 (606 of 723) | 0.37 | 5.96 | 7.8 | claw 408, pistol 203, ghost 58, deploy_dent 17, rifle 9, deploy_ohm 8, machine_pistol 5, rocket_launcher 2, dent_jab 1 | 1.4 |
| rocket_trooper | 150 | 1598 | 0 ±0 | 25 ±8 | 0 ±0 | 0 ±0 | 0 ±0 | 24 ±8 | 29 ±12 | 22 ±7 | 14 | 5.8/11.3/18.8 | 2.58 (111 of 150) | 0.19 | 31.13 | 8.6 | claw 65, ghost 29, pistol 21, machine_pistol 6, deploy_ohm 5, rifle 4, gloria 4, deploy_dent 3, rocket_launcher 3, dent_jab 1, flamethrower 1 | 4.4 |
| swat | 165 | 1515 | 2 ±3 | 0 ±0 | 7 ±1 | 1 ±2 | 10 ±4 | 30 ±12 | 25 ±10 | 25 ±10 | 8 | 4.3/9.8/19.3 | 1.78 (127 of 165) | 0.64 | 10.50 | 7.5 | claw 63, ghost 32, rifle 24, pistol 19, deploy_ohm 8, deploy_dent 5, machine_pistol 4, dent_jab 1, flamethrower 1, ohm_bolt 1 | 3.9 |
| contractor | 160 | 1346 | 3 ±4 | 0 ±0 | 6 ±2 | 3 ±5 | 12 ±8 | 38 ±12 | 19 ±6 | 18 ±7 | 13 | 3.8/8.8/19.8 | 2.50 (134 of 160) | 0.60 | 11.60 | 7.8 | claw 49, ghost 42, rifle 25, deploy_ohm 15, pistol 12, deploy_dent 5, machine_pistol 3, dent_jab 1, turret_gun 1, gloria 1, ohm_bolt 1 | 4.3 |
| riot_cop | 168 | 1138 | 0 ±0 | 11 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 72 ±8 | 15 ±6 | 2 ±1 | 9 | 1.3/6.8/20.8 | 5.22 (97 of 168) | 0.18 | 11.14 | 5.2 | claw 56, ghost 46, pistol 24, rifle 15, deploy_dent 12, deploy_ohm 7, dent_jab 3, rocket_launcher 2, machine_pistol 1 | 1.8 |
| sentry_turret | 56 | 852 | 0 ±0 | 41 ±12 | 13 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 46 ±18 | 0 | 1.3/11.3/21.3 | 6.00 (48 of 56) | 1.61 | 68.14 | 15.3 | claw 31, machine_pistol 3, deploy_kerf 2, gatling 2, deploy_dent 1, pistol 1, deploy_ohm 1, ghost 1, rocket_launcher 1 | 1.1 |
| robot_gunner | 51 | 575 | 0 ±0 | 18 ±4 | 7 ±3 | 0 ±0 | 0 ±0 | 29 ±8 | 14 ±6 | 31 ±5 | 9 | 4.3/10.8/19.8 | 3.78 (42 of 51) | 0.64 | 7.06 | 11.3 | claw 14, pistol 9, ghost 7, deploy_kerf 7, deploy_ohm 4, gloria 2, deploy_dent 1, dent_jab 1, burn 1, rocket_launcher 1 | 4.0 |
| robot_thug | 55 | 507 | 0 ±0 | 16 ±8 | 0 ±0 | 0 ±0 | 0 ±0 | 73 ±11 | 9 ±4 | 3 ±3 | 8 | 1.8/5.3/19.8 | 5.87 (43 of 55) | 0.17 | 7.92 | 8.5 | claw 24, ghost 10, pistol 6, deploy_kerf 3, machine_pistol 2, burn 2, deploy_dent 1, flamethrower 1, gloria 1, deploy_ohm 1, rocket_launcher 1, ohm_bolt 1 | 1.6 |
| war_machine | 22 | 420 | 0 ±0 | 37 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 10 ±4 | 8 ±4 | 45 ±4 | 0 | 0.8/3.8/13.3 | 3.75 (22 of 22) | 0.41 | 227.39 | 21.4 | claw 11, ghost 1, ohm_bolt 1 | 1.1 |
| shield_robot | 8 | 104 | 0 ±0 | 12 ±7 | 5 ±3 | 0 ±0 | 0 ±0 | 59 ±6 | 1 ±1 | 22 ±9 | 1 | 1.3/5.8/18.8 | 8.77 (6 of 8) | 0.14 | 162.20 | 12.9 | pistol 1, gloria 1, deploy_kerf 1 | 1.8 |

Unattributed damage to Rivet (no foe kind could be named): 5.371.

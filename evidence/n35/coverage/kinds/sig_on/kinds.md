# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n35/coverage/kinds/sig_on --seeds=20 --waves=10 --game-flag=--foe-sig=robot_thug+riot_cop+swat+robot_gunner+contractor+shield_robot+sentry_turret+war_machine` at rev `live tree`, 2026-12-01T00:59:05.232Z to 2026-12-01T01:06:34.441Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 20. Waves reached (seeds reaching wave n): 1: 20, 2: 20, 3: 20, 4: 19, 5: 17, 6: 11, 7: 10, 8: 8, 9: 7, 10: 5.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 708 | 6485 | 7 ±1 | 0 ±0 | 11 ±2 | 1 ±2 | 0 ±0 | 48 ±5 | 31 ±4 | 3 ±1 | 9 | 4.3/8.8/18.3 | 2.02 (626 of 708) | 0.48 | 7.39 | 8.5 | claw 414, pistol 188, ghost 68, deploy_dent 14, rifle 8, machine_pistol 4, deploy_ohm 4, burn 2, flamethrower 2, rocket_launcher 1 | 1.3 |
| riot_cop | 181 | 1479 | 0 ±1 | 11 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 66 ±13 | 20 ±10 | 3 ±1 | 12 | 1.3/5.3/19.8 | 5.50 (104 of 181) | 0.18 | 12.08 | 5.7 | claw 60, ghost 47, pistol 14, deploy_dent 13, rifle 10, gloria 3, burn 3, deploy_ohm 3, machine_pistol 2, rocket_launcher 2, gatling 1, flamethrower 1, turret_gun 1 | 1.8 |
| rocket_trooper | 155 | 1411 | 0 ±0 | 27 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 23 ±11 | 28 ±8 | 22 ±5 | 12 | 6.3/11.8/19.3 | 2.38 (111 of 155) | 0.23 | 24.63 | 7.7 | claw 53, ghost 38, pistol 17, deploy_dent 6, deploy_ohm 6, gloria 6, rocket_launcher 6, machine_pistol 4, burn 3, rifle 3, flamethrower 1, turret_gun 1 | 7.2 |
| swat | 159 | 1392 | 1 ±2 | 0 ±0 | 8 ±1 | 3 ±6 | 13 ±5 | 29 ±10 | 24 ±10 | 21 ±8 | 7 | 4.3/10.3/19.8 | 1.28 (127 of 159) | 0.78 | 13.17 | 6.2 | claw 53, ghost 37, rifle 19, pistol 19, deploy_ohm 5, burn 4, deploy_dent 3, gloria 3, machine_pistol 2, rocket_launcher 2 | 5.0 |
| contractor | 161 | 1309 | 1 ±2 | 0 ±0 | 9 ±2 | 4 ±9 | 17 ±12 | 36 ±13 | 16 ±6 | 16 ±7 | 16 | 4.3/9.3/19.3 | 1.72 (144 of 161) | 0.83 | 14.45 | 6.0 | ghost 42, claw 38, rifle 25, pistol 16, deploy_dent 7, deploy_ohm 7, gloria 6, rocket_launcher 4, machine_pistol 2, flamethrower 2, burn 1 | 5.7 |
| sentry_turret | 48 | 974 | 0 ±0 | 11 ±5 | 9 ±4 | 0 ±0 | 0 ±0 | 1 ±1 | 3 ±3 | 77 ±8 | 0 | 1.3/13.3/21.8 | 10.48 (37 of 48) | 1.10 | 57.18 | 19.4 | claw 26, ghost 3, pistol 2, deploy_kerf 2, deploy_ohm 2, rocket_launcher 2, burn 1 | 1.1 |
| robot_gunner | 54 | 823 | 0 ±0 | 21 ±6 | 6 ±2 | 0 ±0 | 0 ±0 | 29 ±10 | 13 ±5 | 31 ±6 | 8 | 4.3/11.3/18.3 | 4.32 (44 of 54) | 0.56 | 8.93 | 12.2 | claw 14, ghost 13, pistol 7, rocket_launcher 6, gloria 3, deploy_kerf 2, gatling 1, machine_pistol 1, flamethrower 1, burn 1 | 5.6 |
| robot_thug | 60 | 648 | 0 ±0 | 14 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 68 ±11 | 14 ±8 | 3 ±3 | 11 | 1.8/5.8/18.3 | 5.65 (40 of 60) | 0.14 | 9.62 | 8.8 | claw 17, gloria 11, ghost 8, pistol 6, burn 3, deploy_kerf 3, deploy_ohm 2, gatling 1, deploy_dent 1, flamethrower 1 | 2.4 |
| war_machine | 22 | 439 | 0 ±0 | 33 ±4 | 1 ±0 | 0 ±0 | 0 ±0 | 19 ±8 | 5 ±3 | 42 ±5 | 0 | 0.8/4.3/15.8 | 3.75 (22 of 22) | 0.38 | 221.57 | 20.2 | claw 8, ghost 3, rocket_launcher 1 | 0.9 |
| shield_robot | 12 | 283 | 0 ±0 | 9 ±5 | 3 ±2 | 0 ±0 | 0 ±0 | 57 ±13 | 13 ±7 | 18 ±7 | 5 | 1.8/5.8/15.8 | 10.90 (9 of 12) | 0.10 | 52.74 | 25.8 | gatling 2, claw 2, gloria 1, machine_pistol 1, rocket_launcher 1, deploy_ohm 1 | 1.9 |

Unattributed damage to Rivet (no foe kind could be named): 57.367.

# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n35/coverage/kinds/sig_on_stop35 --seeds=20 --waves=10 --game-flag=--foe-sig=robot_thug+riot_cop+swat+robot_gunner+contractor+shield_robot+sentry_turret+war_machine` at rev `live tree`, 2026-12-01T01:38:43.354Z to 2026-12-01T01:44:35.180Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 20. Waves reached (seeds reaching wave n): 1: 20, 2: 20, 3: 20, 4: 19, 5: 17, 6: 8, 7: 6, 8: 5, 9: 4, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 690 | 6305 | 7 ±1 | 0 ±0 | 11 ±2 | 1 ±1 | 0 ±0 | 48 ±5 | 31 ±3 | 3 ±1 | 9 | 4.3/8.8/18.3 | 2.02 (609 of 690) | 0.48 | 7.43 | 8.5 | claw 414, pistol 181, ghost 56, deploy_dent 14, rifle 9, machine_pistol 4, burn 4, deploy_ohm 2, flamethrower 1, rocket_launcher 1 | 1.3 |
| riot_cop | 160 | 1341 | 0 ±1 | 11 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 65 ±13 | 21 ±10 | 3 ±1 | 12 | 1.3/4.8/19.3 | 5.43 (94 of 160) | 0.19 | 13.18 | 5.5 | claw 53, ghost 37, deploy_dent 13, pistol 13, rifle 10, burn 3, machine_pistol 2, deploy_ohm 2, flamethrower 1, gloria 1, rocket_launcher 1 | 1.8 |
| rocket_trooper | 131 | 1253 | 0 ±0 | 26 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 22 ±10 | 30 ±7 | 21 ±6 | 12 | 5.8/11.3/19.3 | 2.35 (94 of 131) | 0.22 | 22.90 | 7.7 | claw 51, ghost 33, pistol 10, deploy_dent 6, machine_pistol 4, burn 3, rifle 3, deploy_ohm 3, rocket_launcher 3, gloria 2, gatling 1, flamethrower 1 | 5.5 |
| swat | 138 | 1195 | 1 ±2 | 0 ±0 | 8 ±1 | 1 ±3 | 14 ±5 | 29 ±10 | 24 ±10 | 22 ±7 | 7 | 4.3/10.8/19.8 | 1.32 (108 of 138) | 0.78 | 12.76 | 6.3 | claw 51, ghost 31, rifle 18, pistol 15, deploy_ohm 4, deploy_dent 3, burn 3, machine_pistol 2 | 3.9 |
| contractor | 137 | 1150 | 2 ±2 | 0 ±0 | 9 ±2 | 4 ±9 | 17 ±11 | 35 ±13 | 15 ±6 | 16 ±8 | 15 | 4.3/8.8/18.8 | 1.75 (125 of 137) | 0.84 | 14.46 | 5.6 | claw 37, ghost 29, rifle 23, pistol 14, deploy_dent 7, gloria 5, deploy_ohm 4, machine_pistol 2, gatling 1, flamethrower 1, burn 1 | 5.2 |
| sentry_turret | 29 | 595 | 0 ±0 | 12 ±4 | 9 ±5 | 0 ±0 | 0 ±0 | 1 ±1 | 4 ±2 | 74 ±9 | 0 | 1.3/11.3/22.3 | 10.32 (22 of 29) | 1.18 | 58.56 | 19.9 | claw 13, burn 2, pistol 2, ghost 2, rocket_launcher 2, turret_gun 1, deploy_ohm 1 | 1.2 |
| robot_gunner | 36 | 542 | 0 ±0 | 21 ±7 | 7 ±4 | 0 ±0 | 0 ±0 | 27 ±21 | 11 ±6 | 32 ±10 | 7 | 4.3/10.3/18.3 | 3.82 (30 of 36) | 0.55 | 7.07 | 12.2 | ghost 12, claw 9, pistol 4, deploy_kerf 3, rocket_launcher 3, burn 2, gloria 1, flamethrower 1 | 4.2 |
| robot_thug | 32 | 390 | 0 ±0 | 16 ±7 | 0 ±0 | 0 ±0 | 0 ±0 | 66 ±12 | 14 ±6 | 3 ±2 | 10 | 1.8/5.8/17.3 | 4.67 (21 of 32) | 0.13 | 8.86 | 8.3 | ghost 8, claw 8, pistol 4, burn 3, gloria 3, deploy_ohm 2, deploy_dent 1, flamethrower 1 | 2.9 |
| war_machine | 19 | 353 | 0 ±0 | 34 ±3 | 1 ±0 | 0 ±0 | 0 ±0 | 19 ±6 | 6 ±4 | 41 ±4 | 0 | 0.8/3.8/14.8 | 3.75 (19 of 19) | 0.40 | 267.89 | 20.1 | claw 5, ghost 3, deploy_ohm 1 | 1.1 |
| shield_robot | 7 | 182 | 0 ±0 | 9 ±3 | 3 ±1 | 0 ±0 | 0 ±0 | 58 ±16 | 12 ±8 | 18 ±11 | 6 | 1.8/5.8/16.3 | 12.40 (6 of 7) | 0.10 | 46.72 | 26.6 | claw 1, deploy_ohm 1, burn 1 | 1.5 |

Unattributed damage to Rivet (no foe kind could be named): 7.34.

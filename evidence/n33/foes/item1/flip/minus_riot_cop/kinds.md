# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/flip/minus_riot_cop --seeds=20 --waves=10 --game-flag=--foe-sig=robot_thug+swat+robot_gunner+contractor` at rev `live tree`, 2026-11-28T00:25:34.256Z to 2026-11-28T00:30:31.451Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 20. Waves reached (seeds reaching wave n): 1: 20, 2: 20, 3: 20, 4: 19, 5: 18, 6: 8, 7: 6, 8: 5, 9: 5, 10: 3.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 705 | 6059 | 12 ±2 | 0 ±0 | 8 ±1 | 1 ±2 | 0 ±0 | 46 ±4 | 30 ±4 | 3 ±1 | 8 | 4.3/8.8/19.3 | 2.18 (594 of 705) | 0.38 | 6.18 | 7.8 | claw 397, pistol 193, ghost 62, deploy_dent 14, rifle 11, deploy_ohm 8, machine_pistol 7, rocket_launcher 1, ohm_bolt 1, gloria 1 | 1.4 |
| rocket_trooper | 135 | 1432 | 0 ±0 | 26 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 25 ±12 | 28 ±9 | 21 ±8 | 13 | 6.3/11.3/18.8 | 2.37 (98 of 135) | 0.21 | 36.73 | 7.8 | claw 52, ghost 26, pistol 16, deploy_ohm 9, deploy_dent 6, machine_pistol 6, rifle 5, turret_gun 1, gloria 1 | 6.2 |
| swat | 142 | 1135 | 1 ±2 | 0 ±0 | 6 ±1 | 2 ±5 | 9 ±5 | 31 ±14 | 27 ±9 | 23 ±9 | 7 | 3.8/9.8/19.8 | 1.52 (101 of 142) | 0.60 | 9.47 | 6.6 | claw 54, ghost 36, pistol 15, rifle 12, deploy_ohm 7, deploy_dent 6, machine_pistol 6 | 3.2 |
| contractor | 131 | 1128 | 3 ±4 | 0 ±0 | 6 ±2 | 2 ±4 | 16 ±10 | 38 ±13 | 17 ±6 | 17 ±8 | 13 | 3.8/8.8/19.8 | 2.30 (112 of 131) | 0.63 | 11.06 | 8.1 | claw 43, ghost 32, rifle 17, deploy_ohm 11, pistol 9, deploy_dent 6, machine_pistol 4 | 4.6 |
| riot_cop | 162 | 1064 | 0 ±1 | 13 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 79 ±7 | 6 ±3 | 2 ±1 | 6 | 1.3/5.3/20.8 | 4.62 (88 of 162) | 0.21 | 9.88 | 5.0 | claw 59, ghost 41, pistol 17, rifle 12, deploy_dent 11, deploy_ohm 9, machine_pistol 5, ohm_bolt 2 | 1.6 |
| sentry_turret | 28 | 461 | 0 ±0 | 35 ±13 | 12 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 52 ±19 | 0 | 1.3/11.8/21.8 | 6.27 (21 of 28) | 1.45 | 61.59 | 15.5 | claw 17, machine_pistol 3, deploy_ohm 1, pistol 1 | 1.2 |
| robot_gunner | 36 | 453 | 0 ±0 | 19 ±3 | 7 ±2 | 0 ±0 | 0 ±0 | 27 ±7 | 14 ±4 | 33 ±4 | 9 | 3.8/11.3/19.3 | 4.87 (29 of 36) | 0.65 | 17.08 | 13.1 | claw 10, ghost 8, pistol 8, deploy_ohm 4, machine_pistol 2, gloria 2, turret_gun 1 | 3.0 |
| war_machine | 21 | 355 | 0 ±0 | 36 ±2 | 1 ±0 | 0 ±0 | 0 ±0 | 13 ±4 | 7 ±3 | 44 ±4 | 0 | 0.8/4.3/14.8 | 3.75 (21 of 21) | 0.40 | 260.04 | 21.3 | claw 7, gatling 1, ghost 1 | 0.9 |
| robot_thug | 33 | 300 | 0 ±0 | 12 ±8 | 0 ±0 | 0 ±0 | 0 ±0 | 76 ±10 | 8 ±5 | 5 ±4 | 8 | 1.3/6.3/22.3 | 5.93 (19 of 33) | 0.13 | 11.02 | 7.6 | claw 10, ghost 8, machine_pistol 5, pistol 4, deploy_ohm 3, gloria 2, rifle 1 | 2.2 |
| shield_robot | 12 | 215 | 0 ±0 | 14 ±3 | 4 ±1 | 0 ±0 | 0 ±0 | 60 ±14 | 2 ±1 | 20 ±10 | 1 | 1.3/4.3/16.8 | 8.87 (11 of 12) | 0.15 | 93.59 | 15.0 | claw 3, pistol 3, deploy_ohm 1, gatling 1 | 1.5 |

Unattributed damage to Rivet (no foe kind could be named): 0.

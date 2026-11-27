# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_plant/on2 --seeds=10 --waves=10 --game-flag=--foe-sig=robot_gunner` at rev `live tree`, 2026-11-27T21:44:11.754Z to 2026-11-27T21:48:29.983Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 10, 6: 5, 7: 5, 8: 5, 9: 5, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 369 | 3257 | 12 ±2 | 0 ±0 | 8 ±2 | 1 ±2 | 0 ±0 | 46 ±6 | 30 ±5 | 3 ±1 | 8 | 4.3/8.8/19.3 | 2.33 (302 of 369) | 0.37 | 6.34 | 8.1 | claw 196, pistol 109, ghost 45, rifle 8, deploy_ohm 4, gatling 2, rocket_launcher 1 | 1.4 |
| contractor | 96 | 872 | 4 ±2 | 0 ±0 | 6 ±2 | 4 ±4 | 0 ±0 | 52 ±11 | 30 ±8 | 5 ±3 | 11 | 4.3/9.3/18.8 | 2.50 (81 of 96) | 0.58 | 10.45 | 7.7 | ghost 29, claw 27, rifle 17, pistol 8, deploy_ohm 5, deploy_dent 2, gatling 1, rocket_launcher 1 | 5.8 |
| swat | 85 | 760 | 1 ±2 | 0 ±0 | 7 ±2 | 3 ±3 | 1 ±1 | 44 ±11 | 38 ±9 | 6 ±5 | 10 | 4.3/9.8/19.8 | 2.03 (74 of 85) | 0.65 | 9.39 | 7.8 | ghost 27, claw 27, rifle 12, pistol 12, deploy_ohm 3, gatling 1 | 5.3 |
| rocket_trooper | 85 | 716 | 0 ±0 | 23 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 25 ±11 | 31 ±6 | 21 ±5 | 12 | 5.8/10.8/19.8 | 2.73 (62 of 85) | 0.19 | 27.73 | 7.3 | claw 30, ghost 25, pistol 17, rifle 5, gloria 2, deploy_ohm 2, deploy_dent 1, rocket_launcher 1 | 7.7 |
| riot_cop | 94 | 616 | 0 ±1 | 10 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 83 ±6 | 4 ±2 | 2 ±1 | 4 | 1.8/6.3/20.3 | 5.13 (47 of 94) | 0.17 | 6.84 | 5.1 | claw 36, ghost 28, pistol 15, rifle 7, deploy_ohm 2, rocket_launcher 2, gloria 1, gatling 1, deploy_dent 1 | 1.6 |
| robot_gunner | 28 | 345 | 0 ±0 | 16 ±4 | 6 ±3 | 0 ±0 | 0 ±0 | 34 ±13 | 14 ±5 | 30 ±4 | 12 | 5.3/12.3/20.3 | 4.50 (19 of 28) | 0.57 | 4.67 | 11.7 | ghost 9, pistol 8, claw 5, deploy_dent 3, deploy_kerf 2, gloria 1 | 5.4 |
| sentry_turret | 22 | 315 | 0 ±0 | 34 ±10 | 11 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±1 | 55 ±15 | 0 | 1.3/11.3/21.8 | 6.37 (14 of 22) | 1.28 | 57.85 | 15.6 | claw 13, pistol 3, ghost 1, gatling 1, deploy_dent 1, deploy_ohm 1 | 1.1 |
| war_machine | 12 | 213 | 0 ±0 | 36 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 11 ±3 | 9 ±4 | 43 ±5 | 0 | 0.8/4.3/13.8 | 3.65 (12 of 12) | 0.41 | 226.74 | 18.8 | claw 4, ghost 2, gatling 1 | 1.2 |
| robot_thug | 24 | 197 | 0 ±0 | 13 ±3 | 0 ±0 | 0 ±0 | 0 ±0 | 77 ±4 | 7 ±3 | 2 ±2 | 5 | 1.8/5.8/20.3 | 5.63 (17 of 24) | 0.13 | 11.28 | 7.3 | claw 11, ghost 5, pistol 3, deploy_kerf 2, gloria 1 | 1.5 |
| shield_robot | 8 | 136 | 0 ±0 | 17 ±1 | 5 ±1 | 0 ±0 | 0 ±0 | 57 ±5 | 2 ±1 | 18 ±6 | 1 | 1.3/3.8/15.3 | 6.85 (7 of 8) | 0.20 | 114.86 | 21.3 | claw 2, ghost 1 | 1.6 |

Unattributed damage to Rivet (no foe kind could be named): 0.

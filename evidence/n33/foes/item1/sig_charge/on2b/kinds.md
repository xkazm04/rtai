# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_charge/on2b --seeds=10 --waves=10 --game-flag=--foe-sig=robot_thug` at rev `live tree`, 2026-11-27T15:07:54.857Z to 2026-11-27T15:11:08.640Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 10, 6: 5, 7: 4, 8: 4, 9: 4, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 361 | 3159 | 12 ±2 | 0 ±0 | 8 ±2 | 1 ±1 | 0 ±0 | 46 ±6 | 30 ±5 | 3 ±1 | 8 | 4.3/8.8/19.3 | 2.25 (298 of 361) | 0.37 | 6.00 | 8.1 | claw 194, pistol 108, ghost 42, rifle 7, deploy_ohm 4, rocket_launcher 2, gloria 1 | 1.4 |
| contractor | 86 | 755 | 4 ±2 | 0 ±0 | 6 ±2 | 2 ±4 | 0 ±0 | 52 ±10 | 31 ±9 | 4 ±3 | 11 | 4.3/9.3/19.3 | 2.25 (67 of 86) | 0.58 | 9.62 | 7.1 | ghost 27, claw 25, rifle 15, pistol 7, deploy_ohm 3, gloria 2, gatling 1 | 6.4 |
| rocket_trooper | 82 | 713 | 0 ±0 | 26 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 23 ±13 | 31 ±6 | 20 ±5 | 10 | 5.8/10.3/19.8 | 2.58 (66 of 82) | 0.21 | 35.34 | 7.3 | claw 27, ghost 24, pistol 18, rifle 5, gloria 3, rocket_launcher 2, deploy_ohm 1 | 7.8 |
| swat | 78 | 685 | 1 ±2 | 0 ±0 | 7 ±2 | 1 ±2 | 1 ±1 | 47 ±10 | 39 ±9 | 5 ±6 | 13 | 4.3/10.3/19.8 | 2.32 (65 of 78) | 0.64 | 9.41 | 8.9 | claw 25, ghost 24, rifle 12, pistol 11, deploy_ohm 4, gatling 1 | 5.5 |
| riot_cop | 91 | 599 | 0 ±0 | 11 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 83 ±6 | 5 ±2 | 1 ±1 | 4 | 1.3/6.3/20.3 | 5.18 (45 of 91) | 0.18 | 8.60 | 5.0 | claw 36, ghost 27, pistol 13, rifle 6, deploy_ohm 4, gloria 1, gatling 1, rocket_launcher 1 | 1.6 |
| sentry_turret | 19 | 325 | 0 ±0 | 26 ±14 | 7 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 66 ±18 | 0 | 1.3/17.8/24.8 | 5.92 (12 of 19) | 0.93 | 24.51 | 15.8 | claw 11, ghost 2, pistol 2, deploy_kerf 1, gatling 1 | 1.1 |
| robot_gunner | 23 | 301 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 66 ±11 | 25 ±14 | 8 ±4 | 11 | 6.3/11.3/21.3 | 4.47 (21 of 23) | 0.21 | 8.46 | 13.2 | pistol 7, ghost 5, claw 4, gloria 2, deploy_kerf 2, rocket_launcher 2, deploy_ohm 1 | 6.5 |
| robot_thug | 24 | 193 | 0 ±0 | 17 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 73 ±5 | 9 ±4 | 2 ±2 | 13 | 1.8/4.3/19.8 | 5.13 (20 of 24) | 0.19 | 15.65 | 7.5 | pistol 10, claw 8, ghost 4, gloria 1 | 1.9 |
| war_machine | 12 | 190 | 0 ±0 | 36 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 12 ±4 | 9 ±4 | 43 ±5 | 0 | 0.8/3.8/14.3 | 3.73 (11 of 12) | 0.41 | 246.40 | 18.8 | claw 4, ghost 1 | 1.0 |
| shield_robot | 6 | 106 | 0 ±0 | 11 ±3 | 4 ±1 | 0 ±0 | 0 ±0 | 45 ±24 | 2 ±2 | 38 ±27 | 1 | 1.3/1.8/17.8 | 10.00 (5 of 6) | 0.13 | 132.19 | - | - | - |

Unattributed damage to Rivet (no foe kind could be named): 0.

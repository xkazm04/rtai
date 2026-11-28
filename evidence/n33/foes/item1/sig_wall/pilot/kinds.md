# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_wall/on --seeds=10 --waves=10 --tracks-seeds=1-10 --game-flag=--foe-sig=riot_cop` at rev `live tree`, 2026-11-27T17:06:01.467Z to 2026-11-27T17:09:57.197Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 10, 6: 4, 7: 4, 8: 3, 9: 3, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 350 | 3174 | 11 ±3 | 0 ±0 | 8 ±2 | 1 ±1 | 0 ±0 | 47 ±5 | 30 ±4 | 3 ±1 | 9 | 4.3/8.8/19.3 | 2.27 (292 of 350) | 0.36 | 5.85 | 8.0 | claw 191, pistol 107, ghost 36, rifle 7, deploy_ohm 3, rocket_launcher 2, burn 1 | 1.4 |
| riot_cop | 83 | 1165 | 2 ±2 | 5 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 32 ±22 | 44 ±21 | 18 ±11 | 15 | 2.3/10.3/19.3 | 10.70 (49 of 83) | 0.08 | 6.55 | 11.4 | claw 58, ghost 10, pistol 9, rocket_launcher 3, gloria 1, burn 1 | 1.4 |
| contractor | 87 | 807 | 3 ±2 | 0 ±0 | 6 ±1 | 1 ±1 | 0 ±0 | 53 ±8 | 32 ±9 | 4 ±2 | 11 | 4.3/9.3/18.8 | 2.42 (70 of 87) | 0.63 | 8.98 | 6.5 | claw 29, ghost 23, rifle 15, pistol 9, deploy_ohm 3, gloria 2, burn 1, rocket_launcher 1 | 5.1 |
| swat | 70 | 635 | 0 ±1 | 0 ±0 | 7 ±3 | 1 ±1 | 1 ±1 | 43 ±9 | 42 ±8 | 5 ±3 | 11 | 4.8/10.3/18.8 | 1.53 (60 of 70) | 0.69 | 8.60 | 7.2 | claw 23, ghost 22, rifle 13, pistol 9 | 6.4 |
| rocket_trooper | 70 | 568 | 0 ±0 | 22 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 26 ±14 | 31 ±9 | 21 ±9 | 12 | 4.8/10.8/19.8 | 2.15 (49 of 70) | 0.17 | 29.15 | 6.7 | claw 28, ghost 18, pistol 10, deploy_ohm 5, gloria 4, rocket_launcher 3, rifle 2 | 4.4 |
| sentry_turret | 19 | 346 | 0 ±0 | 38 ±10 | 10 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 51 ±14 | 0 | 1.3/12.3/23.3 | 7.13 (17 of 19) | 1.21 | 65.88 | 17.6 | claw 14, deploy_ohm 2, ghost 1 | 1.0 |
| war_machine | 12 | 220 | 0 ±0 | 36 ±2 | 1 ±0 | 0 ±0 | 0 ±0 | 11 ±4 | 9 ±3 | 43 ±5 | 0 | 1.3/4.3/14.3 | 3.73 (12 of 12) | 0.40 | 225.63 | 17.1 | claw 3, ghost 2, gatling 1 | 1.1 |
| robot_gunner | 23 | 219 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 58 ±7 | 35 ±10 | 6 ±5 | 15 | 4.8/10.8/19.8 | 2.40 (20 of 23) | 0.21 | 4.83 | 8.9 | ghost 5, pistol 5, claw 4, deploy_ohm 3, gloria 2, rocket_launcher 2, burn 1, flamethrower 1 | 6.4 |
| robot_thug | 20 | 181 | 0 ±0 | 13 ±12 | 0 ±0 | 0 ±0 | 0 ±0 | 76 ±16 | 10 ±6 | 1 ±1 | 4 | 1.8/6.3/18.3 | 5.78 (16 of 20) | 0.12 | 3.94 | 9.2 | claw 7, ghost 6, pistol 3, gloria 2, burn 2 | 1.7 |
| shield_robot | 5 | 106 | 0 ±0 | 10 ±7 | 3 ±2 | 0 ±0 | 0 ±0 | 60 ±2 | 5 ±9 | 22 ±2 | 2 | 1.8/6.8/16.8 | 9.95 (3 of 5) | 0.11 | 47.43 | 19.6 | claw 2, deploy_ohm 1, gatling 1, rocket_launcher 1 | 1.6 |

Unattributed damage to Rivet (no foe kind could be named): 1.161.

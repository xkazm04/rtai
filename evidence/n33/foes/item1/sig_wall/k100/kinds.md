# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_wall/k100 --seeds=10 --waves=10 --tracks-seeds=1-10 --game-flag=--foe-sig=riot_cop` at rev `live tree`, 2026-11-27T18:40:51.102Z to 2026-11-27T18:43:49.931Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 10, 6: 6, 7: 6, 8: 5, 9: 5, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 369 | 3192 | 12 ±2 | 0 ±0 | 7 ±2 | 1 ±1 | 0 ±0 | 47 ±6 | 29 ±5 | 3 ±1 | 9 | 4.3/8.8/19.3 | 2.35 (307 of 369) | 0.36 | 5.57 | 8.0 | claw 193, pistol 109, ghost 45, rifle 15, deploy_ohm 4, turret_gun 1 | 1.4 |
| contractor | 101 | 910 | 5 ±3 | 0 ±0 | 6 ±2 | 6 ±8 | 0 ±0 | 47 ±9 | 32 ±10 | 3 ±2 | 11 | 3.8/9.3/18.8 | 2.28 (83 of 101) | 0.58 | 11.16 | 8.1 | claw 35, ghost 29, rifle 18, pistol 8, gloria 2, deploy_ohm 2, gatling 1 | 5.0 |
| rocket_trooper | 85 | 725 | 0 ±0 | 25 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 24 ±10 | 30 ±7 | 21 ±5 | 13 | 5.8/10.8/19.3 | 2.58 (63 of 85) | 0.20 | 31.91 | 7.7 | claw 32, ghost 25, pistol 18, rifle 3, gloria 2, deploy_ohm 2 | 6.2 |
| swat | 85 | 713 | 0 ±1 | 0 ±0 | 7 ±2 | 3 ±5 | 1 ±1 | 46 ±14 | 37 ±11 | 5 ±2 | 9 | 4.8/9.8/19.8 | 1.75 (74 of 85) | 0.65 | 10.23 | 7.8 | ghost 27, claw 27, pistol 12, rifle 11, deploy_ohm 4 | 4.8 |
| riot_cop | 91 | 669 | 1 ±2 | 9 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 66 ±9 | 19 ±8 | 6 ±4 | 7 | 1.8/7.8/19.8 | 6.42 (49 of 91) | 0.14 | 6.89 | 6.8 | claw 38, ghost 24, pistol 15, rifle 9, deploy_ohm 3, gloria 1, gatling 1 | 1.8 |
| sentry_turret | 30 | 448 | 0 ±0 | 39 ±16 | 12 ±7 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±1 | 49 ±22 | 0 | 1.3/13.3/23.3 | 6.08 (23 of 30) | 1.36 | 59.36 | 15.7 | claw 16, deploy_kerf 4, burn 3, pistol 1, gatling 1, ghost 1 | 1.0 |
| robot_gunner | 34 | 353 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 58 ±19 | 31 ±23 | 10 ±8 | 14 | 5.3/11.3/21.8 | 2.47 (30 of 34) | 0.24 | 7.47 | 10.9 | ghost 8, claw 7, pistol 7, deploy_kerf 3, gloria 2, deploy_ohm 2, rifle 1, burn 1 | 6.7 |
| war_machine | 12 | 246 | 0 ±0 | 36 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 10 ±3 | 10 ±3 | 43 ±4 | 0 | 0.8/4.3/13.8 | 3.80 (12 of 12) | 0.40 | 201.22 | 21.2 | claw 5, ghost 1, gatling 1 | 1.0 |
| robot_thug | 30 | 245 | 0 ±0 | 12 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 78 ±9 | 8 ±5 | 1 ±0 | 4 | 1.8/7.3/19.3 | 4.65 (19 of 30) | 0.11 | 6.17 | 7.7 | pistol 10, claw 7, ghost 7, gloria 2, deploy_kerf 2, burn 1 | 2.3 |
| shield_robot | 6 | 91 | 0 ±0 | 10 ±8 | 3 ±3 | 0 ±0 | 0 ±0 | 57 ±14 | 21 ±20 | 9 ±6 | 2 | 1.3/5.8/16.8 | 6.07 (5 of 6) | 0.12 | 63.44 | 32.1 | burn 1 | 6.4 |

Unattributed damage to Rivet (no foe kind could be named): 0.

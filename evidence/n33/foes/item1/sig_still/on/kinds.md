# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_still/on --seeds=10 --waves=10 --game-flag=--foe-sig=rocket_trooper` at rev `live tree`, 2026-11-27T21:04:22.212Z to 2026-11-27T21:07:23.868Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 10, 6: 5, 7: 5, 8: 5, 9: 5, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 369 | 3234 | 12 ±2 | 0 ±0 | 8 ±2 | 1 ±2 | 0 ±0 | 46 ±6 | 30 ±5 | 3 ±1 | 9 | 4.3/8.8/19.3 | 2.25 (303 of 369) | 0.36 | 5.62 | 8.1 | claw 198, pistol 105, ghost 46, rifle 6, deploy_ohm 6, rocket_launcher 2, deploy_dent 1 | 1.4 |
| contractor | 96 | 803 | 4 ±3 | 0 ±0 | 6 ±2 | 4 ±6 | 0 ±0 | 50 ±10 | 32 ±9 | 4 ±3 | 13 | 4.3/9.3/19.3 | 2.00 (77 of 96) | 0.63 | 12.00 | 7.1 | ghost 30, claw 29, rifle 17, pistol 7, deploy_ohm 4, rocket_launcher 2, deploy_dent 1 | 5.8 |
| swat | 85 | 767 | 1 ±2 | 0 ±0 | 7 ±2 | 4 ±4 | 1 ±1 | 44 ±11 | 38 ±8 | 6 ±5 | 10 | 4.8/10.3/19.3 | 2.03 (71 of 85) | 0.67 | 11.82 | 7.8 | ghost 26, claw 26, pistol 13, rifle 10, deploy_ohm 4, rocket_launcher 2, deploy_dent 1 | 5.2 |
| rocket_trooper | 85 | 710 | 0 ±0 | 24 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 25 ±12 | 31 ±6 | 20 ±5 | 13 | 5.8/10.3/19.3 | 2.27 (63 of 85) | 0.20 | 37.07 | 7.7 | claw 32, ghost 24, pistol 15, rifle 4, deploy_ohm 4, rocket_launcher 3, gloria 2 | 7.0 |
| riot_cop | 94 | 575 | 0 ±0 | 11 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 82 ±7 | 5 ±2 | 2 ±1 | 4 | 1.3/6.3/20.8 | 4.60 (49 of 94) | 0.18 | 8.34 | 5.0 | claw 40, ghost 26, pistol 13, rifle 8, deploy_ohm 3, rocket_launcher 2, gloria 1 | 1.4 |
| sentry_turret | 22 | 325 | 0 ±0 | 35 ±12 | 11 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 53 ±18 | 0 | 1.3/14.8/21.8 | 6.50 (16 of 22) | 1.29 | 54.65 | 14.4 | claw 13, pistol 3, deploy_kerf 3, deploy_dent 1 | 1.1 |
| robot_gunner | 28 | 314 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 56 ±15 | 29 ±9 | 15 ±8 | 11 | 5.3/10.8/20.3 | 3.95 (24 of 28) | 0.22 | 5.51 | 10.3 | pistol 7, ghost 5, claw 4, gloria 3, deploy_kerf 3, rocket_launcher 2, deploy_ohm 1, rifle 1 | 6.5 |
| war_machine | 12 | 201 | 0 ±0 | 36 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 12 ±3 | 9 ±4 | 43 ±5 | 0 | 0.8/3.8/14.3 | 3.73 (12 of 12) | 0.41 | 236.75 | 18.5 | claw 5, ghost 1 | 1.0 |
| robot_thug | 24 | 189 | 0 ±0 | 14 ±8 | 0 ±0 | 0 ±0 | 0 ±0 | 75 ±10 | 7 ±1 | 3 ±3 | 5 | 1.8/5.8/19.8 | 5.57 (16 of 24) | 0.16 | 12.59 | 7.9 | ghost 8, pistol 7, claw 3, deploy_kerf 3, gloria 2 | 2.2 |
| shield_robot | 8 | 131 | 0 ±0 | 13 ±10 | 4 ±3 | 0 ±0 | 0 ±0 | 59 ±8 | 2 ±2 | 22 ±8 | 1 | 1.3/5.3/17.3 | 6.28 (5 of 8) | 0.15 | 97.54 | 15.0 | ghost 1, claw 1, rocket_launcher 1 | 6.1 |

Unattributed damage to Rivet (no foe kind could be named): 2.885.

# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_pair/on --seeds=10 --waves=10 --game-flag=--foe-sig=swat` at rev `live tree`, 2026-11-27T15:44:04.055Z to 2026-11-27T15:49:07.561Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 10, 6: 6, 7: 6, 8: 6, 9: 4, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 362 | 3102 | 12 ±2 | 0 ±0 | 8 ±2 | 2 ±3 | 0 ±0 | 46 ±5 | 29 ±4 | 3 ±1 | 8 | 4.3/8.8/19.3 | 2.27 (301 of 362) | 0.36 | 6.03 | 8.1 | claw 196, pistol 106, ghost 46, rifle 5, rocket_launcher 2, gloria 1, gatling 1 | 1.4 |
| swat | 86 | 849 | 1 ±3 | 0 ±0 | 6 ±2 | 2 ±6 | 17 ±6 | 29 ±13 | 26 ±7 | 17 ±6 | 9 | 4.3/9.8/19.3 | 2.38 (74 of 86) | 0.62 | 11.08 | 8.8 | claw 33, ghost 28, pistol 8, rifle 8, rocket_launcher 3, deploy_ohm 2 | 3.7 |
| contractor | 100 | 833 | 4 ±2 | 0 ±0 | 6 ±2 | 2 ±2 | 0 ±0 | 51 ±10 | 32 ±8 | 5 ±2 | 12 | 4.8/9.3/18.8 | 2.40 (77 of 100) | 0.62 | 10.35 | 7.5 | ghost 38, claw 29, rifle 19, pistol 7, deploy_ohm 3, rocket_launcher 3, gloria 1 | 5.8 |
| rocket_trooper | 81 | 676 | 0 ±0 | 24 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 27 ±10 | 29 ±11 | 19 ±12 | 13 | 6.3/11.3/19.3 | 2.17 (63 of 81) | 0.22 | 30.11 | 7.6 | claw 28, ghost 27, pistol 8, rifle 6, rocket_launcher 4, gloria 3, turret_gun 2, deploy_ohm 1 | 8.0 |
| riot_cop | 100 | 584 | 0 ±0 | 11 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 83 ±5 | 4 ±1 | 2 ±0 | 4 | 1.3/6.3/20.3 | 4.87 (55 of 100) | 0.19 | 8.70 | 5.0 | ghost 38, claw 36, pistol 14, rifle 5, rocket_launcher 4, deploy_ohm 2 | 1.8 |
| sentry_turret | 27 | 437 | 0 ±0 | 45 ±11 | 16 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±0 | 38 ±16 | 0 | 1.3/9.8/19.8 | 5.77 (26 of 27) | 1.93 | 80.11 | 16.5 | claw 23, deploy_kerf 1, pistol 1 | 1.0 |
| robot_gunner | 33 | 384 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 54 ±13 | 37 ±14 | 9 ±3 | 12 | 4.8/10.3/19.8 | 2.78 (31 of 33) | 0.23 | 10.13 | 11.9 | ghost 12, claw 8, pistol 4, rocket_launcher 3, deploy_kerf 2, deploy_ohm 2, gloria 1 | 4.7 |
| robot_thug | 31 | 264 | 0 ±0 | 16 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 72 ±7 | 7 ±4 | 5 ±4 | 3 | 1.8/4.8/17.8 | 4.82 (28 of 31) | 0.19 | 13.09 | 7.5 | claw 19, ghost 7, pistol 2, rifle 1 | 1.4 |
| war_machine | 12 | 224 | 0 ±0 | 37 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 11 ±5 | 7 ±3 | 45 ±5 | 1 | 0.8/4.3/13.8 | 3.75 (12 of 12) | 0.41 | 257.47 | 22.5 | claw 5, pistol 1 | 1.0 |
| shield_robot | 8 | 144 | 0 ±0 | 16 ±2 | 5 ±0 | 0 ±0 | 0 ±0 | 65 ±3 | 2 ±2 | 13 ±3 | 1 | 1.3/3.8/15.8 | 9.87 (8 of 8) | 0.18 | 109.52 | 16.8 | deploy_ohm 1, claw 1 | 1.3 |

Unattributed damage to Rivet (no foe kind could be named): 0.112.

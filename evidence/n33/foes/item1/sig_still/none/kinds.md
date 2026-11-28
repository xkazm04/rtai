# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_still/none --rev=90b396e10c87c6e0b31be2ecbf36673920a15275 --seeds=10 --waves=10 --game-flag=--foe-sig=none` at rev `90b396e10c87c6e0b31be2ecbf36673920a15275`, 2026-11-27T20:58:02.033Z to 2026-11-27T21:03:44.702Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 10, 6: 5, 7: 5, 8: 5, 9: 5, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 369 | 3279 | 12 ±2 | 0 ±0 | 8 ±2 | 1 ±2 | 0 ±0 | 46 ±6 | 30 ±5 | 3 ±1 | 8 | 4.3/8.8/19.3 | 2.25 (304 of 369) | 0.37 | 5.93 | 8.3 | claw 196, pistol 106, ghost 46, rifle 8, deploy_ohm 5, rocket_launcher 2, ohm_bolt 1 | 1.4 |
| contractor | 96 | 792 | 4 ±3 | 0 ±0 | 6 ±2 | 4 ±6 | 0 ±0 | 51 ±10 | 30 ±8 | 5 ±3 | 12 | 4.3/9.3/19.3 | 2.03 (78 of 96) | 0.62 | 11.32 | 6.1 | ghost 30, claw 27, rifle 19, pistol 7, deploy_ohm 4, deploy_dent 3, rocket_launcher 2 | 6.2 |
| swat | 85 | 764 | 0 ±2 | 0 ±0 | 7 ±2 | 3 ±4 | 1 ±1 | 45 ±10 | 38 ±8 | 6 ±6 | 11 | 4.3/10.3/19.3 | 1.90 (71 of 85) | 0.66 | 10.63 | 7.8 | ghost 26, claw 26, rifle 12, pistol 11, deploy_ohm 4, deploy_dent 2, rocket_launcher 2, ohm_bolt 1 | 5.5 |
| rocket_trooper | 85 | 692 | 0 ±0 | 24 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 24 ±13 | 29 ±5 | 22 ±6 | 11 | 5.8/10.3/19.8 | 2.32 (64 of 85) | 0.20 | 36.20 | 7.7 | claw 31, ghost 24, pistol 15, rifle 4, deploy_ohm 4, rocket_launcher 3, gloria 2 | 7.7 |
| riot_cop | 94 | 598 | 0 ±0 | 11 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 83 ±6 | 4 ±2 | 2 ±1 | 4 | 1.8/6.8/20.3 | 5.03 (50 of 94) | 0.17 | 6.82 | 5.0 | claw 39, ghost 26, pistol 14, rifle 7, deploy_ohm 4, rocket_launcher 2, gloria 1 | 1.4 |
| sentry_turret | 22 | 318 | 0 ±0 | 34 ±11 | 11 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 55 ±16 | 0 | 1.3/14.8/21.8 | 6.80 (15 of 22) | 1.24 | 52.88 | 13.6 | claw 15, pistol 3, deploy_kerf 2 | 1.1 |
| robot_gunner | 28 | 298 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 56 ±16 | 28 ±9 | 14 ±9 | 10 | 5.8/11.3/20.8 | 3.95 (23 of 28) | 0.23 | 7.42 | 9.3 | pistol 7, ghost 5, claw 5, gloria 3, deploy_kerf 2, deploy_dent 2, rocket_launcher 2 | 5.3 |
| war_machine | 12 | 208 | 0 ±0 | 36 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 12 ±3 | 10 ±4 | 42 ±4 | 0 | 0.8/4.3/13.8 | 3.73 (12 of 12) | 0.40 | 234.01 | 18.5 | claw 5, ghost 1 | 1.0 |
| robot_thug | 24 | 192 | 0 ±0 | 14 ±8 | 0 ±0 | 0 ±0 | 0 ±0 | 76 ±10 | 7 ±2 | 3 ±3 | 4 | 1.8/5.8/19.8 | 5.88 (16 of 24) | 0.16 | 12.41 | 7.2 | ghost 8, pistol 7, deploy_kerf 4, claw 3, gloria 2 | 2.2 |
| shield_robot | 8 | 135 | 0 ±0 | 14 ±9 | 4 ±3 | 0 ±0 | 0 ±0 | 56 ±6 | 2 ±2 | 23 ±10 | 1 | 1.3/5.3/16.8 | 6.80 (6 of 8) | 0.15 | 94.68 | 15.0 | ghost 1, claw 1, rocket_launcher 1 | 6.1 |

Unattributed damage to Rivet (no foe kind could be named): 2.885.

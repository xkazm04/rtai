# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --rev=0c51d6065684e1d9cbdcdb11412987887f2f1cbf --out=evidence/n33/foes/item1/sig_pair/moments3 --seeds=10 --waves=10 --game-flag=--foe-sig=swat` at rev `0c51d6065684e1d9cbdcdb11412987887f2f1cbf`, 2026-11-27T20:28:45.560Z to 2026-11-27T20:31:40.719Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 10, 6: 7, 7: 5, 8: 4, 9: 3, 10: 1.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 362 | 3050 | 12 ±2 | 0 ±0 | 8 ±2 | 1 ±2 | 0 ±0 | 47 ±5 | 29 ±4 | 3 ±1 | 9 | 4.3/8.8/19.3 | 2.25 (303 of 362) | 0.38 | 5.63 | 7.9 | claw 190, pistol 108, ghost 41, rifle 11, deploy_ohm 6, gloria 1, turret_gun 1 | 1.4 |
| contractor | 87 | 788 | 4 ±3 | 0 ±0 | 6 ±2 | 1 ±3 | 0 ±0 | 50 ±11 | 34 ±10 | 4 ±2 | 12 | 3.8/9.3/18.8 | 2.18 (68 of 87) | 0.61 | 10.25 | 8.5 | claw 34, ghost 28, rifle 9, pistol 5, gloria 2, deploy_ohm 1 | 3.4 |
| rocket_trooper | 82 | 661 | 0 ±0 | 26 ±7 | 0 ±0 | 0 ±0 | 0 ±0 | 25 ±11 | 29 ±9 | 20 ±10 | 12 | 6.3/11.3/19.8 | 2.23 (61 of 82) | 0.22 | 38.51 | 7.0 | claw 28, ghost 22, pistol 15, rifle 4, gloria 4, rocket_launcher 2, deploy_ohm 1 | 7.5 |
| swat | 74 | 596 | 0 ±1 | 0 ±0 | 7 ±1 | 2 ±3 | 11 ±4 | 31 ±13 | 21 ±7 | 28 ±9 | 7 | 4.3/10.3/20.3 | 1.47 (54 of 74) | 0.64 | 11.45 | 7.1 | ghost 22, claw 22, rifle 15, pistol 14, deploy_ohm 1 | 4.5 |
| riot_cop | 94 | 559 | 0 ±0 | 11 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 83 ±8 | 4 ±2 | 2 ±0 | 4 | 1.3/6.3/20.3 | 4.43 (51 of 94) | 0.18 | 8.24 | 5.0 | claw 38, ghost 29, pistol 12, rifle 11, gloria 1 | 1.4 |
| sentry_turret | 24 | 498 | 0 ±0 | 32 ±6 | 14 ±3 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 54 ±8 | 0 | 1.3/14.3/20.8 | 6.43 (22 of 24) | 1.70 | 61.43 | 17.9 | claw 15, gloria 1, pistol 1, deploy_ohm 1 | 1.0 |
| robot_gunner | 25 | 388 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 56 ±12 | 35 ±11 | 8 ±3 | 9 | 3.8/10.3/19.8 | 3.02 (22 of 25) | 0.20 | 4.08 | 12.7 | pistol 8, ghost 5, claw 4, rocket_launcher 4, gloria 2, deploy_ohm 1, turret_gun 1 | 9.0 |
| robot_thug | 29 | 240 | 0 ±0 | 17 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 73 ±10 | 7 ±4 | 2 ±2 | 4 | 1.8/4.3/17.8 | 4.75 (23 of 29) | 0.20 | 9.55 | 7.2 | claw 11, pistol 6, ghost 5, gloria 2 | 1.5 |
| war_machine | 11 | 200 | 0 ±0 | 36 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 12 ±4 | 7 ±4 | 43 ±6 | 0 | 0.8/4.3/16.3 | 3.77 (11 of 11) | 0.41 | 217.70 | 19.3 | claw 5, ghost 1, pistol 1 | 1.1 |
| shield_robot | 6 | 130 | 0 ±0 | 12 ±6 | 4 ±2 | 0 ±0 | 0 ±0 | 68 ±2 | 4 ±1 | 11 ±9 | 5 | 1.8/5.3/15.3 | 6.97 (4 of 6) | 0.14 | 83.40 | 4.0 | gloria 1, ghost 1 | 1.7 |

Unattributed damage to Rivet (no foe kind could be named): 0.

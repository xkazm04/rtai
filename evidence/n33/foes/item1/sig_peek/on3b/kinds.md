# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_peek/on3b --seeds=10 --waves=10 --game-flag=--foe-sig=patrol_cop` at rev `live tree`, 2026-11-27T19:31:41.291Z to 2026-11-27T19:36:01.440Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 10, 6: 7, 7: 7, 8: 5, 9: 4, 10: 1.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 366 | 2823 | 13 ±2 | 0 ±0 | 2 ±0 | 7 ±4 | 0 ±0 | 53 ±5 | 23 ±5 | 1 ±0 | 10 | 3.3/8.8/20.3 | 2.18 (136 of 366) | 0.11 | 2.30 | 6.9 | claw 264, pistol 48, ghost 33, rifle 10, deploy_ohm 6, gloria 1, deploy_dent 1 | 1.3 |
| contractor | 103 | 923 | 3 ±4 | 0 ±0 | 6 ±1 | 4 ±4 | 0 ±0 | 51 ±10 | 32 ±9 | 3 ±2 | 12 | 3.8/9.3/18.8 | 2.73 (87 of 103) | 0.58 | 9.36 | 8.6 | claw 37, ghost 28, rifle 18, pistol 7, deploy_ohm 6, gloria 1 | 4.8 |
| swat | 85 | 728 | 1 ±2 | 0 ±0 | 7 ±2 | 3 ±4 | 0 ±1 | 46 ±12 | 37 ±9 | 4 ±2 | 8 | 4.8/10.8/19.3 | 1.67 (68 of 85) | 0.68 | 10.01 | 7.8 | claw 31, ghost 24, rifle 13, pistol 12, deploy_ohm 1 | 5.0 |
| rocket_trooper | 84 | 678 | 0 ±0 | 24 ±7 | 0 ±0 | 0 ±0 | 0 ±0 | 24 ±10 | 31 ±13 | 21 ±7 | 12 | 5.3/11.3/20.3 | 2.37 (63 of 84) | 0.21 | 32.92 | 7.2 | claw 34, ghost 20, pistol 15, rifle 4, deploy_ohm 4, gloria 3, rocket_launcher 3 | 5.6 |
| riot_cop | 92 | 648 | 1 ±1 | 11 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 82 ±7 | 5 ±3 | 1 ±0 | 5 | 1.3/6.8/19.3 | 4.75 (56 of 92) | 0.19 | 10.44 | 6.3 | claw 49, ghost 24, rifle 10, pistol 6, gloria 1, deploy_dent 1, deploy_ohm 1 | 1.3 |
| sentry_turret | 31 | 397 | 0 ±0 | 36 ±11 | 10 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 53 ±17 | 0 | 1.3/12.8/23.3 | 6.15 (20 of 31) | 1.27 | 69.73 | 12.1 | claw 17, pistol 2, ghost 2, deploy_kerf 1, rocket_launcher 1 | 1.1 |
| robot_gunner | 38 | 376 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 48 ±8 | 46 ±10 | 5 ±4 | 12 | 3.8/9.8/20.8 | 2.68 (35 of 38) | 0.23 | 15.80 | 10.7 | claw 11, deploy_kerf 7, ghost 6, pistol 6, deploy_ohm 2, gloria 1, rocket_launcher 1 | 3.8 |
| war_machine | 11 | 222 | 0 ±0 | 36 ±2 | 1 ±0 | 0 ±0 | 0 ±0 | 11 ±2 | 9 ±3 | 43 ±3 | 0 | 0.8/4.3/13.3 | 3.73 (11 of 11) | 0.40 | 205.97 | 19.8 | claw 7, ghost 1 | 0.9 |
| robot_thug | 30 | 219 | 0 ±0 | 13 ±7 | 0 ±0 | 0 ±0 | 0 ±0 | 78 ±16 | 8 ±8 | 1 ±1 | 3 | 1.3/6.3/19.3 | 5.42 (26 of 30) | 0.16 | 15.81 | 7.3 | claw 13, ghost 7, pistol 6, deploy_kerf 1, gloria 1 | 1.5 |
| shield_robot | 5 | 47 | 0 ±0 | 10 ±12 | 3 ±4 | 0 ±0 | 0 ±0 | 67 ±14 | 1 ±2 | 18 ±20 | 1 | 1.3/7.8/18.8 | 7.97 (3 of 5) | 0.11 | 157.55 | 4.8 | rocket_launcher 1 | 6.9 |

Unattributed damage to Rivet (no foe kind could be named): 0.146.

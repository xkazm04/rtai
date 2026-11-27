# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_peek/on2 --seeds=10 --waves=10 --game-flag=--foe-sig=patrol_cop` at rev `live tree`, 2026-11-27T16:27:52.745Z to 2026-11-27T16:33:17.582Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 10, 6: 7, 7: 7, 8: 5, 9: 4, 10: 4.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 371 | 3313 | 12 ±2 | 0 ±0 | 6 ±1 | 3 ±4 | 0 ±0 | 48 ±4 | 28 ±3 | 2 ±1 | 10 | 4.3/9.3/19.3 | 2.37 (269 of 371) | 0.29 | 3.84 | 7.3 | claw 220, pistol 84, ghost 46, rifle 9, deploy_ohm 3, rocket_launcher 3, gloria 1 | 1.4 |
| rocket_trooper | 87 | 1053 | 0 ±0 | 27 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 20 ±11 | 27 ±10 | 26 ±12 | 12 | 5.8/10.3/19.8 | 2.93 (65 of 87) | 0.21 | 29.95 | 8.0 | claw 34, ghost 26, pistol 8, rocket_launcher 5, gloria 4, deploy_ohm 3, gatling 2, rifle 1 | 4.8 |
| contractor | 105 | 999 | 2 ±2 | 0 ±0 | 6 ±2 | 1 ±1 | 0 ±0 | 50 ±10 | 36 ±10 | 4 ±2 | 12 | 4.3/8.8/18.3 | 2.38 (84 of 105) | 0.59 | 8.79 | 7.6 | ghost 41, claw 38, rifle 8, pistol 7, deploy_ohm 4, gatling 1, gloria 1, rocket_launcher 1 | 5.3 |
| swat | 86 | 792 | 1 ±1 | 0 ±0 | 7 ±2 | 3 ±7 | 0 ±1 | 43 ±9 | 40 ±8 | 6 ±3 | 10 | 4.8/9.8/18.8 | 1.58 (69 of 86) | 0.65 | 9.82 | 8.5 | claw 34, ghost 30, rifle 10, pistol 8, gatling 1, deploy_ohm 1, rocket_launcher 1 | 4.3 |
| riot_cop | 98 | 730 | 0 ±0 | 13 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 79 ±7 | 6 ±2 | 2 ±1 | 5 | 1.3/4.8/19.3 | 5.43 (55 of 98) | 0.22 | 7.29 | 6.0 | claw 42, ghost 33, pistol 10, rifle 5, gloria 3, deploy_ohm 2, rocket_launcher 1 | 1.7 |
| sentry_turret | 29 | 489 | 0 ±0 | 35 ±12 | 11 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 53 ±18 | 0 | 1.3/13.8/23.8 | 6.78 (21 of 29) | 1.29 | 51.94 | 15.8 | claw 19, ghost 2, deploy_kerf 1, pistol 1, deploy_ohm 1, ohm_bolt 1 | 1.0 |
| robot_gunner | 37 | 401 | 0 ±0 | 1 ±1 | 0 ±0 | 0 ±0 | 0 ±0 | 53 ±14 | 38 ±15 | 7 ±5 | 10 | 3.8/10.3/19.3 | 1.78 (31 of 37) | 0.19 | 7.07 | 9.7 | claw 13, ghost 9, pistol 4, gloria 3, rocket_launcher 3, deploy_kerf 2, turret_gun 1, deploy_ohm 1 | 3.3 |
| robot_thug | 32 | 247 | 0 ±0 | 13 ±7 | 0 ±0 | 0 ±0 | 0 ±0 | 77 ±8 | 6 ±2 | 4 ±3 | 3 | 1.8/6.8/20.3 | 5.30 (21 of 32) | 0.14 | 6.92 | 6.9 | claw 14, ghost 7, pistol 4, deploy_kerf 2, gloria 1, deploy_ohm 1, rifle 1 | 1.5 |
| war_machine | 14 | 237 | 0 ±0 | 36 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 13 ±4 | 8 ±3 | 43 ±5 | 0 | 0.8/3.8/14.3 | 3.73 (14 of 14) | 0.41 | 260.33 | 23.2 | claw 5, deploy_kerf 1, pistol 1 | 1.1 |
| shield_robot | 8 | 131 | 0 ±0 | 6 ±5 | 2 ±2 | 0 ±0 | 0 ±0 | 69 ±16 | 2 ±2 | 21 ±11 | 1 | 1.3/5.3/15.3 | 9.45 (6 of 8) | 0.08 | 25.64 | 16.4 | claw 2, rocket_launcher 2, deploy_ohm 1, ohm_bolt 1 | 1.4 |

Unattributed damage to Rivet (no foe kind could be named): 9.797.

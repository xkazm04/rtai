# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_peek/on3 --seeds=10 --waves=10 --game-flag=--foe-sig=patrol_cop` at rev `live tree`, 2026-11-27T19:21:12.370Z to 2026-11-27T19:28:31.969Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 10, 6: 7, 7: 6, 8: 5, 9: 3, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 362 | 2994 | 13 ±3 | 0 ±0 | 3 ±1 | 5 ±1 | 0 ±0 | 49 ±3 | 28 ±4 | 2 ±1 | 14 | 4.3/9.3/20.3 | 2.35 (197 of 362) | 0.17 | 2.86 | 7.5 | claw 245, pistol 70, ghost 27, deploy_ohm 10, rifle 7 | 1.3 |
| contractor | 98 | 906 | 3 ±4 | 0 ±0 | 6 ±2 | 1 ±3 | 0 ±0 | 52 ±11 | 34 ±11 | 4 ±3 | 11 | 3.8/8.8/19.3 | 2.48 (74 of 98) | 0.56 | 9.01 | 8.0 | claw 41, ghost 25, rifle 11, deploy_ohm 9, pistol 4, gloria 2, rocket_launcher 2, ohm_bolt 1 | 3.2 |
| rocket_trooper | 82 | 773 | 0 ±0 | 25 ±8 | 0 ±0 | 0 ±0 | 0 ±0 | 26 ±13 | 29 ±9 | 20 ±7 | 14 | 6.3/10.8/19.8 | 2.53 (60 of 82) | 0.18 | 25.96 | 6.5 | claw 27, ghost 19, pistol 14, rifle 5, gloria 4, deploy_ohm 4, rocket_launcher 2, ohm_bolt 1 | 6.1 |
| swat | 83 | 711 | 0 ±1 | 0 ±0 | 7 ±3 | 0 ±0 | 0 ±0 | 48 ±14 | 39 ±10 | 5 ±4 | 9 | 5.3/10.8/19.3 | 1.78 (71 of 83) | 0.69 | 10.19 | 7.3 | claw 25, rifle 19, ghost 19, pistol 13, deploy_ohm 6, rocket_launcher 1 | 6.7 |
| riot_cop | 91 | 642 | 0 ±0 | 13 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 78 ±9 | 6 ±2 | 2 ±2 | 6 | 1.3/5.3/19.8 | 5.12 (50 of 91) | 0.22 | 13.02 | 5.9 | claw 35, ghost 23, pistol 14, rifle 12, deploy_ohm 3, gloria 1 | 1.6 |
| sentry_turret | 32 | 474 | 0 ±0 | 36 ±17 | 11 ±8 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 53 ±25 | 0 | 1.3/11.8/23.3 | 6.73 (20 of 32) | 1.29 | 84.28 | 15.9 | claw 22, pistol 3, deploy_kerf 1, ghost 1 | 1.0 |
| robot_gunner | 31 | 359 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 55 ±11 | 35 ±13 | 9 ±5 | 12 | 5.3/10.8/21.3 | 3.45 (30 of 31) | 0.22 | 2.68 | 11.9 | claw 8, pistol 6, ghost 5, deploy_kerf 4, gloria 3, rocket_launcher 2, rifle 1, turret_gun 1, deploy_ohm 1 | 6.4 |
| robot_thug | 34 | 288 | 0 ±0 | 12 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 77 ±8 | 7 ±3 | 3 ±3 | 4 | 1.8/6.3/20.3 | 6.55 (25 of 34) | 0.14 | 7.96 | 8.9 | claw 14, pistol 8, ghost 6, gloria 2, rocket_launcher 2, deploy_ohm 1 | 1.6 |
| war_machine | 12 | 241 | 0 ±0 | 37 ±2 | 1 ±0 | 0 ±0 | 0 ±0 | 10 ±4 | 9 ±3 | 45 ±4 | 0 | 0.8/4.3/13.3 | 3.80 (12 of 12) | 0.40 | 203.71 | 20.0 | claw 4, ghost 2, deploy_kerf 1, pistol 1, ohm_bolt 1 | 1.1 |
| shield_robot | 2 | 38 | 0 ±0 | 13 ±3 | 4 ±2 | 0 ±0 | 0 ±0 | 57 ±10 | 1 ±0 | 25 ±15 | 1 | 1.3/6.8/17.3 | 8.47 (2 of 2) | 0.16 | 148.17 | 10.0 | ghost 1 | 1.8 |

Unattributed damage to Rivet (no foe kind could be named): 1.656.

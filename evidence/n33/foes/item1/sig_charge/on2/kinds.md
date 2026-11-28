# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_charge/on2 --seeds=10 --waves=10 --game-flag=--foe-sig=robot_thug` at rev `live tree`, 2026-11-27T15:00:53.452Z to 2026-11-27T15:05:32.843Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 10, 6: 5, 7: 5, 8: 5, 9: 5, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 368 | 3250 | 12 ±2 | 0 ±0 | 8 ±2 | 2 ±2 | 0 ±0 | 46 ±6 | 29 ±5 | 3 ±1 | 8 | 4.3/8.8/19.3 | 2.25 (305 of 368) | 0.37 | 5.87 | 8.1 | claw 198, pistol 109, ghost 44, rifle 7, deploy_ohm 5 | 1.4 |
| contractor | 95 | 814 | 4 ±2 | 0 ±0 | 6 ±2 | 5 ±6 | 0 ±0 | 50 ±10 | 29 ±8 | 5 ±3 | 11 | 4.3/9.3/19.3 | 2.27 (77 of 95) | 0.62 | 10.70 | 7.1 | claw 30, ghost 26, rifle 17, pistol 8, deploy_ohm 4, gloria 2, gatling 1, rocket_launcher 1 | 6.0 |
| swat | 84 | 745 | 1 ±3 | 0 ±0 | 7 ±2 | 4 ±6 | 1 ±1 | 46 ±11 | 37 ±8 | 5 ±5 | 12 | 4.3/10.3/19.8 | 2.23 (68 of 84) | 0.65 | 10.36 | 7.8 | claw 29, ghost 21, pistol 13, rifle 12, deploy_ohm 4, gloria 1, gatling 1 | 5.3 |
| rocket_trooper | 86 | 701 | 0 ±0 | 24 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 23 ±12 | 31 ±5 | 22 ±6 | 12 | 5.3/10.8/19.8 | 2.20 (67 of 86) | 0.20 | 24.79 | 7.3 | claw 29, ghost 24, pistol 17, rifle 5, gloria 4, rocket_launcher 4, deploy_ohm 2 | 7.6 |
| riot_cop | 94 | 606 | 0 ±1 | 10 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 84 ±7 | 4 ±2 | 1 ±1 | 4 | 1.8/6.3/20.3 | 5.15 (49 of 94) | 0.17 | 7.37 | 5.3 | claw 39, ghost 28, pistol 14, rifle 6, deploy_ohm 2, gloria 1, ohm_bolt 1, turret_gun 1, rocket_launcher 1 | 1.5 |
| sentry_turret | 22 | 319 | 0 ±0 | 28 ±7 | 8 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 63 ±12 | 0 | 1.3/15.3/25.8 | 5.87 (12 of 22) | 1.01 | 34.62 | 12.7 | claw 12, ghost 2, pistol 2, deploy_kerf 2, gatling 1, deploy_ohm 1 | 1.1 |
| robot_gunner | 28 | 308 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 64 ±15 | 29 ±17 | 6 ±3 | 13 | 5.8/11.3/21.8 | 3.85 (25 of 28) | 0.21 | 9.36 | 10.7 | pistol 7, ghost 5, claw 5, gloria 3, deploy_kerf 2, deploy_dent 2, rocket_launcher 2 | 7.7 |
| war_machine | 12 | 222 | 0 ±0 | 35 ±3 | 1 ±0 | 0 ±0 | 0 ±0 | 14 ±6 | 9 ±4 | 42 ±5 | 0 | 0.8/4.3/13.8 | 3.72 (12 of 12) | 0.40 | 222.59 | 18.8 | claw 4, pistol 1, ghost 1 | 1.0 |
| robot_thug | 25 | 183 | 0 ±0 | 14 ±2 | 0 ±0 | 0 ±0 | 0 ±0 | 75 ±10 | 10 ±8 | 1 ±0 | 9 | 1.8/5.8/19.8 | 5.13 (19 of 25) | 0.15 | 11.80 | 6.8 | pistol 10, claw 6, ghost 5, gloria 2, deploy_kerf 1, rocket_launcher 1 | 1.9 |
| shield_robot | 8 | 105 | 0 ±0 | 13 ±8 | 4 ±3 | 0 ±0 | 0 ±0 | 70 ±10 | 2 ±2 | 10 ±7 | 1 | 1.8/4.3/18.8 | 7.27 (5 of 8) | 0.15 | 111.79 | 10.4 | ghost 1, gloria 1 | 1.8 |

Unattributed damage to Rivet (no foe kind could be named): 3.329.

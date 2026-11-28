# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --rev=bf08b196f1df3db0262bf1daba58e98b2ed410aa --seeds=4 --waves=10 --game-flag=--foe-sig=swat --out=evidence/n33/foes/item1/sig_pair/base2` at rev `bf08b196f1df3db0262bf1daba58e98b2ed410aa`, 2026-11-27T18:00:16.979Z to 2026-11-27T18:02:14.590Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 4. Waves reached (seeds reaching wave n): 1: 4, 2: 4, 3: 4, 4: 4, 5: 4, 6: 3, 7: 3, 8: 3, 9: 2, 10: 1.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 146 | 1221 | 12 ±3 | 0 ±0 | 8 ±2 | 3 ±5 | 0 ±0 | 45 ±7 | 28 ±5 | 3 ±2 | 8 | 4.3/8.8/17.8 | 2.08 (122 of 146) | 0.39 | 4.87 | 7.4 | claw 65, pistol 47, ghost 26, rifle 2, gloria 1, rocket_launcher 1, gatling 1 | 3.1 |
| contractor | 43 | 344 | 5 ±3 | 0 ±0 | 6 ±2 | 2 ±3 | 0 ±0 | 53 ±12 | 29 ±10 | 5 ±3 | 12 | 4.8/9.3/19.8 | 2.45 (31 of 43) | 0.57 | 9.30 | 7.5 | ghost 17, claw 8, rifle 8, pistol 5, deploy_ohm 2, rocket_launcher 2, gloria 1 | 6.5 |
| rocket_trooper | 39 | 319 | 0 ±0 | 23 ±9 | 0 ±0 | 0 ±0 | 0 ±0 | 29 ±14 | 29 ±6 | 19 ±7 | 15 | 6.8/11.3/18.8 | 2.58 (31 of 39) | 0.21 | 29.68 | 6.5 | ghost 15, claw 9, pistol 8, gloria 3, rifle 1, turret_gun 1 | 9.0 |
| swat | 31 | 306 | 1 ±5 | 0 ±0 | 7 ±1 | 6 ±9 | 17 ±6 | 26 ±15 | 26 ±8 | 17 ±5 | 11 | 3.8/9.3/18.8 | 1.67 (27 of 31) | 0.65 | 10.68 | 8.0 | ghost 12, pistol 7, claw 6, rifle 3 | 4.8 |
| robot_gunner | 20 | 253 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 58 ±16 | 31 ±16 | 11 ±1 | 10 | 4.8/10.8/19.8 | 2.20 (18 of 20) | 0.22 | 13.46 | 12.8 | ghost 7, pistol 4, rocket_launcher 3, claw 2, deploy_ohm 2, gloria 1 | 6.0 |
| riot_cop | 43 | 220 | 0 ±0 | 10 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 84 ±6 | 4 ±1 | 2 ±1 | 4 | 1.8/7.3/20.3 | 4.40 (18 of 43) | 0.16 | 5.88 | 4.5 | ghost 19, pistol 10, claw 8, rocket_launcher 3, deploy_ohm 2, rifle 1 | 2.9 |
| sentry_turret | 12 | 206 | 0 ±0 | 38 ±11 | 14 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 47 ±17 | 0 | 1.3/12.8/20.3 | 7.38 (11 of 12) | 1.62 | 69.82 | 16.5 | claw 11, pistol 1 | 1.0 |
| robot_thug | 18 | 162 | 0 ±0 | 17 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 71 ±11 | 7 ±4 | 4 ±3 | 4 | 1.8/4.3/16.3 | 4.68 (16 of 18) | 0.20 | 11.98 | 7.6 | claw 11, ghost 3, pistol 2 | 1.4 |
| war_machine | 5 | 87 | 0 ±0 | 37 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 11 ±4 | 7 ±3 | 44 ±2 | 1 | 0.8/4.8/14.3 | 3.75 (5 of 5) | 0.40 | 239.89 | 16.4 | claw 2, pistol 1 | 1.1 |
| shield_robot | 4 | 75 | 0 ±0 | 17 ±0 | 5 ±0 | 0 ±0 | 0 ±0 | 65 ±3 | 1 ±0 | 12 ±3 | 1 | 1.3/3.3/15.3 | 4.52 (4 of 4) | 0.19 | 105.40 | 16.8 | deploy_ohm 1 | 1.3 |

Unattributed damage to Rivet (no foe kind could be named): 0.112.

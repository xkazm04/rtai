# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_wall/on --seeds=10 --waves=10 --tracks-seeds=1-10 --game-flag=--foe-sig=riot_cop` at rev `live tree`, 2026-11-27T17:20:53.921Z to 2026-11-27T17:24:27.260Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 8, 6: 3, 7: 3, 8: 2, 9: 2, 10: 1.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 341 | 3032 | 12 ±2 | 0 ±0 | 8 ±2 | 1 ±2 | 0 ±0 | 45 ±5 | 31 ±4 | 3 ±1 | 9 | 4.3/8.8/18.8 | 2.17 (281 of 341) | 0.37 | 6.48 | 8.1 | claw 187, pistol 103, ghost 38, rifle 10 | 1.4 |
| riot_cop | 77 | 889 | 1 ±1 | 12 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 58 ±12 | 22 ±15 | 7 ±3 | 10 | 1.3/4.8/16.8 | 6.02 (66 of 77) | 0.20 | 11.16 | 9.9 | claw 48, ghost 13, pistol 4, rifle 1 | 1.3 |
| contractor | 76 | 822 | 5 ±2 | 0 ±0 | 6 ±2 | 1 ±2 | 0 ±0 | 48 ±9 | 34 ±10 | 4 ±2 | 13 | 4.8/9.3/18.3 | 2.23 (62 of 76) | 0.61 | 11.48 | 9.5 | claw 25, ghost 21, rifle 13, pistol 5, deploy_ohm 3, gatling 1, gloria 1 | 6.0 |
| swat | 63 | 648 | 0 ±2 | 0 ±0 | 6 ±3 | 1 ±3 | 1 ±1 | 41 ±11 | 42 ±8 | 8 ±4 | 10 | 4.8/9.3/18.3 | 1.75 (57 of 63) | 0.63 | 12.42 | 9.2 | ghost 22, claw 20, pistol 8, rifle 7 | 6.2 |
| rocket_trooper | 61 | 576 | 0 ±0 | 24 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 23 ±10 | 32 ±7 | 20 ±8 | 13 | 5.3/10.3/18.8 | 2.58 (43 of 61) | 0.20 | 37.38 | 7.7 | claw 23, ghost 16, pistol 8, rifle 4, gloria 3, gatling 1, deploy_ohm 1 | 5.3 |
| robot_gunner | 18 | 201 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 63 ±4 | 32 ±7 | 4 ±3 | 7 | 3.3/10.3/19.8 | 2.78 (17 of 18) | 0.19 | 10.96 | 11.2 | ghost 6, pistol 4, claw 3, gloria 2 | 5.7 |
| war_machine | 9 | 154 | 0 ±0 | 32 ±8 | 1 ±0 | 0 ±0 | 0 ±0 | 14 ±6 | 7 ±4 | 45 ±7 | 0 | 0.8/4.8/15.3 | 3.73 (9 of 9) | 0.38 | 224.90 | 16.7 | claw 3, pistol 1 | 1.0 |
| sentry_turret | 10 | 152 | 0 ±0 | 41 ±17 | 14 ±8 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 44 ±26 | 0 | 1.3/10.3/21.8 | 8.13 (9 of 10) | 1.74 | 69.31 | 15.2 | claw 7, ghost 1 | 1.1 |
| robot_thug | 13 | 103 | 0 ±0 | 15 ±9 | 0 ±0 | 0 ±0 | 0 ±0 | 78 ±10 | 6 ±1 | 1 ±1 | 2 | 1.8/4.8/17.3 | 3.65 (8 of 13) | 0.15 | 10.71 | 6.3 | ghost 5, claw 3, pistol 3, gloria 1 | 2.1 |
| shield_robot | 4 | 46 | 0 ±0 | 7 ±5 | 2 ±2 | 0 ±0 | 0 ±0 | 75 ±9 | 2 ±1 | 13 ±14 | 0 | 1.8/7.3/17.8 | 6.85 (2 of 4) | 0.09 | 91.24 | 10.2 | gloria 1, deploy_ohm 1 | 1.4 |

Unattributed damage to Rivet (no foe kind could be named): 0.

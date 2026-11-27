# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --waves=10 --seeds=6 --game-flag=--foe-sig=robot_gunner --out=evidence/n33/foes/item1/sig_plant/on` at rev `live tree`, 2026-11-27T14:18:55.796Z to 2026-11-27T14:23:04.881Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 6. Waves reached (seeds reaching wave n): 1: 6, 2: 6, 3: 6, 4: 6, 5: 6, 6: 3, 7: 3, 8: 3, 9: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 219 | 1923 | 12 ±2 | 0 ±0 | 9 ±2 | 0 ±0 | 0 ±0 | 46 ±7 | 29 ±5 | 3 ±1 | 8 | 4.8/8.8/18.8 | 2.17 (186 of 219) | 0.40 | 5.78 | 8.1 | claw 107, pistol 78, ghost 27, rifle 3, deploy_ohm 2 | 1.9 |
| contractor | 50 | 426 | 3 ±2 | 0 ±0 | 5 ±1 | 2 ±4 | 0 ±0 | 55 ±9 | 31 ±8 | 4 ±2 | 13 | 4.3/9.3/20.3 | 2.37 (40 of 50) | 0.54 | 8.04 | 7.1 | ghost 18, claw 12, pistol 7, rifle 6, deploy_ohm 4, gloria 1 | 7.2 |
| rocket_trooper | 52 | 423 | 0 ±0 | 24 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 29 ±14 | 29 ±5 | 18 ±5 | 12 | 6.3/11.3/19.8 | 2.58 (37 of 52) | 0.18 | 28.96 | 6.5 | pistol 18, ghost 12, claw 12, rifle 4, gloria 3 | 8.5 |
| swat | 41 | 376 | 0 ±1 | 0 ±0 | 6 ±1 | 0 ±0 | 1 ±1 | 45 ±10 | 42 ±10 | 6 ±6 | 9 | 4.3/9.8/19.3 | 2.58 (34 of 41) | 0.57 | 7.24 | 7.8 | ghost 12, pistol 11, claw 11, rifle 3, deploy_ohm 2 | 6.2 |
| riot_cop | 53 | 317 | 0 ±0 | 10 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 84 ±7 | 4 ±2 | 2 ±0 | 3 | 1.8/6.3/20.8 | 5.03 (24 of 53) | 0.16 | 7.71 | 5.0 | pistol 16, claw 16, ghost 12, rifle 3, deploy_ohm 3, gloria 1 | 1.8 |
| robot_gunner | 18 | 240 | 0 ±0 | 17 ±2 | 6 ±1 | 0 ±0 | 0 ±0 | 43 ±4 | 13 ±6 | 21 ±3 | 10 | 4.8/12.3/21.3 | 5.58 (15 of 18) | 0.60 | 3.57 | 11.9 | pistol 6, ghost 5, claw 3, gloria 2, deploy_ohm 2 | 4.7 |
| sentry_turret | 13 | 200 | 0 ±0 | 22 ±15 | 7 ±7 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 70 ±23 | 0 | 1.3/14.8/23.3 | 7.32 (6 of 13) | 0.88 | 74.99 | 14.6 | claw 4, pistol 3, deploy_kerf 2, gloria 1 | 1.1 |
| robot_thug | 17 | 131 | 0 ±0 | 14 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 78 ±10 | 6 ±5 | 1 ±0 | 5 | 1.8/5.3/19.8 | 5.10 (13 of 17) | 0.17 | 10.36 | 6.4 | pistol 5, claw 4, ghost 3, deploy_kerf 2, gloria 1, deploy_ohm 1 | 1.9 |
| war_machine | 6 | 102 | 0 ±0 | 37 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 12 ±4 | 9 ±5 | 42 ±6 | 0 | 1.3/3.8/14.3 | 3.60 (6 of 6) | 0.41 | 247.06 | 18.4 | claw 3 | 1.0 |
| shield_robot | 1 | 23 | 0 ±0 | 17 ±0 | 6 ±0 | 0 ±0 | 0 ±0 | 56 ±0 | 0 ±0 | 21 ±0 | 0 | 1.3/3.3/22.3 | 13.92 (1 of 1) | 0.22 | 234.78 | - | - | - |

Unattributed damage to Rivet (no foe kind could be named): 0.

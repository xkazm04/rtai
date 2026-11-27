# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --waves=10 --seeds=6 --game-flag=--foe-sig=robot_gunner --out=evidence/n33/foes/item1/sig_plant/on` at rev `live tree`, 2026-11-27T14:14:23.364Z to 2026-11-27T14:17:10.711Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 6. Waves reached (seeds reaching wave n): 1: 6, 2: 6, 3: 6, 4: 6, 5: 6, 6: 3, 7: 3, 8: 3, 9: 3, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 223 | 2015 | 12 ±2 | 0 ±0 | 9 ±2 | 1 ±2 | 0 ±0 | 46 ±6 | 28 ±6 | 3 ±1 | 8 | 4.3/8.8/18.8 | 2.18 (192 of 223) | 0.40 | 5.54 | 8.4 | claw 108, pistol 76, ghost 29, deploy_ohm 4, rifle 3, gatling 1 | 2.2 |
| contractor | 54 | 475 | 4 ±3 | 0 ±0 | 5 ±2 | 3 ±4 | 0 ±0 | 56 ±11 | 29 ±9 | 3 ±2 | 13 | 4.3/9.3/19.8 | 2.35 (41 of 54) | 0.52 | 7.15 | 7.3 | ghost 18, claw 13, pistol 8, rifle 6, deploy_ohm 6, gloria 1 | 7.5 |
| rocket_trooper | 55 | 430 | 0 ±0 | 24 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 28 ±11 | 29 ±6 | 19 ±3 | 13 | 6.3/11.3/20.3 | 2.73 (43 of 55) | 0.20 | 37.16 | 6.3 | pistol 18, ghost 15, claw 12, rifle 4, gloria 4, deploy_ohm 1 | 8.5 |
| swat | 45 | 384 | 0 ±0 | 0 ±0 | 6 ±2 | 3 ±4 | 1 ±1 | 47 ±9 | 36 ±11 | 7 ±6 | 9 | 4.3/10.3/19.8 | 2.18 (33 of 45) | 0.58 | 8.59 | 7.8 | ghost 13, pistol 12, claw 11, rifle 4, deploy_ohm 2, ohm_bolt 1, turret_gun 1, gatling 1 | 6.7 |
| riot_cop | 56 | 323 | 0 ±0 | 10 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 85 ±8 | 4 ±2 | 2 ±1 | 3 | 1.8/6.3/20.8 | 5.03 (22 of 56) | 0.14 | 6.68 | 5.0 | claw 17, ghost 16, pistol 16, rifle 3, deploy_ohm 2, ohm_bolt 1 | 1.6 |
| robot_gunner | 20 | 259 | 0 ±0 | 17 ±1 | 5 ±2 | 0 ±0 | 0 ±0 | 47 ±12 | 12 ±5 | 20 ±6 | 8 | 4.8/10.8/21.3 | 5.70 (14 of 20) | 0.44 | 3.24 | 11.2 | pistol 8, ghost 5, claw 4, gloria 2, deploy_ohm 1 | 3.1 |
| sentry_turret | 14 | 196 | 0 ±0 | 32 ±10 | 8 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±1 | 60 ±17 | 0 | 1.3/12.8/23.8 | 7.97 (8 of 14) | 0.97 | 56.34 | 14.4 | claw 7, pistol 4, ghost 1, deploy_kerf 1, gatling 1 | 1.1 |
| robot_thug | 18 | 144 | 0 ±0 | 13 ±7 | 0 ±0 | 0 ±0 | 0 ±0 | 77 ±13 | 7 ±6 | 3 ±0 | 5 | 1.8/5.3/19.8 | 5.55 (13 of 18) | 0.16 | 16.91 | 7.5 | claw 8, pistol 5, deploy_ohm 2, ghost 1, gloria 1, deploy_kerf 1 | 1.7 |
| war_machine | 8 | 134 | 0 ±0 | 36 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 12 ±4 | 9 ±5 | 42 ±5 | 0 | 0.8/4.3/14.3 | 3.73 (8 of 8) | 0.40 | 225.53 | 17.9 | claw 3, pistol 1, ohm_bolt 1 | 1.2 |
| shield_robot | 4 | 57 | 0 ±0 | 8 ±4 | 2 ±2 | 0 ±0 | 0 ±0 | 78 ±3 | 0 ±1 | 11 ±9 | 1 | 1.8/5.3/15.3 | 6.97 (3 of 4) | 0.09 | 86.50 | 11.0 | pistol 2 | 1.8 |

Unattributed damage to Rivet (no foe kind could be named): 0.

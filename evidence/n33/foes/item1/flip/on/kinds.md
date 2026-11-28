# Foe kinds: what each kind does (flipped default)

Seed 14 froze in wave 3. This table includes its partial observation and the other 19 completed runs. [Paired damage rail](../flip.md)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/flip/on --seeds=20 --waves=10 --tracks-seeds=1-3` at rev `live tree`, 2026-11-27T23:55:43.162Z to 2026-11-28T00:01:15.384Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 20. Waves reached (seeds reaching wave n): 1: 20, 2: 20, 3: 20, 4: 18, 5: 18, 6: 9, 7: 7, 8: 7, 9: 5, 10: 4.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 710 | 6187 | 12 ±2 | 0 ±0 | 8 ±2 | 1 ±2 | 0 ±0 | 47 ±4 | 30 ±4 | 3 ±1 | 9 | 4.3/8.8/19.3 | 2.25 (596 of 710) | 0.37 | 5.93 | 7.7 | claw 399, pistol 195, ghost 60, deploy_dent 17, rifle 10, machine_pistol 9, deploy_ohm 6, ohm_bolt 3, gloria 1, rocket_launcher 1 | 1.4 |
| riot_cop | 155 | 1444 | 0 ±1 | 8 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 59 ±17 | 16 ±7 | 17 ±18 | 8 | 1.8/4.8/19.3 | 5.78 (82 of 155) | 0.13 | 6.46 | 6.1 | claw 57, ghost 37, pistol 21, machine_pistol 8, deploy_dent 8, rifle 7, deploy_ohm 7, ohm_bolt 2, rocket_launcher 1 | 1.7 |
| rocket_trooper | 135 | 1387 | 0 ±0 | 26 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 23 ±10 | 28 ±9 | 22 ±9 | 12 | 5.8/11.3/18.8 | 2.22 (94 of 135) | 0.20 | 36.33 | 7.9 | claw 60, ghost 23, pistol 20, machine_pistol 8, deploy_ohm 6, rocket_launcher 5, deploy_dent 3, gloria 3, rifle 3 | 4.5 |
| swat | 152 | 1342 | 2 ±2 | 0 ±0 | 7 ±2 | 2 ±4 | 11 ±8 | 30 ±13 | 23 ±12 | 26 ±10 | 7 | 4.3/9.8/19.8 | 1.55 (116 of 152) | 0.63 | 9.21 | 7.2 | claw 54, ghost 36, rifle 18, pistol 18, deploy_ohm 8, deploy_dent 5, machine_pistol 4, rocket_launcher 3, gatling 1 | 4.0 |
| contractor | 147 | 1195 | 3 ±4 | 0 ±0 | 6 ±2 | 2 ±3 | 13 ±8 | 39 ±11 | 20 ±7 | 17 ±8 | 13 | 3.8/9.3/20.8 | 2.35 (114 of 147) | 0.58 | 10.37 | 7.5 | ghost 47, claw 47, rifle 13, pistol 10, deploy_ohm 9, machine_pistol 6, deploy_dent 4, rocket_launcher 3, gloria 2, gatling 1, ohm_bolt 1 | 4.6 |
| sentry_turret | 45 | 663 | 0 ±0 | 38 ±17 | 12 ±9 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±0 | 49 ±27 | 0 | 1.3/12.3/23.8 | 5.43 (32 of 45) | 1.54 | 68.28 | 14.2 | claw 23, machine_pistol 6, pistol 3, deploy_kerf 2, deploy_dent 1, gloria 1, gatling 1, ghost 1, deploy_ohm 1 | 1.1 |
| robot_thug | 44 | 413 | 0 ±0 | 14 ±7 | 0 ±0 | 0 ±0 | 0 ±0 | 74 ±9 | 8 ±3 | 4 ±4 | 9 | 1.8/5.8/21.3 | 5.72 (32 of 44) | 0.16 | 8.52 | 9.0 | claw 15, pistol 10, ghost 6, machine_pistol 3, deploy_dent 2, deploy_ohm 2, gloria 2, rocket_launcher 2, rifle 1, ohm_bolt 1 | 1.6 |
| war_machine | 22 | 404 | 0 ±0 | 37 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 10 ±4 | 8 ±5 | 44 ±6 | 0 | 0.8/3.8/14.8 | 3.73 (22 of 22) | 0.41 | 241.74 | 19.8 | claw 8, plasma_rifle 1, gatling 1, ghost 1 | 1.2 |
| robot_gunner | 36 | 383 | 0 ±0 | 17 ±5 | 7 ±3 | 0 ±0 | 0 ±0 | 31 ±13 | 14 ±6 | 31 ±5 | 10 | 4.8/12.8/20.8 | 4.37 (27 of 36) | 0.65 | 7.26 | 11.0 | claw 10, ghost 7, pistol 6, machine_pistol 4, gloria 3, deploy_kerf 2, deploy_ohm 2, deploy_dent 1 | 5.3 |
| shield_robot | 7 | 141 | 0 ±0 | 11 ±7 | 3 ±3 | 0 ±0 | 0 ±0 | 67 ±13 | 4 ±3 | 15 ±11 | 2 | 1.8/6.8/18.8 | 12.87 (5 of 7) | 0.13 | 70.31 | 22.6 | plasma_rifle 3, claw 1, rocket_launcher 1 | 6.4 |

Unattributed damage to Rivet (no foe kind could be named): 2.061.

# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=C:\Users\kazda\kiro\gtai-wt\n23-prologue\evidence\n33\foes\item1\sig_wall\plate --seeds=10 --waves=10 --game-flag=--foe-sig=riot_cop` at rev `live tree`, 2026-11-27T17:28:49.486Z to 2026-11-27T17:31:52.735Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 8, 6: 4, 7: 3, 8: 3, 9: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 346 | 2899 | 12 ±2 | 0 ±0 | 8 ±2 | 1 ±1 | 0 ±0 | 47 ±6 | 30 ±5 | 3 ±1 | 8 | 4.3/8.8/19.8 | 2.17 (283 of 346) | 0.36 | 5.87 | 7.7 | claw 190, pistol 103, ghost 44, rifle 8 | 1.4 |
| contractor | 80 | 721 | 4 ±3 | 0 ±0 | 7 ±2 | 3 ±5 | 0 ±0 | 49 ±9 | 32 ±10 | 4 ±2 | 12 | 4.3/9.3/19.3 | 2.23 (66 of 80) | 0.64 | 13.81 | 6.7 | ghost 31, claw 25, rifle 8, pistol 5, deploy_ohm 2 | 5.0 |
| riot_cop | 80 | 707 | 1 ±2 | 14 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 76 ±8 | 8 ±5 | 2 ±1 | 8 | 1.3/4.3/18.8 | 4.43 (63 of 80) | 0.24 | 13.44 | 6.8 | claw 52, ghost 12, pistol 3, deploy_ohm 2 | 1.3 |
| rocket_trooper | 64 | 655 | 0 ±0 | 22 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 25 ±10 | 30 ±9 | 22 ±12 | 18 | 6.3/11.8/20.3 | 2.68 (47 of 64) | 0.18 | 33.40 | 6.7 | claw 24, ghost 21, pistol 9, gloria 3, rifle 3 | 5.6 |
| swat | 65 | 606 | 0 ±1 | 0 ±0 | 6 ±3 | 1 ±2 | 1 ±1 | 48 ±15 | 37 ±11 | 6 ±3 | 11 | 5.3/10.8/20.3 | 1.78 (55 of 65) | 0.62 | 12.25 | 7.9 | ghost 30, claw 15, rifle 9, pistol 6 | 5.9 |
| robot_gunner | 20 | 246 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 59 ±11 | 30 ±14 | 11 ±8 | 12 | 4.3/10.8/18.8 | 2.40 (16 of 20) | 0.23 | 4.83 | 11.7 | ghost 6, claw 5, pistol 4, gloria 3 | 3.0 |
| sentry_turret | 12 | 179 | 0 ±0 | 35 ±21 | 12 ±9 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 51 ±30 | 0 | 1.3/12.8/23.8 | 6.67 (9 of 12) | 1.54 | 99.95 | 15.9 | claw 5, ghost 2, pistol 1 | 1.1 |
| war_machine | 8 | 146 | 0 ±0 | 36 ±2 | 1 ±0 | 0 ±0 | 0 ±0 | 11 ±3 | 8 ±4 | 44 ±6 | 0 | 0.8/3.8/13.8 | 3.70 (8 of 8) | 0.42 | 224.48 | 18.0 | claw 4 | 1.0 |
| robot_thug | 15 | 94 | 0 ±0 | 14 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 77 ±7 | 6 ±4 | 3 ±2 | 3 | 1.3/5.8/19.8 | 4.88 (9 of 15) | 0.14 | 12.21 | 5.3 | claw 6, pistol 4, ghost 3, gloria 1, turret_gun 1 | 1.8 |
| shield_robot | 3 | 54 | 0 ±0 | 11 ±5 | 3 ±1 | 0 ±0 | 0 ±0 | 77 ±17 | 0 ±0 | 8 ±10 | 0 | 1.8/5.8/17.8 | 9.45 (3 of 3) | 0.11 | 100.86 | - | - | - |

Unattributed damage to Rivet (no foe kind could be named): 4.029.

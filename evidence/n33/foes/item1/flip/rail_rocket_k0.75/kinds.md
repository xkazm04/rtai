# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=C:\Users\kazda\kiro\gtai-wt\n23-prologue\evidence\n33\foes\item1\flip\rail_rocket_k0.75 --seeds=20 --waves=4` at rev `live tree`, 2026-11-28T03:11:02.793Z to 2026-11-28T03:15:59.415Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=4.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 20. Waves reached (seeds reaching wave n): 1: 20, 2: 20, 3: 20, 4: 19.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 634 | 5476 | 13 ±2 | 0 ±0 | 8 ±1 | 0 ±0 | 0 ±0 | 46 ±4 | 29 ±4 | 3 ±1 | 9 | 4.3/8.8/19.3 | 2.18 (538 of 634) | 0.38 | 6.08 | 8.0 | claw 394, pistol 185, ghost 31, deploy_dent 9, rifle 8, machine_pistol 4 | 1.4 |
| rocket_trooper | 83 | 1146 | 0 ±0 | 28 ±7 | 0 ±0 | 0 ±0 | 0 ±0 | 22 ±9 | 26 ±10 | 23 ±8 | 11 | 6.3/10.8/18.8 | 2.97 (67 of 83) | 0.18 | 24.13 | 9.8 | claw 47, ghost 11, pistol 10, rifle 4, deploy_dent 3, machine_pistol 2 | 1.3 |
| swat | 100 | 885 | 2 ±3 | 0 ±0 | 6 ±2 | 0 ±0 | 11 ±6 | 28 ±14 | 26 ±11 | 26 ±9 | 7 | 3.8/8.8/19.3 | 1.52 (76 of 100) | 0.57 | 8.31 | 7.8 | claw 50, rifle 18, ghost 13, pistol 12, machine_pistol 2, deploy_dent 2 | 1.5 |
| riot_cop | 106 | 815 | 0 ±0 | 12 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 68 ±12 | 18 ±8 | 2 ±2 | 11 | 1.3/5.8/20.8 | 5.38 (68 of 106) | 0.20 | 14.14 | 6.2 | claw 53, ghost 23, pistol 15, rifle 10, deploy_dent 5 | 1.4 |
| contractor | 85 | 675 | 4 ±5 | 0 ±0 | 6 ±2 | 0 ±0 | 15 ±13 | 37 ±14 | 19 ±7 | 17 ±8 | 13 | 3.8/8.8/19.8 | 2.13 (75 of 85) | 0.63 | 10.89 | 7.8 | claw 38, ghost 17, rifle 17, pistol 7, deploy_dent 3, machine_pistol 2 | 3.5 |

Unattributed damage to Rivet (no foe kind could be named): 0.

# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=C:\Users\kazda\kiro\gtai-wt\n23-prologue\evidence\n33\foes\item1\flip\rail_rocket_k0.65 --seeds=20 --waves=4` at rev `live tree`, 2026-11-28T03:31:27.292Z to 2026-11-28T03:35:09.289Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=4.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 20. Waves reached (seeds reaching wave n): 1: 20, 2: 20, 3: 20, 4: 20.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 636 | 5501 | 13 ±2 | 0 ±0 | 8 ±1 | 0 ±0 | 0 ±0 | 46 ±4 | 29 ±4 | 3 ±1 | 8 | 4.3/8.8/19.3 | 2.22 (540 of 636) | 0.37 | 5.96 | 8.0 | claw 396, pistol 187, ghost 31, deploy_dent 9, rifle 7, machine_pistol 4, burn 1, flamethrower 1 | 1.4 |
| rocket_trooper | 85 | 927 | 0 ±0 | 25 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 23 ±10 | 30 ±9 | 22 ±9 | 13 | 5.3/10.8/18.3 | 2.60 (63 of 85) | 0.17 | 21.26 | 9.8 | claw 53, ghost 11, pistol 10, rifle 4, deploy_dent 3, machine_pistol 2, burn 2 | 1.3 |
| swat | 102 | 883 | 2 ±3 | 0 ±0 | 6 ±2 | 0 ±0 | 11 ±6 | 28 ±14 | 26 ±11 | 26 ±9 | 7 | 3.8/8.8/19.8 | 1.62 (78 of 102) | 0.57 | 8.56 | 7.7 | claw 53, rifle 19, ghost 13, pistol 11, machine_pistol 2, burn 2, deploy_dent 2 | 1.4 |
| riot_cop | 110 | 792 | 0 ±0 | 10 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 69 ±11 | 19 ±9 | 2 ±2 | 11 | 1.3/6.3/20.8 | 5.57 (69 of 110) | 0.17 | 13.99 | 6.1 | claw 52, ghost 23, pistol 15, rifle 14, deploy_dent 5, burn 1 | 1.4 |
| contractor | 87 | 776 | 4 ±5 | 0 ±0 | 7 ±2 | 0 ±0 | 15 ±13 | 35 ±14 | 20 ±5 | 19 ±8 | 14 | 3.8/8.8/18.8 | 2.22 (77 of 87) | 0.65 | 10.20 | 9.2 | claw 40, ghost 17, rifle 15, pistol 8, deploy_dent 3, machine_pistol 2, flamethrower 1, burn 1 | 3.5 |

Unattributed damage to Rivet (no foe kind could be named): 0.

# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=build/n33/novice_e49 --profiles=novice --seeds=20 --waves=4 --rev=e4927ff3c` at rev `e4927ff3cdab12744925e073416e83847d61bc0f`, 2026-11-27T23:48:25.095Z to 2026-11-27T23:55:00.737Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=4.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 20. Waves reached (seeds reaching wave n): 1: 20, 2: 20, 3: 20, 4: 19.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 634 | 4802 | 14 ±2 | 0 ±0 | 7 ±2 | 0 ±0 | 0 ±0 | 44 ±5 | 31 ±4 | 3 ±1 | 8 | 3.8/8.8/19.8 | 2.10 (529 of 634) | 0.36 | 6.76 | 6.8 | claw 418, pistol 156, ghost 25, deploy_dent 14, rifle 13, machine_pistol 4, burn 1 | 1.3 |
| swat | 98 | 826 | 1 ±2 | 0 ±0 | 7 ±3 | 0 ±0 | 1 ±1 | 41 ±11 | 42 ±9 | 8 ±5 | 13 | 4.8/9.8/19.3 | 1.62 (84 of 98) | 0.72 | 15.05 | 7.5 | claw 45, ghost 19, rifle 16, pistol 12, deploy_dent 2, machine_pistol 2, burn 2 | 4.4 |
| riot_cop | 108 | 731 | 0 ±0 | 15 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 73 ±11 | 9 ±6 | 2 ±2 | 11 | 1.3/4.3/20.8 | 4.32 (73 of 108) | 0.26 | 25.13 | 4.9 | claw 45, ghost 27, rifle 15, pistol 11, deploy_dent 3, machine_pistol 1 | 1.4 |
| contractor | 84 | 725 | 5 ±5 | 0 ±0 | 6 ±3 | 0 ±1 | 0 ±0 | 45 ±12 | 39 ±12 | 4 ±4 | 14 | 3.8/8.8/18.3 | 1.90 (73 of 84) | 0.64 | 13.67 | 7.4 | claw 39, rifle 17, ghost 14, pistol 7, deploy_dent 3, machine_pistol 2, burn 1 | 2.9 |
| rocket_trooper | 84 | 689 | 0 ±0 | 24 ±7 | 0 ±0 | 0 ±0 | 0 ±0 | 19 ±12 | 33 ±11 | 23 ±7 | 11 | 5.3/9.3/18.8 | 2.00 (65 of 84) | 0.17 | 48.99 | 6.3 | claw 44, ghost 18, pistol 6, machine_pistol 3, burn 2, rifle 2, deploy_dent 1 | 1.4 |

Unattributed damage to Rivet (no foe kind could be named): 0.

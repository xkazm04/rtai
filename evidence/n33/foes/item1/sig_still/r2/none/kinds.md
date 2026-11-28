# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --rev=90b396e10c87c6e0b31be2ecbf36673920a15275 --out=evidence/n33/foes/item1/sig_still/r2/none --profiles=novice --seeds=10 --waves=10 --game-flag=--foe-sig=none` at rev `90b396e10c87c6e0b31be2ecbf36673920a15275`, 2026-11-28T01:34:37.739Z to 2026-11-28T01:38:03.997Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 9, 5: 8.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 318 | 2493 | 14 ±3 | 0 ±0 | 7 ±1 | 0 ±1 | 0 ±0 | 45 ±5 | 31 ±4 | 3 ±1 | 8 | 3.8/8.8/19.8 | 2.08 (260 of 318) | 0.34 | 6.44 | 7.0 | claw 217, pistol 73, ghost 15, rifle 6 | 1.3 |
| contractor | 54 | 450 | 4 ±5 | 0 ±0 | 6 ±2 | 0 ±1 | 0 ±0 | 46 ±10 | 38 ±12 | 5 ±4 | 14 | 4.3/8.3/17.8 | 1.90 (44 of 54) | 0.60 | 14.56 | 6.4 | claw 24, rifle 11, ghost 10, pistol 6 | 2.7 |
| swat | 46 | 424 | 1 ±2 | 0 ±0 | 8 ±3 | 0 ±0 | 1 ±1 | 39 ±14 | 41 ±8 | 9 ±6 | 13 | 5.3/9.3/18.3 | 1.58 (43 of 46) | 0.78 | 15.48 | 7.7 | claw 20, ghost 9, rifle 9, pistol 6 | 4.1 |
| riot_cop | 59 | 421 | 0 ±0 | 17 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 69 ±12 | 12 ±7 | 2 ±1 | 12 | 1.3/3.3/18.8 | 3.87 (39 of 59) | 0.29 | 26.85 | 4.8 | claw 20, ghost 14, rifle 10, pistol 8 | 1.3 |
| rocket_trooper | 43 | 378 | 0 ±0 | 24 ±8 | 0 ±0 | 0 ±0 | 0 ±0 | 18 ±13 | 32 ±13 | 26 ±8 | 9 | 5.3/8.3/17.8 | 1.87 (33 of 43) | 0.16 | 35.64 | 5.8 | claw 18, ghost 10, pistol 4, rifle 1 | 1.4 |
| war_machine | 8 | 58 | 0 ±0 | 36 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 27 ±8 | 8 ±4 | 28 ±9 | 0 | 1.3/5.3/22.3 | 3.68 (8 of 8) | 0.38 | 675.52 | - | - | - |

Unattributed damage to Rivet (no foe kind could be named): 0.

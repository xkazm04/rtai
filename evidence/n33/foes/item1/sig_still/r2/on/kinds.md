# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --rev=fb7420cf8c9dde1855999389308496cef3584428 --out=evidence/n33/foes/item1/sig_still/r2/on --profiles=novice --seeds=10 --waves=10 --game-flag=--foe-sig=rocket_trooper` at rev `fb7420cf8c9dde1855999389308496cef3584428`, 2026-11-28T01:38:31.868Z to 2026-11-28T01:41:19.674Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 9, 5: 8.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 318 | 2479 | 14 ±3 | 0 ±0 | 7 ±2 | 0 ±1 | 0 ±0 | 45 ±5 | 31 ±4 | 3 ±1 | 8 | 3.8/8.8/19.8 | 2.08 (259 of 318) | 0.34 | 6.36 | 7.0 | claw 216, pistol 73, ghost 16, rifle 6 | 1.3 |
| contractor | 54 | 436 | 6 ±6 | 0 ±0 | 6 ±2 | 0 ±0 | 0 ±0 | 46 ±10 | 37 ±13 | 5 ±4 | 13 | 4.3/8.8/18.3 | 1.90 (43 of 54) | 0.59 | 13.57 | 6.3 | claw 25, rifle 11, ghost 9, pistol 6 | 1.7 |
| riot_cop | 59 | 415 | 0 ±0 | 17 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 69 ±12 | 12 ±7 | 2 ±1 | 11 | 1.3/3.3/18.8 | 3.88 (37 of 59) | 0.28 | 26.93 | 4.8 | claw 22, ghost 13, rifle 10, pistol 7 | 1.3 |
| swat | 46 | 386 | 1 ±3 | 0 ±0 | 8 ±4 | 0 ±0 | 1 ±1 | 41 ±17 | 39 ±13 | 9 ±6 | 14 | 4.8/9.3/18.8 | 1.57 (39 of 46) | 0.76 | 14.77 | 7.2 | claw 21, ghost 10, rifle 7, pistol 6 | 3.9 |
| rocket_trooper | 43 | 362 | 0 ±0 | 24 ±8 | 0 ±0 | 0 ±0 | 0 ±0 | 18 ±14 | 31 ±13 | 26 ±8 | 9 | 5.8/8.3/17.8 | 1.87 (33 of 43) | 0.15 | 32.05 | 4.8 | claw 17, ghost 11, pistol 4, rifle 1 | 1.8 |
| war_machine | 8 | 63 | 0 ±0 | 36 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 25 ±9 | 9 ±4 | 29 ±9 | 0 | 1.3/5.3/21.8 | 3.67 (8 of 8) | 0.38 | 650.59 | - | - | - |

Unattributed damage to Rivet (no foe kind could be named): 0.

# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --parity --seeds=3 --waves=4 --out=C:/Users/kazda/kiro/gtai-wt/wk-04-ai/evidence/week/04-ai/ai01/parity` at rev `live tree`, 2026-12-01T21:13:09.555Z to 2026-12-01T21:14:47.679Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=4.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 3. Waves reached (seeds reaching wave n): 1: 3, 2: 3, 3: 3, 4: 3.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 | rush n | answered % | free kill % | back near % |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 91 | 723 | 8 ±0 | 0 ±0 | 11 ±3 | 1 ±0 | 0 ±0 | 50 ±11 | 29 ±8 | 2 ±1 | 8 | 4.3/9.3/17.8 | 1.70 (80 of 91) | 0.49 | 5.98 | 8.4 | claw 45, pistol 27, ghost 17, rifle 2 | 1.9 | 69 | 4 | 57 | 6 |
| riot_cop | 18 | 122 | 0 ±0 | 6 ±1 | 0 ±0 | 0 ±0 | 0 ±0 | 73 ±9 | 19 ±9 | 1 ±0 | 8 | 1.8/7.3/18.8 | 6.50 (12 of 18) | 0.11 | 5.89 | 6.6 | claw 7, ghost 6, pistol 5 | 1.5 | 0 | - | - | 0 |
| rocket_trooper | 16 | 122 | 0 ±0 | 19 ±9 | 0 ±0 | 0 ±0 | 0 ±0 | 35 ±10 | 32 ±12 | 14 ±12 | 26 | 7.3/12.3/18.3 | 3.23 (8 of 16) | 0.11 | 4.75 | 6.6 | ghost 9, pistol 6, claw 1 | 7.9 | 0 | - | - | 0 |
| contractor | 14 | 76 | 3 ±3 | 0 ±0 | 6 ±2 | 0 ±0 | 6 ±5 | 58 ±10 | 15 ±6 | 13 ±3 | 11 | 4.3/11.8/19.8 | 2.42 (9 of 14) | 0.57 | 8.11 | 5.1 | ghost 5, claw 5, rifle 2, pistol 2 | 4.0 | 10 | 0 | 60 | 7 |
| swat | 12 | 70 | 5 ±5 | 1 ±0 | 9 ±1 | 0 ±0 | 23 ±9 | 25 ±23 | 14 ±11 | 24 ±11 | 5 | 4.8/11.8/19.8 | 0.85 (9 of 12) | 0.87 | 5.67 | 5.2 | pistol 5, claw 4, ghost 3 | 5.8 | 6 | 0 | 83 | 7 |

Unattributed damage to Rivet (no foe kind could be named): 0.

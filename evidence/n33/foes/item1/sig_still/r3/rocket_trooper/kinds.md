# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --rev=7006976a99c6b420451ab2bdd90d7da2af88a812 --out=evidence/n33/foes/item1/sig_still/r3/rocket_trooper --profiles=average --seeds=10 --waves=10 --game-flag=--stalk,--stalk-s=75,--foe-sig=rocket_trooper` at rev `7006976a99c6b420451ab2bdd90d7da2af88a812`, 2026-11-28T02:20:32.797Z to 2026-11-28T02:23:57.604Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 291 | 2378 | 12 ±3 | 0 ±0 | 8 ±2 | 1 ±1 | 0 ±0 | 47 ±6 | 30 ±5 | 3 ±1 | 9 | 4.3/9.3/19.8 | 2.22 (241 of 291) | 0.37 | 6.69 | 7.8 | claw 168, pistol 88, ghost 14 | 1.4 |
| riot_cop | 29 | 223 | 0 ±0 | 14 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 79 ±6 | 6 ±4 | 2 ±1 | 11 | 1.3/3.8/19.3 | 3.92 (28 of 29) | 0.23 | 19.42 | - | - | - |
| contractor | 25 | 201 | 0 ±0 | 0 ±0 | 8 ±3 | 0 ±0 | 0 ±0 | 49 ±14 | 35 ±8 | 8 ±13 | 17 | 5.3/9.3/20.8 | 1.73 (23 of 25) | 0.75 | 42.63 | - | - | - |
| swat | 21 | 171 | 0 ±0 | 0 ±0 | 8 ±3 | 0 ±0 | 1 ±1 | 48 ±17 | 33 ±14 | 10 ±7 | 7 | 5.8/9.8/20.3 | 1.53 (20 of 21) | 0.74 | 45.02 | - | - | - |
| rocket_trooper | 20 | 143 | 0 ±0 | 24 ±6 | 1 ±0 | 0 ±0 | 0 ±0 | 20 ±12 | 27 ±9 | 29 ±8 | 8 | 6.8/9.3/19.8 | 2.05 (20 of 20) | 0.36 | 270.63 | - | - | - |

Unattributed damage to Rivet (no foe kind could be named): 0.

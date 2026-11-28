# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --rev=24d92860cef3aea85e9502752edf87fb963d5558 --out=evidence/n33/foes/item1/sig_pair/parity3/before --seeds=1 --waves=10 --game-flag=--foe-sig=none` at rev `24d92860cef3aea85e9502752edf87fb963d5558`, 2026-11-27T20:24:01.973Z to 2026-11-27T20:24:25.558Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 1. Waves reached (seeds reaching wave n): 1: 1, 2: 1, 3: 1, 4: 1, 5: 1, 6: 1, 7: 1, 8: 1, 9: 1.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 40 | 302 | 13 ±0 | 0 ±0 | 8 ±0 | 6 ±0 | 0 ±0 | 44 ±0 | 26 ±0 | 3 ±0 | 6 | 3.8/9.3/17.3 | 1.97 (35 of 40) | 0.38 | 4.65 | 8.4 | ghost 22, pistol 12, claw 6 | 5.8 |
| rocket_trooper | 13 | 123 | 0 ±0 | 24 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 22 ±0 | 32 ±0 | 22 ±0 | 10 | 5.3/9.3/17.8 | 2.58 (13 of 13) | 0.23 | 61.36 | 9.3 | ghost 8, claw 5 | 4.5 |
| swat | 11 | 86 | 0 ±0 | 0 ±0 | 5 ±0 | 10 ±0 | 0 ±0 | 43 ±0 | 39 ±0 | 2 ±0 | 6 | 3.8/8.8/19.8 | 2.10 (11 of 11) | 0.56 | 3.76 | 7.8 | ghost 11 | 7.0 |
| robot_gunner | 7 | 86 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 40 ±0 | 35 ±0 | 24 ±0 | 8 | 4.3/8.3/19.3 | 1.72 (6 of 7) | 0.22 | 3.34 | 10.3 | ghost 3, claw 2 | 1.3 |
| contractor | 13 | 79 | 0 ±0 | 0 ±0 | 4 ±0 | 0 ±0 | 0 ±0 | 66 ±0 | 25 ±0 | 5 ±0 | 10 | 3.3/10.8/20.8 | 4.85 (10 of 13) | 0.42 | 3.01 | 6.7 | ghost 12, claw 1 | 7.5 |
| sentry_turret | 3 | 55 | 0 ±0 | 32 ±0 | 8 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±0 | 58 ±0 | 0 | 1.3/12.8/22.8 | 14.13 (3 of 3) | 1.04 | 17.45 | 17.2 | claw 3 | 1.2 |
| riot_cop | 12 | 51 | 0 ±0 | 5 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 91 ±0 | 2 ±0 | 2 ±0 | 3 | 2.3/9.3/22.3 | 4.53 (3 of 12) | 0.06 | 3.65 | 5.0 | ghost 10, rifle 1, claw 1 | 2.7 |
| shield_robot | 2 | 40 | 0 ±0 | 26 ±0 | 9 ±0 | 0 ±0 | 0 ±0 | 49 ±0 | 1 ±0 | 16 ±0 | 2 | 1.3/2.3/6.8 | 4.75 (2 of 2) | 0.30 | 93.02 | - | - | - |
| robot_thug | 4 | 31 | 0 ±0 | 24 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 66 ±0 | 9 ±0 | 1 ±0 | 5 | 1.3/3.3/15.3 | 3.58 (4 of 4) | 0.23 | 20.82 | 7.2 | ghost 4 | 1.3 |
| war_machine | 1 | 18 | 0 ±0 | 37 ±0 | 1 ±0 | 0 ±0 | 0 ±0 | 8 ±0 | 10 ±0 | 44 ±0 | 0 | 0.8/3.3/10.3 | 3.75 (1 of 1) | 0.44 | 0.00 | 18.4 | claw 1 | 1.0 |

Unattributed damage to Rivet (no foe kind could be named): 0.

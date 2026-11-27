# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --rev=cec0cc57102842da30705220a37b85d2a5b60126 --seeds=4 --waves=10 --game-flag=--foe-sig=swat --out=evidence/n33/foes/item1/sig_pair/moments2` at rev `cec0cc57102842da30705220a37b85d2a5b60126`, 2026-11-27T18:23:04.845Z to 2026-11-27T18:26:14.693Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 4. Waves reached (seeds reaching wave n): 1: 4, 2: 4, 3: 4, 4: 4, 5: 4, 6: 2, 7: 2, 8: 2, 9: 2, 10: 1.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 143 | 1166 | 13 ±3 | 0 ±0 | 9 ±1 | 1 ±2 | 0 ±0 | 46 ±6 | 28 ±6 | 4 ±2 | 8 | 4.3/8.8/17.8 | 2.00 (119 of 143) | 0.41 | 5.15 | 7.7 | claw 62, pistol 49, ghost 27, rifle 3, gloria 1 | 4.0 |
| contractor | 39 | 338 | 4 ±3 | 0 ±0 | 5 ±1 | 5 ±6 | 0 ±0 | 52 ±9 | 29 ±9 | 5 ±3 | 12 | 4.3/9.3/19.3 | 2.48 (29 of 39) | 0.48 | 9.83 | 7.1 | ghost 16, claw 9, rifle 6, pistol 3, deploy_ohm 3, gloria 1 | 6.1 |
| rocket_trooper | 36 | 296 | 0 ±0 | 24 ±7 | 0 ±0 | 0 ±0 | 0 ±0 | 27 ±16 | 32 ±6 | 17 ±8 | 12 | 6.3/9.8/18.3 | 2.05 (28 of 36) | 0.21 | 31.65 | 7.8 | ghost 15, claw 9, pistol 8, gloria 2, deploy_ohm 1 | 9.8 |
| swat | 29 | 253 | 1 ±5 | 0 ±0 | 8 ±1 | 2 ±3 | 19 ±7 | 23 ±12 | 17 ±7 | 29 ±10 | 9 | 5.3/9.8/19.3 | 1.55 (26 of 29) | 0.75 | 10.28 | 7.8 | ghost 12, claw 7, pistol 6, rifle 3, gloria 1 | 5.4 |
| riot_cop | 38 | 215 | 0 ±0 | 11 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 81 ±6 | 5 ±2 | 3 ±1 | 4 | 1.3/6.3/19.3 | 4.45 (20 of 38) | 0.17 | 8.72 | 5.0 | ghost 18, claw 10, pistol 7, rifle 3 | 1.8 |
| robot_gunner | 16 | 183 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 57 ±6 | 39 ±3 | 4 ±3 | 10 | 4.8/10.3/18.8 | 2.85 (15 of 16) | 0.24 | 8.67 | 11.3 | ghost 7, pistol 5, gloria 2, claw 1, deploy_ohm 1 | 4.7 |
| sentry_turret | 6 | 116 | 0 ±0 | 33 ±6 | 11 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 56 ±12 | 0 | 1.3/12.3/22.8 | 9.95 (4 of 6) | 1.36 | 66.14 | 16.4 | claw 4, pistol 2 | 1.1 |
| war_machine | 5 | 86 | 0 ±0 | 33 ±3 | 1 ±0 | 0 ±0 | 0 ±0 | 18 ±11 | 8 ±5 | 40 ±8 | 0 | 0.8/4.8/15.8 | 3.72 (5 of 5) | 0.35 | 166.51 | 17.0 | pistol 2, claw 1 | 2.6 |
| shield_robot | 4 | 71 | 0 ±0 | 16 ±6 | 5 ±2 | 0 ±0 | 0 ±0 | 56 ±6 | 1 ±1 | 21 ±3 | 3 | 1.3/2.8/13.8 | 7.45 (4 of 4) | 0.20 | 119.28 | 18.2 | ghost 1, deploy_ohm 1, pistol 1 | 1.2 |
| robot_thug | 10 | 63 | 0 ±0 | 16 ±7 | 0 ±0 | 0 ±0 | 0 ±0 | 78 ±13 | 4 ±5 | 1 ±0 | 4 | 1.8/4.3/18.3 | 4.00 (8 of 10) | 0.19 | 11.33 | 6.2 | ghost 5, pistol 3, claw 1, gloria 1 | 1.8 |

Unattributed damage to Rivet (no foe kind could be named): 0.

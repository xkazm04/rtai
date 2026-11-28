# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_peek/on --seeds=10 --waves=10 --game-flag=--foe-sig=patrol_cop` at rev `live tree`, 2026-11-27T15:30:31.616Z to 2026-11-27T15:34:20.829Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 9, 5: 9, 6: 4, 7: 3, 8: 3, 9: 3, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 342 | 3026 | 12 ±2 | 0 ±0 | 7 ±2 | 3 ±2 | 0 ±0 | 45 ±3 | 31 ±2 | 3 ±1 | 11 | 4.3/9.3/18.8 | 2.45 (243 of 342) | 0.31 | 4.40 | 7.8 | claw 220, pistol 85, ghost 24, rifle 3, deploy_ohm 3, gloria 1 | 1.3 |
| contractor | 81 | 708 | 2 ±3 | 0 ±0 | 6 ±3 | 3 ±4 | 0 ±0 | 54 ±12 | 32 ±12 | 3 ±3 | 13 | 4.3/8.8/18.8 | 2.27 (66 of 81) | 0.60 | 11.97 | 7.0 | claw 25, ghost 23, deploy_ohm 11, rifle 10, pistol 3, gloria 2 | 5.6 |
| rocket_trooper | 68 | 706 | 0 ±0 | 26 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 24 ±10 | 28 ±4 | 22 ±4 | 13 | 6.8/10.8/18.3 | 2.23 (50 of 68) | 0.20 | 40.08 | 7.7 | ghost 19, claw 18, pistol 9, rifle 5, gloria 3, deploy_ohm 3, burn 2 | 8.1 |
| riot_cop | 79 | 581 | 0 ±0 | 15 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 77 ±7 | 6 ±2 | 2 ±1 | 6 | 1.3/4.3/19.3 | 4.47 (48 of 79) | 0.26 | 12.88 | 5.3 | claw 26, ghost 20, rifle 12, pistol 10, deploy_ohm 2, gloria 1 | 1.7 |
| swat | 62 | 529 | 0 ±0 | 0 ±0 | 7 ±2 | 1 ±1 | 0 ±1 | 45 ±12 | 40 ±12 | 6 ±4 | 10 | 5.3/10.3/18.8 | 1.58 (54 of 62) | 0.71 | 11.27 | 7.9 | claw 24, ghost 18, rifle 10, pistol 6, deploy_ohm 3 | 5.2 |
| robot_gunner | 24 | 267 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 53 ±10 | 40 ±10 | 6 ±1 | 12 | 4.3/10.8/18.3 | 1.78 (20 of 24) | 0.20 | 10.78 | 10.8 | ghost 8, pistol 5, claw 4, deploy_kerf 2, deploy_ohm 2, burn 1, flamethrower 1 | 6.4 |
| sentry_turret | 17 | 251 | 0 ±0 | 37 ±6 | 12 ±1 | 0 ±0 | 0 ±0 | 1 ±1 | 3 ±2 | 48 ±6 | 0 | 1.3/12.3/22.8 | 7.07 (12 of 17) | 1.46 | 61.66 | 13.7 | claw 9, ghost 2, pistol 2, burn 2, gatling 1 | 1.0 |
| war_machine | 11 | 204 | 0 ±0 | 37 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 12 ±7 | 7 ±3 | 43 ±7 | 0 | 1.3/4.3/14.3 | 3.80 (11 of 11) | 0.41 | 207.35 | 21.6 | claw 5, burn 1 | 1.1 |
| robot_thug | 20 | 188 | 0 ±0 | 14 ±1 | 0 ±0 | 0 ±0 | 0 ±0 | 77 ±4 | 8 ±2 | 1 ±1 | 4 | 1.8/6.8/19.3 | 5.25 (18 of 20) | 0.12 | 6.08 | 8.4 | claw 8, ghost 8, pistol 2, flamethrower 1 | 1.6 |
| shield_robot | 4 | 35 | 0 ±0 | 9 ±12 | 3 ±4 | 0 ±0 | 0 ±0 | 65 ±8 | 0 ±0 | 22 ±18 | 1 | 1.3/6.8/20.3 | 5.40 (2 of 4) | 0.12 | 96.60 | 7.3 | ghost 1, gloria 1, gatling 1 | 3.3 |

Unattributed damage to Rivet (no foe kind could be named): 0.

# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_wall/k050 --seeds=10 --waves=10 --tracks-seeds=1-10 --game-flag=--foe-sig=riot_cop` at rev `live tree`, 2026-11-27T18:46:47.277Z to 2026-11-27T18:50:31.402Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 8, 6: 4, 7: 3, 8: 3, 9: 2, 10: 1.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 345 | 2996 | 11 ±2 | 0 ±0 | 8 ±2 | 1 ±1 | 0 ±0 | 47 ±6 | 30 ±4 | 3 ±1 | 9 | 4.3/8.8/19.3 | 2.20 (285 of 345) | 0.37 | 5.94 | 8.1 | claw 185, pistol 103, ghost 44, rifle 10, gloria 1 | 1.4 |
| riot_cop | 77 | 776 | 1 ±2 | 10 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 58 ±15 | 24 ±15 | 7 ±4 | 10 | 1.3/5.3/17.8 | 6.70 (50 of 77) | 0.16 | 8.65 | 8.5 | claw 33, ghost 23, pistol 7, deploy_ohm 2, rifle 2 | 1.4 |
| contractor | 80 | 766 | 4 ±3 | 0 ±0 | 6 ±2 | 1 ±1 | 0 ±0 | 50 ±11 | 33 ±9 | 5 ±2 | 11 | 4.3/9.3/17.8 | 2.23 (62 of 80) | 0.60 | 12.18 | 7.8 | ghost 28, claw 24, rifle 16, pistol 4, gloria 1, deploy_ohm 1 | 6.8 |
| swat | 63 | 663 | 0 ±0 | 0 ±0 | 7 ±3 | 0 ±0 | 1 ±1 | 43 ±12 | 43 ±9 | 6 ±3 | 10 | 4.8/9.8/17.8 | 2.12 (57 of 63) | 0.65 | 11.41 | 9.0 | ghost 25, claw 17, rifle 9, pistol 7 | 5.3 |
| rocket_trooper | 64 | 616 | 0 ±0 | 26 ±3 | 0 ±0 | 0 ±0 | 0 ±0 | 23 ±9 | 31 ±7 | 19 ±6 | 14 | 5.3/10.3/18.8 | 2.58 (49 of 64) | 0.23 | 44.89 | 8.5 | claw 25, ghost 22, pistol 8, gloria 4, rifle 2 | 4.6 |
| sentry_turret | 17 | 286 | 0 ±0 | 37 ±15 | 14 ±9 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 48 ±24 | 0 | 1.3/11.8/23.3 | 6.80 (15 of 17) | 1.52 | 80.23 | 18.0 | claw 9, burn 3, ghost 1, pistol 1 | 1.0 |
| robot_gunner | 22 | 217 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 51 ±9 | 43 ±7 | 5 ±3 | 15 | 3.8/10.3/19.3 | 2.93 (19 of 22) | 0.22 | 10.82 | 10.8 | ghost 11, claw 4, pistol 4, gloria 1, burn 1 | 4.6 |
| war_machine | 9 | 163 | 0 ±0 | 36 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 10 ±8 | 10 ±3 | 42 ±8 | 0 | 0.8/4.3/13.8 | 3.75 (9 of 9) | 0.41 | 209.30 | 22.4 | claw 3, ghost 1, gatling 1 | 1.0 |
| robot_thug | 18 | 152 | 0 ±0 | 15 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 74 ±6 | 9 ±5 | 1 ±0 | 4 | 1.8/6.3/17.8 | 4.13 (12 of 18) | 0.13 | 4.68 | 8.5 | ghost 8, claw 5, pistol 3, gloria 1, burn 1 | 1.9 |
| shield_robot | 2 | 49 | 0 ±0 | 5 ±5 | 2 ±2 | 0 ±0 | 0 ±0 | 53 ±14 | 31 ±33 | 9 ±12 | 1 | 2.3/5.8/12.3 | 5.68 (2 of 2) | 0.06 | 47.99 | 32.1 | burn 1 | 6.4 |

Unattributed damage to Rivet (no foe kind could be named): 0.

# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --rev=cec0cc57102842da30705220a37b85d2a5b60126 --out=evidence/n33/foes/item1/sig_pair/moments2_run --seeds=10 --waves=10 --game-flag=--foe-sig=swat` at rev `cec0cc57102842da30705220a37b85d2a5b60126`, 2026-11-27T20:32:52.354Z to 2026-11-27T20:35:53.052Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 10, 6: 6, 7: 5, 8: 5, 9: 4, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 367 | 3167 | 12 ±2 | 0 ±0 | 8 ±2 | 2 ±2 | 0 ±0 | 46 ±4 | 29 ±4 | 3 ±2 | 9 | 4.3/8.8/19.3 | 2.27 (302 of 367) | 0.37 | 5.80 | 8.1 | claw 198, pistol 108, ghost 40, rifle 9, deploy_ohm 3, rocket_launcher 3, gloria 1 | 1.4 |
| contractor | 96 | 850 | 5 ±3 | 0 ±0 | 6 ±2 | 4 ±6 | 0 ±0 | 51 ±9 | 30 ±6 | 4 ±2 | 12 | 3.8/8.8/18.8 | 2.33 (74 of 96) | 0.55 | 10.72 | 7.8 | claw 35, ghost 31, rifle 16, deploy_ohm 5, pistol 4, gloria 1 | 4.4 |
| rocket_trooper | 81 | 764 | 0 ±0 | 22 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 25 ±10 | 33 ±9 | 19 ±8 | 15 | 5.3/10.3/18.3 | 2.58 (62 of 81) | 0.18 | 28.27 | 8.9 | claw 37, ghost 25, pistol 8, gloria 2, deploy_ohm 2, rifle 2, rocket_launcher 2 | 3.1 |
| swat | 80 | 649 | 1 ±3 | 0 ±0 | 7 ±2 | 1 ±2 | 17 ±6 | 27 ±10 | 17 ±5 | 29 ±7 | 8 | 4.3/9.8/19.3 | 1.80 (65 of 80) | 0.67 | 11.24 | 7.7 | claw 31, ghost 29, rifle 12, pistol 7, gloria 1 | 3.1 |
| riot_cop | 97 | 574 | 0 ±0 | 10 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 83 ±5 | 5 ±2 | 2 ±1 | 4 | 1.8/6.8/20.3 | 4.70 (53 of 97) | 0.17 | 9.04 | 5.0 | ghost 34, claw 34, rifle 16, pistol 9, rocket_launcher 2, deploy_ohm 1 | 1.7 |
| sentry_turret | 21 | 374 | 0 ±0 | 41 ±8 | 14 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±0 | 45 ±11 | 0 | 1.3/11.8/21.8 | 6.43 (19 of 21) | 1.73 | 78.63 | 15.4 | claw 12, deploy_kerf 2, ghost 2, pistol 2 | 1.1 |
| robot_gunner | 32 | 342 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 55 ±4 | 40 ±4 | 4 ±2 | 15 | 4.3/10.3/19.3 | 2.63 (29 of 32) | 0.23 | 8.85 | 10.9 | ghost 10, claw 6, pistol 5, deploy_ohm 3, deploy_kerf 2, gloria 2, rocket_launcher 2, deploy_dent 1 | 4.7 |
| war_machine | 12 | 196 | 0 ±0 | 35 ±2 | 1 ±0 | 0 ±0 | 0 ±0 | 15 ±7 | 9 ±4 | 40 ±7 | 0 | 0.8/4.3/15.8 | 3.73 (12 of 12) | 0.38 | 237.43 | 18.2 | claw 5, pistol 2 | 1.2 |
| robot_thug | 24 | 171 | 0 ±0 | 17 ±8 | 0 ±0 | 0 ±0 | 0 ±0 | 73 ±12 | 7 ±3 | 3 ±3 | 5 | 1.8/4.3/18.8 | 4.32 (21 of 24) | 0.19 | 13.00 | 6.5 | claw 11, ghost 7, pistol 3, gloria 1, deploy_kerf 1 | 1.5 |
| shield_robot | 8 | 150 | 0 ±0 | 13 ±6 | 4 ±2 | 0 ±0 | 0 ±0 | 57 ±5 | 2 ±1 | 25 ±9 | 2 | 1.3/3.3/13.8 | 8.52 (7 of 8) | 0.16 | 118.04 | 18.2 | ghost 1, deploy_ohm 1, pistol 1, rocket_launcher 1, claw 1 | 1.5 |

Unattributed damage to Rivet (no foe kind could be named): 13.583.

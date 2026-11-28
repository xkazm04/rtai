# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_charge/on --seeds=10 --waves=10 --game-flag=--foe-sig=robot_thug` at rev `live tree`, 2026-11-27T13:55:11.405Z to 2026-11-27T14:04:09.711Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 10, 6: 5, 7: 5, 8: 5, 9: 4, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 364 | 3229 | 12 ±2 | 0 ±0 | 8 ±2 | 1 ±1 | 0 ±0 | 46 ±6 | 30 ±5 | 3 ±1 | 9 | 4.3/8.8/19.3 | 2.35 (303 of 364) | 0.37 | 5.82 | 8.1 | claw 199, pistol 107, ghost 39, deploy_ohm 9, rifle 7 | 1.4 |
| contractor | 95 | 824 | 4 ±2 | 0 ±0 | 6 ±2 | 4 ±5 | 0 ±0 | 50 ±10 | 31 ±7 | 5 ±3 | 11 | 4.3/9.3/19.3 | 2.27 (77 of 95) | 0.60 | 10.11 | 7.1 | claw 31, ghost 29, rifle 15, pistol 8, deploy_ohm 6, gloria 1 | 6.0 |
| swat | 84 | 774 | 1 ±2 | 0 ±0 | 7 ±2 | 4 ±6 | 1 ±1 | 46 ±11 | 36 ±7 | 6 ±5 | 12 | 4.8/10.3/19.3 | 2.30 (69 of 84) | 0.63 | 10.31 | 7.8 | claw 27, ghost 24, rifle 13, pistol 13, deploy_ohm 5 | 6.2 |
| rocket_trooper | 83 | 691 | 0 ±0 | 25 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 23 ±12 | 31 ±6 | 21 ±5 | 10 | 5.8/10.8/19.8 | 2.58 (67 of 83) | 0.21 | 33.17 | 7.1 | claw 30, ghost 23, pistol 17, rifle 6, gloria 3, deploy_ohm 1, ohm_bolt 1, rocket_launcher 1 | 7.5 |
| riot_cop | 90 | 609 | 0 ±0 | 11 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 83 ±7 | 4 ±2 | 2 ±1 | 4 | 1.3/6.3/20.3 | 5.58 (48 of 90) | 0.18 | 8.74 | 5.4 | claw 38, ghost 25, pistol 14, rifle 6, deploy_ohm 2, deploy_dent 2, gloria 1, ohm_bolt 1 | 1.6 |
| sentry_turret | 21 | 326 | 0 ±0 | 32 ±11 | 9 ±7 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 57 ±18 | 0 | 1.3/15.8/23.3 | 7.42 (12 of 21) | 1.14 | 61.67 | 15.2 | claw 12, pistol 4, deploy_kerf 2, deploy_ohm 1 | 1.1 |
| robot_gunner | 28 | 299 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 70 ±14 | 24 ±13 | 5 ±3 | 12 | 6.3/11.8/22.3 | 3.05 (26 of 28) | 0.23 | 6.43 | 10.4 | pistol 7, claw 6, ghost 5, deploy_kerf 4, gloria 2, deploy_ohm 1, rifle 1, deploy_dent 1, rocket_launcher 1 | 7.0 |
| war_machine | 12 | 211 | 0 ±0 | 35 ±2 | 1 ±0 | 0 ±0 | 0 ±0 | 14 ±7 | 9 ±4 | 41 ±6 | 0 | 0.8/4.3/15.8 | 3.73 (12 of 12) | 0.40 | 238.62 | 18.8 | claw 5, pistol 1, ghost 1 | 1.2 |
| robot_thug | 25 | 207 | 0 ±0 | 14 ±2 | 0 ±0 | 0 ±0 | 0 ±0 | 74 ±6 | 2 ±2 | 9 ±4 | 1 | 1.8/5.8/19.8 | 5.27 (21 of 25) | 0.17 | 11.48 | 8.1 | claw 8, pistol 6, ghost 4, gloria 3, rifle 2, deploy_kerf 2 | 1.7 |
| shield_robot | 6 | 74 | 0 ±0 | 13 ±9 | 4 ±3 | 0 ±0 | 0 ±0 | 65 ±9 | 1 ±1 | 17 ±3 | 2 | 1.3/6.3/17.8 | 8.45 (4 of 6) | 0.14 | 104.35 | 8.6 | claw 1, ghost 1, rocket_launcher 1 | 4.5 |

Unattributed damage to Rivet (no foe kind could be named): 0.

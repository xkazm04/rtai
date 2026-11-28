# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --rev=988f578f0b0701f8c24a25c19b881e51a4c7a171 --out=evidence/n33/foes/item1/sig_pair/on4 --seeds=10 --waves=10 --tracks-seeds=1-10` at rev `988f578f0b0701f8c24a25c19b881e51a4c7a171`, 2026-11-28T04:19:10.841Z to 2026-11-28T04:21:59.115Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 10, 6: 6, 7: 6, 8: 6, 9: 6, 10: 3.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 367 | 3283 | 12 ±2 | 0 ±0 | 8 ±2 | 1 ±1 | 0 ±0 | 46 ±5 | 31 ±4 | 3 ±1 | 9 | 4.3/8.8/19.3 | 2.25 (301 of 367) | 0.36 | 5.40 | 8.1 | claw 202, pistol 111, ghost 37, deploy_ohm 9, rifle 5, ohm_bolt 1 | 1.4 |
| contractor | 109 | 981 | 4 ±3 | 0 ±0 | 6 ±1 | 6 ±7 | 14 ±9 | 38 ±10 | 16 ±4 | 16 ±4 | 14 | 3.8/8.8/19.3 | 2.22 (90 of 109) | 0.61 | 12.89 | 6.7 | claw 39, ghost 31, rifle 14, deploy_ohm 8, pistol 6, deploy_dent 4, gloria 3, gatling 1 | 3.9 |
| rocket_trooper | 88 | 827 | 0 ±0 | 25 ±7 | 0 ±0 | 0 ±0 | 0 ±0 | 25 ±11 | 30 ±9 | 20 ±6 | 12 | 5.8/10.8/19.8 | 2.58 (65 of 88) | 0.19 | 24.41 | 7.3 | claw 32, ghost 24, pistol 17, gloria 5, deploy_ohm 5, rifle 3, ohm_bolt 1 | 5.8 |
| swat | 94 | 781 | 0 ±1 | 0 ±0 | 7 ±2 | 2 ±4 | 1 ±2 | 47 ±7 | 32 ±8 | 9 ±5 | 10 | 4.8/10.3/19.3 | 1.62 (76 of 94) | 0.64 | 10.09 | 6.4 | claw 33, ghost 25, rifle 12, pistol 12, deploy_ohm 4, ohm_bolt 2, deploy_dent 2, turret_gun 1, gatling 1, burn 1 | 5.1 |
| riot_cop | 95 | 693 | 0 ±0 | 10 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 73 ±7 | 14 ±7 | 2 ±2 | 7 | 1.3/6.3/19.8 | 5.08 (53 of 95) | 0.17 | 7.90 | 6.2 | claw 39, ghost 22, pistol 15, rifle 11, deploy_ohm 6, gatling 1, ohm_bolt 1 | 1.4 |
| sentry_turret | 34 | 525 | 0 ±0 | 41 ±10 | 12 ±4 | 0 ±0 | 0 ±0 | 1 ±1 | 2 ±2 | 45 ±11 | 0 | 1.3/11.8/22.8 | 6.35 (30 of 34) | 1.49 | 46.66 | 14.9 | claw 19, ghost 4, deploy_kerf 3, pistol 2, deploy_ohm 2, turret_gun 1, gatling 1, flamethrower 1 | 1.2 |
| robot_gunner | 37 | 413 | 0 ±0 | 18 ±1 | 7 ±4 | 0 ±0 | 0 ±0 | 31 ±7 | 12 ±6 | 33 ±5 | 7 | 4.8/10.3/20.3 | 4.13 (29 of 37) | 0.51 | 3.64 | 11.2 | ghost 10, claw 8, pistol 8, deploy_ohm 4, gloria 2, rocket_launcher 1, deploy_kerf 1, deploy_dent 1, burn 1, gatling 1 | 5.8 |
| robot_thug | 32 | 282 | 0 ±0 | 16 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 70 ±9 | 8 ±3 | 5 ±5 | 8 | 1.8/5.8/20.3 | 5.20 (26 of 32) | 0.14 | 6.90 | 8.2 | claw 11, pistol 7, ghost 5, deploy_ohm 4, deploy_kerf 2, gloria 1, burn 1, flamethrower 1 | 1.9 |
| war_machine | 13 | 275 | 0 ±0 | 36 ±2 | 1 ±0 | 0 ±0 | 0 ±0 | 11 ±3 | 9 ±3 | 44 ±4 | 1 | 0.8/4.3/13.8 | 3.73 (13 of 13) | 0.40 | 191.16 | 23.7 | claw 5, deploy_kerf 1, ghost 1, gatling 1 | 1.1 |
| shield_robot | 7 | 135 | 0 ±0 | 9 ±9 | 3 ±3 | 0 ±0 | 0 ±0 | 56 ±12 | 11 ±14 | 21 ±12 | 8 | 1.3/5.8/15.3 | 9.15 (4 of 7) | 0.11 | 50.74 | 15.5 | claw 1, rocket_launcher 1, burn 1 | 6.2 |

Unattributed damage to Rivet (no foe kind could be named): 0.

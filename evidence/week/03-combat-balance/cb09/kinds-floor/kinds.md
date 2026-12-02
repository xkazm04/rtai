# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/week/03-combat-balance/cb09/kinds-floor --profiles=average,expert --seeds=10 --waves=10 --game-flag=--rivet-floor=1` at rev `live tree`, 2026-12-02T02:31:14.378Z to 2026-12-02T02:45:28.747Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 20. Waves reached (seeds reaching wave n): 1: 20, 2: 20, 3: 20, 4: 20, 5: 17, 6: 17, 7: 17, 8: 17, 9: 17, 10: 17.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 774 | 12695 | 4 ±2 | 0 ±0 | 13 ±3 | 8 ±8 | 0 ±0 | 39 ±9 | 30 ±4 | 6 ±3 | 9 | 3.8/8.3/16.3 | 2.17 (677 of 774) | 0.53 | 3.87 | 8.8 | claw 404, pistol 211, ghost 94, rifle 16, deploy_ohm 16, gatling 14, rocket_launcher 9, kerf_slice 1, ohm_bolt 1 | 1.4 |
| rocket_trooper | 214 | 10010 | 0 ±0 | 33 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 19 ±8 | 18 ±6 | 29 ±6 | 13 | 8.3/12.8/18.8 | 2.90 (162 of 214) | 0.21 | 5.27 | 11.0 | claw 60, ghost 56, pistol 26, gatling 13, rocket_launcher 13, deploy_ohm 12, gloria 9, rifle 8, ohm_bolt 2, turret_gun 1, burn 1 | 8.1 |
| riot_cop | 236 | 9018 | 0 ±0 | 9 ±7 | 0 ±0 | 0 ±0 | 0 ±0 | 42 ±19 | 39 ±13 | 10 ±6 | 20 | 1.3/5.3/12.8 | 6.10 (135 of 236) | 0.16 | 1.99 | 6.6 | claw 87, ghost 72, pistol 22, deploy_ohm 17, rifle 8, rocket_launcher 5, ohm_bolt 3, gatling 2, gloria 2, turret_gun 2 | 1.6 |
| contractor | 251 | 7954 | 1 ±1 | 0 ±0 | 8 ±3 | 12 ±13 | 30 ±14 | 21 ±15 | 13 ±4 | 14 ±15 | 18 | 2.8/7.8/14.8 | 2.63 (218 of 251) | 0.72 | 2.86 | 9.2 | ghost 80, claw 52, rifle 49, pistol 18, deploy_ohm 16, rocket_launcher 9, gatling 8, ohm_bolt 5, gloria 4, deploy_kerf 1 | 5.8 |
| swat | 207 | 7107 | 0 ±1 | 0 ±0 | 9 ±2 | 9 ±7 | 13 ±4 | 16 ±11 | 16 ±8 | 36 ±17 | 7 | 3.3/9.3/15.3 | 1.25 (175 of 207) | 0.82 | 2.59 | 9.2 | ghost 68, claw 53, pistol 22, rifle 19, gatling 10, deploy_ohm 10, rocket_launcher 6, ohm_bolt 5, burn 1 | 5.3 |
| sentry_turret | 101 | 5515 | 0 ±0 | 8 ±6 | 7 ±5 | 0 ±0 | 0 ±0 | 0 ±1 | 1 ±2 | 84 ±11 | 0 | 3.8/23.3/59.8 | 11.63 (76 of 101) | 0.84 | 16.56 | 21.1 | claw 60, gatling 10, deploy_ohm 8, rocket_launcher 5, deploy_kerf 5, pistol 3, ghost 2 | 1.1 |
| robot_gunner | 99 | 2776 | 0 ±0 | 20 ±5 | 8 ±3 | 0 ±0 | 0 ±0 | 25 ±12 | 12 ±5 | 36 ±6 | 10 | 6.3/12.3/18.3 | 4.32 (72 of 99) | 0.68 | 3.42 | 13.3 | ghost 19, claw 17, gatling 13, rocket_launcher 13, pistol 11, deploy_ohm 7, deploy_kerf 7, gloria 4, burn 3, ohm_bolt 1 | 6.6 |
| war_machine | 34 | 1867 | 0 ±0 | 37 ±4 | 1 ±0 | 0 ±0 | 0 ±0 | 10 ±8 | 4 ±3 | 48 ±4 | 0 | 1.3/8.3/13.8 | 3.95 (34 of 34) | 0.35 | 40.44 | 25.8 | claw 10, gatling 6, ghost 4, rocket_launcher 4, pistol 3, deploy_ohm 2, deploy_kerf 2, kerf_slice 1 | 4.3 |
| robot_thug | 112 | 1796 | 0 ±0 | 17 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 69 ±8 | 10 ±5 | 4 ±6 | 11 | 1.3/3.8/20.8 | 5.88 (90 of 112) | 0.20 | 4.48 | 10.9 | claw 49, ghost 28, gatling 7, pistol 6, deploy_kerf 5, gloria 4, deploy_ohm 4, rifle 2, ohm_bolt 2, rocket_launcher 2, turret_gun 2, flamethrower 1 | 1.6 |
| shield_robot | 31 | 1535 | 0 ±0 | 7 ±7 | 2 ±2 | 0 ±0 | 0 ±0 | 55 ±14 | 8 ±9 | 28 ±8 | 5 | 1.3/6.3/16.3 | 18.87 (22 of 31) | 0.08 | 13.05 | 30.5 | gatling 9, claw 5, rocket_launcher 5, ghost 3, deploy_kerf 3, pistol 2, turret_gun 1, flamethrower 1, gloria 1 | 4.5 |

Unattributed damage to Rivet (no foe kind could be named): 33.219.

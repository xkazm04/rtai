# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/week/03-combat-balance/cb09/kinds-nofloor --profiles=average --seeds=10 --waves=10` at rev `live tree`, 2026-12-02T02:47:19.331Z to 2026-12-02T02:52:11.056Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 8, 6: 6, 7: 3, 8: 3, 9: 3, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 349 | 3219 | 7 ±1 | 0 ±0 | 11 ±2 | 2 ±2 | 0 ±0 | 48 ±6 | 30 ±4 | 3 ±1 | 9 | 4.3/8.8/19.3 | 2.05 (309 of 349) | 0.47 | 7.61 | 8.6 | claw 204, pistol 90, ghost 35, deploy_ohm 7, rifle 5, gatling 3, rocket_launcher 2 | 1.3 |
| contractor | 84 | 773 | 2 ±2 | 0 ±0 | 8 ±2 | 2 ±3 | 18 ±12 | 39 ±15 | 15 ±5 | 16 ±9 | 15 | 3.8/8.8/19.8 | 1.85 (76 of 84) | 0.78 | 11.35 | 5.9 | claw 26, ghost 23, rifle 12, pistol 7, deploy_ohm 5, gatling 4, ohm_bolt 1 | 4.4 |
| riot_cop | 86 | 705 | 0 ±0 | 11 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 65 ±14 | 21 ±11 | 3 ±2 | 12 | 1.3/5.3/19.8 | 5.83 (54 of 86) | 0.19 | 13.45 | 6.6 | claw 32, ghost 25, pistol 8, deploy_ohm 6, rifle 3, gatling 1, rocket_launcher 1, ohm_bolt 1 | 1.6 |
| rocket_trooper | 67 | 697 | 0 ±0 | 26 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 24 ±8 | 28 ±9 | 21 ±7 | 16 | 6.8/11.8/19.8 | 2.33 (48 of 67) | 0.22 | 24.14 | 7.8 | claw 22, ghost 17, pistol 8, deploy_ohm 6, gatling 4, rocket_launcher 3, rifle 2, ohm_bolt 2 | 7.1 |
| swat | 66 | 601 | 1 ±2 | 0 ±0 | 9 ±2 | 0 ±0 | 17 ±3 | 26 ±11 | 20 ±11 | 27 ±9 | 7 | 4.3/10.8/19.8 | 1.12 (56 of 66) | 0.81 | 11.65 | 7.3 | claw 24, ghost 15, pistol 9, rifle 6, gatling 3, ohm_bolt 2, deploy_ohm 1, rocket_launcher 1 | 5.6 |
| sentry_turret | 26 | 546 | 0 ±0 | 11 ±3 | 8 ±3 | 0 ±0 | 0 ±0 | 0 ±0 | 2 ±1 | 79 ±7 | 0 | 1.3/11.3/22.3 | 11.57 (21 of 26) | 1.04 | 62.68 | 19.6 | claw 9, gatling 4, deploy_ohm 3, rocket_launcher 2, ghost 1 | 1.0 |
| robot_gunner | 21 | 265 | 0 ±0 | 22 ±3 | 8 ±5 | 0 ±0 | 0 ±0 | 24 ±11 | 12 ±8 | 34 ±7 | 9 | 5.3/11.8/18.8 | 1.97 (14 of 21) | 0.70 | 15.31 | 11.8 | gatling 7, rocket_launcher 5, claw 4, deploy_ohm 2, pistol 1, ohm_bolt 1 | 7.4 |
| robot_thug | 26 | 259 | 0 ±0 | 12 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 70 ±9 | 8 ±4 | 10 ±9 | 8 | 1.8/5.8/20.8 | 5.90 (19 of 26) | 0.14 | 4.92 | 9.6 | claw 11, ghost 9, gatling 2, ohm_bolt 2, deploy_kerf 1, pistol 1 | 1.7 |
| war_machine | 10 | 233 | 0 ±0 | 36 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 11 ±4 | 7 ±2 | 46 ±4 | 0 | 1.3/4.8/14.3 | 3.75 (10 of 10) | 0.39 | 157.80 | 19.8 | claw 4, ghost 2 | 1.2 |
| shield_robot | 4 | 109 | 0 ±0 | 4 ±3 | 1 ±1 | 0 ±0 | 0 ±0 | 49 ±20 | 11 ±15 | 35 ±11 | 12 | 2.3/4.8/17.3 | 16.78 (3 of 4) | 0.06 | 22.81 | 15.6 | gatling 1 | 7.6 |

Unattributed damage to Rivet (no foe kind could be named): 0.

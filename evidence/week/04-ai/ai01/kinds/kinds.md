# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=C:/Users/kazda/kiro/gtai-wt/wk-04-ai/evidence/week/04-ai/ai01/kinds --seeds=20 --waves=10` at rev `live tree`, 2026-12-01T22:58:44.287Z to 2026-12-01T23:12:45.333Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 20. Waves reached (seeds reaching wave n): 1: 20, 2: 20, 3: 20, 4: 19, 5: 17, 6: 8, 7: 4, 8: 4, 9: 3, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 | rush n | answered % | free kill % | back near % |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 683 | 6264 | 7 ±1 | 0 ±0 | 11 ±2 | 1 ±2 | 0 ±0 | 48 ±4 | 31 ±3 | 3 ±1 | 9 | 4.3/8.8/18.8 | 2.03 (607 of 683) | 0.48 | 7.68 | 8.6 | claw 412, pistol 177, ghost 48, deploy_dent 12, rifle 9, deploy_ohm 7, machine_pistol 4, burn 3, gatling 3, rocket_launcher 2, flamethrower 1 | 1.3 | 613 | 3 | 57 | 7 |
| rocket_trooper | 116 | 1267 | 0 ±0 | 26 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 23 ±8 | 30 ±9 | 21 ±7 | 15 | 6.3/11.3/19.3 | 2.33 (83 of 116) | 0.22 | 24.74 | 8.3 | claw 50, ghost 19, pistol 10, deploy_ohm 6, burn 5, machine_pistol 4, gatling 4, deploy_dent 3, rocket_launcher 3, rifle 2, ohm_bolt 2 | 3.9 | 0 | - | - | 0 |
| swat | 133 | 1233 | 1 ±2 | 0 ±0 | 8 ±1 | 0 ±0 | 15 ±5 | 27 ±10 | 22 ±10 | 27 ±9 | 8 | 4.3/10.8/19.8 | 1.12 (107 of 133) | 0.77 | 10.93 | 6.1 | claw 51, ghost 27, rifle 14, pistol 14, deploy_dent 4, burn 4, gatling 3, machine_pistol 2, ohm_bolt 2, flamethrower 1, deploy_ohm 1, rocket_launcher 1 | 4.2 | 102 | 5 | 47 | 7 |
| riot_cop | 147 | 1201 | 0 ±1 | 11 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 65 ±13 | 21 ±11 | 2 ±2 | 12 | 1.3/5.3/20.3 | 5.83 (91 of 147) | 0.18 | 10.84 | 5.9 | claw 55, ghost 34, pistol 10, rifle 9, deploy_dent 8, deploy_ohm 6, burn 4, machine_pistol 2, flamethrower 1, gatling 1, rocket_launcher 1, ohm_bolt 1 | 1.6 | 0 | - | - | 0 |
| contractor | 130 | 1173 | 2 ±2 | 0 ±0 | 8 ±3 | 1 ±2 | 18 ±11 | 38 ±14 | 16 ±6 | 17 ±9 | 15 | 3.8/8.8/19.8 | 1.85 (119 of 130) | 0.80 | 12.31 | 5.9 | claw 36, ghost 32, rifle 24, pistol 11, deploy_dent 5, deploy_ohm 5, gatling 4, burn 3, flamethrower 1, ohm_bolt 1 | 5.0 | 124 | 10 | 35 | 8 |
| sentry_turret | 32 | 724 | 0 ±0 | 12 ±5 | 8 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 2 ±5 | 78 ±13 | 0 | 1.3/12.3/21.8 | 11.57 (26 of 32) | 1.06 | 61.46 | 19.6 | claw 11, gatling 4, deploy_ohm 3, rocket_launcher 2, deploy_kerf 1, ghost 1 | 1.0 | 0 | - | - | 0 |
| robot_gunner | 28 | 426 | 0 ±0 | 22 ±3 | 8 ±5 | 0 ±0 | 0 ±0 | 27 ±10 | 13 ±8 | 31 ±7 | 9 | 5.3/11.3/18.3 | 2.60 (20 of 28) | 0.59 | 10.49 | 12.7 | gatling 7, deploy_kerf 5, claw 5, rocket_launcher 5, deploy_ohm 2, flamethrower 1, pistol 1, ohm_bolt 1 | 6.6 | 11 | 9 | 45 | 4 |
| war_machine | 19 | 409 | 0 ±0 | 36 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 11 ±4 | 7 ±3 | 45 ±4 | 0 | 1.3/4.3/14.3 | 3.75 (19 of 19) | 0.40 | 222.58 | 24.1 | claw 6, ghost 2 | 1.2 | 0 | - | - | 0 |
| robot_thug | 32 | 382 | 0 ±0 | 14 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 67 ±9 | 10 ±6 | 8 ±8 | 11 | 1.8/5.8/20.8 | 7.12 (24 of 32) | 0.15 | 7.55 | 10.9 | claw 13, ghost 9, gatling 2, ohm_bolt 2, deploy_dent 1, burn 1, deploy_kerf 1, pistol 1 | 1.6 | 0 | - | - | 0 |
| shield_robot | 4 | 109 | 0 ±0 | 4 ±3 | 1 ±1 | 0 ±0 | 0 ±0 | 49 ±20 | 11 ±15 | 35 ±11 | 12 | 2.3/4.8/17.3 | 16.78 (3 of 4) | 0.06 | 22.81 | 15.6 | gatling 1 | 7.6 | 0 | - | - | 0 |

Unattributed damage to Rivet (no foe kind could be named): 16.

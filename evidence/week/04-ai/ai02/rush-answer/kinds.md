# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=C:/Users/kazda/kiro/gtai-wt/wk-04-ai/evidence/week/04-ai/ai02/rush-answer --seeds=20 --waves=6 --game-flag=--foe-close=answer,--bot-style=rush` at rev `live tree`, 2026-12-01T23:33:38.414Z to 2026-12-01T23:42:02.163Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=6.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 20. Waves reached (seeds reaching wave n): 1: 20, 2: 20, 3: 20, 4: 19, 5: 17, 6: 8.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 | rush n | answered % | free kill % | back near % |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 668 | 5207 | 7 ±1 | 3 ±0 | 10 ±2 | 0 ±0 | 0 ±0 | 45 ±5 | 29 ±4 | 5 ±2 | 9 | 3.8/8.8/18.3 | 1.65 (636 of 668) | 0.56 | 10.81 | 7.2 | claw 438, pistol 166, ghost 35, rifle 13, deploy_dent 9, deploy_ohm 2, machine_pistol 1, burn 1 | 1.2 | 592 | 37 | 37 | 6 |
| riot_cop | 128 | 1051 | 0 ±0 | 13 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 63 ±12 | 21 ±12 | 2 ±2 | 12 | 1.3/4.3/18.8 | 5.00 (88 of 128) | 0.22 | 12.29 | 5.5 | claw 61, ghost 26, pistol 8, rifle 8, deploy_dent 7, burn 3, machine_pistol 1, deploy_ohm 1 | 1.4 | 0 | - | - | 0 |
| rocket_trooper | 98 | 1000 | 0 ±0 | 26 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 22 ±11 | 33 ±8 | 19 ±6 | 14 | 5.8/10.3/18.3 | 2.32 (69 of 98) | 0.20 | 15.85 | 8.1 | claw 53, ghost 21, pistol 10, rifle 3, machine_pistol 3, flamethrower 1, burn 1, deploy_dent 1 | 1.4 | 0 | - | - | 0 |
| contractor | 106 | 951 | 2 ±3 | 4 ±1 | 8 ±2 | 0 ±0 | 23 ±15 | 31 ±13 | 14 ±5 | 18 ±6 | 16 | 3.3/8.3/17.3 | 1.48 (102 of 106) | 0.89 | 18.20 | 6.8 | claw 46, rifle 19, ghost 18, pistol 9, deploy_dent 2, machine_pistol 2, deploy_ohm 1 | 1.5 | 113 | 32 | 23 | 7 |
| swat | 114 | 838 | 0 ±1 | 3 ±1 | 8 ±2 | 0 ±0 | 14 ±6 | 24 ±10 | 24 ±7 | 27 ±8 | 7 | 4.3/9.8/19.3 | 1.32 (98 of 114) | 0.86 | 16.91 | 5.3 | claw 48, ghost 27, rifle 18, pistol 10, deploy_dent 6, machine_pistol 1 | 3.0 | 93 | 39 | 31 | 5 |
| war_machine | 17 | 290 | 0 ±0 | 36 ±3 | 1 ±0 | 0 ±0 | 0 ±0 | 11 ±9 | 9 ±4 | 44 ±8 | 0 | 0.8/3.8/14.3 | 3.73 (17 of 17) | 0.41 | 256.83 | 21.4 | claw 6, ghost 2 | 1.0 | 0 | - | - | 0 |
| sentry_turret | 12 | 194 | 0 ±0 | 13 ±6 | 9 ±6 | 0 ±0 | 0 ±0 | 2 ±6 | 7 ±9 | 70 ±13 | 2 | 1.3/7.3/22.3 | 9.97 (12 of 12) | 1.14 | 88.87 | 15.3 | claw 9, pistol 1, turret_gun 1 | 1.1 | 0 | - | - | 0 |
| robot_gunner | 12 | 189 | 0 ±0 | 22 ±3 | 9 ±3 | 0 ±0 | 0 ±0 | 15 ±7 | 16 ±5 | 37 ±7 | 11 | 3.3/8.8/14.8 | 2.82 (12 of 12) | 0.84 | 10.27 | 15.8 | claw 8, pistol 2, ghost 1, rocket_launcher 1 | 1.3 | 20 | 5 | 45 | 5 |
| robot_thug | 15 | 163 | 0 ±0 | 13 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 70 ±10 | 12 ±10 | 4 ±7 | 10 | 1.8/5.8/16.3 | 6.10 (13 of 15) | 0.15 | 10.58 | 9.6 | claw 8, ghost 5, deploy_dent 1, rocket_launcher 1 | 1.2 | 0 | - | - | 0 |

Unattributed damage to Rivet (no foe kind could be named): 4.078.

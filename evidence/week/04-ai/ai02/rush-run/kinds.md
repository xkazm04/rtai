# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=C:/Users/kazda/kiro/gtai-wt/wk-04-ai/evidence/week/04-ai/ai02/rush-run --seeds=20 --waves=6 --game-flag=--foe-close=run,--bot-style=rush` at rev `live tree`, 2026-12-01T23:26:28.131Z to 2026-12-01T23:33:38.330Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=6.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 20. Waves reached (seeds reaching wave n): 1: 20, 2: 20, 3: 20, 4: 19, 5: 17, 6: 9.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 | rush n | answered % | free kill % | back near % |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 666 | 5202 | 8 ±2 | 0 ±0 | 11 ±2 | 0 ±0 | 0 ±0 | 46 ±4 | 32 ±3 | 3 ±1 | 9 | 3.8/8.8/18.3 | 1.63 (599 of 666) | 0.49 | 7.72 | 7.2 | claw 423, pistol 174, ghost 36, rifle 16, deploy_dent 7, machine_pistol 3, deploy_kerf 1, burn 1, rocket_launcher 1 | 1.2 | 618 | 5 | 58 | 8 |
| riot_cop | 131 | 1077 | 0 ±0 | 13 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 63 ±14 | 21 ±12 | 3 ±2 | 11 | 1.3/4.3/18.8 | 5.02 (83 of 131) | 0.22 | 10.98 | 5.8 | claw 70, ghost 29, deploy_dent 6, pistol 6, rifle 3, machine_pistol 2, burn 2 | 1.3 | 0 | - | - | 0 |
| contractor | 109 | 1016 | 3 ±3 | 1 ±0 | 9 ±2 | 0 ±0 | 22 ±12 | 31 ±13 | 17 ±7 | 17 ±8 | 16 | 3.8/8.3/17.3 | 1.58 (102 of 109) | 0.89 | 14.88 | 7.4 | claw 52, ghost 23, rifle 17, pistol 4, machine_pistol 3, deploy_dent 1 | 1.5 | 116 | 12 | 42 | 8 |
| swat | 117 | 881 | 0 ±1 | 0 ±0 | 8 ±2 | 0 ±0 | 14 ±9 | 26 ±14 | 24 ±11 | 27 ±11 | 8 | 4.3/9.8/18.8 | 1.03 (92 of 117) | 0.79 | 12.18 | 5.4 | claw 51, ghost 28, rifle 15, pistol 12, deploy_dent 4, machine_pistol 2 | 2.1 | 97 | 7 | 49 | 8 |
| rocket_trooper | 100 | 864 | 0 ±0 | 25 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 24 ±12 | 33 ±12 | 18 ±6 | 14 | 5.3/9.8/18.3 | 2.37 (71 of 100) | 0.19 | 22.60 | 6.8 | claw 50, ghost 19, pistol 11, rifle 6, deploy_dent 5, machine_pistol 4, burn 1 | 1.5 | 0 | - | - | 0 |
| war_machine | 17 | 311 | 0 ±0 | 36 ±3 | 1 ±0 | 0 ±0 | 0 ±0 | 11 ±7 | 8 ±5 | 44 ±8 | 0 | 0.8/3.8/14.3 | 3.73 (17 of 17) | 0.41 | 232.17 | 22.5 | claw 4, ghost 3, deploy_kerf 1, pistol 1 | 1.4 | 0 | - | - | 0 |
| sentry_turret | 13 | 221 | 0 ±0 | 10 ±6 | 8 ±5 | 0 ±0 | 0 ±0 | 1 ±3 | 4 ±12 | 77 ±11 | 1 | 1.3/7.3/22.8 | 13.43 (10 of 13) | 1.00 | 67.09 | 15.3 | claw 5, rocket_launcher 2, deploy_ohm 1, dent_jab 1, burn 1 | 1.1 | 0 | - | - | 0 |
| robot_gunner | 15 | 185 | 0 ±0 | 24 ±12 | 7 ±5 | 0 ±0 | 0 ±0 | 22 ±15 | 18 ±16 | 30 ±8 | 12 | 3.3/10.8/17.3 | 5.10 (12 of 15) | 0.59 | 4.59 | 13.0 | claw 8, deploy_ohm 2, pistol 2, rocket_launcher 2, ghost 1 | 1.4 | 12 | 0 | 50 | 6 |
| robot_thug | 14 | 126 | 0 ±0 | 16 ±8 | 0 ±0 | 0 ±0 | 0 ±0 | 63 ±8 | 14 ±9 | 6 ±6 | 8 | 1.3/4.3/16.8 | 3.97 (12 of 14) | 0.21 | 17.12 | 9.0 | claw 12, deploy_ohm 1, ghost 1 | 1.3 | 0 | - | - | 0 |

Unattributed damage to Rivet (no foe kind could be named): 0.

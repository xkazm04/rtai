# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --from=evidence/n33/foes/item1/sig_charge/none --out=evidence/n33/foes/item1/sig_charge/none` at rev `live tree`, 2026-11-27T13:56:27.929Z to 2026-11-27T13:56:27.929Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 10, 6: 5, 7: 5, 8: 5, 9: 4, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 368 | 3325 | 12 ±2 | 0 ±0 | 8 ±2 | 1 ±2 | 0 ±0 | 46 ±6 | 30 ±5 | 3 ±1 | 8 | 4.3/8.8/19.3 | 2.32 (304 of 368) | 0.38 | 6.32 | 8.4 | claw 194, pistol 106, ghost 46, rifle 10, deploy_ohm 6, rocket_launcher 2 | 1.4 |
| contractor | 92 | 798 | 4 ±2 | 0 ±0 | 6 ±2 | 2 ±6 | 0 ±0 | 51 ±9 | 33 ±9 | 4 ±3 | 12 | 4.3/9.3/18.8 | 2.23 (74 of 92) | 0.60 | 11.13 | 7.1 | ghost 30, claw 28, rifle 18, pistol 7, deploy_ohm 3, rocket_launcher 2 | 6.3 |
| swat | 82 | 768 | 1 ±2 | 0 ±0 | 7 ±2 | 2 ±3 | 0 ±1 | 45 ±9 | 38 ±8 | 7 ±5 | 11 | 4.8/10.3/19.3 | 2.10 (68 of 82) | 0.67 | 10.65 | 9.3 | ghost 26, claw 25, pistol 15, rifle 11, deploy_ohm 2, rocket_launcher 2 | 6.2 |
| rocket_trooper | 84 | 687 | 0 ±0 | 24 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 25 ±13 | 30 ±5 | 21 ±6 | 11 | 5.8/10.3/19.8 | 2.20 (60 of 84) | 0.20 | 32.00 | 7.3 | claw 31, ghost 24, pistol 17, rifle 4, rocket_launcher 3, gloria 2, deploy_ohm 2 | 7.7 |
| riot_cop | 94 | 601 | 0 ±0 | 11 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 83 ±6 | 4 ±2 | 2 ±1 | 4 | 1.3/6.3/20.3 | 5.03 (51 of 94) | 0.18 | 7.26 | 5.3 | claw 41, ghost 26, pistol 14, rifle 7, rocket_launcher 2, gloria 1, deploy_ohm 1, gatling 1 | 1.5 |
| sentry_turret | 21 | 330 | 0 ±0 | 33 ±11 | 10 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±1 | 57 ±15 | 0 | 1.3/16.3/22.3 | 8.27 (15 of 21) | 1.14 | 49.84 | 16.8 | claw 13, pistol 2, deploy_kerf 2, deploy_ohm 1, gatling 1 | 1.1 |
| robot_gunner | 28 | 323 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 56 ±14 | 30 ±11 | 13 ±9 | 10 | 5.8/10.8/20.8 | 3.32 (24 of 28) | 0.23 | 8.72 | 9.3 | pistol 7, ghost 5, claw 3, gloria 3, deploy_kerf 2, rocket_launcher 2, rifle 1, deploy_ohm 1 | 6.5 |
| war_machine | 12 | 231 | 0 ±0 | 36 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 11 ±3 | 9 ±4 | 43 ±5 | 0 | 0.8/4.3/12.8 | 3.65 (12 of 12) | 0.41 | 200.58 | 18.5 | claw 5, ghost 1 | 1.0 |
| robot_thug | 23 | 192 | 0 ±0 | 13 ±8 | 0 ±0 | 0 ±0 | 0 ±0 | 77 ±11 | 7 ±2 | 2 ±3 | 4 | 1.8/6.3/20.3 | 5.72 (16 of 23) | 0.15 | 15.76 | 8.3 | ghost 8, pistol 8, claw 4, gloria 2, deploy_ohm 1 | 1.8 |
| shield_robot | 6 | 116 | 0 ±0 | 14 ±10 | 5 ±4 | 0 ±0 | 0 ±0 | 57 ±7 | 2 ±2 | 22 ±10 | 1 | 1.3/5.3/16.3 | 6.28 (4 of 6) | 0.16 | 95.98 | 15.0 | ghost 1, claw 1, rocket_launcher 1 | 6.1 |

Unattributed damage to Rivet (no foe kind could be named): 2.885.

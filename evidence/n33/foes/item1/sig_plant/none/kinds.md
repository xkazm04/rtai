# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --waves=10 --seeds=6 --game-flag=--foe-sig=none --out=evidence/n33/foes/item1/sig_plant/none` at rev `live tree`, 2026-11-27T13:30:16.832Z to 2026-11-27T13:44:55.216Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 6. Waves reached (seeds reaching wave n): 1: 6, 2: 6, 3: 6, 4: 6, 5: 6, 6: 3, 7: 3, 8: 3, 9: 3, 10: 1.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 223 | 2012 | 12 ±2 | 0 ±0 | 9 ±1 | 1 ±2 | 0 ±0 | 46 ±6 | 29 ±5 | 3 ±1 | 8 | 4.3/8.8/18.8 | 2.13 (192 of 223) | 0.41 | 5.74 | 8.4 | claw 107, pistol 74, ghost 32, rifle 3, deploy_ohm 3 | 1.9 |
| rocket_trooper | 54 | 424 | 0 ±0 | 24 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 27 ±15 | 30 ±7 | 19 ±5 | 12 | 5.8/10.8/19.3 | 2.32 (41 of 54) | 0.20 | 39.07 | 7.1 | ghost 15, claw 15, pistol 15, rifle 3, deploy_ohm 3, gloria 2 | 8.1 |
| contractor | 53 | 417 | 3 ±3 | 0 ±0 | 5 ±1 | 3 ±8 | 0 ±0 | 56 ±9 | 29 ±9 | 3 ±2 | 12 | 3.8/9.3/20.3 | 2.22 (40 of 53) | 0.53 | 7.83 | 6.7 | ghost 21, claw 13, rifle 8, pistol 6, deploy_ohm 3 | 7.3 |
| swat | 44 | 379 | 0 ±0 | 0 ±0 | 6 ±2 | 2 ±4 | 1 ±1 | 46 ±10 | 38 ±10 | 6 ±6 | 8 | 4.3/10.3/19.3 | 2.15 (37 of 44) | 0.58 | 8.45 | 7.8 | ghost 15, pistol 11, claw 10, deploy_ohm 4, rifle 3 | 5.6 |
| riot_cop | 56 | 317 | 0 ±0 | 10 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 84 ±8 | 4 ±2 | 2 ±0 | 4 | 1.8/6.8/20.8 | 4.68 (25 of 56) | 0.16 | 7.40 | 5.0 | claw 19, ghost 17, pistol 12, rifle 4, deploy_ohm 2, gloria 1 | 1.6 |
| robot_gunner | 20 | 239 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 52 ±15 | 30 ±8 | 17 ±8 | 10 | 5.8/10.8/20.8 | 4.03 (16 of 20) | 0.20 | 5.23 | 10.3 | pistol 7, ghost 5, gloria 3, claw 2, deploy_kerf 1 | 6.5 |
| sentry_turret | 14 | 182 | 0 ±0 | 33 ±13 | 9 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 58 ±20 | 0 | 1.3/14.3/22.8 | 5.65 (8 of 14) | 1.08 | 60.83 | 13.4 | claw 8, pistol 3, deploy_kerf 2 | 1.1 |
| robot_thug | 17 | 125 | 0 ±0 | 13 ±11 | 0 ±0 | 0 ±0 | 0 ±0 | 79 ±12 | 7 ±2 | 1 ±0 | 5 | 1.8/5.8/20.3 | 4.98 (9 of 17) | 0.14 | 10.35 | 7.2 | pistol 7, ghost 4, deploy_kerf 3, gloria 2, claw 1 | 2.5 |
| war_machine | 7 | 113 | 0 ±0 | 36 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 12 ±4 | 9 ±5 | 42 ±6 | 0 | 1.3/4.3/14.3 | 3.73 (7 of 7) | 0.40 | 274.11 | 18.4 | claw 3 | 1.0 |
| shield_robot | 3 | 61 | 0 ±0 | 22 ±8 | 7 ±3 | 0 ±0 | 0 ±0 | 54 ±9 | 2 ±3 | 14 ±3 | 2 | 1.3/2.8/15.3 | 6.28 (3 of 3) | 0.26 | 154.10 | - | - | - |

Unattributed damage to Rivet (no foe kind could be named): 0.

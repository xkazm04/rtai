# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --waves=10 --seeds=6 --game-flag=--foe-sig=robot_gunner --out=evidence/n33/foes/item1/sig_plant/on` at rev `live tree`, 2026-11-27T14:07:08.336Z to 2026-11-27T14:10:16.825Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 6. Waves reached (seeds reaching wave n): 1: 6, 2: 6, 3: 6, 4: 6, 5: 6, 6: 3, 7: 3, 8: 3, 9: 3, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 223 | 2039 | 12 ±2 | 0 ±0 | 9 ±2 | 2 ±3 | 0 ±0 | 46 ±6 | 28 ±6 | 3 ±1 | 8 | 4.3/8.8/18.8 | 2.25 (189 of 223) | 0.40 | 5.60 | 8.4 | claw 108, pistol 76, ghost 29, deploy_ohm 5, rifle 3 | 1.8 |
| contractor | 54 | 484 | 4 ±3 | 0 ±0 | 6 ±1 | 4 ±5 | 0 ±0 | 53 ±10 | 30 ±10 | 4 ±2 | 13 | 4.3/9.3/20.3 | 2.85 (44 of 54) | 0.55 | 8.22 | 7.4 | ghost 21, claw 12, pistol 10, rifle 6, deploy_ohm 2, gloria 1 | 6.1 |
| rocket_trooper | 55 | 463 | 0 ±0 | 24 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 25 ±14 | 31 ±8 | 19 ±4 | 13 | 5.8/10.8/19.8 | 2.55 (44 of 55) | 0.21 | 27.91 | 7.7 | ghost 16, pistol 16, claw 13, gloria 3, rifle 3, deploy_ohm 2, turret_gun 1 | 8.5 |
| swat | 45 | 420 | 0 ±0 | 0 ±0 | 6 ±1 | 3 ±6 | 1 ±1 | 45 ±9 | 38 ±10 | 8 ±6 | 9 | 4.3/10.3/19.8 | 1.78 (36 of 45) | 0.58 | 8.49 | 7.8 | pistol 16, ghost 14, claw 10, rifle 2, deploy_ohm 2, deploy_kerf 1 | 6.2 |
| riot_cop | 56 | 340 | 0 ±0 | 11 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 84 ±7 | 4 ±2 | 1 ±0 | 3 | 1.8/6.3/20.8 | 5.03 (27 of 56) | 0.17 | 6.61 | 5.0 | ghost 19, claw 17, pistol 14, rifle 3, gloria 1, deploy_ohm 1 | 1.7 |
| robot_gunner | 20 | 223 | 0 ±0 | 14 ±2 | 5 ±1 | 0 ±0 | 0 ±0 | 57 ±14 | 17 ±7 | 6 ±7 | 10 | 4.3/10.8/22.8 | 4.75 (14 of 20) | 0.41 | 2.24 | 11.6 | ghost 7, pistol 5, claw 3, gloria 2, deploy_ohm 1, turret_gun 1, deploy_kerf 1 | 3.4 |
| sentry_turret | 14 | 208 | 0 ±0 | 36 ±10 | 11 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±0 | 52 ±14 | 0 | 1.3/12.3/23.8 | 9.40 (9 of 14) | 1.35 | 78.42 | 15.9 | claw 9, pistol 3, deploy_kerf 2 | 1.2 |
| robot_thug | 18 | 144 | 0 ±0 | 14 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 78 ±9 | 6 ±5 | 1 ±1 | 6 | 1.8/5.3/20.8 | 4.63 (14 of 18) | 0.15 | 10.53 | 7.3 | pistol 9, ghost 4, claw 3, gloria 2 | 2.7 |
| war_machine | 8 | 131 | 0 ±0 | 37 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 12 ±4 | 9 ±5 | 42 ±6 | 0 | 1.3/4.3/15.3 | 3.73 (8 of 8) | 0.41 | 245.95 | 15.6 | claw 4 | 1.0 |
| shield_robot | 4 | 55 | 0 ±0 | 11 ±8 | 3 ±3 | 0 ±0 | 0 ±0 | 69 ±5 | 1 ±1 | 16 ±7 | 1 | 1.3/4.3/18.3 | 3.58 (2 of 4) | 0.13 | 51.16 | 5.5 | pistol 2 | 1.7 |

Unattributed damage to Rivet (no foe kind could be named): 0.

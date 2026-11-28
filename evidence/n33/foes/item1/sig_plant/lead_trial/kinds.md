# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --waves=10 --seeds=6 --game-flag=--foe-sig=robot_gunner --out=evidence/n33/foes/item1/sig_plant/on` at rev `live tree`, 2026-11-27T14:11:06.538Z to 2026-11-27T14:13:51.367Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 6. Waves reached (seeds reaching wave n): 1: 6, 2: 6, 3: 6, 4: 6, 5: 6, 6: 3, 7: 3, 8: 3, 9: 3, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 223 | 2030 | 12 ±2 | 0 ±0 | 9 ±1 | 2 ±3 | 0 ±0 | 45 ±6 | 29 ±6 | 3 ±1 | 8 | 4.3/8.8/18.8 | 2.18 (192 of 223) | 0.40 | 5.43 | 8.4 | claw 107, pistol 76, ghost 31, rifle 3, deploy_ohm 2, ohm_bolt 2 | 2.2 |
| contractor | 54 | 450 | 2 ±2 | 0 ±0 | 5 ±2 | 4 ±7 | 0 ±0 | 55 ±8 | 30 ±9 | 4 ±2 | 12 | 4.3/9.3/20.3 | 2.98 (43 of 54) | 0.47 | 7.35 | 7.1 | ghost 18, claw 12, rifle 7, pistol 7, deploy_ohm 5, gloria 2, gatling 1 | 7.5 |
| rocket_trooper | 55 | 437 | 0 ±0 | 25 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 26 ±11 | 28 ±8 | 21 ±4 | 12 | 6.3/11.3/20.8 | 2.58 (44 of 55) | 0.21 | 34.30 | 6.5 | pistol 16, ghost 14, claw 12, rifle 5, gloria 5, deploy_ohm 1 | 8.5 |
| swat | 45 | 401 | 0 ±0 | 0 ±0 | 6 ±2 | 3 ±6 | 1 ±1 | 44 ±8 | 39 ±9 | 7 ±6 | 8 | 4.3/10.3/19.8 | 2.32 (37 of 45) | 0.62 | 9.00 | 7.8 | ghost 15, claw 11, pistol 10, deploy_ohm 4, rifle 3, gatling 1 | 5.6 |
| riot_cop | 56 | 313 | 0 ±0 | 11 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 83 ±7 | 4 ±1 | 2 ±0 | 4 | 1.8/6.8/20.8 | 5.03 (24 of 56) | 0.16 | 7.37 | 4.3 | claw 17, ghost 16, pistol 15, rifle 3, deploy_ohm 3, gatling 1 | 1.8 |
| robot_gunner | 20 | 255 | 0 ±0 | 19 ±1 | 7 ±2 | 0 ±0 | 0 ±0 | 40 ±12 | 13 ±6 | 21 ±4 | 11 | 5.8/11.8/21.3 | 4.48 (16 of 20) | 0.64 | 6.72 | 12.2 | pistol 8, claw 6, ghost 4, gloria 1, deploy_kerf 1 | 6.6 |
| sentry_turret | 14 | 227 | 0 ±0 | 28 ±14 | 8 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±2 | 63 ±19 | 0 | 1.3/17.3/21.8 | 7.63 (9 of 14) | 1.03 | 52.33 | 15.9 | claw 7, pistol 3, deploy_kerf 2, gatling 1 | 1.1 |
| robot_thug | 18 | 139 | 0 ±0 | 13 ±8 | 0 ±0 | 0 ±0 | 0 ±0 | 78 ±15 | 6 ±7 | 3 ±2 | 3 | 1.8/6.8/20.8 | 5.92 (13 of 18) | 0.15 | 11.34 | 8.2 | pistol 7, claw 5, ghost 3, gloria 1, deploy_ohm 1 | 1.8 |
| war_machine | 8 | 134 | 0 ±0 | 35 ±3 | 1 ±0 | 0 ±0 | 0 ±0 | 15 ±10 | 8 ±5 | 41 ±7 | 0 | 1.3/4.3/15.3 | 3.60 (8 of 8) | 0.39 | 203.31 | 18.4 | claw 3, ohm_bolt 1 | 1.0 |
| shield_robot | 4 | 111 | 0 ±0 | 10 ±7 | 3 ±3 | 0 ±0 | 0 ±0 | 51 ±26 | 0 ±0 | 36 ±35 | 0 | 0.8/2.8/13.3 | 9.92 (4 of 4) | 0.10 | 68.30 | 51.3 | deploy_ohm 1 | 1.2 |

Unattributed damage to Rivet (no foe kind could be named): 0.

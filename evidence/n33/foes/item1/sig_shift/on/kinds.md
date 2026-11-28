# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_shift/on --seeds=10 --waves=10 --game-flag=--foe-sig=contractor --tracks-seeds=1-10` at rev `live tree`, 2026-11-27T22:20:15.884Z to 2026-11-27T22:28:54.712Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 10. Waves reached (seeds reaching wave n): 1: 10, 2: 10, 3: 10, 4: 10, 5: 10, 6: 6, 7: 6, 8: 5, 9: 4, 10: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 367 | 3206 | 12 ±3 | 0 ±0 | 8 ±2 | 1 ±1 | 0 ±0 | 46 ±5 | 29 ±4 | 3 ±1 | 8 | 4.3/8.8/19.3 | 2.25 (302 of 367) | 0.36 | 5.76 | 8.1 | claw 197, pistol 113, ghost 40, rifle 5, deploy_ohm 4, rocket_launcher 2, gloria 1 | 1.4 |
| contractor | 98 | 827 | 5 ±4 | 0 ±0 | 7 ±2 | 3 ±4 | 16 ±8 | 36 ±16 | 16 ±6 | 18 ±7 | 13 | 4.3/9.8/19.3 | 2.23 (79 of 98) | 0.67 | 10.90 | 7.6 | claw 33, ghost 23, rifle 19, deploy_ohm 8, pistol 7, gloria 2, rocket_launcher 2, gatling 1 | 4.7 |
| rocket_trooper | 88 | 741 | 0 ±0 | 25 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 23 ±10 | 30 ±8 | 22 ±5 | 12 | 5.8/11.8/19.8 | 2.53 (64 of 88) | 0.21 | 43.61 | 7.1 | claw 33, ghost 24, pistol 18, gloria 3, rifle 3, rocket_launcher 3, deploy_ohm 1 | 6.5 |
| swat | 80 | 694 | 1 ±2 | 0 ±0 | 7 ±1 | 2 ±4 | 0 ±0 | 47 ±9 | 38 ±8 | 5 ±3 | 10 | 5.3/10.8/19.8 | 1.78 (65 of 80) | 0.66 | 9.93 | 7.1 | ghost 22, claw 21, rifle 17, pistol 14, deploy_ohm 3, rocket_launcher 1 | 5.7 |
| riot_cop | 91 | 618 | 0 ±0 | 9 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 85 ±6 | 4 ±2 | 2 ±1 | 4 | 1.8/6.8/20.3 | 5.12 (48 of 91) | 0.15 | 6.29 | 5.2 | claw 40, ghost 31, pistol 11, rifle 8, rocket_launcher 1 | 1.5 |
| sentry_turret | 27 | 370 | 0 ±0 | 31 ±9 | 9 ±7 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 59 ±17 | 0 | 1.3/15.3/22.8 | 7.35 (15 of 27) | 1.06 | 62.79 | 13.9 | claw 16, deploy_kerf 2, gatling 2, pistol 1, ghost 1 | 1.0 |
| robot_gunner | 33 | 332 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 61 ±13 | 32 ±14 | 6 ±4 | 13 | 3.3/10.8/19.8 | 2.28 (30 of 33) | 0.21 | 13.87 | 10.4 | claw 10, ghost 6, pistol 6, deploy_kerf 3, gloria 2, rifle 1, deploy_dent 1, deploy_ohm 1, rocket_launcher 1 | 4.1 |
| war_machine | 12 | 230 | 0 ±0 | 37 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 10 ±3 | 7 ±3 | 45 ±4 | 0 | 0.8/4.3/14.3 | 3.75 (12 of 12) | 0.41 | 206.46 | 20.0 | claw 5, pistol 1, ghost 1, deploy_ohm 1 | 0.9 |
| robot_thug | 27 | 210 | 0 ±0 | 14 ±8 | 0 ±0 | 0 ±0 | 0 ±0 | 76 ±15 | 8 ±7 | 2 ±2 | 3 | 1.3/6.3/19.8 | 6.57 (21 of 27) | 0.16 | 6.79 | 8.4 | claw 10, pistol 5, ghost 5, deploy_kerf 3, rocket_launcher 2, gloria 1, deploy_ohm 1 | 1.7 |
| shield_robot | 7 | 102 | 0 ±0 | 9 ±7 | 3 ±2 | 0 ±0 | 0 ±0 | 60 ±7 | 2 ±2 | 25 ±6 | 1 | 1.3/6.8/18.8 | 8.97 (4 of 7) | 0.12 | 92.97 | 13.1 | rocket_launcher 2, gatling 1 | 5.7 |

Unattributed damage to Rivet (no foe kind could be named): 4.08.

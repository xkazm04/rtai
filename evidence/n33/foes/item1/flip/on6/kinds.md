# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=C:\Users\kazda\kiro\gtai-wt\n23-prologue\evidence\n33\foes\item1\flip\on6 --seeds=20 --waves=10` at rev `7b9285e7f37b6155dab7ded65bb0a60daf0e985b`, 2026-11-28T03:57:33.732Z to 2026-11-28T04:02:53.791Z; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=10.

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Private Git index exported under build/. Verified project/, tools/ and versions.toml against the switch commit after all runs.

Runs: 20. Waves reached (seeds reaching wave n): 1: 20, 2: 20, 3: 20, 4: 20, 5: 20, 6: 12, 7: 12, 8: 11, 9: 7, 10: 5.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 730 | 6585 | 12 ±2 | 0 ±0 | 8 ±1 | 1 ±2 | 0 ±0 | 46 ±4 | 29 ±3 | 3 ±1 | 9 | 4.3/8.8/18.8 | 2.27 (607 of 730) | 0.37 | 5.81 | 8.0 | claw 410, pistol 199, ghost 60, deploy_dent 17, rifle 11, deploy_ohm 11, machine_pistol 9, burn 3, flamethrower 3, gloria 1, rocket_launcher 1, gatling 1, ohm_bolt 1 | 1.4 |
| rocket_trooper | 162 | 1748 | 0 ±0 | 25 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 23 ±9 | 28 ±10 | 24 ±8 | 13 | 5.8/11.3/18.8 | 2.48 (123 of 162) | 0.21 | 21.01 | 8.9 | claw 69, ghost 28, pistol 23, deploy_ohm 9, rifle 6, machine_pistol 5, burn 4, deploy_dent 4, gloria 3, rocket_launcher 2, gatling 1, flamethrower 1 | 5.2 |
| swat | 173 | 1613 | 2 ±3 | 0 ±0 | 6 ±1 | 3 ±5 | 10 ±6 | 31 ±12 | 25 ±10 | 23 ±10 | 7 | 4.3/9.8/19.3 | 1.78 (138 of 173) | 0.59 | 9.07 | 7.5 | claw 64, ghost 38, rifle 23, pistol 20, burn 6, deploy_dent 4, machine_pistol 4, deploy_ohm 4, gatling 2, flamethrower 1, ohm_bolt 1 | 4.3 |
| contractor | 172 | 1581 | 3 ±4 | 0 ±0 | 6 ±2 | 8 ±11 | 13 ±10 | 34 ±11 | 17 ±5 | 19 ±8 | 12 | 3.8/9.3/19.3 | 2.43 (147 of 172) | 0.62 | 9.98 | 8.6 | claw 49, ghost 41, rifle 25, pistol 16, deploy_ohm 9, deploy_dent 7, machine_pistol 3, gloria 3, flamethrower 2, burn 2, turret_gun 2, gatling 1, rocket_launcher 1 | 4.3 |
| riot_cop | 188 | 1285 | 0 ±0 | 10 ±4 | 0 ±0 | 0 ±0 | 0 ±0 | 72 ±8 | 16 ±7 | 2 ±1 | 9 | 1.3/6.3/20.8 | 5.57 (101 of 188) | 0.17 | 10.53 | 5.8 | claw 68, ghost 47, pistol 21, rifle 16, deploy_dent 15, deploy_ohm 11, machine_pistol 3, burn 3, gatling 1, dent_jab 1 | 1.8 |
| sentry_turret | 62 | 1049 | 0 ±0 | 39 ±9 | 12 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 48 ±12 | 0 | 1.3/11.3/21.3 | 6.07 (53 of 62) | 1.48 | 53.91 | 15.2 | claw 38, machine_pistol 3, ghost 3, deploy_dent 2, pistol 2, rocket_launcher 2, deploy_kerf 2, gatling 1, deploy_ohm 1 | 1.1 |
| robot_thug | 70 | 773 | 0 ±0 | 17 ±7 | 0 ±0 | 0 ±0 | 0 ±0 | 67 ±9 | 12 ±5 | 4 ±4 | 14 | 1.8/4.3/17.3 | 5.53 (56 of 70) | 0.18 | 11.07 | 9.4 | claw 26, ghost 10, pistol 8, machine_pistol 4, burn 3, gloria 3, deploy_kerf 2, rifle 2, gatling 2, deploy_ohm 2, flamethrower 1, rocket_launcher 1, turret_gun 1 | 1.6 |
| robot_gunner | 64 | 745 | 0 ±0 | 22 ±3 | 8 ±3 | 0 ±0 | 0 ±0 | 26 ±7 | 12 ±4 | 33 ±5 | 10 | 4.8/11.3/18.8 | 3.08 (46 of 64) | 0.69 | 8.11 | 10.0 | ghost 14, deploy_kerf 11, pistol 8, claw 7, rocket_launcher 5, burn 4, deploy_dent 4, deploy_ohm 3, gloria 3, machine_pistol 2, ohm_bolt 1 | 7.0 |
| war_machine | 25 | 488 | 0 ±0 | 36 ±2 | 1 ±0 | 0 ±0 | 0 ±0 | 13 ±4 | 7 ±3 | 44 ±4 | 0 | 0.8/4.3/14.3 | 3.75 (25 of 25) | 0.40 | 212.07 | 19.7 | claw 12, ghost 1, machine_pistol 1, deploy_ohm 1 | 1.1 |
| shield_robot | 13 | 181 | 0 ±0 | 7 ±7 | 2 ±2 | 0 ±0 | 0 ±0 | 64 ±18 | 7 ±6 | 19 ±9 | 6 | 1.8/7.3/19.3 | 8.20 (7 of 13) | 0.09 | 58.64 | 18.3 | pistol 4, ghost 1, machine_pistol 1, deploy_ohm 1 | 2.0 |

Unattributed damage to Rivet (no foe kind could be named): 0.

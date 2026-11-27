# Foe kinds: what each kind does (base)

Method: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/base --profiles=average --seeds=5 --seed0=1 --waves=10 --tracks-seeds=1-5` in the live tree at HEAD a0942f1c3 (project/ code identical to e4927ff3c apart from dev/foes_n33; the --rev temp worktree took 10 min to create on the loaded machine), 2026-11-27 11:27 to 11:53 local; aggregated with `--from`. PARTIAL: 3 of the 20 planned seeds (seeds 1-3); the sweep was cut at 11:50 on the director's order (machine heavily loaded, about 140 s a seed). Per-seed sd is over 3 seeds. Parity (seed 1, --rev=e4927ff3c, waves 10): probe and plain gauntlet run results identical (evidence/n33/foes/item1/parity).

Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold (project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell (EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % of the step radial (extra, not a class). Damage to Rivet is each tick's HP drop split over the kinds whose weapon struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon (kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.

Runs: 3. Waves reached (seeds reaching wave n): 1: 3, 2: 3, 3: 3, 4: 3, 5: 3, 6: 2, 7: 2, 8: 2, 9: 2.

Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).

| kind | n | alive s | flee | tell | fire | cover | flank | close | back | hold | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| patrol_cop | 111 | 829 | 13 ±0 | 0 ±0 | 8 ±1 | 2 ±3 | 0 ±0 | 49 ±9 | 25 ±6 | 3 ±1 | 7 | 4.3/9.3/18.3 | 2.00 (93 of 111) | 0.38 | 5.08 | 7.8 | claw 40, pistol 38, ghost 32 | 4.2 |
| rocket_trooper | 31 | 216 | 0 ±0 | 22 ±3 | 0 ±0 | 0 ±0 | 0 ±0 | 34 ±16 | 26 ±8 | 18 ±5 | 13 | 5.8/10.8/19.3 | 2.58 (23 of 31) | 0.20 | 48.64 | 7.1 | ghost 15, pistol 8, claw 6, gloria 2 | 8.6 |
| contractor | 30 | 184 | 0 ±1 | 0 ±0 | 4 ±1 | 7 ±11 | 0 ±0 | 62 ±3 | 22 ±8 | 3 ±2 | 10 | 3.8/11.3/22.3 | 2.98 (19 of 30) | 0.46 | 5.61 | 6.7 | ghost 21, claw 4, pistol 3, rifle 2 | 7.5 |
| robot_gunner | 16 | 181 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 0 ±0 | 55 ±20 | 28 ±9 | 16 ±10 | 9 | 6.3/10.8/20.3 | 4.02 (13 of 16) | 0.22 | 6.91 | 9.3 | ghost 5, pistol 4, gloria 3, claw 2 | 5.3 |
| swat | 22 | 162 | 0 ±0 | 0 ±0 | 5 ±2 | 5 ±6 | 0 ±0 | 48 ±6 | 34 ±7 | 7 ±9 | 7 | 4.8/10.8/19.3 | 1.53 (17 of 22) | 0.51 | 6.88 | 7.5 | ghost 15, pistol 7 | 8.0 |
| riot_cop | 34 | 159 | 0 ±0 | 7 ±5 | 0 ±0 | 0 ±0 | 0 ±0 | 88 ±6 | 3 ±1 | 2 ±0 | 2 | 2.3/8.3/20.8 | 5.03 (10 of 34) | 0.11 | 3.90 | 4.8 | ghost 17, pistol 8, claw 5, rifle 2, gloria 1 | 3.4 |
| sentry_turret | 6 | 93 | 0 ±0 | 25 ±12 | 5 ±6 | 0 ±0 | 0 ±0 | 0 ±0 | 1 ±1 | 69 ±19 | 0 | 1.3/15.8/23.3 | 14.13 (3 of 6) | 0.61 | 10.31 | 16.1 | claw 4, pistol 1 | 1.1 |
| robot_thug | 9 | 62 | 0 ±0 | 14 ±15 | 0 ±0 | 0 ±0 | 0 ±0 | 78 ±17 | 7 ±2 | 1 ±0 | 6 | 1.8/5.8/18.8 | 4.18 (5 of 9) | 0.13 | 10.52 | 7.2 | ghost 4, pistol 2, gloria 2, claw 1 | 2.1 |
| shield_robot | 3 | 61 | 0 ±0 | 22 ±8 | 7 ±3 | 0 ±0 | 0 ±0 | 54 ±9 | 2 ±3 | 14 ±3 | 2 | 1.3/2.8/15.3 | 6.28 (3 of 3) | 0.26 | 154.10 | - | - | - |
| war_machine | 3 | 52 | 0 ±0 | 37 ±1 | 1 ±0 | 0 ±0 | 0 ±0 | 11 ±4 | 6 ±6 | 45 ±6 | 0 | 0.8/3.3/13.3 | 3.73 (3 of 3) | 0.42 | 219.99 | 15.6 | claw 2 | 1.0 |

Unattributed damage to Rivet (no foe kind could be named): 0.

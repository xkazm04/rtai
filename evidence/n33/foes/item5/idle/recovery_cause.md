# Why the ranged cooldown runs long

**The extended recovery is a firing rule.** A patrol cop, SWAT officer or contractor spends its weapon cooldown on ticks when its trigger can run. The idle observer measures elapsed arena ticks since the last round. A foe can spend a second moving or waiting for a firing slot, then pick up the same positive counter when it can shoot again.

## Who writes the counter

The observer snapshots `Fighter.cooldown` before the squad steps. Once the last round falls outside the burst, cooldown and six-tick allowance, a positive pre-step value can be labelled `late_cooldown`. The observer includes gait settling in engaged time. See `project/dev/foes_n33/idle_tally.gd:16`, `project/dev/foes_n33/idle_tally.gd:133`, `project/dev/foes_n33/idle_tally.gd:145` and `project/dev/foes_n31/waiting_engaged.gd:15`.

| Writer | Effect in the opening waves |
|---|---|
| `project/features/combat/fighter.gd:21`, `project/features/combat/combat_arena.gd:79`, `project/features/combat/squad/arena_squad.gd:57` | The field starts at zero. Spawning a guard draws its opening delay, then squad enrollment clamps it. These writes precede the first shot. |
| `project/features/combat/squad/foe_own_gun.gd:41`, `project/features/combat/squad/foe_own_gun.gd:38` | Arming a burst loads the gun's full cooldown. The burst and its gaps run first at line 26. Subsequent eligible trigger calls subtract one tick each. |
| `project/features/combat/squad/foe_sig_shift.gd:62` | A contractor also spends one tick of cooldown during its signature shift. Its ordinary trigger is gated for that step. |
| `project/features/combat/squad/foe_sig_peek.gd:52` | A patrol with its peek signature enabled can spend a cooldown tick while returning to cover. The shipped six-kind signature list excludes patrol cops (`project/data/tables/enemies.json:512`). |
| `project/features/combat/squad/foe_rocket.gd:102`, `project/features/combat/squad/foe_rocket.gd:49` | The rocket trooper loads its cooldown on release and subtracts one on each stepped rocket tick, before checking relocation or firing permission. |

The gauntlet street delegates firing to the squad at `project/features/gauntlet/gauntlet_street.gd:45`. The squad tests token, range, sight, gait and signature before calling the ordinary trigger. A closed gate saves any remaining burst rounds and returns with the cooldown intact. A later eligible tick restores the burst. The SWAT pair code explicitly describes this pause. The separate pit recovery timer belongs to `EnemyAgent`. See `project/features/combat/squad/arena_squad.gd:180`, `project/features/combat/squad/arena_squad.gd:191`, `project/features/combat/squad/foe_sig_pair_gait.gd:107` and `project/features/combat/ai/enemy_brain.gd:188`.

## How many extra ticks

A read-only probe replayed average seed 7, waves 1–4, with the shipped settings at `17cbe4b6b`. Its complete waiting payload matched b51. For each burst with an observed final round and subsequent zero counter, **extra ticks** equal the elapsed ticks between those events minus the observer window, floored at zero. The last column is a separate 20-seed measure of how often this counted as clear, in-range idle. [Archived counts by seed and kind](cause-average.json)

| Kind | Gun cooldown / observer window | Completed intervals over window | Median extra ticks, all completed | Median extra ticks, over-window only | Classified late ticks per enrolled foe, 20 seeds |
|---|---:|---:|---:|---:|---:|
| Patrol cop | 96 / 118 | 5 of 19 | 0 | 104 | 11,632 / 636 = 18.3 |
| SWAT | 108 / 128 | 7 of 15 | 0 | 102 | 2,429 / 102 = 23.8 |
| Contractor | 108 / 128 | 9 of 17 | 31 | 82 | 1,883 / 87 = 21.6 |
| Rocket trooper | 66 / 72 | 0 of 3 | 0 | — | 0 / 85 = 0 |

Wave 3 SWAT officer 29 released its last round on tick 2418 with 108 ticks of cooldown. The counter held for 257 ticks, spent 108, and reached zero on 2783. That is 365 elapsed ticks, **237 beyond its 128-tick window**. Of those, 108 ticks were classified as extended cooldown. Travel, sight and other blockers take precedence in the tally.

The positive counter can coexist with blocked sight. Of seed 7's 1,175 classified late ticks, it decreased on 1,073. The other 102 belonged to patrol cop 39. On each of those ticks the trigger position had a blocked line, while the fighter position sampled after the street's boundary clamp had a clear line. The classifier therefore credited cooldown while the trigger was still blocked. See `project/features/combat/squad/arena_squad.gd:182`, `project/features/gauntlet/gauntlet_street.gd:153` and `project/dev/foes_n33/idle_tally.gd:78`.

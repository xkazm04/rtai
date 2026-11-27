Probe: `project/dev/fight_n33/last_kill_probe.tscn` (headless, bot `average`, seeds 1-10, first 3 wave ends each, the real
`gauntlet.gd` `_physics_process` with manual picks). `needed` = ticks the last kill's death needs: data-table ticks
(hitstop + grind, stand + crumble, track end, cells/loose/whirl/writhe/arc ticks) or the gib pool's own settle
(every piece at rest; run ahead on a copy when the world is frozen). `visible` = cards tick - kill tick.
Standard (no signature row) deaths would count 48 ticks (0.8 s); none was the last kill in these runs.
Needed ticks, 30 wave ends: min 48 / 41, median 62, max 94 (before) / 80 (after, measured in the running sim).
Not counted: smoke residue (smoke_ticks), blood marks, the wall pushes in the run-ahead copy.

# Last kill of a wave before the pick cards (hold 0 ticks)

| seed | wave | kill tick | cards tick | row | weapon | needed | visible | full |
|---|---|---|---|---|---|---|---|---|
| 1 | 1 | 969 | 970 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 1 | 2 | 1819 | 1820 | tonnage_wave | stomp_wave | 65 | 1 | false |
| 1 | 3 | 2330 | 2331 | tonnage_wave | stomp_wave | 61 | 1 | false |
| 2 | 1 | 2001 | 2002 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 2 | 2 | 3188 | 3189 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 2 | 3 | 4640 | 4641 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 3 | 1 | 1214 | 1215 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 3 | 2 | 2436 | 2437 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 3 | 3 | 3484 | 3485 | claw_rake_kill_contractor | claw | 54 | 1 | false |
| 4 | 1 | 964 | 965 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 4 | 2 | 1959 | 1960 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 4 | 3 | 4821 | 4822 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 5 | 1 | 1387 | 1388 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 5 | 2 | 2599 | 2600 | nail_pin | gloria | 80 | 1 | false |
| 5 | 3 | 3452 | 3453 | nail_pin | gloria | 80 | 1 | false |
| 6 | 1 | 1151 | 1152 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 6 | 2 | 2477 | 2478 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 6 | 3 | 4001 | 4002 | claw_rake_kill_contractor | claw | 54 | 1 | false |
| 7 | 1 | 1643 | 1644 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 7 | 2 | 2934 | 2935 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 7 | 3 | 3993 | 3994 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 8 | 1 | 1833 | 1834 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 8 | 2 | 2858 | 2859 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 8 | 3 | 3670 | 3671 | claw_rake_kill_contractor | claw | 54 | 1 | false |
| 9 | 1 | 1311 | 1312 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 9 | 2 | 2645 | 2646 | baton_overload_patrol_cop | electro_baton | 48 | 1 | false |
| 9 | 3 | 5041 | 5042 | hand_cannon_blowback | hand_cannon | 94 | 1 | false |
| 10 | 1 | 1044 | 1045 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 10 | 2 | 2019 | 2020 | claw_rake_kill_patrol_cop | claw | 62 | 1 | false |
| 10 | 3 | 3279 | 3280 | claw_rake_kill_contractor | claw | 54 | 1 | false |

fully visible: 0/30 wave ends; 0/10 seeds with every wave end visible

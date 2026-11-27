# enemy melee vs a sidestep: before

Real CombatArena + ArenaSquad (FoeAttacks.swing), bare map, 60 Hz, Rivet straight on at the swing start distance. From the tell start he waits 0..telegraph ticks (step 3), then sidesteps at 3 / 5 / 6.75 m/s, or walks at the foe at 3 m/s, or stands. Unfair = a sidestep hit with his whole body (radius 0.6 m) outside the drawn sector (full angle = drawn arc, radius reach_m) at the strike tick.

| foe | weapon | drawn arc deg | trials | hits | sidestep trials | sidestep hits | unfair hits | straight-on/standing trials | straight-on/standing hits | max sidestep hit angle deg |
|---|---|---|---|---|---|---|---|---|---|---|
| riot_cop | baton | 124 | 60 | 38 | 36 | 14 | 0 | 24 | 24 | 28 |
| robot_thug | claw | 70 | 85 | 51 | 51 | 17 | 0 | 34 | 34 | 27 |

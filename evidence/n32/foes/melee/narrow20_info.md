# enemy melee vs a sidestep: narrow20_info

Real CombatArena + ArenaSquad (FoeAttacks.swing), bare map, 60 Hz, Rivet straight on at the swing start distance. From the tell start he waits 0..telegraph ticks (step 3), then sidesteps at 3 / 5 / 6.75 m/s, or walks at the foe at 3 m/s, or stands. Unfair = a sidestep hit with his whole body (radius 0.6 m) outside the drawn sector (full angle = drawn arc, radius reach_m) at the strike tick.

| foe | weapon | drawn arc deg | trials | hits | sidestep trials | sidestep hits | unfair hits | straight-on/standing trials | straight-on/standing hits | max sidestep hit angle deg |
|---|---|---|---|---|---|---|---|---|---|---|
| riot_cop | baton | 20 | 60 | 34 | 36 | 10 | 0 | 24 | 24 | 20.6 |
| robot_thug | claw | 20 | 85 | 47 | 51 | 13 | 0 | 34 | 34 | 20.7 |

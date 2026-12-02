# enemy melee vs a sidestep: cb-base

Real CombatArena + ArenaSquad (FoeAttacks.swing), bare map, 60 Hz, Rivet straight on at the swing start distance. From the tell start he waits 0..telegraph ticks (step 3), then sidesteps at 3 / 5 / 6.75 m/s, or walks at the foe at 3 m/s, or stands. Unfair = a sidestep hit with his whole body (radius 0.6 m) outside the drawn weapon (a capsule along the aim to reach_m, that half-width) at the strike tick.

| foe | weapon | half-width m | trials | hits | sidestep trials | sidestep hits | unfair hits | straight-on/standing trials | straight-on/standing hits | max sidestep hit angle deg |
|---|---|---|---|---|---|---|---|---|---|---|
| riot_cop | baton | 0.1 | 60 | 33 | 36 | 9 | 0 | 24 | 24 | 18 |
| robot_thug | claw | 0.25 | 85 | 47 | 51 | 13 | 0 | 34 | 34 | 18.6 |
| shield_robot | shove | 0 | 85 | 0 | 51 | 0 | 0 | 34 | 0 | 0 |
| appliance_warden | shove | 0 | 60 | 33 | 36 | 9 | 5 | 24 | 24 | 13.9 |

Per delay (ticks after the tell start) x mode and speed: H hit, . miss.

| riot_cop (tell 33) | 0 | 3 | 6 | 9 | 12 | 15 | 18 | 21 | 24 | 27 | 30 | 33 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| side 3 | . | . | . | . | . | . | . | . | H | H | H | H |
| side 5 | . | . | . | . | . | . | . | . | . | H | H | H |
| side 6.75 | . | . | . | . | . | . | . | . | . | . | H | H |
| straight_on 0 | H | H | H | H | H | H | H | H | H | H | H | H |
| straight_on 3 | H | H | H | H | H | H | H | H | H | H | H | H |

| robot_thug (tell 48) | 0 | 3 | 6 | 9 | 12 | 15 | 18 | 21 | 24 | 27 | 30 | 33 | 36 | 39 | 42 | 45 | 48 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| side 3 | . | . | . | . | . | . | . | . | . | . | . | H | H | H | H | H | H |
| side 5 | . | . | . | . | . | . | . | . | . | . | . | . | . | H | H | H | H |
| side 6.75 | . | . | . | . | . | . | . | . | . | . | . | . | . | . | H | H | H |
| straight_on 0 | H | H | H | H | H | H | H | H | H | H | H | H | H | H | H | H | H |
| straight_on 3 | H | H | H | H | H | H | H | H | H | H | H | H | H | H | H | H | H |

| shield_robot (tell 48) | 0 | 3 | 6 | 9 | 12 | 15 | 18 | 21 | 24 | 27 | 30 | 33 | 36 | 39 | 42 | 45 | 48 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| side 3 | . | . | . | . | . | . | . | . | . | . | . | . | . | . | . | . | . |
| side 5 | . | . | . | . | . | . | . | . | . | . | . | . | . | . | . | . | . |
| side 6.75 | . | . | . | . | . | . | . | . | . | . | . | . | . | . | . | . | . |
| straight_on 0 | . | . | . | . | . | . | . | . | . | . | . | . | . | . | . | . | . |
| straight_on 3 | . | . | . | . | . | . | . | . | . | . | . | . | . | . | . | . | . |

| appliance_warden (tell 33) | 0 | 3 | 6 | 9 | 12 | 15 | 18 | 21 | 24 | 27 | 30 | 33 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| side 3 | . | . | . | . | . | . | . | . | H | H | H | H |
| side 5 | . | . | . | . | . | . | . | . | . | H | H | H |
| side 6.75 | . | . | . | . | . | . | . | . | . | . | H | H |
| straight_on 0 | H | H | H | H | H | H | H | H | H | H | H | H |
| straight_on 3 | H | H | H | H | H | H | H | H | H | H | H | H |

# Hand-cannon kill at 64 px/m

The muzzle flash catches each target standing. By +6 all five are down, and each slides along the street in the same fallen drawing through +15, +30 and +50. The riot cop's shield and the rocket trooper's launcher are visible beside them.

Seed 1, tilt 70 degrees, one primary press per strip. The five PNGs in this directory are the fixed cells. The matching files under `before/` came from a temporary checkout of `20e25eb70ee354155d4a695b6c2109ab42e232e8` with the matrix pinned to that revision. The upper strips show wounds at +0, +2, +6, +12 and +24. The lower strips show kills at +0, +6, +15, +30 and +50. The lethal crop follows the visible bounds at native resolution so the longer lying cards fit.

| Human | Wound travel at +24 (m) | Kill travel at +50 (m) | Kill travel cosine | All pieces settled (ticks) |
|---|---:|---:|---:|---:|
| Patrol cop | 0.342 | 4.906 | 0.9997 | 102 |
| Riot cop | 0.342 | 4.906 | 0.9997 | 102 |
| SWAT | 0.342 | 4.906 | 0.9997 | 102 |
| Contractor | 0.342 | 4.906 | 0.9997 | 102 |
| Rocket trooper | 0.342 | 4.906 | 0.9997 | 102 |

Travel is measured in the street plane from the pre-contact position. For a survivor it includes the rig's reaction carry. For a blowback kill it uses the simulated body piece. The cap is excluded from travel and included in the all-pieces-rest check. The shipped knockdown's full authored travel is 0.90 m. Each kill exceeds even that full distance by +50.

# Melee reaction matrix at 64 px/m

Capture revision `12ee8085f`, tilt 70°, 64 px/m. All 50 cells were read against the 03s rubric, scoring the victim in each strip. The recorded combat fields match 03n on all 50 pairs of takes. The five melee weapons each faced all ten kinds. The 90 ranged cells retain their 03n scores. An upper strip marked “first contact kills” shows the execution itself.

## Ground travel and claw kills

The horizontal position below is the centroid of the blue riot helmet, measured in native pixels from the left of each column in the upper strip. The same eight-connected colour mask was applied to both revisions. Its largest component was the helmet in each measured frame (RGB thresholds B > R + 14, G > R + 5, B > G + 3, B < 165 and R > 20).

| Cell | 03n Δx, +0 to +12 | 03v x at +0 | 03v x at +12 | 03v Δx |
|---|---:|---:|---:|---:|
| Katana / riot cop | +2.2 px | 204.2 px | 244.5 px | **+40.2 px** |
| Claw / riot cop | +4.9 px | 144.8 px | 187.7 px | **+42.9 px** |

The katana clears the 25 px bar at 64 px/m. Both frontal blocks show a slide and partial recovery with the shield still raised. The claw has no distinct contact spark on the slab. Its rear kill keeps the complete prone cop, thrown shield and contact pool visible together at +30 and +50. The contractor and SWAT kills keep the whole body, dropped gear and pool in those columns as well.

The baton produces an oversized shutdown drawing on the light robots and primed turret/shield kills. The drawn bounds keep the wreck in the picture at native size. The distorted chassis still counts against those death scores.

## Changed cells (23 of 50 reviewed)

- katana/riot_cop h r d 2 0 3 -> 2 2 3: The white puff meets the slab and the helmet slides 40 px right by +12.
- katana/robot_thug h r d 2 1 2 -> 2 2 2: The same claw and shoulder move right before the pose switches to a crouch.
- katana/robot_gunner h r d 2 1 2 -> 2 2 2: The head and gun travel right together before the stance changes.
- katana/sentry_turret h r d 2 1 2 -> 1 2 2: The slash hangs above the dome. The whole bolted base slides right against the ground.
- katana/shield_robot h r d 2 1 2 -> 2 2 2: The plate and both boots move right together before the guard lowers its stance.
- katana/war_machine h r d 2 1 2 -> 2 2 2: Both feet slide across the fixed ground mark before the walker lifts one foot.
- claw/riot_cop h r d 1 0 2 -> 1 2 3: The shield bearer slides 43 px. Three rake bars precede the fallen body, plate and pool.
- claw/swat h r d 3 2 2 -> 3 2 3: Rake marks, the bloody throw and the prone landing stay visible alongside the pool.
- claw/contractor h r d 3 2 2 -> 3 2 3: The rake crosses the vest, the body pitches forward, and the pool remains beside it.
- claw/rocket_trooper h r d 3 2 2 -> 3 2 3: The rake catches the torso. The launcher tumbles clear and the body lands in the pool.
- claw/sentry_turret h r d 2 1 2 -> 2 2 2: The entire mounting plate slides right while the white rake marks fade from the dome.
- chainsaw/patrol_cop h r d 2 1 2 -> 1 1 2: The first star hangs in the gap before the cop is pulled toward it.
- chainsaw/riot_cop h r d 2 1 2 -> 1 1 1: The star sits ahead of the slab. By +50 chunks fly but the torso remains upright.
- chainsaw/swat h r d 2 1 2 -> 1 1 1: The star sits left of the rifle. The saw throws chunks while the officer stays upright.
- chainsaw/contractor h r d 2 1 2 -> 1 1 1: The star floats in front of the hands. The grinder sprays, but the standing body never settles.
- chainsaw/rocket_trooper h r d 2 1 2 -> 1 1 1: The first star sits at the muzzle, away from the body. The cut still holds at +50.
- electro_baton/contractor h r d 3 2 2 -> 3 2 3: A fading arc follows the contractor into a backward fall. The blackened body lies flat at +50.
- electro_baton/rocket_trooper h r d 3 2 2 -> 3 1 2: The bolt writhes across the launcher and chest while the trooper holds the same firing stance.
- plasma_sword/robot_thug h r d 2 1 2 -> 2 2 2: The upper arm and head slide right of their contact position before the crouch.
- plasma_sword/robot_gunner h r d 2 1 2 -> 2 2 2: The gunner slides right with the orange slash still crossing its chest, then steps.
- plasma_sword/sentry_turret h r d 1 1 2 -> 1 2 2: The orange bars hover above the dome, but the whole base moves right across the floor.
- plasma_sword/shield_robot h r d 2 1 2 -> 2 2 2: The bright plate and his feet slide right together before he drops into the guarded pose.
- plasma_sword/war_machine h r d 2 1 2 -> 2 2 2: Both heavy feet shift right across the ground mark before the walking pose takes over.

## Means on the 0–3 rubric

Each mean uses the scored axes in its row. The five unscored ranged death entries are excluded. The arrows compare 03n with 03v.

| Scope | Overall | Hit | Reaction | Death |
|---|---:|---:|---:|---:|
| Full matrix (140) | 1.70 → 1.72 | 1.87 → 1.83 | 1.16 → 1.26 | 2.07 → 2.08 |
| Recaptured melee (50) | 1.83 → 1.89 | 2.20 → 2.08 | 1.20 → 1.48 | 2.10 → 2.12 |
| patrol_cop | 1.78 → 1.76 | 1.79 → 1.71 | 1.36 → 1.36 | 2.23 → 2.23 |
| riot_cop | 1.71 → 1.78 | 2.07 → 2.00 | 0.79 → 1.07 | 2.31 → 2.31 |
| swat | 1.80 → 1.78 | 1.79 → 1.71 | 1.36 → 1.36 | 2.31 → 2.31 |
| robot_thug | 1.64 → 1.69 | 1.86 → 1.86 | 1.14 → 1.29 | 1.93 → 1.93 |
| robot_gunner | 1.64 → 1.69 | 1.86 → 1.86 | 1.14 → 1.29 | 1.93 → 1.93 |
| contractor | 1.76 → 1.76 | 1.79 → 1.71 | 1.36 → 1.36 | 2.15 → 2.23 |
| rocket_trooper | 1.68 → 1.63 | 1.64 → 1.57 | 1.36 → 1.29 | 2.08 → 2.08 |
| sentry_turret | 1.60 → 1.64 | 1.93 → 1.86 | 0.93 → 1.14 | 1.93 → 1.93 |
| shield_robot | 1.69 → 1.74 | 2.00 → 2.00 | 1.14 → 1.29 | 1.93 → 1.93 |
| war_machine | 1.69 → 1.74 | 2.00 → 2.00 | 1.07 → 1.21 | 2.00 → 2.00 |

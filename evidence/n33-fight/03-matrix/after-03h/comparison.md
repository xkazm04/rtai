# Gauntlet reaction comparison

**FAIL** on the first-contact bar. The before matrix had 43 qualifying cells. The after matrix has 7, including **7 outside the bolted sentry turret exemption**.

Both captures used seed 1, a 70° tilt, and 64 px/m. The before capture measured `e4927ff3cdab12744925e073416e83847d61bc0f`. The after capture measured `f34c15916da6abd7a55906eddf2add98261765b4` on `n33-fight`. All 140 after cells were recaptured. All 420 director scores are blank. [Before data](../before/cells.json) · [After data](cells.json) · [Scorecard](../scores_after-03h.json)

The melee panels follow the drawn victim with Rivet behind it. The robot thug’s head and feet stay in frame through contact, and the shield robot and its fallen shield fit at native scale. The chainsaw/thug and katana/shield lethal panels expand from 192 px to 232 and 360 px wide respectively. [Chainsaw against robot thug](cells/chainsaw_robot_thug.png) · [Katana against shield robot](cells/katana_shield_robot.png)

## Measured changes

- Measurable knockback rose from 45 to 99 of 140 first contacts. Knockback changed in 54 cells and stagger duration in 54.
- The assault rifle dealt damage in all ten cells and produced zero knockback and zero stagger ticks in all ten. All five machines showed metal spray. The riot cop showed metal spray in the before capture only, which brings that cell into the after list.
- On the measured branch, commit `5f238ac3a` records a machine-pistol movie. The picked-up assault rifle fires a built-in round. Its hit goes directly to arena damage, bypassing the weapon-spec path that applies shove. [03f take](../after-03f/light_guns_take.json) · [Rifle firing](../../../../project/features/combat/combat_arena.gd) · [Projectile dispatch](../../../../project/features/combat/arena_projectiles.gd) · [Shove on impact](../../../../project/features/combat/weapons/fight_areas.gd)
- Block status changed in 0 cells, lethal death style in 0, and settling time in 0.

## Cells with no measured first-contact response

A cell qualifies when its hit take has less than 0.000001 m of knockback, zero stagger ticks, no block, and no observed metal spray. The rule includes first-contact kills. Flame panic is measured separately.

- `electro_baton` × `robot_thug` (immediate shutdown kill, outside the exemption).
- `electro_baton` × `robot_gunner` (immediate shutdown kill, outside the exemption).
- `assault-rifle` × `patrol_cop` (survived first contact, outside the exemption).
- `assault-rifle` × `riot_cop` (survived first contact, outside the exemption).
- `assault-rifle` × `swat` (survived first contact, outside the exemption).
- `assault-rifle` × `contractor` (survived first contact, outside the exemption).
- `assault-rifle` × `rocket_trooper` (survived first contact, outside the exemption).

## Per-cell measurements

Each entry reads before → after. Knockback, stagger, and block come from the first-contact take. Death style and settle time come from the lethal take. A null settle time means the pieces had yet to settle at the observation limit. Knockback is shown to six significant digits.

| Weapon | Enemy | Knockback (m) | Stagger (ticks) | Blocked | Death style | Settle (ticks) |
|---|---|---:|---:|---|---|---:|
| `claw` | `patrol_cop` | 0.390497 → 0.390497 | 0 → 0 | no → no | rake → rake | 61 → 61 |
| `claw` | `riot_cop` | 0.390497 → 0.390497 | 0 → 0 | yes → yes | rake → rake | 50 → 50 |
| `claw` | `swat` | 0.390497 → 0.390497 | 0 → 0 | no → no | rake → rake | 44 → 44 |
| `claw` | `robot_thug` | 0.390497 → 0.390497 | 0 → 0 | no → no | generic → generic | 13 → 13 |
| `claw` | `robot_gunner` | 0.390497 → 0.390497 | 0 → 0 | no → no | generic → generic | 13 → 13 |
| `claw` | `contractor` | 0.390497 → 0.390497 | 0 → 0 | no → no | rake → rake | 53 → 53 |
| `claw` | `rocket_trooper` | 0.390497 → 0.390497 | 0 → 0 | no → no | rake → rake | 72 → 72 |
| `claw` | `sentry_turret` | 0.390497 → 0.390497 | 0 → 0 | no → no | generic → generic | 13 → 13 |
| `claw` | `shield_robot` | 0.390497 → 0.390497 | 0 → 0 | yes → yes | generic → generic | 13 → 13 |
| `claw` | `war_machine` | 0.390497 → 0.390497 | 0 → 0 | no → no | generic → generic | 13 → 13 |
| `chainsaw` | `patrol_cop` | 1.7111 → 1.7111 | 15 → 15 | no → no | split → split | 136 → 136 |
| `chainsaw` | `riot_cop` | 1.7111 → 1.7111 | 15 → 15 | no → no | split → split | 155 → 155 |
| `chainsaw` | `swat` | 1.7111 → 1.7111 | 15 → 15 | no → no | split → split | 144 → 144 |
| `chainsaw` | `robot_thug` | 1.7111 → 1.7111 | 15 → 15 | no → no | generic → generic | 6 → 6 |
| `chainsaw` | `robot_gunner` | 1.7111 → 1.7111 | 15 → 15 | no → no | generic → generic | 6 → 6 |
| `chainsaw` | `contractor` | 1.7111 → 1.7111 | 15 → 15 | no → no | split → split | 154 → 154 |
| `chainsaw` | `rocket_trooper` | 1.7111 → 1.7111 | 15 → 15 | no → no | split → split | 145 → 145 |
| `chainsaw` | `sentry_turret` | 0.111109 → 0.111109 | 36 → 36 | no → no | generic → generic | 6 → 6 |
| `chainsaw` | `shield_robot` | 0.111109 → 0.111109 | 36 → 36 | yes → yes | generic → generic | 6 → 6 |
| `chainsaw` | `war_machine` | 0.111109 → 0.111109 | 36 → 36 | no → no | generic → generic | 6 → 6 |
| `electro_baton` | `patrol_cop` | 0.290497 → 0.290497 | 0 → 0 | no → no | cook → cook | 33 → 33 |
| `electro_baton` | `riot_cop` | 0.290497 → 0.290497 | 0 → 0 | no → no | cook → cook | 30 → 30 |
| `electro_baton` | `swat` | 0.290497 → 0.290497 | 0 → 0 | no → no | cook → cook | 29 → 29 |
| `electro_baton` | `robot_thug` | 0 → 0 | 0 → 0 | no → no | shutdown → shutdown | 12 → 12 |
| `electro_baton` | `robot_gunner` | 0 → 0 | 0 → 0 | no → no | shutdown → shutdown | 12 → 12 |
| `electro_baton` | `contractor` | 0.290497 → 0.290497 | 0 → 0 | no → no | cook → cook | 37 → 37 |
| `electro_baton` | `rocket_trooper` | 0.290497 → 0.290497 | 0 → 0 | no → no | cook → cook | 32 → 32 |
| `electro_baton` | `sentry_turret` | 0 → 0 | 149 → 149 | no → no | shutdown → shutdown | 12 → 12 |
| `electro_baton` | `shield_robot` | 0 → 0 | 149 → 149 | no → no | shutdown → shutdown | 12 → 12 |
| `electro_baton` | `war_machine` | 0 → 0 | 29 → 29 | no → no | generic → generic | 0 → 0 |
| `flamethrower` | `patrol_cop` | 0 → 0.199806 | 0 → 6 | no → no | burn → burn | 21 → 21 |
| `flamethrower` | `riot_cop` | 0 → 0.199806 | 0 → 6 | no → no | burn → burn | 21 → 21 |
| `flamethrower` | `swat` | 0 → 0.199806 | 0 → 6 | no → no | burn → burn | 21 → 21 |
| `flamethrower` | `robot_thug` | 0 → 0.129874 | 0 → 6 | no → no | generic → generic | 0 → 0 |
| `flamethrower` | `robot_gunner` | 0 → 0.129874 | 0 → 6 | no → no | generic → generic | 0 → 0 |
| `flamethrower` | `contractor` | 0 → 0.199806 | 0 → 6 | no → no | burn → burn | 21 → 21 |
| `flamethrower` | `rocket_trooper` | 0 → 0.199806 | 0 → 6 | no → no | burn → burn | 21 → 21 |
| `flamethrower` | `sentry_turret` | 0 → 0 | 0 → 0 | no → no | generic → generic | 0 → 0 |
| `flamethrower` | `shield_robot` | 0 → 0.0899125 | 0 → 6 | no → no | generic → generic | 0 → 0 |
| `flamethrower` | `war_machine` | 0 → 0.0479539 | 0 → 7 | no → no | generic → generic | 0 → 0 |
| `gatling` | `patrol_cop` | 0 → 0.186487 | 0 → 6 | no → no | shred → shred | 15 → 15 |
| `gatling` | `riot_cop` | 0 → 0.186487 | 0 → 6 | no → no | shred → shred | 15 → 15 |
| `gatling` | `swat` | 0 → 0.186487 | 0 → 6 | no → no | shred → shred | 15 → 15 |
| `gatling` | `robot_thug` | 0 → 0.121215 | 0 → 6 | no → no | generic → generic | 0 → 0 |
| `gatling` | `robot_gunner` | 0 → 0.121215 | 0 → 6 | no → no | generic → generic | 0 → 0 |
| `gatling` | `contractor` | 0 → 0.186487 | 0 → 6 | no → no | shred → shred | 15 → 15 |
| `gatling` | `rocket_trooper` | 0 → 0.186487 | 0 → 6 | no → no | shred → shred | 15 → 15 |
| `gatling` | `sentry_turret` | 0 → 0 | 0 → 0 | no → no | generic → generic | 0 → 0 |
| `gatling` | `shield_robot` | 0 → 0.0839191 | 0 → 6 | yes → yes | generic → generic | 0 → 0 |
| `gatling` | `war_machine` | 0 → 0.0447562 | 0 → 7 | no → no | generic → generic | 0 → 0 |
| `gloria` | `patrol_cop` | 0 → 0.319689 | 0 → 10 | no → no | pin → pin | 17 → 17 |
| `gloria` | `riot_cop` | 0 → 0.319689 | 0 → 10 | no → no | pin → pin | 17 → 17 |
| `gloria` | `swat` | 0 → 0.319689 | 0 → 10 | no → no | pin → pin | 17 → 17 |
| `gloria` | `robot_thug` | 0 → 0.207798 | 0 → 10 | no → no | generic → generic | 0 → 0 |
| `gloria` | `robot_gunner` | 0 → 0.207798 | 0 → 10 | no → no | generic → generic | 0 → 0 |
| `gloria` | `contractor` | 0 → 0.319689 | 0 → 10 | no → no | pin → pin | 17 → 17 |
| `gloria` | `rocket_trooper` | 0 → 0.319689 | 0 → 10 | no → no | pin → pin | 17 → 17 |
| `gloria` | `sentry_turret` | 0 → 0 | 0 → 0 | no → no | generic → generic | 0 → 0 |
| `gloria` | `shield_robot` | 0 → 0.14386 | 0 → 10 | yes → yes | generic → generic | 0 → 0 |
| `gloria` | `war_machine` | 0 → 0.076725 | 0 → 11 | no → no | generic → generic | 0 → 0 |
| `hand_cannon` | `patrol_cop` | 0 → 0 | 82 → 82 | no → no | blowback → blowback | 102 → 102 |
| `hand_cannon` | `riot_cop` | 0 → 0 | 82 → 82 | no → no | blowback → blowback | 102 → 102 |
| `hand_cannon` | `swat` | 0 → 0 | 82 → 82 | no → no | blowback → blowback | 102 → 102 |
| `hand_cannon` | `robot_thug` | 0 → 0 | 82 → 82 | no → no | generic → generic | 0 → 0 |
| `hand_cannon` | `robot_gunner` | 0 → 0 | 82 → 82 | no → no | generic → generic | 0 → 0 |
| `hand_cannon` | `contractor` | 0 → 0 | 82 → 82 | no → no | blowback → blowback | 102 → 102 |
| `hand_cannon` | `rocket_trooper` | 0 → 0 | 82 → 82 | no → no | blowback → blowback | 102 → 102 |
| `hand_cannon` | `sentry_turret` | 0 → 0 | 82 → 82 | no → no | generic → generic | 0 → 0 |
| `hand_cannon` | `shield_robot` | 0 → 0 | 82 → 82 | yes → yes | generic → generic | 0 → 0 |
| `hand_cannon` | `war_machine` | 0 → 0 | 82 → 82 | no → no | generic → generic | 0 → 0 |
| `katana` | `patrol_cop` | 0.390497 → 0.390497 | 0 → 0 | no → no | split → split | 110 → 110 |
| `katana` | `riot_cop` | 2.023 → 2.023 | 0 → 0 | yes → yes | split → split | 103 → 103 |
| `katana` | `swat` | 0.390497 → 0.390497 | 0 → 0 | no → no | split → split | 99 → 99 |
| `katana` | `robot_thug` | 2.023 → 2.023 | 0 → 0 | no → no | generic → generic | 13 → 13 |
| `katana` | `robot_gunner` | 2.023 → 2.023 | 0 → 0 | no → no | generic → generic | 13 → 13 |
| `katana` | `contractor` | 0.390497 → 0.390497 | 0 → 0 | no → no | split → split | 123 → 123 |
| `katana` | `rocket_trooper` | 0.390497 → 0.390497 | 0 → 0 | no → no | split → split | 107 → 107 |
| `katana` | `sentry_turret` | 0.390497 → 0.390497 | 0 → 0 | no → no | generic → generic | 13 → 13 |
| `katana` | `shield_robot` | 0.390497 → 0.390497 | 0 → 0 | yes → yes | generic → generic | 13 → 13 |
| `katana` | `war_machine` | 0.390497 → 0.390497 | 0 → 0 | no → no | generic → generic | 13 → 13 |
| `machine_pistol` | `patrol_cop` | 0 → 0.159845 | 0 → 6 | no → no | stitch → stitch | 16 → 16 |
| `machine_pistol` | `riot_cop` | 0 → 0.159845 | 0 → 6 | no → no | stitch → stitch | 16 → 16 |
| `machine_pistol` | `swat` | 0 → 0.159845 | 0 → 6 | no → no | stitch → stitch | 16 → 16 |
| `machine_pistol` | `robot_thug` | 0 → 0.1039 | 0 → 6 | no → no | generic → generic | 0 → 0 |
| `machine_pistol` | `robot_gunner` | 0 → 0.1039 | 0 → 6 | no → no | generic → generic | 0 → 0 |
| `machine_pistol` | `contractor` | 0 → 0.159845 | 0 → 6 | no → no | stitch → stitch | 16 → 16 |
| `machine_pistol` | `rocket_trooper` | 0 → 0.159845 | 0 → 6 | no → no | stitch → stitch | 16 → 16 |
| `machine_pistol` | `sentry_turret` | 0 → 0 | 0 → 0 | no → no | generic → generic | 0 → 0 |
| `machine_pistol` | `shield_robot` | 0 → 0.0719292 | 0 → 6 | yes → yes | generic → generic | 0 → 0 |
| `machine_pistol` | `war_machine` | 0 → 0.0383624 | 0 → 7 | no → no | generic → generic | 0 → 0 |
| `pistol` | `patrol_cop` | 0 → 0.199806 | 0 → 6 | no → no | snap → snap | 17 → 17 |
| `pistol` | `riot_cop` | 0 → 0.199806 | 0 → 6 | no → no | snap → snap | 17 → 17 |
| `pistol` | `swat` | 0 → 0.199806 | 0 → 6 | no → no | snap → snap | 17 → 17 |
| `pistol` | `robot_thug` | 0 → 0.129875 | 0 → 6 | no → no | generic → generic | 0 → 0 |
| `pistol` | `robot_gunner` | 0 → 0.129875 | 0 → 6 | no → no | generic → generic | 0 → 0 |
| `pistol` | `contractor` | 0 → 0.199806 | 0 → 6 | no → no | snap → snap | 17 → 17 |
| `pistol` | `rocket_trooper` | 0 → 0.199806 | 0 → 6 | no → no | snap → snap | 17 → 17 |
| `pistol` | `sentry_turret` | 0 → 0 | 0 → 0 | no → no | generic → generic | 0 → 0 |
| `pistol` | `shield_robot` | 0 → 0.0899136 | 0 → 6 | yes → yes | generic → generic | 0 → 0 |
| `pistol` | `war_machine` | 0 → 0.0479529 | 0 → 7 | no → no | generic → generic | 0 → 0 |
| `plasma_rifle` | `patrol_cop` | 0 → 0.266408 | 0 → 10 | no → no | hole → hole | 34 → 34 |
| `plasma_rifle` | `riot_cop` | 0 → 0.266408 | 0 → 10 | no → no | hole → hole | 34 → 34 |
| `plasma_rifle` | `swat` | 0 → 0.266408 | 0 → 10 | no → no | hole → hole | 34 → 34 |
| `plasma_rifle` | `robot_thug` | 0 → 0.173166 | 0 → 10 | no → no | generic → generic | 0 → 0 |
| `plasma_rifle` | `robot_gunner` | 0 → 0.173166 | 0 → 10 | no → no | generic → generic | 0 → 0 |
| `plasma_rifle` | `contractor` | 0 → 0.266408 | 0 → 10 | no → no | hole → hole | 34 → 34 |
| `plasma_rifle` | `rocket_trooper` | 0 → 0.266408 | 0 → 10 | no → no | hole → hole | 34 → 34 |
| `plasma_rifle` | `sentry_turret` | 0 → 0 | 0 → 0 | no → no | generic → generic | 0 → 0 |
| `plasma_rifle` | `shield_robot` | 0 → 0.119884 | 0 → 10 | yes → yes | generic → generic | 0 → 0 |
| `plasma_rifle` | `war_machine` | 0 → 0.0639383 | 0 → 11 | no → no | generic → generic | 0 → 0 |
| `plasma_sword` | `patrol_cop` | 0.491091 → 0.491091 | 0 → 0 | no → no | split → split | 110 → 110 |
| `plasma_sword` | `riot_cop` | 0.491091 → 0.491091 | 0 → 0 | no → no | split → split | 103 → 103 |
| `plasma_sword` | `swat` | 0.491091 → 0.491091 | 0 → 0 | no → no | split → split | 99 → 99 |
| `plasma_sword` | `robot_thug` | 0.491091 → 0.491091 | 0 → 0 | no → no | generic → generic | 14 → 14 |
| `plasma_sword` | `robot_gunner` | 0.491091 → 0.491091 | 0 → 0 | no → no | generic → generic | 14 → 14 |
| `plasma_sword` | `contractor` | 0.491091 → 0.491091 | 0 → 0 | no → no | split → split | 123 → 123 |
| `plasma_sword` | `rocket_trooper` | 0.491091 → 0.491091 | 0 → 0 | no → no | split → split | 107 → 107 |
| `plasma_sword` | `sentry_turret` | 0.491091 → 0.491091 | 0 → 0 | no → no | generic → generic | 14 → 14 |
| `plasma_sword` | `shield_robot` | 0.491091 → 0.491091 | 0 → 0 | yes → yes | generic → generic | 14 → 14 |
| `plasma_sword` | `war_machine` | 0.491091 → 0.491091 | 0 → 0 | no → no | generic → generic | 14 → 14 |
| `rocket_launcher` | `patrol_cop` | 0 → 0 | 82 → 82 | no → no | gib → gib | 87 → 87 |
| `rocket_launcher` | `riot_cop` | 0 → 0 | 82 → 82 | no → no | gib → gib | 87 → 87 |
| `rocket_launcher` | `swat` | 0 → 0 | 82 → 82 | no → no | gib → gib | 87 → 87 |
| `rocket_launcher` | `robot_thug` | 0 → 0 | 82 → 82 | no → no | generic → generic | 0 → 0 |
| `rocket_launcher` | `robot_gunner` | 0 → 0 | 82 → 82 | no → no | generic → generic | 0 → 0 |
| `rocket_launcher` | `contractor` | 0 → 0 | 82 → 82 | no → no | gib → gib | 87 → 87 |
| `rocket_launcher` | `rocket_trooper` | 0 → 0 | 82 → 82 | no → no | gib → gib | 87 → 87 |
| `rocket_launcher` | `sentry_turret` | 0 → 0 | 82 → 82 | no → no | generic → generic | 0 → 0 |
| `rocket_launcher` | `shield_robot` | 0 → 0 | 82 → 82 | no → no | generic → generic | 0 → 0 |
| `rocket_launcher` | `war_machine` | 0 → 0 | 82 → 82 | no → no | generic → generic | 0 → 0 |
| `assault-rifle` | `patrol_cop` | 0 → 0 | 0 → 0 | no → no | generic → generic | 0 → 0 |
| `assault-rifle` | `riot_cop` | 0 → 0 | 0 → 0 | no → no | generic → generic | 0 → 0 |
| `assault-rifle` | `swat` | 0 → 0 | 0 → 0 | no → no | generic → generic | 0 → 0 |
| `assault-rifle` | `robot_thug` | 0 → 0 | 0 → 0 | no → no | generic → generic | 0 → 0 |
| `assault-rifle` | `robot_gunner` | 0 → 0 | 0 → 0 | no → no | generic → generic | 0 → 0 |
| `assault-rifle` | `contractor` | 0 → 0 | 0 → 0 | no → no | generic → generic | 0 → 0 |
| `assault-rifle` | `rocket_trooper` | 0 → 0 | 0 → 0 | no → no | generic → generic | 0 → 0 |
| `assault-rifle` | `sentry_turret` | 0 → 0 | 0 → 0 | no → no | generic → generic | 0 → 0 |
| `assault-rifle` | `shield_robot` | 0 → 0 | 0 → 0 | yes → yes | generic → generic | 0 → 0 |
| `assault-rifle` | `war_machine` | 0 → 0 | 0 → 0 | no → no | generic → generic | 0 → 0 |

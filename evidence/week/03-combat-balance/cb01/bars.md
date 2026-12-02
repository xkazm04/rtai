## S2 bars

- PASS robot_thug front pistol kills (2.93 s)
- PASS robot_thug front machine_pistol kills (1.53 s)
- PASS robot_thug front gloria kills (2.97 s)
- PASS robot_gunner front pistol kills (1.73 s)
- PASS robot_gunner front machine_pistol kills (0.93 s)
- PASS robot_gunner front gloria kills (1.77 s)
- PASS sentry_turret front pistol kills (11.12 s)
- PASS sentry_turret front machine_pistol kills (6.53 s)
- PASS sentry_turret front gloria kills (9.77 s)
- PASS shield_robot front pistol kills (10.03 s)
- PASS shield_robot front machine_pistol kills (6.35 s)
- PASS shield_robot front gloria kills (9.37 s)
- PASS war_machine front pistol kills (11.53 s)
- PASS war_machine front machine_pistol kills (6.73 s)
- PASS war_machine front gloria kills (10.17 s)
- PASS robot_thug front pistol 2.93 s <= 12 s
- PASS robot_gunner front pistol 1.73 s <= 12 s
- PASS sentry_turret front pistol 11.12 s <= 12 s
- PASS shield_robot front pistol 10.03 s <= 12 s
- PASS war_machine front pistol 11.53 s <= 12 s
- PASS robot_thug front best type plasma 0.58 s <= worst fire 14.75 / 2.5
- PASS robot_thug rear best type plasma 0.58 s <= worst fire 14.75 / 2.5
- PASS robot_gunner front best type blunt 0.10 s <= worst fire 8.88 / 2.5
- PASS robot_gunner rear best type blunt 0.10 s <= worst fire 8.88 / 2.5
- PASS sentry_turret front best type blast 1.10 s <= worst fire 23.92 / 2.5
- PASS sentry_turret rear best type plasma 0.58 s <= worst fire 26.67 / 2.5
- PASS shield_robot front best type plasma 0.38 s <= worst electric 30.00 / 2.5
- PASS shield_robot rear best type plasma 0.38 s <= worst fire 30.00 / 2.5
- PASS war_machine front best type rend 3.58 s <= worst fire 30.00 / 2.5
- PASS war_machine rear best type plasma 1.48 s <= worst fire 30.00 / 2.5
- PASS shield_robot front counter plasma_sword 0.68 -> 0.68 s (within 10 %)
- PASS shield_robot rear counter plasma_sword 0.68 -> 0.68 s (within 10 %)
- PASS shield_robot front counter ray_gun 0.38 -> 0.38 s (within 10 %)
- PASS shield_robot rear counter ray_gun 0.38 -> 0.38 s (within 10 %)
- PASS shield_robot front counter plasma_rifle 0.58 -> 0.58 s (within 10 %)
- PASS shield_robot rear counter plasma_rifle 0.58 -> 0.58 s (within 10 %)
- PASS war_machine front counter chainsaw 3.58 -> 3.58 s (within 10 %)
- PASS war_machine rear counter chainsaw 2.38 -> 2.38 s (within 10 %)
- PASS sentry_turret front counter chainsaw 1.18 -> 1.18 s (within 10 %)
- PASS sentry_turret rear counter chainsaw 1.18 -> 1.18 s (within 10 %)
- PASS only light guns on armoured robots moved (9 rows moved, 0 others)
- PASS types-off rows identical to the base

## Checks (report only)

- CHECK over sentry_turret pistol flank: rear 6.82 s = 0.61 x front 11.12 s (<= 0.6)
- CHECK over sentry_turret machine_pistol flank: rear 4.73 s = 0.72 x front 6.53 s (<= 0.6)
- CHECK over sentry_turret gloria flank: rear 6.17 s = 0.63 x front 9.77 s (<= 0.6)
- CHECK ok sentry_turret front fastest light machine_pistol 6.53 s = 5.94 x counter mini_nuke 1.10 s (>= 3.0)
- CHECK over shield_robot pistol flank: rear 7.23 s = 0.72 x front 10.03 s (<= 0.6)
- CHECK over shield_robot machine_pistol flank: rear 4.93 s = 0.78 x front 6.35 s (<= 0.6)
- CHECK over shield_robot gloria flank: rear 6.57 s = 0.70 x front 9.37 s (<= 0.6)
- CHECK ok shield_robot front fastest light machine_pistol 6.35 s = 16.58 x counter ray_gun 0.38 s (>= 3.0)
- CHECK over war_machine pistol flank: rear 10.03 s = 0.87 x front 11.53 s (<= 0.6)
- CHECK over war_machine machine_pistol flank: rear 6.23 s = 0.93 x front 6.73 s (<= 0.6)
- CHECK over war_machine gloria flank: rear 9.37 s = 0.92 x front 10.17 s (<= 0.6)
- CHECK over war_machine front fastest light machine_pistol 6.73 s = 1.88 x counter chainsaw 3.58 s (>= 3.0)

## Weapon niches

| robot | face | best | s | runner-up | s |
|---|---|---|---:|---|---:|
| robot_thug | front | ray_gun | 0.58 | plasma_sword | 0.68 |
| robot_thug | rear | ray_gun | 0.58 | plasma_sword | 0.68 |
| robot_gunner | front | hand_cannon | 0.10 | rocket_launcher | 0.38 |
| robot_gunner | rear | hand_cannon | 0.10 | rocket_launcher | 0.38 |
| sentry_turret | front | mini_nuke | 1.10 | chainsaw | 1.18 |
| sentry_turret | rear | ray_gun | 0.58 | plasma_sword | 0.68 |
| shield_robot | front | ray_gun | 0.38 | plasma_rifle | 0.58 |
| shield_robot | rear | ray_gun | 0.38 | plasma_rifle | 0.58 |
| war_machine | front | chainsaw | 3.58 | ray_gun | 4.38 |
| war_machine | rear | ray_gun | 1.48 | plasma_rifle | 1.73 |

- pistol is dominated by machine_pistol on all 10 robot cells
- machine_pistol is dominated by plasma_rifle on all 10 robot cells
- flamethrower is dominated by pistol on all 10 robot cells
- rocket_launcher is dominated by ray_gun on all 10 robot cells
- electro_gun is dominated by pistol on all 10 robot cells
- molotov is dominated by pistol on all 10 robot cells
- gloria is dominated by machine_pistol on all 10 robot cells
- plasma_rifle is dominated by ray_gun on all 10 robot cells
- homing_shard is dominated by plasma_rifle on all 10 robot cells
- gatling is dominated by plasma_rifle on all 10 robot cells
- claw is dominated by plasma_rifle on all 10 robot cells
- electro_baton is dominated by machine_pistol on all 10 robot cells
- katana is dominated by hand_cannon on all 10 robot cells
- plasma_sword is dominated by ray_gun on all 10 robot cells

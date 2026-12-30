# n45 guns-all: report

**Before:** only the pistol had been looked at. With the other weapons his boot slid 36 to 68 cm a step when he walked sideways,
he hopped when a blow or a reload met running legs, and firing the flamethrower at the camera lifted him half his height off the ground.
**Now** (`--guns-all-n45`, off by default, on in `--n45=on`): the boot holds within 0 to 12 cm, a quarter fewer hops in the street
and a sixth fewer at the boss, and he stands on his boots. Six weapons still have no walk or run drawing at the boss camera; that needs pictures.

## Expected, and did it hold
- **Boots and wrong flash points: yes.** Ten flash points were wrong, all of them mended.
- **A missing or doubled hand: not as expected.** No fight showed two weapons at once. The empty hand is a missing drawing (below).
- **Hops: only partly.** The glide covers standing to running, not the change from one drawn pose to the next. The baton at the boss got none better (482 > 495).
- **Same-size's flamethrower blow: no fault.** Its helmet reading of 1.17 was the tanks; checked by eye.

## Earlier work used
gun-steps (planted boots, its finding that diagonals look worse planted), same-size (its size table and measuring scene), the
recoil snap of n33, `RivetHalves` of n43. The launch-flag row `guns_all_n45` did not exist, so I added it.

## Landed
Behind `--guns-all-n45`, drawing only:
1. Planted boots on a sideways walk for the ten other weapons (street), and gatling, katana, plasma rifle (boss).
2. The hop between standing and running legs is paid out over a few ticks (`rivet_glide.gd`).
3. The kick of a shot runs out along the line it was fired on; it used to turn with him.
4. Ten flash points at the drawn muzzle (gatling, plasma rifle, hand cannon, rocket launcher).
5. The flamethrower fired at the camera: he stands on his boots.

Behind `--same-size-n45`, as asked: the four sizes that had come out worse.

No switch (bots and dev scenes): a bot now draws the weapon it was launched with. The arena's weapon wheel stowed it on the first tick, and the
boss bot never drew it again. If it is not in his hand after 90 ticks, one warning line says so.

**Taken back:** sizes read cell by cell by a program (tanks and belt boxes fooled it).

## See it
`node tools/dev/run.mjs arena --windowed -- --position 0,1440 --boss=torque --weapon=flamethrower --boss-cam --n45=on`, stand still and fire toward
the camera; add `--guns-all-n45=off` for the old picture. I have not run this line myself.

## Measured
Boot slip in one step, sideways at 1.8 m/s, left / right, cm (`test_rivet_guns_all`):

| | before | now |
|---|---|---|
| boss: gatling | 67 / 68 | 8.5 / 8.0 |
| boss: katana | 49 / 60 | 0 / 0 |
| boss: plasma rifle | 49 / 56 | 0 / 5.9 |
| street: assault rifle | 46 / 43 | 2.4 / 0.1 |
| street: baton | 38 / 42 | 0 / 0.6 |
| street: chainsaw | 44 / 42 | 0 / 0 |
| street: flamethrower | 42 / 42 | 0 / 0 |
| street: gatling | 38 / 47 | 0 / 0.1 |
| street: hand cannon | 47 / 44 | 0 / 1.2 |
| street: katana | 37 / 50 | 0 / 3.0 |
| street: plasma rifle | 51 / 48 | 9.0 / 3.0 |
| street: plasma sword | 36 / 42 | 0 / 0.8 |
| street: rocket launcher | 45 / 54 | 3.0 / 11.7 |

One 60 s fight a weapon with `--n45=on` (street seed 1, Torque seed 3), counted by `tools/art/rivet_gun_count.py`. "Bare" is ticks of 3600 in
which the drawn figure has no weapon. "Off" is rounds whose flash starts at his body, not at the gun.

| weapon | street hops | boss hops | boss size jumps | boss bare | boss off / rounds |
|---|---|---|---|---|---|
| assault rifle | 47 > 18 | 76 > 69 | 1141 > 1141 | 317 of 470 | 10 > 10 / 149 |
| baton | 15 > 17 | 482 > 495 | 614 > 245 | 14 | - |
| chainsaw | 26 > 24 | 67 > 55 | 867 > 867 | 1060 | - |
| flamethrower | 21 > 19 | 40 > 39 | 454 > 454 | 0 | 34 > 34 / 816 |
| gatling | 20 > 15 | 42 > 31 | 483 > 483 | 0 | 24 > 21 / 644 |
| gloria | 22 > 16 | 44 > 43 | 977 > 977 | 0 | 29 > 29 / 139 |
| hand cannon | 55 > 44 | 63 > 55 | 1130 > 1130 | 1632 | 14 > 14 / 60 |
| katana | 10 > 10 | 167 > 39 | 696 > 234 | 0 | - |
| machine pistol | 38 > 22 | 105 > 85 | 1109 > 1109 | 0 | 86 > 86 / 368 |
| pistol | 29 > 18 | 51 > 43 | 1269 > 1269 | 0 | 26 > 26 / 123 |
| plasma rifle | 46 > 25 | 73 > 50 | 681 > 679 | 0 | 31 > 31 / 253 |
| plasma sword | 12 > 11 | 239 > 212 | 777 > 777 | 599 | - |
| rocket launcher | 44 > 36 | 59 > 59 | 715 > 716 | 2711 | 2 > 1 / 33 |
| **all** | **385 > 275** | **1508 > 1275** | | | |

- The first runs were made before the size table changed. So the size gain of the katana and the baton comes from the mended sizes, not from
  this switch. The filmed katana pair has one size table on both sides: 25 hops in 8 s before, 6 now.
- The boss runs of the hand cannon, assault rifle, pistol, machine pistol, gloria and rocket launcher had the new sizes on both sides, so their size column cannot move.
- The boss bot put the assault rifle away for the gloria at tick 471, so its row counts mostly the gloria.
- Street "off" counts did not change (6 to 18 a weapon). Those left are mostly shots up the screen, where his back hides the gun.
- **Hashes: all 26 fights end on the same state hash before and now.**

Sizes the four had (helmet / height, 1.00 = bare run): hand cannon street shot 0.96/0.84 > 0.99/0.88 (it was 0.91 before same-size; the rest is his crouch);
katana boss blow 1.04/1.11 > 0.99/1.05; baton street blow 1.10/1.02 > 1.02/1.00; gatling street stand 1.05 > 1.03 (it was 1.00), its shot 1.11 > 1.07.

## Checks
- Lint: 23 of 23, on each commit.
- Unit: nine files beside the change (test_crowd_readback with them), 65 of 65.
- Scenarios: gunplay_fight, rivet_katana, moves_replay, 3 of 3. The full suites were not run.
- Debt: the dev scenes' lines accepted with a reason.

## Outside my folders
`project/features/combat/weapons/gunplay_hook.gd` and `project/dev/bosses/boss_blade_bot.gd` (the bot's weapon, asked for in the brief);
`project/data/tables/rivet_soles.json`, `rivet_same_size.json` and three schemas; `project/dev/rivet_motion/` (new `gun_boss`, `gun_street`,
`gun_log`; `size_table.gd` now sets both switches); `tools/art/`.

## Needs a drawing
- Boss camera, no walk (32 pictures) and no run (64 pictures) with the weapon: assault rifle, baton, chainsaw, hand cannon, plasma sword,
  rocket launcher. He walks on the bare-handed drawing there, with the weapon laid over him. **6 x 96 = 576 pictures.** By ticks lost, rocket launcher, hand cannon and chainsaw come first.
- No reload at either camera: flamethrower, rocket launcher (11 pictures a camera, 44 in all).
- Boss camera, flamethrower walk: one step without a readable front boot (1 picture).
- Boss camera: the baton's and the plasma sword's left blow are painted yellower than their other poses (2 pictures).

## Found, not mine
- Rounds leave while no weapon is drawn, mostly in a roll: plasma rifle 25, flamethrower 96 (Torque, seed 3, `gun_boss.tscn`; `rivet_gun_count.py <folder> --where=<weapon>` gives the ticks).

## For the owner
1. Turn `--guns-all-n45` on for good? **I recommend yes**, mainly for the boots and the flamethrower.
2. The boss walk and run for the rocket launcher, hand cannon and chainsaw when there are pictures again? **I recommend those three first**, 288 pictures.

## Still weak
- A player will hardly notice the hops, the kick or most flash points. The boots show only when he walks straight sideways.
- The flamethrower mend is proven by the drawing step's own output and a test. In my counted fights the bots never stood still and fired at the camera, so I have not seen it in play.
- Ten flash points and the four sizes were read by eye. Nobody else has checked them.
- Diagonal walks still slide. The baton at the boss still hops from windup to blow about 100 times a minute each way.
- No frame times were taken.

## Takes
`C:/Users/kazda/kiro/gtai-masters/n45/guns-all/` with `frames.json`: the katana (gained most in a fight) and the plasma rifle for same-size's card, each off and on; the flamethrower
toward the camera; one sheet a weapon in `sheets/`. In the plasma rifle pair the rifle is in his hand in both; at that size the two look nearly alike.

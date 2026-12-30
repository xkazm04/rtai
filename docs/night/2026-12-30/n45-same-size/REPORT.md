# n45 same-size: report

**Before:** Rivet changed size with the weapon and the way he looked. With the plasma sword in the street, turning round made
his helmet a fifth larger; at the boss camera he stood 9 to 18 % taller than he runs, so he grew each time he stopped.
**Now** (`--same-size-n45`, off by default, on in `--n45=on`): standing, his helmet is within 1 % of one size with every weapon
(gatling in the street: 5 %), and at the boss camera he stands 3 to 4 % taller than he runs. His blows and shots are still uneven with some weapons.

## Expected, and did it hold
- **Partly.** The brief supposed the helmet was wrong at the boss camera. Bare-handed and with the pistol it was right (0.99);
  the standing drawing has longer legs. One scale a sheet cannot mend that without shrinking the head. So a standing cell is
  also pressed below the neck; the helmet stays round and the boots stay on the ground.
- **The table decides, but was partly read by eye.** Where tanks, blades or flashes fooled the measuring, I told it the size
  (`tools/art/rivet_same_size.json`).
- **The run after a dodge** now ends when he stops. My first rule also took the run from him when he drove off out of a
  dodge; the second does not.

## Measured
Helmet width / whole height, 1.00 = his bare run at the same camera, median of eight facings. The whole table, with the
narrowest and widest helmet, is `sizes.txt` in the takes folder.

| Boss camera, standing | before | now |
|---|---|---|
| bare hands | 0.99 / 1.09 | 1.00 / 1.04 |
| pistol | 0.99 / 1.09 | 1.00 / 1.04 |
| hand cannon | 1.08 / 1.16 | 1.00 / 1.04 |
| plasma rifle | 1.07 / 1.17 | 1.00 / 1.03 |
| gatling | 1.11 / 1.18 | 1.00 / 1.03 |
| flamethrower | 1.10 / 1.18 | 1.01 / 1.03 |
| rocket launcher | 1.05 / 1.17 | 1.00 / 1.04 |
| plasma sword | 1.01 / 1.13 | 1.00 / 1.03 |

| Street camera | before | now |
|---|---|---|
| plasma sword, standing, narrowest to widest helmet | 0.84 to 1.07 | 0.90 to 1.05 |
| plasma rifle, standing | 1.06 / 1.01 | 1.00 / 0.97 |
| rocket launcher, standing | 0.95 / 1.01 | 1.00 / 1.03 |
| rifle, walking and running (helmet) | 0.93, 0.89 | 0.96, 0.96 |
| rocket launcher, walking and running (helmet) | 0.95, 0.93 | 0.96, 0.96 |
| chainsaw, walking and running (helmet) | 0.91, 0.90 | 0.97, 0.95 |

- **Run drawn while he slows down below 1.5 m/s** (average bot, pistol, 2400 ticks): seed 1 from 4 ticks to 0, seed 2 from 10 to 0.
- **State hash off and on:** equal for seeds 1 and 2 (gauntlet, average bot, pistol, 2400 ticks). Place, pace, aim and gun differ
  on 0 of 4800 ticks. A check with the plasma rifle did not finish: both runs hit my time limit, with no result.
- **Painted neck:** all 229 painted sheets have the cells of their plain ones. The outer edge differs by more than 1 pixel on
  three (Gloria's body sheets, 2 pixels). They take their scale from the plain sheet's row, so he is the same size on or off.
  I compared the sheets and read the code; I did not film the two together.

## The takes
In `gtai-masters/n45/same-size/`: one sheet a camera, and Torque at the boss camera with the boss bot, seed 3, off and on.
- **Pistol:** the change is small. 92 of 600 frames differ, all of it on Rivet; he seldom stands in this fight.
  The clearest moment is tick 344 in `boss_stops_off_on.png`.
- **Bare hands:** meant to show the gatling, then the plasma rifle. The bot held neither: the two pairs were the same file
  byte for byte. I kept one as the bare-handed fight. From tick 419 his steps fall on the other foot; I did not trace why.
- So no film shows the weapons that gain most. The boss camera sheet does.

## Landed
- `rivet_same_size.gd` with its table and schema (one factor a sheet), `rivet_press.gd` (pressing below the neck), and small
  hooks in the `rivet_*` files that place, bob, walk, dodge and fire.
- The muzzle is moved with the pressed gun; a unit test holds it.
- Tools: `tools/art/rivet_same_size.py` makes the table; `project/dev/rivet_motion/size_table.tscn` with
  `tools/art/rivet_size_sheet.py` measures it and draws the sheets.

**Taken back:** pressing the whole figure (the helmet went up to 15 % flat); the full factor on the street walks of the rifle,
rocket launcher and chainsaw (14 to 16 % too tall, so they get part of it); the first dodge rule.

**Earlier work used:** n39 `RivetFit`, n43 `RivetSize` and its helmet measuring, n44 stand, and n45 armed-body, neck-arms and
stop-turn (its counting scene gave the hashes and the dodge ticks).

## See it
`node tools/film/take.mjs arena --out=same.mp4 --unit=tick --from=240 --seconds=10 -- --boss=torque --bot=boss --seed=3 --boss-cam --ppm=48 --weapon=pistol --same-size-n45=on`

## Checks
- **Lint:** the full lint passed in the hook of the first commit, and the hook's lint of the staged files on the second. The debt
  check names one inherited rise (`project/dev/chase_clean`), not mine.
- **Unit:** 35 files beside the change, in two runs on the final code: 187 and 88 tests passed, 0 failed (`test_rivet_same_size` ran in both).
  `test_crowd_readback` is among them. The full suite was not run.
- **Scenarios:** gunplay_fight, rivet_katana and rivet_vault passed. The full suite was not run.

## Written outside my folders
- `launch_flags.json`: my row, which was not there yet.
- `docs/decisions.md`: one line. `tools/debt/accepted.jsonl`: three lines, for `rivet_frames.gd` and `rivet_walk.gd` over the
  soft length (1 and 2 lines of it mine) and the new measuring scene in `project/dev/rivet_motion`.
- The tools, the table, its schema and the unit test named above.

## Found, not mine
- In the Torque arena, `--weapon=gatling` and `--weapon=plasma_rifle` gave the same bare-handed film with `--bot=boss`, without
  a word. Whoever films a boss with a gun should check that he holds it.

## For the owner to decide
**Turn it on?** I recommend yes, after a look at the boss camera sheet. The standing figure is clearly steadier and the fight
is unchanged; the catch is that some blows are still off, as listed below.

## Still weak
- **Blows and shots.** The median helmet is still off with the electro baton (1.10 at both cameras), the flamethrower (1.17 boss,
  1.11 street, where the tanks disturb the reading) and the gatling (1.11 street).
- **Worse than before in the reading:** the hand cannon's street shot is lower (height 0.91 to 0.84), the katana's boss blow taller
  (1.05 to 1.11), the baton's street blow wider (1.06 to 1.10), the gatling's street stand wider (1.00 to 1.05).
- **Not mended:** the plasma rifle's street walk, 1.06 before and now.
- **Single facings** still stray by 5 to 10 %, a few by more; the table above is medians.
- **Left at their old size:** electro gun, molotov, ray gun, homing shard and mini nuke (no fight hands them out), and the vault,
  roll and guard drawings.
- The baton's smear is not moved with the pressed arm.

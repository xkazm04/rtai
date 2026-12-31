# n45 roll-fire: report

**Before:** Rivet came out of a roll and his first shot left while his hands were still empty; the flash stood beside his leg for two frames.
**Now** (`--roll-fire-n45`, off by default, on in `--n45=on`): the gun is up in the tick that shot leaves, and the flash is on it. 0 such rounds with every gun.
**How much one sees:** two frames a roll. At normal speed it is a small thing. Not mended: shots while he gets up after a car has hit him (below).

## Expected, and did it hold
- **"He fires in the roll": no.** He cannot. The owner decided that in night n10 (call r-2, `1fb07bb5a`): a held trigger does nothing in the roll, because no
  gun is drawn there. It stood only in the code and in `test_no_fire_in_roll`; it is now in `docs/decisions.md`.
- **What was seen is the drawing lagging the fight**, at both ends. Coming up: the round leaves in the tick the roll ends, over the last tumbling pose.
  Going down: the flash of the last round was still drawn beside him, and flames in the air jumped, at the boss by up to 1.5 m.
- **What stays in the picture:** flames already out burn on for about half a second while he rolls away under them. They have left the gun; I kept them.

## Earlier work used
Call r-2 (n10), the roll-recovery-gun decision (8 November), the drawn roll of n44, the muzzle points and the finding of guns-all. Its 96 and 25 rounds fit this fault: about one a roll.

## Landed
Behind `--roll-fire-n45`, drawing only (`RollFire`): the shot ends the tumbling pose; no flash from empty hands; a flame in the air keeps the muzzle it left.
No switch: `roll_fire.tscn` (street) and `roll_fire_boss.tscn` (boss), a bot that holds the trigger and rolls every 55 ticks, and a count of every round against the picture.

**Not built:** a gun held in the tumbling hand (no round leaves there, it would only change the roll the owner chose). A trigger that waits until he is up:
not needed after a roll. It would cost at most 3.1 flame rounds, 1.5 machine pistol rounds or 0.8 plasma rounds a roll (25, 75 or 123 table damage).

## See it
The exact films: `node tools/film/take.mjs res://dev/rivet_motion/roll_fire.tscn --out=<file.mp4> --from=45 --seconds=5 -- --rf-out=<file.txt> --rf-guns=machine_pistol --rf-ticks=600 --rf-ppm=110 --roll-fire-n45=on`

## Measured
Street, seed 1, 1500 ticks (25 s), 28 rolls a gun. Rounds that left with no weapon in the picture. A normal start and `--n45=on` gave the same numbers.

| gun | rounds coming out of the roll | empty hands before | now |
|---|---|---|---|
| pistol | 24 | 24 | 0 |
| gloria | 27 | 27 | 0 |
| hand cannon | 24 | 22 | 0 |
| shotgun | 23 | 22 | 0 |
| plasma rifle | 23 | 22 | 0 |
| flamethrower | 88 | 22 | 0 |
| ray gun | 45 | 22 | 0 |
| machine pistol | 42 | 21 | 0 |
| homing shard | 38 | 19 | 0 |
| electro gun | 21 | 12 | 0 |
| rocket launcher | 11 | 7 | 0 |
| mini nuke | 3 | 3 | 0 |
| gatling | 0 (its barrels spin up first) | 0 | 0 |
| molotov | 0 | 0 | 0 |
| the contractors' assault rifle (counted after the merge) | 31 | 11 | 0 |

- In the roll itself: 0 rounds with every gun. The molotov's 20 throws count as "empty" in a swing, before and now: the bottle has just left his hand.
- Torque, seed 3, 2400 ticks: flamethrower 38 > 0, gloria 43 > 0, plasma rifle 38 > 0, machine pistol 35 > 0. The "now" of the plasma rifle and the machine pistol ran with `--n45=on`.
- Ticks with a flash and no gun: flamethrower 64 > 0, machine pistol 42 > 0, assault rifle 29 > 0 (street). Flames off their place at Torque: 118 ticks > 0.
- **Over 25 cm from the drawn muzzle:** 0 where the muzzle is known; there the round is drawn from that point, so this proves little. It is unknown for some
  boss poses seen from behind, see "Found".
- **Other states:** standing up to every blow (street with four guns, Torque with the flamethrower): 0. Vault: he cannot fire. In a car: he cannot fire (`--drive-by` is off). These two I read in the code, I did not run them.
- **Getting up after a car:** 7 knock-downs (put on by the counter, no real car): flamethrower 53 rounds, machine pistol 21, plasma rifle 18, **all from the ground**.
- **Hashes:** 28 of 28 street fights end on the same state hash as before, the rifle's off and on too; Torque's flamethrower and gloria too.

No frame times were taken.

## Checks
- Lint: 24 of 24 at each commit.
- Unit, on top of the merged `int-n45`: 22 files beside the change, `test_crowd_readback` with them, 142 of 142. New: `test_roll_fire`, 6 tests.
- Scenarios, after the merge: 5 of 5 (gunplay_fight, gunplay_fire, moves_replay, quest_collect_call, quest1_keys). Before it, with the first form of the rifle's mend, 16 of 16: gunplay_fight, gunplay_fire, moves_replay, and the thirteen that name a quest or the prologue (quest 1 draws Rivet with the same code).
- Full suites not run. Debt: the dev scene's lines accepted with a reason.

## Outside my folders
`rig_input.gd`, `rivet_muzzle.gd`, `shot_lift.gd`, `weapon_fx_art.gd`, `weapon_art.gd` (a line or two each), the flag's row, `docs/decisions.md`, `tools/debt/accepted.jsonl`.
No quest file: my line in `bare_gun_fx.gd` is taken back, the file is what `int-n45` has. `WeaponArt.muzzle_fx` now names no flash while a roll has his hands, and
the rifle's flash asks there. Its other readers (the shared muzzle flash, the dev reader `move_reading.gd`) ask the same thing: is there a flash now.

## Found, not mine
- Boss camera, Rivet seen from behind: the flamethrower's walk and run have no muzzle point (rows 4 of `rivet_walk_eq_flamethrower` and `rivet_run8_eq_flamethrower`),
  so 60 of 297 rounds start at a guessed spot. Torque, seed 3, `roll_fire_boss.tscn --weapon=flamethrower`; it prints the drawings as `blind`.
- The contractors' assault rifle: the drawn line of 88 of 91 rounds starts over 25 cm beside the muzzle, rolling or not, because it is drawn on the ground and not at the
  height of the gun (street, seed 1). That drawing is in a quest folder (`bare_gun_fx.gd`), so nobody may mend it there in this run.

## For the owner
1. Turn `--roll-fire-n45` on for good? **I recommend yes**: it changes no fight.
2. After a car has knocked him down he can fire for about 0.4 s while drawn lying or kneeling. **I recommend that the trigger waits until he is up**, the same rule as
   in the roll. At most it costs 7.6 flame rounds, 3 machine pistol rounds or 2.6 plasma rounds a knock-down (61, 150 or 386 table damage). The other way, standing up
   at once on the shot, would pop him from lying to standing in one frame.

## Still weak
- The contractors' assault rifle is counted, not filmed.
- The two films show the street only; the bigger jump of the flames at the boss is counted, not filmed.
- In the tick the shot leaves he changes from the bent pose to standing. He did that before too, two frames later.

## Takes
`C:/Users/kazda/kiro/gtai-masters/n45/roll-fire/` with `frames.json`: machine pistol and flamethrower, off and on, seed 1, one camera; a sheet of each, frame by frame.

# n45 no-boards: report

Worked 23:51 on 30 December to 00:59 on 31 December 2026. Switch `--no-boards-n45`, off by default. Only drawings change.

## Now against before
1. Before, a shot officer ended stretched stiff, legs together, up to twice as long as he stood. Now he lies curled, or chest down with a leg bent.
2. Before, a man killed by the plasma rifle in survival, or by Ohm's shock anywhere, never fell: his standing picture was tipped and stretched, the
   plasma's with a big hole through it. Now he falls, and the plasma's burn mark lies on his back.
3. Before, robots' oil had white rings round every drop. Now it is plain black.

**What a player will hardly notice:** the shock (seen only with Ohm at Rivet's side or the electro gun), and a contractor killed by the claw, who
now keeps his own clothes. In survival the change with the plasma rifle is the largest of all. The change is easy to see with the pistol, plasma rifle, hand cannon and katana, and nil with the machine pistol and Gloria.

## What I expected, and whether it held
The brief guessed turned standing pictures. In survival that holds for every officer the plasma rifle kills, and everywhere for the shocked. In the
street fight it does not: there the boards are drawings that somebody drew stiff, the last row of the pistol's death (`*_pistol_snap.png`)
and of the ordinary fall (`*_between_fall.png`), where the plasma rifle, hand cannon, katana and Tonnage's wave all end.
I counted only street fights at first and wrote that the guess was wrong. A film of survival at 00:50 showed me it was not.

## Earlier work found and used
body-jumps' lab, dead-stand's kill copy, look-whole's numbers 11 and 25. In `docs/decisions.md`, n11 chose on purpose that "bodies keep their
length". This switch goes against that; see "For the owner".

## Landed
- `project/features/combat/kills/loose_lie.gd` and `loose_lie_table.gd`: the pistol's dead end in the same man's curled picture from the machine
  pistol's death, on the same spot, head at the same end; the ordinary fall stops at its picture before the last, at 0.86 size.
- A shocked man, and one killed by the plasma rifle outside a street finale (`kill_hole_fx.gd`), plays his own fall; a contractor killed by the claw keeps his own sheet; oil has no pale rim.
- The count: `project/dev/body_jumps/board_watch.gd` (`boards` in the lab's JSON), several weapons in one run with `--jumps-loadout=a,b`.
- `project/tests/unit/test_loose_lie.gd`, eleven tests. One row in the flag table: `no_boards_n45`.

Taken back: the first way of placing the curled man. In eleven facings of 35 his head came to rest at the other end, and on the lower camera a riot
officer jumped 44 px of his cell. No count showed the heads; I saw it on the sheets at 00:37. The first films of the shock and of survival showed
the fallen men with the white outline and the standing shadow of the living; both are gone.

## See it
`node tools/dev/run.mjs gauntlet --windowed -- --bot=average --pick-view --pick-hold=0 --waves=5 --start-loadout=plasma_rifle --seed=13 --no-boards-n45=on`

Films and six pairs: `C:/Users/kazda/kiro/gtai-masters/n45/no-boards/`; start with `pair_survival.jpg`, `pair_shock.jpg` and `pair_5.jpg`, then `plasma8_off.mp4` and `plasma8_on.mp4`.

## Measured
"Board": he ends in one of the two stiff rows, or in his standing picture. Wave 3 of the street fight, each pair on the same seed.

| Killed by | Dead | Boards, before -> after | Mean length of the officers, before -> after |
|---|---|---|---|
| pistol | 39 | 22 -> 0 | 3.0 m -> 1.9 m |
| plasma rifle | 52 | 32 -> 0 | 2.5 m -> 2.2 m |
| hand cannon | 12 | 7 -> 0 | 2.6 m -> 2.2 m |
| katana | 11 | 5 -> 0 | 2.5 m -> 2.0 m |
| Ohm's shock | 7 | 7 -> 0, all standing pictures | 2.1 m -> 2.0 m |
| the claw | 1 | 1 -> 0 | 2.7 m -> 2.0 m |
| Gloria, machine pistol, shock baton | 51 | 0 -> 0 | unchanged |
| **All** | **173** | **74 -> 0** | |

- Seeds: six weapons on seed 2, 25 s each (83 dead, 31 -> 0); five new seeds, 3 to 7, with plasma rifle and pistol, 18 s each (90 dead, 43 -> 0).
- State hashes: equal in all 16 pairs. The same men die on the same ticks.
- The six weapons were counted again on the final code, with the same result. The five new seeds and the `--n45=on` run came before the last step (the
  plasma's dead in survival, a path the street fight never takes).
- Rocket troopers and contractors are left out of the lengths: their falls are other drawings, which I left alone.
- A reader who knew nothing got pair 3: on the left "a stiff, oversized giant", "straight as a plank"; "the right half looks natural".
- With `--n45=on` (body-jumps and crowd-upright with it), seed 2, plasma rifle, pistol and katana, 20 s each, after only: 38 dead, 0 boards, no errors.
- Eight men died within the last 19 ticks of a run and were still falling; they count as dead, not as boards.

- Survival, by eye only: seed 13, ticks 1200 to 1535, plasma rifle, off and on in step. Off, every officer in the picture is a holed standing card; on, all lie.
  Hand cannon, seed 13, ticks 1200 to 1547, on only: all lie, chest down or curled.

**Not done:** the brief also asked to count survival and the range. The lab only knows the street fight and the chase. Survival I filmed with two weapons
and one seed; the range I did not look at. The lower camera is tested on the sheets only, not seen in play.

## Checks
- Lint: all 24 checks pass (full, also in the commit hook).
- Unit, on the final code: 16 files, 121 passed, 0 failed, `test_crowd_readback` among them. Thirteen more files near the change passed on the way (147 and
  82 passed in those two runs). The very first run had one red, the 44 px jump named above.
- Scenarios, on the final code, 9 passed: `human_react`, `corpse_horde`, `brutality_kills`, `quest_collect_call`, `quest_selftest`, `quest1_dent`, `quest1_kerf`, `quest1_ohm`,
  `quest1_tonnage`. They ran with the switch off, so they show that nothing changes there. No quest was played with it on.

## Pictures still missing
None is needed for what the count saw. Two lists for later:
- The lower camera's long falls (`*_long_fall.png` in p55: patrol, riot, SWAT, thug) have no chest-down picture and still end stiff: 20 pictures.
- The riot officer's curl is bent in two of five facings; the other three borrow those two: 3 pictures.

## Outside my own folders
`project/features/characters/`: `street_walker_fall.gd`, `street_fall_between.gd`, `street_fall_fit.gd`, `rig_cast_shadows.gd` (one or two lines each: the
ordinary fall and its shadow are drawn there). `project/features/fx/noir/noir_fluid.gd` (the oil). `project/dev/body_jumps/` (the count).
`docs/decisions.md` and one accepted debt line for the lab.

## Found, not mine
The kill lab takes `--sig-lab --sig-gun=electro_gun` and never fires it.

## For the owner
Turn it on? I recommend yes. It bends your n11 rule that bodies keep their length: the long bodies are what looked like boards beside the living.

## Still weak
- A man shot with the pistol now lies like one shot with the machine pistol: wounds in the body, none in the head.
- A man on his chest with his arms ahead still measures more than a standing man, because of the arms.
- Two dead of one kind and facing look alike more often than before.
- A rocket trooper or contractor killed by the plasma rifle in survival has no burn mark once he lies: his fall is drawn another way round.
- Rivet's own oil trail loses its pale line too. On very dark ground it will be harder to see.
- Rocket troopers and contractors lie on their backs, arms spread, legs fairly straight. I did not call that a board and left it.

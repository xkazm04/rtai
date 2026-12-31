# look-again: the game with everything on, looked at once more

I built nothing. All films and stills: `C:/Users/kazda/kiro/gtai-masters/n45/look-again/` (`frames.json` lists them).

## In three lines
- **Before (last evening):** wanted and on foot, 28 seconds of nobody; a hut that swallowed Krump and Servo; half of survival's picture dark ground; the dead gone after a moment.
- **Now, everything on:** the police come, block the road and get out; all five bosses fight in the open and a fall is told; the yard fills the picture; the dead stay.
- **Left:** four faults of one kind (something is painted over somebody who stands nearer) and one sign that says the wrong thing.

**Expected, and whether it held.** I expected clashes between the switches that move the drawing order. There is none I could find. The one real clash is elsewhere: the WANTED paper and the hunt on foot.

## What is better, with a pair of the same seed and second
| | Before | After |
|---|---|---|
| Wanted and on foot | `pair_wanted_before.jpg` | `pair_wanted_after.jpg` |
| The street fight | `pair_street_before.jpg` | `pair_street_after.jpg` |
| Survival at the wall | `pair_survival_before.jpg` | `pair_survival_after.jpg` |
| Servo | `pair_servo_before.jpg` | `pair_servo_after.jpg` |
| **For the chase card**, 280 px | `card_chase_off.jpg` | `card_chase_on.jpg` |

- **Chase, seed 18:** he squeezes past a roadblock at 23 s, meets a second at 31 s with officers aiming over their bonnets, his car burns out, shields come from both sides, he falls and is told so.
- **Chase, seed 5, wanted 2:** the 28 empty seconds are gone; six officers come and shoot.
- **Chase, seed 4, wanted 3:** the best of all: the cars wedge and burn, he is thrown clear, a ring of shields closes, he falls and is told so.
- **The chase card, two blind readers at 280 px:** off "stands alone, nothing much seems to be happening"; on "probably riot police" facing him, two police cars or taxis.
- **King, seeds 5 and 2** (`--king-behind-n45`, first time with all the others): he, his car, his guards, the parked cars and Rivet lie right in every still I took. Only crates do not (fault 4).
- **Krump, Servo, Kronk, Torque, seed 5:** no hut, no gaps, nobody outside the yard. Flare, dark ground and burst read at once; Kronk's magnet and scrap lie right.

## What is worse than before the night
- **In a normal start: nothing, and nothing is better either.** I laid my normal-start films on last evening's, picture on picture: Servo, the street, the wanted chase, Krump, King, Kronk, survival, same seeds, 8 to 30 s each and deep into the fight. All 6,038 pictures match (36 to 45 dB on average, none under 28; one picture out of step gives 25; `tools/same.sh` beside the films). So tonight's gain is all behind the switches: without a yes Servo still fights from inside his hut and Rivet still walks out of the yard (`pair_servo_before.jpg`).
- **With everything on:** I found one fault that was not there before, number 1 below. Two switches also make the fight harder on purpose, not better or worse: `--they-come-n45` and `--riot-mill-n45`. A dead man on the stall now stays there (fault 3), where he used to vanish.

## Faults left, worst first
All with `--n45=on`; bosses with `--boss-brain=on --duel-kit=on --stance=on --bot=boss --bot-human`.

1. **The WANTED paper goes thin ("nobody sees you") while officers shoot him.** The only fault that needs two switches on: `--foot-hunt-n45` and `--wanted-sign-n45`. `chase_probe.tscn --seed=18 --chase-driver=careful --chase-calm=60`, tick 2520 to 2820, health 96 to 76. Cause, read in the code: `CityHeat` holds the hunt with `held`, the sign asks only `heat.seen` (`project/boot/roam_world.gd:132`). One line. `fault_wanted_thin_under_fire.jpg`
2. **The soul at a car's wheel is painted over the boss in front of the car.** Torque at the taxi, seed 5, tick ~1110 to 1230 (`fault_driver_over_torque.jpg`); Servo over the van, seed 5, tick 2145 to 2205. Also with `--king-behind-n45=off`. Older than tonight, read in the code: since 14 December the driver at the wheel is drawn in the effects layer, over everybody (`project/features/souls/ghost_deploy_view.gd:84`). `--krump-call-n45` now lifts Servo over the van, but not over the driver. `fault_soul_over_servo.jpg`
3. **A dead robot, its oil and rifles lie on the stall's roof.** `gauntlet --bot=average --waves=5 --start-loadout=machine_pistol --seed=11`, tick ~2240. Also with `--dead-linger-n45=off`: `--stall-roof-n45` covers the living only, because a killed robot is drawn by `KillView`. `fault_dead_on_the_stall.jpg`
4. **Crates are painted over the King in front of them** when Rivet is behind them (seed 5, tick 1290 to 1340), and his car over a nearer crate (seed 2, tick 1200 to 1260). krump-call mended this for Servo only. `fault_crates_over_king.jpg`
5. **Rivet behind a boss sits on his shoulder.** Krump, seed 5, tick 3240 to 3300. The owner's own choice of n44 (`RivetSeen`); look-whole had it as number 18. `fault_rivet_on_krumps_shoulder.jpg`

Small: the dead lie half on survival's wall (before too); a step in the arena wall where its gaps were shut; two "+10 %" cards beside the weapon in survival's first hand, three in the street fight; nine calm seconds before the first police car of seed 18; the paper also stays thin for three seconds while he drives right behind a police car with its lights on (`city_frames --drive=chase --drive-heat=3 --seed=4`, tick ~840 to 1050).

**The worst thing in the game now:** who stands in front of whom. Faults 2 to 5 are one family, and each mend so far was for one body. One rule for everybody (props, bosses, the dead, souls) would be worth more than four more mends. Second: Servo still looks like a flat plan from above; that needs new drawings.

## Answer 1: do the chase switches belong on together?
**Yes, all nine as one question.** Two are bad alone:
- `--chase-bites-n45` without `--car-loose-n45` and `--cruiser-loose-n45`: the good driver is caught in 14 of 30 chases, with them in 5 of 30. *(Counted by chase-bites, not by me.)*
- `--car-loose-n45` alone: nobody catches him any more, 5 catches became 0. *(Counted by car-loose.)*

`--cruiser-loose-n45` alone does nothing; by their lanes' reports the other six are safe alone. On foot the chase gets somewhat harder: he loses 75 health instead of 66 on average *(they-come's count)*.

## Answer 2: is a boss switch worse with the others on?
**I found none** in all five fights. Three belong in pairs: `--arena-edge-n45` with `--yard-shut-n45`; `--krump-call-n45` with `--krump-look-n45` and `--shell-shadow-n45`; `--kronk-scrap-n45` needs `--kronk-seen-n45`, which is on already.

## Good enough to ask the owner for a yes?
"Seen" is what I saw myself with everything on; "its own pair" means I only looked at the lane's film.

| Switch | Seen by me with all on | Ask for a yes? |
|---|---|---|
| **The police chase, one question** | | |
| `--car-loose-n45` | all three chases | **yes**, only with the next two |
| `--cruiser-loose-n45` | all three chases | **yes**; does nothing without car-loose |
| `--chase-bites-n45` | all three chases | **yes**, not without the two above |
| `--they-come-n45` | all three chases | **yes** |
| `--foot-hunt-n45` | all three chases | **yes** |
| `--block-men-n45` | seed 18, two blocks | **yes** |
| `--shield-true-n45` | seed 18 | **yes** |
| `--his-car-n45` | all three chases | **yes** |
| `--wanted-sign-n45` | all three chases | **yes**, after fault 1 is mended |
| **The boss fights, one question** | | |
| `--told-down-n45` | King, Krump, Kronk | **yes**: one always learns why the boss is whole again |
| `--yard-shut-n45` | all five | **yes**, with arena-edge |
| `--arena-edge-n45` | all five | **yes**, with yard-shut; a small step where the gaps were |
| `--king-behind-n45` | King, two seeds; Servo | **yes** |
| `--king-cars-n45` | King, seed 5 | **yes** |
| `--krump-look-n45` | Krump | **yes**, with the next two |
| `--krump-call-n45` | Krump | **yes**, with krump-look |
| `--shell-shadow-n45` | Krump | **yes**, with krump-call |
| `--servo-look-n45` | Servo | **yes**; he still looks flat from above |
| `--kronk-scrap-n45` | Kronk | **yes**; needs `--kronk-seen-n45` (on already) |
| `--cult-apart-n45` | Kronk | **yes**; a small gain with King |
| `--seen-helper-n45` | Kronk | **yes**; a small gain with King |
| **The street fight and the dead, one question** | | |
| `--dead-linger-n45` | street | **yes** |
| `--no-boards-n45` | street | **yes** |
| `--body-jumps-n45` | street | **yes** |
| `--rounds-seen-n45` | street | **yes** |
| `--stall-roof-n45` | street | **yes**: right for the living; the dead still lie on the roof (fault 3) |
| `--riot-mill-n45` | no riot rank in my films; its own pair | **yes**, the fight gets harder |
| `--souls-feel-n45` | no soul called in my films; its own still | **yes**, after one try by hand |
| `--stumble-n45` | looked for, not seen | not worth a question of its own |
| `--survival-look-n45` | survival, seed 3 | **yes**: the clearest gain of all |
| **Rivet's body, one question** | | |
| `--painted-neck-n45` | everywhere | **yes** |
| `--same-size-n45` | everywhere | **yes** |
| `--stop-turn-n45` | street | **yes** |
| `--guns-all-n45` | street | **yes**; hardly seen |
| **The city, one question** | | |
| `--crowd-upright-n45` | all three chases | **yes** |
| `--city-spell-n45` | not looked for; its own pair | **yes** |
| `--swing-back-n45` | not looked for; its own pair | **yes** |

## Six takes for the page (all `--n45=on`)
1. `best_1_two_roadblocks.mp4`: the second roadblock (10 s)
2. `best_2_shields_close_in.mp4`: his car burns, he is thrown clear, shields close in from both sides (10 s); **if only one, this one**
3. `best_3_king_knocks_the_car.mp4`: King knocks a car out of his way (8.5 s)
4. `best_4_street.mp4`: the street fight, the dead stay (8 s)
5. `best_5_krump_calls.mp4`: the flare, the dark ground, the burst (7.5 s)
6. `best_6_kronk_up_close.mp4`: Kronk and the magnet, up close (8.5 s)

## What the owner has to decide
- The chase as one yes. **I recommend yes**, after fault 1 is mended.
- The bosses, the street with survival, Rivet's body, the city: one yes each. **I recommend yes to all four.** `--stumble-n45` needs no question: I looked for it and could not see it.

## One command to see it
`node tools/dev/run.mjs city_frames --windowed --drive=chase --drive-heat=3 --drive-seconds=70 --seed=4 --n45=on`

## The rest
- **Used:** look-whole's 33 findings, its films as "before", its scenes and seeds; the reports of the lanes.
- **Taken back:** two faults I had noted (two cruisers in each other, a cruiser in a taxi): close stills showed an ordinary crash.
- **Checks:** full lint: all 24 checks pass (one debt rise in `prop_occlusion.gd` came with the base). Unit `test_crowd_readback`: 4 passed, 0 failed. Scenarios not run: I changed no game file. Every film run ended with exit 0; I did not count error lines.
- **Not done:** no katana, plasma or range; Torque and the seed 18 chase have no picture test against last evening; `--riot-mill-n45`, `--souls-feel-n45`, `--city-spell-n45` and `--swing-back-n45` I judged by their lanes' own films only.
- **Outside my folders:** nothing.
- **Weak:** one or two seeds a scene, a bot at the controls, looked at as stills and strips. With this bot no boss lost more than about a fifth of his health before Rivet fell, so the later phases are unseen. Nothing here says how it feels in the hand.
- **A player will not notice:** the guns in every pose, the stumble, the step in the wall.
- **Load:** films shared the machine, CPU 25 to 37 %. No frame time was taken.

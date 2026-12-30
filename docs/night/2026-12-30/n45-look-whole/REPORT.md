# look-whole: the whole game looked at, worst first

Nothing was built and nothing in the game was changed. This is a list for others.

## In three lines
- **Before:** each piece of this run had looked at its own corner; nobody had looked at all of it in one evening.
- **Now:** Thirty runs with a window, sheets of all of them, 33 findings, nearly all with a close still.
- **The worst is not a drawing.** It is what the game does not tell or does not do: the police leave a wanted man standing in the road, a boss fight does not say that you died, and the city does not show that you are wanted.

## One command to see it
The worst one, from the tree of this branch (Rivet loses his car after 30 s, then nobody comes):
`node tools/film/take.mjs city_frames --out=C:/Users/kazda/kiro/gtai-masters/n45/look-whole/again.mp4 --unit=tick --from=1800 --seconds=30 -- --drive=chase --drive-heat=2 --drive-seconds=70 --seed=5`
Or open `hunted2_off.mp4` at 30 s.

## The list, worst first
"Normal" is the game as it starts for everybody; "on" is `--n45=on`. For the bosses "normal" means the line of the play page (brain, duel kit and stance on) without tonight's switches. The commands (A to Z2) with their seeds stand below the list. Ticks are read from the film and are good to about ten. What is marked **guess** I did not prove.

**1. Wanted, on foot, in the middle of the road, and nobody comes.** His car blows up at 30.5 s, he gets up on the kerb, and 1.5 s later a police car with its lights on drives past him at about 4 m and away. For the other 28 s nothing at all happens.
B, 32.0 to 60 s (tick ~1980 to 3640). Still `03_cruiser_drives_past_him.jpg`, `03b_nobody_comes.jpg`. **In two of five chases** (seeds 5 to 9, he lost his car in each): seed 5 (28 s, the hunter 67 m off) and seed 6 (20 s to the end at wanted 3, two hunters 42 and 47 m off, both at speed 0). In seeds 7, 8 and 9 a police car stood 7 to 11 m off and left the hunt within seconds, as it does when its crew gets out; those three I only measured. In a film of another chase (Z2, wanted 3) one sees how it should be: three police cars pin him, shields and officers get out and beat him down (14 to 33 s). Normal. Folder `project/features/vehicles/vehicle_pursuit*`, `project/features/police/`. **Cause measured** (same seed again, headless, a line every half second): he stays wanted 2 for 20 s after the crash; the only car that hunts him stands 67 m off at speed 0 from then to the end, and it already stood still at 60 m while he drove. `VehiclePursuit.drive` holds the handbrake of every hunting car as soon as he is on foot, and `VehiclePursuitCrew` lets the crew out only within 40 m, so a car farther off than that neither comes nor sends anybody. The car that drives past him is not one of the hunters; whose it is I did not find (**guess:** the city's own dispatch). For chase-bites.

**2. At the wheel Rivet stands on the roof of his car,** whole, in mid stride, for as long as he drives; he turns with it and burns with it.
A, B and P, every second at the wheel. Stills `01_on_the_roof.jpg`, `01b_roof_seen_off.jpg`, `01c_on_the_roof_and_inside_same_second.jpg` (T), `32_he_drives_on_in_flames.jpg` (P, 42 to 44 s). Normal and on. **Cause proven:** `RivetSeen` (`project/features/characters/rivet_seen.gd`, `--seen-n44`) prints him over all that covers him, his own car too; with `--seen-n44=off` the same seed hides him. He must not be printed while he drives. crowd-upright said it twice and nobody took it. Small to mend.

**3. In a boss fight you die and are not told.** Rivet's own health is nowhere in the picture. He goes down for 0.8 s, small, often behind crates; the picture is dark for half a second; he stands somewhere else, and the boss's bar is full again. Who plays thinks the game has jumped and that their work was lost by a fault.
Seen with all five: Torque 57.0 s (I, normal), Krump 23.9 and 50.3 s (F), 20.5, 39.1 and 55.7 s (Y, normal: three times in one minute), King 42.4 s (E) and 46.2 s (Q, normal), Kronk 32.9 s (H) and 32.1 s (Z, normal), Servo 29.3 s (G) and 38.4 s (X, normal); the times are of the dark picture, measured. Stills `02_death_without_a_word.jpg`, `02b_king_bar_back_to_full.jpg`. Normal and on. Folders `project/features/player/death_beat.gd`, `project/features/hud/hud_vitals.gd` (setting `hud_vitals`, off by default), `project/features/bosses/`. The city already does it right: his health comes up when he is hurt, and after his fall a strip says "Knocked flat by the police. You come to where you started; the heat is off." (Z2, 24 to 42 s, `40_the_city_says_it_the_arena_does_not.jpg`). The dying itself and the full bar were decided by the owner; the missing word and the missing health were not.

**4. The city never says that you are wanted.** At wanted 3, with police cars ramming him, the only words in the picture, beside the names of the souls, are "$0" and "unarmed".
A and B, every second. Still `14_parked_cruiser_wanted3.jpg`. Normal and on. **Cause read in the code:** `project/features/hud/hud_view.gd`, `_top_left` ends early when there is no quest headline, and the wanted signs hang below that headline. So free roam has none. Small to mend, outside quest files.

**5. The first thing one sees says "[melee]: quick claw".** The start of the slice is a cream page with a black frame, four lines of small keys and three grey bars; one of the keys is the program's own word instead of F. No picture, no Rivet; Options is not there. The other start (`res://boot/main.tscn`, what `godot --path project` opens) has no title at all: Rivet stands in the middle of a crossroads, cars pass him, and not one word says what this is.
U, V. Stills `35_the_title_card.jpg`, `36_the_start_without_a_word.jpg`. Every start. Normal. **Cause of the word read:** `project/boot/launch_args.gd` puts the actions in place before the card only on a handheld; otherwise they come later, so the card finds no key for "melee". One line, outside the quest folders. A painted title page exists already behind the setting `ux_title` (off, `project/features/menus/title_page.gd`); I did not look at it. The card itself lies in `project/boot/quest1_card.gd`, which this run may not touch: for the owner.

**6. A parked car is painted over the King just as he strikes.** He stands in front of it, nearer to us, but the sedan hides his crown, his face and the raised cannon for more than a second; Rivet is struck and dies in just that second (46.1 s), and one could not have seen it coming.
Q, 45.3 to 46.8 s (tick ~2750 to 2840). Still `33_car_over_the_king_as_he_strikes.jpg`. Once, in one of the two King films. Normal. Folders `project/features/arena/`, `project/features/bosses/king/`. **Cause read, not proven:** `rig_depth_sort.gd` orders bodies among themselves, and all its levels stay below the layer of the vehicles, so a car always wins over a boss. draw-order found nothing to mend in the city; it did not look at the arena. For king-walls or near-far.

**7. Servo follows Rivet into the black hut and stays in it.** Rivet dies in there, starts again on the other side of the yard, and from then on Servo stands in the hut, turns and throws parcels at him, to the end of the film. The boss fight has become a turret in a corner.
X, 34 s to the end (tick ~2070 to 3600). Still `38_servo_cannot_leave_the_hut.jpg`. **Measured** (normal launch, headless, twice a second, the first minute): in three of four seeds: seed 5 for 25.5 s without a break, seed 7 for the last 14.5 s of the minute; seed 8 for 22.5 and again 8.5 s; not in seed 6. Krump and the same hut are further down the list. `--play-watch` did not notice, because he throws. Folder `project/features/bosses/servo/`, the hut in the arena's plan. **Cause read in the tables:** the hut's door is 2 m wide (`project/data/tables/arena_stations/arena.json`, station "pit", x 27 to 29 at y 24), Servo is 3.2 m wide and Krump 3 m (`radius_m` 1.6 and 1.5 in `project/data/tables/bosses.json`). On foot neither fits through. How Servo got in I did not find (**guess:** a dash carries him through the wall). A door of 4 m, or no hut where a wide boss fights, mends this and number 17. For servo-duel and boss-servo.

**8. Rivet can walk out of the world.** In the bosses' yard he steps over the lower edge (Servo) or rolls through the gap in the upper wall (Krump) and fights on from blank paper; nothing stops him.
X, 50.8 to 52.8 s (tick ~3080 to 3200); Y, 57.4 to 58.9 s (tick ~3470 to 3560). Stills `37_rivet_off_the_edge_of_the_world.jpg`, `39_rivet_outside_with_krump_too.jpg`. In both films of that yard in a normal launch, two seconds each. The yard ends at 32 m; the measuring run had him at 35.7 m. Folder `project/features/arena/`. parked-solid has it on its list for `--arena-edge-n45` only and says "with it off nothing changes": the normal launch needs it as much.

**9. On foot the officers who hunt him stand in a heap and shuffle on the spot.** Five or six of them at a shop corner some 16 m off, painted one over the other, stepping to and fro for twenty seconds; half of them aim away from him. He stands in the open and loses ten health points in all. A shield comes and joins the heap.
K, 17 to 40 s (tick ~1080 to 2460). Stills `28_officers_in_a_heap.jpg`, `28b_the_heap_in_a_normal_launch.jpg`. Normal and on, the same (K, S). In the normal launch a second police car drives past the whole scene and away (S, 12 to 17 s). **Measured in a normal launch** (headless, a line every half second): seed 2: from 17.5 s on four to six officers hold at 15 to 18 m, never nearer, for the 24 s left; they fire 55 rounds, his health never falls below 89 of 100, and the wanted level drops to 1 while they are still shooting at him. Seeds 3 and 4 went otherwise: the wanted level rose to 3, they came to within 1.5 and 2.4 m and a fight began. So it is one time in three. Folder `project/features/police/`, `project/features/city/`. **Guess:** they have reached the place where they last saw him or their shooting distance, and nobody has the order to come nearer.

**10. On pale ground one can hardly see the police's rounds.** Amber on cream. In survival the whole floor is cream, so there one loses health to something one never saw; in the street it is the kiosk square.
D from start to end, L 5 to 7 s (tick ~360 to 480). Stills `22_rounds_gone_on_survival_floor.jpg`, `06_rounds_on_pale_square.jpg`. Normal and on. On the dark road they read well (C). Folder `project/features/combat/` (the round's drawing). **Guess:** an ink line round the round would be enough. For unseen-blow and survival-look.

**11. A man falls like a board.** Shot or cut down, he tips over in one piece in a third of a second and lies stiff, arms at his sides, half as long again as the living beside him; the others curl up small.
D, 10.8 to 11.1 s (tick ~710), again 52 s. O, 23.7 to 34 s: four of them in one street. Stills `20_dead_like_a_board.jpg`, `20b_boards_in_the_range.jpg`, `20c_boards_after_the_sword.jpg` (both kinds of dead side by side). Twice in a minute of survival, four times in a minute with the sword, two men in the range (N, 1 s and 17 s: patrol cop, riot cop), and nearly every officer the plasma rifle hits (R, whole run: at 28 s five or six of them lie like planks, some in one pile; two stills more: `34_plasma_and_the_boards.jpg`, `34b_whose_rounds_and_the_boards.jpg`). Normal and on. Folder `project/features/combat/kills/`. **Guess:** a kill style that has no fall drawn for this facing turns the standing card (`kill_card_fall.gd` says what falls back to what).

**12. Officers and robots stand on the roof of the food stall and on the dumpster; the dead lie on top of it; Rivet's legs are painted over the stall's roof when he stands behind it.**
C, 34.3 to 36.3 s, 40 to 41 s, 56 to 60 s; D, 10.8 s and 45.7 to 60 s. O, 11.3 to 12.8 s: two officers at once. Stills `15_robot_on_the_stall.jpg`, `15b_officers_on_the_stall.jpg`, `21_dead_on_the_dumpster.jpg`, `16_rivet_over_the_stall_roof.jpg`. In all three runs that have such a thing. Normal and on. Folders `project/features/gauntlet/`, `project/features/survival/`; Rivet's part is number 2's cause again. **Guess:** throws and falls end inside the solid square and the drawing sorts by the feet. draw-order counts cars only; this is the same fault with things that stand in the street.

**13. The dead turn black and shrink away in half a second,** a few steps from you, in the middle of the fight; their blood and their guns stay.
C, 14.0 to 14.5 s and 36.5 s; L, 13.8 and 31.0 s. Stills `13_bodies_turn_black.jpg`, `13b_black_bodies_normal_launch.jpg`. Each street run, many times. Normal and on. Folder `project/features/combat/decay/`. Meant so, but it looks like a fault. **Guess:** let them go when they are out of the picture or far off.

**14. The plasma rifle shoots the same amber rounds as the police.** In a full street one cannot tell his own from theirs, and the great weapon looks like any gun.
R, whole run, best at 28 to 31 s (tick ~1400, reckoned, because the cards stop the clock). Stills `34_plasma_and_the_boards.jpg`, `34b_whose_rounds_and_the_boards.jpg` (whose are they? I cannot tell). Every shot. Normal. Folder `project/features/combat/` (the round's drawing; the same place as the rounds on pale ground). For unseen-blow, or guns-all.

**15. Numbers with half points fly off the men: 0.5, 0.3, 1.1, 2.4.** Half as tall as the man and they say nothing one can use; three rounds from the machine pistol are three times "0.5".
C, whole run. Still `15_robot_on_the_stall.jpg` (all three of them in one). Every run with a gun. Normal. (The sword shows a whole "1".) Setting `hud_damage_numbers`, drawing in `project/features/combat/`. **Guess:** tenths are the sim's own scale; times ten and without a point would do.

**16. Servo is a flat plan.** He is drawn straight from above and turned like a card, while Rivet, the gates and the van are seen at a slant. He looks as if he lay on the ground.
G, whole run. Stills `26_servo_flat_from_above.jpg`, `24_servo_walks_over_the_crates.jpg` (he also passes over crate stacks at 22.3, 23.8 and 40.7 s). Every second, in both films (G, X). Normal and on. Folder `project/features/bosses/servo/`. No image is left, so this is not for tonight. For boss-servo.

**17. Krump cannot get at Rivet in the black hut.** Rivet stands in its door for ten seconds and shoots out, Krump stands outside. It is not safe (Rivet dies there at 50 s), it is only dull.
F, 39 to 50 s (tick ~2370 to 3030). Still `10_krump_at_the_hut.jpg`. Once. On. The door is 2 m, he is 3 m wide (number 7). Folder `project/features/bosses/krump/` and the arena's plan. For boss-krump.

**18. Rivet is painted over a boss who stands in front of him,** so that he seems to ride on Torque's shoulders.
J, 14.0 to 14.5 s (tick ~870). Still `07_rivet_on_torques_shoulders.jpg`. Normal by its rule, seen with it on. Same cause as 2. Decided in n44 so that one never loses him; **guess:** a line round him without the fill would keep that and put him behind.

**19. The boss arenas are lots with toys on them.** Grey ground, the same pyramid of three crates again and again, black walls without a house; Servo's gates stand free, with paving behind the doorway.
E to I, X to Z. Stills `25_bay_number_on_the_van.jpg`, `26_servo_flat_from_above.jpg`. All five. Normal is worse: a third of the picture is blank paper (I, 17 to 24 s), and more than half of it with the King (Q, 28 to 45 s); `--arena-edge-n45` mends that part. Folder `project/features/arena/`.

**20. Krump's shell goes off as a flat cream disc,** larger than the shadow that announced it, lying over ground and crates.
F, 53.5 s (tick ~3210); Y, 58.0 s. Still `11_krump_shell_disc.jpg`. Once in each film. Normal and on. Folder `project/features/bosses/krump/`. For boss-krump.

**21. Rivet's health card in the city reads the wrong way round.** Whole is a black bar, what he has lost is white paper. At 100 of 100 it looks empty, at 21 of 100 it looks almost full. The boss's bar is full when it is red, the gauntlet's when it is white.
Z2, 24 to 37 s (tick ~1500 to 2280). Still `41_the_health_bar_is_black.jpg`. Every time the card comes. Normal. Folder `project/features/hud/` (`hud_vitals.gd`, the city's card). The number beside it saves it. Three bars, three languages: one colour for "still there" everywhere would do. In the strip after his fall the words also sit on the paper's lower edge (`40_the_city_says_it_the_arena_does_not.jpg`).

**22. The panel of the four souls does not make way.** King with his car fights under it.
E, 43.6 s (tick ~2645). Still `09_king_under_the_soul_panel.jpg`. Once. On. Folder `project/features/hud/`. The boss bar already makes way (bar-clear); the panel could do the same.

**23. A bay's painted number stands on the roof of the van.** The "3" and the bay's line run over the white van.
G, 43.5 to 44.0 s; X, 41 s. Stills `25_bay_number_on_the_van.jpg`, `38_servo_cannot_leave_the_hut.jpg` (left). In both films. Normal and on. Folder `project/features/bosses/servo/servo_bays.gd`, `servo_depot_draw.gd`. **Guess:** the lettering is drawn with the actors.

**24. Three games' worth of panels.** The gauntlet and survival have a black box top left with tiny letters and a second bar without a name; the city has a torn paper card; the boss arena has nothing of Rivet's at all.
C, D, A, E. Normal and on. Folders `project/features/gauntlet/gauntlet_draw.gd`, `project/features/hud/`.

**25. A broken robot leaves a chain of white rings.** It is meant as oil. It looks like a necklace, and is brighter than the men who still stand.
C, from 33.3 s to the end of the wave. Still `17_oil_as_a_chain_of_rings.jpg`. Each robot. Normal. Folder `project/features/combat/kills/` (`gib_blob.gd`, **guess**). Black without the pale line would do.

**26. When you break Kronk's guard you hardly notice.** He turns grey-blue and a small shield appears beside him; he stands as he stood.
H, 59.5 s. Still `27_kronk_guard_broken_blue.jpg`. Once. On. Folder `project/features/bosses/kronk/`. It is the moment one has worked for; the body should give way.

**27. At the edge of the survival yard more than half the picture is empty and dark.**
D, 12 to 15 s and 23 to 24 s. The camera keeps him in the middle, the yard ends. Normal. Folder `project/features/survival/`. For survival-look.

**28. One bump and both cars look burnt out.** Sand-coloured before, black with a few flakes of paint a fifth of a second later, both of them. When his then catches fire a few seconds on, the front of it is clean again.
P, 34.4 to 34.6 s (tick ~2130) and 40.6 to 41.0 s. Stills `31_one_bump_two_black_cars.jpg`, `31b_burning_makes_it_clean_again.jpg`. Once in a minute of driving. Normal. Folder `project/features/vehicles/`. **Cause read:** the second damage state's card is that dark (`vehicle_burn_look.gd` says so itself), a hard bump can skip the first state (`vehicle_damage.gd`, `state_for`), and a burning car is drawn with the first state again.

**29. Most rewards are the same card.** "+10 %" and a word: all three of them in survival, eleven of twelve in two street runs. Such a card has no picture and gives nothing to look forward to. The third street run (R) shows how it could be: a pistol, a sword, a flamethrower, Gloria, a gatling, each drawn.
C 20 and 42 s, D 28 s, O 30 and 56 s; the good ones R 11.5 and 42 s. Normal and on. Folder `project/features/gauntlet/`.

**30. As soon as 2 is mended he will lose his car.** It is a sand-coloured sedan among four or five of the same in one picture.
A, 15 s. Normal and on. Folder `project/features/vehicles/`. A mark on the roof, a lamp, his stripes: something of his.

**31. An officer changes size between walking and aiming:** the cap and shoulders grow by about a third.
L, 5 to 7 s (tick ~360 to 480). Stills `05_officer_heads.jpg`, `05b_officer_sizes.jpg`. In one run of three; in C I looked for it and found almost none. On. Folder `project/features/characters/`.

**32. Four foes in the range are called `RANGE__KIND__POUNCER`, `RANGE__KIND__WINCH`, `RANGE__KIND__LOBBER` and `RANGE__KIND__SNAPPER`.**
N, the whole run. Still `29_raw_words_in_the_range.jpg`. Normal. **Cause read:** these four keys are missing in `project/data/loc/en.po`. Four lines of text.

**33. Pale rectangles lie in the middle of the road** as if somebody had left paper there: hard edges, no kerb, one with a small flat stall on it and one empty.
O, 35 to 40 s; C, 52 to 60 s; R, 52 s. Still `30_paper_on_the_road.jpg`. Three street runs of four. Normal and on. Folder `project/features/gauntlet/`. A kerb line round them would make them islands.

**Small, seen, not worth a piece of their own:** a sheet of newspaper longer than Rivet tumbles over the houses (C, 15.8 to 18 s, `19_sheet_of_paper.jpg`); a dead man lies on top of the yard's wall (D, 10 to 14 s); the word STRIKE is painted on almost every street; dark motorcycles vanish on the dark road; the soul at the wheel of the King's sedan looks stuck on its side, not sitting in it (Q, `33_car_over_the_king_as_he_strikes.jpg`); in the test menu the panel stands before the painted hero, only his feet show (`23_menu_covers_him.jpg`; a menu for us, not for players).

## What is good
1. The street fight reads: many foes, who aims, who calls for help, where the cover is. The caller with the blue waves is understood at once (survival 24 s and 49 s, gauntlet).
2. King, Kronk and Krump tell their blows with the body. Kronk's magnet is the best of them: raised, glowing, down (H, 13 to 15 s; Z, 25 to 29 s, a normal launch).
3. A police car overtakes, brakes in front of Rivet and is spun round (A, 34 to 39 s). And when three police cars pin him to the kerb and shields and officers get out (Z2, 12 to 33 s), one understands at once that it is over. That is the city at its best.
4. The city looks alive and clean: people, light cones at dusk, smoke from the drains, streets one would like to walk into.
5. The route cards of the gauntlet: what waits, what it pays, one look.

## Where it bores (ten seconds in which nothing asks anything)
- **Wanted, and the police do not come:** 28 s after his car is gone (B), 20 s in front of the knot of officers (K). This is the worst boredom, because one expects the opposite.
- **The chase empties itself:** no lit police car in the picture from 14.8 to 22.0 s and from 45.3 to 60 s at wanted 3 (A, counted at four pictures a second). For chase-bites.
- **Krump and the hut:** ten seconds at a door (F, 39 to 50 s).
- **A walk through the city:** a minute in which nothing asks anything (M, the whole film). It is good to look at; nothing in it says that something could happen.
- **Any boss for a minute with the bot:** the bar goes down by a sixth, he dies, it is full again (E to I). A person plays better than the bot; still, the first minutes are like this.
- `--play-watch` noted no ten quiet seconds in any of the twelve fights. That fits the street and survival, which never let go of one. It did not see the hut, and it did not see the minute in which Rivet himself stood still (J): it is a floor, not a judge.

## The runs, for whoever looks again
All windowed, 1280x720, filmed with `node tools/film/take.mjs <scene> --out=<file> --unit=tick --from=<tick> --seconds=60 -- <flags>`. Boss flags `$A` = `--boss-brain=on --duel-kit=on --stance=on --bot=boss --bot-human`; street flags `$G` = `gauntlet -- --bot=average --pick-view --pick-hold=0 --waves=5`. Film second s is tick `from + 60 s` as long as no card is open.

| | Film | Scene and flags | Seed | From tick | Start |
|---|---|---|---|---|---|
| A | `hunted3_on` | `city_frames --drive=chase --drive-heat=3 --drive-seconds=70` | 4 | 60 | on |
| B | `hunted2_off` | `city_frames --drive=chase --drive-heat=2 --drive-seconds=70` | 5 | 60 | normal |
| C | `street_rifle_off` | `$G --start-loadout=machine_pistol` | 11 | 60 | normal |
| D | `survival_off` | `survival --bot=average --pick-view --pick-hold=0 --waves=5` | 3 | 60 | normal |
| E | `king_on` | `arena --boss=king $A` | 2 | 30 | on |
| F | `krump_on` | `arena --boss=krump $A` | 2 | 30 | on |
| G | `servo_on` | `arena --boss=servo $A` | 2 | 30 | on |
| H | `kronk_on` | `arena --boss=kronk $A` | 2 | 30 | on |
| I | `torque_off` | `arena --boss=torque $A` | 3 | 30 | normal |
| J | `torque_on` | the same with `--bot=average` (Rivet stands still) | 2 | 30 | on |
| K | `roamfoot_on` | `roam_probe --roam-take=chase --roam-seconds=70` | 2 | 60 | on |
| L | `street_bare_on` | `$G`, bare hands | 4 | 60 | on |
| M | `city_foot_on` | `city_frames --drive=foot --drive-seconds=70` | 3 | 90 | on |
| N | `range_off` | `range --demo` (by frames) | 1 | 1 | normal |
| O | `street_katana_on` | `$G --start-loadout=katana` | 12 | 60 | on |
| P | `drive_off` | `city_frames --drive=ride --drive-seconds=70` | 6 | 60 | normal |
| Q | `king_off` | `arena --boss=king $A` | 5 | 30 | normal |
| R | `street_plasma_off` | `$G --start-loadout=plasma_rifle` | 13 | 60 | normal |
| S | `roamfoot_off` | `roam_probe --roam-take=chase --roam-seconds=50`, 22 s | 2 | 1200 | normal |
| T | `roof_normal`, `roof_seenoff` | `city_frames --drive=chase --drive-heat=3 --drive-seconds=40`, 4 s; the second with `--seen-n44=off` | 4 | 1400 | normal |
| U | `start_slice` | `res://boot/quest1.tscn`, by frames, 12 s, nobody presses anything | - | 1 | normal |
| V | `start_real` | `res://boot/main.tscn`, by frames, 14 s, nobody at the stick | - | 1 | normal |
| W | `survival_sharp` | as D, `--crf=10`, 2 s | 3 | 2600 | normal |
| X | `servo_off` | `arena --boss=servo $A` | 5 | 30 | normal |
| Y | `krump_off` | `arena --boss=krump $A` | 5 | 30 | normal |
| Z | `kronk_off` | `arena --boss=kronk $A` | 5 | 30 | normal |
| Z2 | `hunted3_off` | `city_frames --drive=chase --drive-heat=3 --drive-seconds=70` | 8 | 60 | normal |

## What I had expected, and whether it held
I had expected mostly faults of drawing, because this run mended so many. It half held: about half of the list is drawing. Of the first four only the roof is.
I had also expected the switches to bring new faults with them. I saw none that is there only with `--n45=on`; but I did not play every scene both ways.

## Earlier work found and used
- `day.md` "Found and not yet given out", `plan.json` and all briefs still to come: what stands there is left out here, or named with "For ...".
- crowd-upright's report (Rivet on the roof, said twice), car-loose's `seed2_off.mp4` (the roof in a normal launch), n30 (size jitter of the men), n39 (the boss's full bar, `BossPhaseBack`), d8 (the owner's yes to the short death), n44 (`RivetSeen`), arena-edge, bar-clear, roam-health (the health card in the city: it comes when he is hurt; the boss arena could have the same one).
- `tools/film/take.mjs`, `tools/play/play.mjs`, `--play-watch`.

## Four stills shown to somebody who knows nothing of the game
They were asked only what goes on and what looks odd. Without a hint they named: the car drawn over the King, "I couldn't read his attack" (6); the officers as a tangle, "I can't tell who they are fighting" (9); rounds that "don't show who fired them" (14); both cars burnt-looking after one bump (28); Rivet at full size on top of his car (2). Of the stiff dead (11) they said only that the bodies lie in nearly the same pose and read as one clump: so that one is weaker in a still than in motion.

## Struck again after a close still
- "A taxi drives through Rivet" (city on foot, seed as in the table, 25.5 s): it passes behind him, his feet are below its wheels.
- "He does not fall when he dies": he does, for 0.8 s, small and half behind crates.
- My first film of Torque counts for the picture only: `--bot=average` puts nobody at the stick in the arena, Rivet stood still for a minute. **Who measures a boss with `--bot=average` measures an idle Rivet.**

## State
- **Lint** (`node tools/lint/lint.mjs`, whole): all 23 checks pass, tool tests included.
- **Unit** (`run_unit.mjs --select=test_crowd_readback`): 4 passed, 0 failed.
- **Scenarios:** not run, none is needed: only two documents changed. The full suites were not run.
- The game's code and data are byte for byte what they were at 97eaabcd1. My loggers were throwaway scenes and are gone from the project.
- `--play-watch` ran in the twelve street, survival and boss films A to R: 0 episodes. My fourteen headless measuring runs had 0 script errors. The film tool does not count script errors, so I cannot say it for the films.

## Written outside my own folder
Nothing in the repository. Films and stills in `C:/Users/kazda/kiro/gtai-masters/n45/look-whole/` with `frames.json`.

## For the owner to decide
1. **Shall a boss fight show Rivet's health, and one word when he dies?** I recommend yes: the same health card and the same one-line strip the city already has, and nothing else on the screen.
2. **Shall the dead stay lying while they are in the picture?** I recommend yes, if the frame time allows it; else let them go only when they are off screen.
3. **What does the game open with?** I recommend: put the actions in place before the card (the raw "[melee]" goes), and look at the painted title page behind `ux_title` with a view to switching it on. Both touch the start of quest 1, which was closed to this run.
4. The rest needs no decision; numbers 1, 2, 4 and 6 to 12 of the list are plain faults.

## What is weak in this look
- One run a scene, mostly one seed. "Once" in the list means once in one minute, not how often it is in the game.
- Bots play, not a person. They do not get lost, do not look about, and do not misread anything. What a player *feels* is my reading of the picture.
- Films have no sound here; nothing is said about sound.
- The films are pressed (crf 25). Thin pale things suffer first; the rounds on pale ground were looked at in a film of better quality too: it is the same there, small amber specks on cream which I find only when I search for them (W).
- What a player will not notice I left out; numbers 23, 26 and 31 are near that line.

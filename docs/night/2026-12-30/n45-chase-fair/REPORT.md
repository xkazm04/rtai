# n45 chase-fair: report

The arrest was already fair in one sense: there is nearly always a way out. What I mended is how the police cars park and what the officers do when he drives off. All of it sits behind `--chase-bites-n45` and `--they-come-n45`, both off by default. Worked 02:01 to 03:30.

## Now against before
1. **Police cars drive into other cars less.** A cruiser takes no place where a car already stands, brakes for standing cars and goes round them. Good driver, 30 chases: 109 times before, 57 now.
2. **Officers with him in their sights jump aside when he starts.** Fewer are run over: 35 before, 27 now (average driver 26 and 20).
3. **The road search of they-come no longer costs a hitch.** 4.1 ms in one tick at worst before, 0.75 ms now, and the cars drive the same ways.

## Can he escape an arrest?
Good driver, `--n45=on`, with my changes. An arrest here means officers aiming at his stopped car.

| who drives | seeds | arrests | had a way out | got away | car wrecked on the way | caught |
|---|---|---|---|---|---|---|
| a bot that looks for the gap, starts after 0.5 s | 11 to 40 | 19 | 19 | **17** | 2 | 0 |
| the same bot, starts after 1.25 s | 21 to 30 | 5 | 5 | **1** | 4 | 0 |
| a plain bot, holds one direction, starts after 0.75 s | 21 to 30 | 4 | 4 | **1** | 3 | 0 |
| one who sits still | 21 to 30 | 4 | 4 | **0** | 0 | 4 |

- **Your aim was about half for one who acts in the first second.** The searching bot is far above it, the plain one below. The searching bot tries out many ways in its head, so it is better than a person. The small rows are only four or five arrests each.
- **Nobody who sat still escaped.**
- **What stops him is his car, not a missing gap.** When he is stopped, his car has about a quarter of its health left (median 26 of 100). One touch on the way out often ends it.

## What I expected, and whether it held
- **No gap wide enough:** wrong. Before my changes 24 of 25 arrests had a way out (seeds 1 to 40 good driver, 1 to 20 average), and 20 of 25 got away. So "two of fourteen" in the report of chase-bites came from bots that did not know what the officers meant. I left the gap as it was.
- **Fewer cars in each other:** held for the good driver. For the average driver only the number fell, not the time (see the table).

## The table of chase-bites once more
Bots that do not know about the officers, `--n45=on`, seeds 1 to 30, before = `ac2be448d`, after = `a0a37dcf5`.

| | good, before | good, after | average, before | average, after |
|---|---|---|---|---|
| caught | 1 | 4 | 5 | 6 |
| wrecked / still running | 25 / 4 | 25 / 1 | 20 / 5 | 21 / 3 |
| boxed in over 2 s | 12 | 9 | 12 | 15 |
| longest time without a police car near, mean | 5.1 s | 4.6 s | 5.1 s | 4.7 s |
| police car in a car that is not police | 109 (57.9 s) | **57 (26.2 s)** | 100 (45.9 s) | **73 (44.5 s)** |
| police cars in each other | 15 (2.8 s) | 7 (1.8 s) | 17 (3.5 s) | **18 (6.2 s)** |
| rams | 92 | 86 | 121 | 121 |
| officers run over | 35 | 27 | 26 | 20 |
| police cars in walls | 0 | 0 | 0 | 0 |

- **Worse:** the average driver has police cars in each other for longer, 6.2 s against 3.5 s. Two chases (seeds 8 and 22) make up 4.1 s of it. I did not trace them.
- **The average driver's time in other cars** hardly fell because of seed 28: 8.6 s there is one patrol car of the street, no hunter, standing in another standing car near him. My rules are for the hunting cars.
- The normal start with only `--chase-bites-n45=on` was **not counted again**.

## The two small things of they-come
- **Road search:** 156 searches on seeds 1 and 2. Whole search: median 1.4 ms, worst 4.1 ms. Now spread over ticks: dearest tick median 0.48 ms, worst 0.75 ms. None of the 156 ways differs.
- **Two cars in a line stop in a line** (`eed5b229a`): seeds 16 to 40, police cars in each other 0 without it and 0 with it, 98 crew members out in both. It stays, by your rule. The case it was made for did not come up in these chases; only the unit test shows that it works.

## The hand-over to the fight on foot
- **Shield officers who turn plain: cause found, not mended.** In the street an ordinary foot officer is drawn by his number, so about half of them carry a shield they do not have. The fight then draws them as what they are. The place is `RigVariant.look_for`, outside my files.
- **Officers who vanish for a tenth of a second: not checked.** Seed 18 plays differently now; at tick 1985 he is still in his car, so there is no hand-over to look at.

## What landed, what I took back
- **`ac2be448d`:** the spread road search, the line rule, the bot that knows.
- **`a0a37dcf5`:** the places, the braking, the leap aside.
- **Taken back:** braking for slow traffic too. Chases with an arrest fell from 8 to 3 of 20.

## See it
`node tools/dev/run.mjs project/dev/chase_bites/escape_film.tscn --windowed --seed=30 --chase-react=75 --n45=on`

They have him at about 39 s, and he is out 2.4 s after that. Add `--chase-bites-n45=off` for the same chase without the new arrest.

Films in `C:/Users/kazda/kiro/gtai-masters/n45/chase-fair/`:
- `escape_last.mp4`: out at the last moment, between the house and the taxi. They stop him a second time, and there his car burns out.
- `too_late.mp4`: the same waiting time on another seed; they pull him out.
- `taxi_before.mp4` and `taxi_after.mp4`: same seed and camera. The difference is small and only in the last two seconds.

## Checks
- **Switch off, nothing changes:** the state hashes of each second are the same before and after, 30 s on seeds 1 to 3, with `--n45=on --chase-bites-n45=off` and with the normal start.
- **Lint:** all 24 checks of the commit hook pass at both code commits. A full `lint.mjs` with the slow tool tests was started at the end and stopped after four minutes without a result; it still has to be run.
- **Unit:** `test_crowd_readback`, `test_chase_fair_n45`, `test_chase_bites_n45`, `test_they_come_n45`: 26 passed, 0 failed. Before that also `test_cruiser_loose_n45`, `test_crew_doors_n45`, `test_block_men_n45`, green on the final code. The whole suite was not run, as the rules say.
- **Scenarios:** 18 passed, 0 failed: `city_chase`, `vehicle_drive`, `vehicle_carnage`, `vehicle_doors`, `vehicle_yield`, `city_replay`, `city_scare`, `rivet_city_fight` and the ten that name a quest. The whole suite was not run.
- **Load:** the computer was shared, CPU at 50 to 80 %, one engine of mine at a time. The counts do not depend on load; the milliseconds do, so each is the least of three runs.

## Written outside my own files
`project/features/police/hold_fire.gd`, `project/features/police/city_heat.gd` (one line), the new `project/features/police/crew_leap.gd`, the bots in `project/dev/chase_bites/`, two unit files, `docs/decisions.md`, `tools/debt/accepted.jsonl` (two lines for the size of the dev code).

## Found, not mine
- The shields above: a foot officer of the street should be drawn as a patrol officer.

## For you to decide
1. **How much health his car should have left when he is stopped.** This now decides an escape more than the gap does. I would let the car survive the first touch after an arrest and leave everything else. I changed nothing here, because damage and health were ruled out.
2. **The three switches together.** Turn `--chase-bites-n45` on only together with `--car-loose-n45` and `--cruiser-loose-n45`: a cruiser can go round a standing car only with the last one.

## Still weak
- Most chases still end in a wreck (46 of 60).
- Few arrests a count: 8 in 30 chases with the plain bots. A difference of two or three there means little.
- The average driver was not counted with the knowing bot after my changes, only before.

## What a player will not notice
The road search, and the line rule. The better parking is seen only by someone who watches the second and third police car.

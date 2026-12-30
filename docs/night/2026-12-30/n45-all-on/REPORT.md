# n45 all-on: report

"Tonight's set" below is what a normal launch gets once `yes-live` is in: `--n45=on` without stumble, seen-helper and car-loose.
"Off" is always `--n45=off`.

**In three sentences.** The game is better than this morning: with everything on the scene doctor named 8 faults in eight scenes then and names
1 in nine scenes now, against 26 with the night off (seed 1; the doctor was itself mended in between, which took away some of the 8). It is worse in one place I could count: the police ram Rivet's car less (38 rams in ten chases off, 23 on), so a chase bites less.
A player would first complain that his car can still get stuck between parked cars, where neither gas nor reverse frees it.

**Expected, and whether it held.** I expected clashes where several pieces changed what is solid: chase-clean, street-wrecks, free-spot,
torque-pin. I found one, and it was already known: under free-spot two of Torque's parked cars are drawn in one place and solid in another.
`yes-live` mends that first. **I wrote no stop file:** none of the sixteen switches showed a reason to stay off.

## Faults the doctor finds (20 s a scene, off -> tonight's set)
| scene | seed 1 | seed 2 |
|---|---|---|
| gauntlet | 2 -> 0 | 1 -> 0 |
| King | 2 -> 0 | 3 -> 0 |
| Kronk | 3 -> 0 | 4 -> 1, a small car in a van |
| Torque | 1 -> 1, a parked car in a wall | not run |
| Krump, survival | 0 -> 0 | not run |
| police chase on foot | 7 -> 0 | 0 -> 0 |
| city, start street | 5 -> 0 | not run |
| city, dock | 6 -> 0 | not run |

Not run: Servo (the doctor has no case for him), the claw course, downtown, turf. The doctor was itself mended today, so its counts do not
compare with the 11:00 table. It does not see King's car as a car (below).

**A normal launch without any flag** (seed 1, merged tree with arms-live): gauntlet 0, Torque 1, Kronk 3, police chase 7. In the street the
wave runs in and nothing looked wrong on a sheet of 15 frames of a 14 s film. The other scenes show every fault that "off" shows: their mends are not
in a launch without flags yet. They come with `yes-live`, so please look at Kronk and the chase once more after that merge.

## The play pass (windowed, `--n45=on`)
Street, King, Krump 60 s each; Kronk, Servo, Torque, survival, city drive, police chase 35 s each: no foe idle in reach, none stuck far off, no
10 s of nothing, no error line. The city drive in this pass has nobody at the wheel; driving was looked at in the chase films.

## Frame time (ms: median / 99th percentile / frames over 25 ms, after the first second; seed 1, three alternating pairs)
| scene | pair | off | everything on |
|---|---|---|---|
| street | 1 | 8.2 / 21.5 / 12 of 2882 | 10.2 / 24.2 / 28 of 3013 |
| street | 2 | 9.2 / 20.8 / 8 of 2914 | 7.7 / 20.2 / 10 of 3019 |
| street | 3 | 10.5 / 26.4 / 45 of 2909 | 10.6 / 23.5 / 19 of 3069 |
| king | 1 | 9.7 / 13.4 / 0 of 1725 | 6.3 / 8.7 / 0 of 1696 |
| king | 2 | 6.7 / 11.1 / 0 of 1690 | 6.0 / 9.8 / 0 of 1707 |
| king | 3 | 6.7 / 11.1 / 0 of 1687 | 6.0 / 9.2 / 0 of 1695 |
| city | 1 | 5.0 / 8.1 / 0 of 963 | 7.9 / 12.1 / 0 of 1005 |
| city | 2 | 4.6 / 7.7 / 0 of 964 | 4.8 / 7.8 / 0 of 976 |
| city | 3 | 4.4 / 8.1 / 0 of 955 | 5.2 / 8.7 / 0 of 961 |

No cost I would call real in the street or with King. The city's median is higher with the night on in all three pairs, by 0.2 to 2.9 ms, and
far under 16.7. King's first "off" run overlapped another run of mine, so leave that pair out.

## Clashes looked for
- **Quest 1's street with traffic and free-spot:** its own scripted pad plays it to the end with the night off, on, and with tonight's set. All six
  beats come at the same ticks, done at tick 19109; the end states differ, so the switches do reach it. One route only.
- **A stuck car,** ten car chases of 62 s, "stuck" = no stick held for 2 s frees it:

| | stuck | rams | chases that end wrecked / caught / undecided |
|---|---|---|---|
| off | 2 (25 s) | 38 | 9 / 0 / 1 |
| tonight's set | 3 (19 s) | 23 | 5 / 2 / 3 |
| tonight's set without chase-clean | 1 (8 s) | 28 | 9 / 1 / 0 |

  Ten chases cannot tell 3 from 2 or 1. They do show that the fault is still in tonight's launch; `--car-loose-n45` is the piece that mends it.
- **Police on foot,** seeds 1 to 5, everything on, after small-faults came in: no fault counted.
- **The street hunt:** 38 runs with bots at random, boss waves, survival and a normal launch among them: one fault, older (below).

## For the page
In `C:/Users/kazda/kiro/gtai-masters/n45/all-on/`, listed in `frames.json`, 720p, 18 s, each pair the same seed, tick and bot:
street (seed 1), Kronk with his cultists (seed 1), a police chase in the rain (seed 5). A King pair is there as a spare.
I looked at a sheet of 20 frames of every take and at close-ups of the street, Kronk, King and the roadblock, not at the films at full speed.
They were filmed before arms-live was merged, but `--n45=on` already had its three switches. Rivet's newly painted neck is not in them.
The first city take (seed 2) was thrown away: the bot sat among parked cars for 12 s without trying reverse.

## Landed
`quest_street` in `project/dev/together/`. `night_umbrella.gd` needed no change. Nothing in the game was changed, nothing taken back.

**See it:** `node tools/dev/run.mjs arena --windowed -- --rigs --boss=kronk --bot=boss --boss-brain=on --duel-kit=on --stance=on --seed=1 --n45=on`;
the quest: `node tools/dev/run.mjs quest_street --n45=on`

## Checks
- Lint: in full by the commit hook, green. One debt line signed: the probe.
- Unit and scenarios, `--changed` against `4b4e93b50`, the `int-n45` I merged: nothing to run, a dev probe reaches no test. The two unit files of the
  switches: 15 passed after the merge.
- Against today's `int-n45`, which has moved on, 53 scenarios are chosen because of other pieces' files: 22 ran and passed, then my time limit stopped them.

**Outside my folders:** one line in `tools/debt/accepted.jsonl`.

## Found, not mine
- **King's car drives into a parked sedan and stays in it for seconds** (seed 1, from about tick 960, everything on; `king_s1_on.mp4`, second 11). Nothing in
  `project/features/bosses/king/` asks where parked cars stand; the car moves in `king_moves.gd:126`. Older than today.
- **Officers at a roadblock stand still while Rivet squeezes past them** on the pavement (`city_s5_on.mp4`, about second 12; seen on stills three a second, so a shot in between could have escaped me).
- Kronk's cultists are as dark as he is: one who walks in front of him is hard to see.
- Kronk's arena, seed 2, about tick 1080: a small car stands 42 % inside a parked van, with the night on and off.
- A thug who dies in a blast is 1.2 m further on in the next tick (hunt seed 921, tick 6034; with the night off too).

## For the owner
Turn `--car-loose-n45` on as well? **I recommend yes.** It is the mend for the first thing I expect a player to complain about, and its own count is 13
stuck cars in thirty chases before, none after.

## Still weak
- Nobody played it by hand; every run is a bot.
- The chase numbers are ten seeds, the doctor's one or two.
- `yes-live`, neck-stand, first-poses and cruiser-loose came after my merge and are not in anything here.

# n45 together: report

**Now against before**
- With everything on, the doctor finds 8 faults in eight scenes (seed 1); without, 27. One of the 8 is new:
  two police cars in each other in the chase.
- Two places where today's pieces tripped over each other are mended: a boss wave no longer throws a script error, and three
  thrown wrecks with Torque in the gap no longer hold Rivet.
- Still open: everything together costs about 8 % more frame time in the street, and two police cars can stand in each other.

**Expected, and whether it held.** I expected drawings that fall back to the old look or draw over one another. I found none in
what I looked at. The clashes were in the rules: who is solid, and who is in a wave.

**Earlier work used.** The reports of the day; the vault of the player lane, whose table already had a height for `car_wreck`;
the hunt's random player; the walk-in probe. Spread-in and road-ahead had already answered question 3 of the brief.

## The table (seed 1, off = `--n45=off`, on = `--n45=on`)
| scene | looked at | faults off | faults on |
|---|---|---|---|
| gauntlet | doctor 30 s, film 16 s | 3 | 0 |
| King | doctor 30 s | 3 | 0 |
| Torque | doctor 30 s | 1 | 1, the same: a parked car in a wall |
| Kronk | doctor 20 s | 3 | 0 |
| dev arena, claw | doctor 30 s | 5 | 4, the same: foes put back in place at once |
| city, on foot | doctor 20 s | 5 | 0 |
| police chase | doctor 20 s | 7 | 3: two cruisers in each other, a SWAT man who is suddenly there, a riot cop who slides 1 m |
| survival | doctor 20 s | 0 | 0 |

**Trees.** The first three fights and the claw row were seen on `4e787f6f6`, with the hoop still on. Kronk, the city, the chase, survival, the
films and the frame time are from after "the hoop is taken back", with `--armed-body-n45=off`.

**Errors.** Headless smoke, 45 runs over all modes and dev scenes: none fails, no error line that only the switches print. 35 of
the runs are from the older tree. Two failed there because I was editing the code under them; they passed when run again.

**Frame time** (gauntlet, seed 1, two waves, one pair on a shared computer): 16.2 -> 17.5 ms a frame; when wave 2 opens
24.6 -> 26.0; frames over 25 ms 170 -> 271 of about 3000. One pair is a hint, not a measure.

**How waves arrive** (seeds 1 to 5, two waves each): men who appear in the picture 55 -> 0 of 152; three within 2 m 28.8 -> 16.9 %;
Rivet's first blow hits 1 man on average, never three, in both. A wave lasts 16.3 -> 21.2 s and costs 17.0 -> 22.4
health. Ten waves cannot prove that, but watch it: the pieces were each called "about as hard" alone.

## The brief's four questions
1. **The slam on the run.** Not filmed in a real fight: in 45 s of gauntlet and 45 s of King the bots never slammed while running. In the
   dev arena with real foes it tears without the switch (12 times in 30 s, 31 px of air) and never with it, on the same course.
2. **Pink legs.** Not seen in play. In the street torso and legs have one colour (`blows_on_the_run_street.png`). Against King
   and Torque the bots never had him drawn as two halves, so the pink cannot show there. With a hand on the pad it might: not tested.
3. **Bunched officers, the swapped block.** Mended today by spread-in and road-ahead; the first is confirmed above with everything
   on. I did not film the block again: road-ahead's pair shows it.
4. **The pocket.** Before the mend he could not always get out. With Torque starting in the gap he was still inside after 12 s in the
   narrower pockets if he rolled; with Torque standing still, never. Now he vaults the wreck beside him: out in 0.55 s in 18 of
   18 staged pockets, square or turned. Before the mend, in five random boss-wave fights (seeds 206 to 210) wrecks never closed a pocket, so it is rare.

## Landed
- `VaultHulls`, under `--street-wrecks-n45`: Rivet vaults a thrown wreck, at any angle, by the rules of a parked car.
- `SquadWalkInBerths.slow`: a boss in the wave has no roster row and is left out (seed 205, `--gauntlet-boss=on`).
- `project/dev/together/`: the pocket probe and the slam watcher. **Taken back:** nothing.

**See it:** `node tools/dev/run.mjs gauntlet --windowed --seed=1 --bot=average --n45=on --armed-body-n45=off`; the pockets:
`node tools/dev/run.mjs pocket_probe --part=staged --n45=on`

## Checks
- Unit `--changed=int-n45`: 210 passed, 0 failed. Scenarios `--changed=int-n45`: 44 passed in three parts.
- Lint: in full by the commit hook, green.

**Outside my folders:** `vault_probe.gd`, the new `vault_hulls.gd`, `street_car_solids.gd` (`_vault`), `squad_walk_in_berths.gd` (one
condition), two test files, `docs/decisions.md`, `tools/debt/accepted.jsonl`. `night_umbrella.gd` needed no change.

## Found, not mine
- Two waiting cruisers stand in each other (chase, seed 1, tick 872, 46 %; not in the run without the switches, which takes another course; `chase_two_cruisers_on.jpg`). free-spot and
  no-standoff both name this fault as older and open.
- A SWAT man is suddenly there in the chase (seed 1, tick 932; tick 886 without the switches); walk-in covers the gauntlet and survival only.
- Torque can pin Rivet between himself, a parked car and the kerb for 3.8 s (seed 206, tick 2290). Older, no wreck needed.
- The random player stood 17 s in the gap between a street prop and the kerb wall (seed 210, x 47, y -5.6). I did not find out
  whether he could have walked out.

## For the owner
Nothing new. Solid wrecks go on by default today; I recommend that only together with this mend, which is on the same switch.

## Still weak
- Not done: the play pass, Krump and Servo in a window, driving a car by hand or bot in the city, the doctor's `all`.
- One seed a scene. I looked at stills and film sheets, not at a fight at full speed. Nobody played it by hand.
- He vaults a wreck only once it lies still, and not where a second wreck or a wall is behind it: a double ring would still hold him.
- The mended vault was seen in numbers and tests, not on film.

# n45 king-cars: report

Switch `--king-cars-n45`, off by default, on under `--n45=on`. Worked 19:20 to 20:28 on 30 December 2026.

## Now against before
1. King's car hits a parked sedan and knocks it away: it crumples, turns and slides, and his charge goes on at full speed.
2. Before, he drove into it and stood in it: 40 times in ten fights, 62 s in all, the longest 6.7 s. Now never.
3. Where the sedan can go no further (a planter, the kerb), he pushes it along or stops at it. He was never held.

## What I expected, and whether it held
- *That it might be too rare to mend.* No: it happened in 8 of 10 fights.
- *That a shoved car would need new machinery.* Only the contact itself. The blow, the turn, the dents and the slide are the game's own.
- *That he would have to learn to drive round cars.* Not needed: "held" (walking for a second without getting anywhere) is 0, off and on.

## Earlier work found and used
all-on's film and lead; torque-walls and street-wrecks (what is solid and who asks); car-loose (a car as one whole box); boss-beat's
log of many fights in one run. `king_detour.gd` was not needed.

## Landed
- `KingCars` (`project/features/bosses/king/king_cars.gd`): the contact. Only the first touch is a blow, after that he pushes.
  He dents a car but never wrecks it, because Dent seizes these two. It hurts nobody: no car in this arena does.
- `KingHull` (same folder): how far two turned boxes stand in each other.
- `KingCarWatch` (`project/dev/boss_beat/car_watch.gd`): the count, inside the existing `tools/bosses/beat.mjs`.

**Taken back:** the first form struck the car anew every tick. Wedged at the kerb, the sedan swung to and fro (seen on film, seed 6).
**Not built:** the plain way (he stops at every car and drives round), so there was no comparison of two ways. The first way worked.

## See it
`node tools/dev/run.mjs arena --windowed -- --rigs --boss=king --bot=boss --boss-brain=on --duel-kit=on --stance=on --seed=1 --n45=on`
(the charge comes 16 s in; before: add `--king-cars-n45=off`).
The count: `node tools/bosses/beat.mjs --boss=king --seeds=1-5 --s=150 --bots=human --flag=--king-cars-n45 --out=<dir>`, `cars` in its JSON.

## Measured, off -> on
| | average bot, seeds 1-10, 150 s each | bot that keeps its distance, seeds 1-6, 120 s each |
|---|---|---|
| times his car stood in a parked car | 40 -> 0 | 33 -> 0 |
| ticks of that | 3708 -> 0 | 1720 -> 0 |
| longest | 404 ticks -> 0 | 335 ticks -> 0 |
| charges that end in one | 7 of 134 -> 0 of 134 | 5 of 30 -> 0 of 31 |
| ticks he was held | 0 -> 0 | 0 -> 0 |
| his blows a minute | 23.6 -> 23.6 | 19.9 -> 19.8 |
| of those, reached Rivet, a minute | 14.6 -> 14.8 | not worked out |
| health Rivet lost, all fights | 3745 -> 3818 | 774 -> 762 |
| his largest step in a tick | 0.38 -> 0.38 m | 0.30 -> 0.32 m |
| ticks a sedan stood in a planter | 0 -> 0 | 0 -> 43 |

- **Length of the fights:** neither bot wins in that time. The parrying bot wins all ten (seeds 1 to 10, 50 to 83 s), to the tick the same off
  and on, but he never leads King to the cars. So there is no won fight in which a car was hit.
- **On, a car at a wall touched his:** 9 stretches in the ten fights, the longest 68 ticks. I filmed a like one of 76 ticks (seed 5 of
  the second bot): he ploughs the sedan along the kerb and keeps moving.
- **Switch off:** the state hash of all ten fights equals the one from before my change.

## Films, looked at frame by frame
Seed 1, off and on, same tick and camera, 9 s; a still pair; 3 s of him pushing a car along the kerb. What is wrong in them:
- The sedan goes from clean to badly dented in one frame; there is no state between.
- At the moment of contact his raised bonnet is drawn a little over the sedan's near edge.
- The sedan slides out of the picture on the right, so one does not see it come to rest.

## Checks
- Lint: all 23 checks pass (the commit hook, full), on the final code.
- Unit: `test_king_cars_n45` (7 tests) and `test_crowd_readback`, 11 passed, on the final code. Eighteen files about King, the boss fight and
  the flags: 139 passed, before the last change (one blow a contact); of those only the two named above ran again.
- Scenarios `arena_squad` and `car_combat`: passed, on the final code. No quest scenario: the hook exists only for King, with the switch on.
- Full suites: not run, as asked.

**Outside my folders:** `boss_hook.gd` (one line that adds the hook, one comment line shorter: only there are the stage and the fight both
known), the flag row, `project/dev/boss_beat/`, the unit test, `docs/decisions.md`, one file's rise in `tools/debt/accepted.jsonl`.

## Found, not mine
- **Rivet and King on foot walk through these two sedans**: they are in the car service but not in the arena's walls. King on foot stood in
  one for 31 ticks in the ten fights, 245 in the six (394 with the switch on).
- **King's car stands in the planters at the kerb**: 11054 of 84885 ticks off, 10181 on. For walls he counts as a circle of 2 m; his car
  is 6.6 m long.

## For the owner
Turn it on? **I recommend yes**, after one fight by hand near the two sedans at the east end.

## Still weak
- A shoved sedan slides through Rivet and the gang without touching them.
- Two sedans, one arena; nobody played it by hand.

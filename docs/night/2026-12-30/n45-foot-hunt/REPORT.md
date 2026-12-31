# n45 foot-hunt: report

`--foot-hunt-n45` works and is committed on `n45-foot-hunt`: off by default, on under `--n45=on`, free roam only. Worked 00:47 to 02:00 on 31 December 2026.

## Now against before
1. **Officers who shoot at Rivet on foot come for him.** On look-whole's seed 2 the first one reaches him 16 s into the hunt, before 46 s. On seed 6 it was never, now 11 s.
2. **The wanted level no longer falls while they fire at him:** 4 times in 40 hunts before, 0 now.
3. **The heap is only partly gone.** The officers no longer mill about at the corner. In the fight itself they still stand in one another about as long as before (48 to 45.5 s, all pairs in 40 hunts).

## The cause
An officer fires from 20 m (`project/features/city/sim/sim_cops.gd`), but the police count Rivet as seen only within 10 m (`sight_m` in `project/data/tables/heat.json`).
In between, officers shot at him and still searched the place where he was last seen, 17 m from him on seed 2.

## What I expected, and whether it held
- **One cause for the waiting:** held. All 35.7 s of the waiting outside a fight had it.
- **That it is common:** not held. The long wait came in 2 of 40 hunts, both from look-whole's own starting place (10 seeds). In two more streets one round was fired and the level fell all the same.
- **That it gets harder:** a little. See the table.

## Earlier work used
look-whole number 9 (seed and commands), n18 heat ladder, n40 roam (the fight takes six officers), block-men (its order to walk to a place), chase-bites (cars only, untouched).

## Landed
- `FootHunt` (`project/features/police/foot_hunt.gd`), asked by `CityHeat`. A round fired at him moves the place they are sent to onto him, as long as an officer within 20 m keeps him in sight. It does not make more crimes witnessed.
- Officers the fight has no room for, who stand in another man, step to a free place on the ring round Rivet.
- `foot_hunt_probe` (`project/dev/foot_hunt/`): the count.

## Taken back, or not done
- Going round a fighter on the run up: 7.6 to 6.4 pair seconds on six streets. Not proven, so removed.
- A longer `sight_m` for everybody: rejected without building it. A constable strolling by at 20 m would then see him too.
- **The brief's "the others spread and cover" is not built.** They only step out of one another.

## See it
`node tools/dev/run.mjs project/dev/n40_roam/roam_probe.tscn --windowed --roam-take=chase --roam-seconds=50 --seed=2 --foot-hunt-n45=on` (from about 11 s; `=off` for before).

The count: `node tools/dev/run.mjs foot_hunt_probe --hunt-out=<abs .json> --hunt-streets=102,106 --hunt-arms=off,on`.

## Measured
Normal start, 60 s a hunt, wanted 1 to 3, the average bot. "First 30" is twenty streets and look-whole's start on seeds 1 to 10; "new" is ten streets I had not looked at before.

| | first 30, off | on | 10 new, off | on |
|---|---|---|---|---|
| two or more see him, nobody within 10 m, no fight on | 102.7 s | 62.2 s | 14.1 s | 18.2 s |
| nobody comes nearer nor takes a new place | 38.9 s | 4.9 s | 7.5 s | 1.7 s |
| of that, sent to an old place | 35.7 s | 0.1 s | 0 | 0 |
| level fell under fire | 4 | 0 | 0 | 0 |
| hunts in which nobody reached him | 3 | 1 | 1 | 0 |
| standing officers who face over 60 degrees away | 317.7 s | 231.8 s | 87.1 s | 84.0 s |
| in one another: street officer and fighter | 29.3 s | 17.5 s | 6.3 s | 6.1 s |
| in one another: two fighters | 11.0 s | 19.3 s | 1.4 s | 2.6 s |

- **On the new streets the waiting did not improve** (14.1 to 18.2 s). None of them had the fault for long. The 7.5 s there were one fight on one street; I call that chance.
- **Harder:** health lost a minute hunted 56 to 59, all causes together, traffic too. Falls 3 and 3 in 40 hunts.
- **With `--n45=on`,** six streets, 45 s: waiting 76.9 to 16.9 s, standing about 30.6 to 0.7 s, level falls under fire 2 to 0. Officers in one another rose from 1.7 to 4.1 s.
- **Switch off:** the state hashes of all 30 first hunts equal the ones taken before I changed the game.
- **Time a tick:** not comparable tonight, so not claimed.

## Checks
- **Lint:** all 24 checks pass.
- **Unit:** 73 passed, 0 failed, in twelve files, `test_crowd_readback` and the seven new tests among them. No full suite.
- **Scenarios:** `arena_city`, `city_chase`, `city_replay` and `quest1_city_cover` pass. The other quest scenarios were not run: `CityHeat` makes `FootHunt` only without a quest meter, and a unit test holds that.

## Outside my folders
`project/boot/roam_world.gd` (two lines), `project/data/tables/launch_flags.json` (the row was missing, I added it), `project/dev/foot_hunt/`, `project/tests/unit/test_foot_hunt_n45.gd`, `docs/decisions.md`, `tools/debt/accepted.jsonl` (five lines).

## Found, not mine
- **A squad gets out between two cars and is penned there:** `still_on.jpg`, seed 2, about tick 1260. Four officers stand in a row between the ambulance and their cruiser, painted over the ambulance. The crew's way out is in `project/features/vehicles/` and `project/boot/city_crew_exit.gd`.
- **Two fighters stand in one another** in the same picture (two shields, 5 s on seed 2, normal start). With `--n45=on` it is 0.4 s; I take that to be `--riot-mill-n45`, not checked alone.
- **On street 6 at wanted 1 no officer ever comes near** in 25 s, off and on. That is a matter of who is sent.

## For the owner
**Turn it on? Yes, together with `--riot-mill-n45`.** Being shot at from a corner by people who never come is gone, at a small price in health.

## Still weak
- **What a player will not notice:** the officers' new places on the ring. The count falls by a third, and I have not seen it on film.
- Officers beyond the six still stand 5 to 7 m off and shoot. They do not take cover.
- Escaping on foot is harder within 20 m and in their sight. I did not measure an escape, and nobody has played it by hand.

Takes in `C:/Users/kazda/kiro/gtai-masters/n45/foot-hunt/` with `frames.json`: seed 2 off and on, 720p, 12 s from tick 780. I looked at eight pictures of each and one still, not at every frame.

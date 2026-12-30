# n45 dead-stay: report

Worked 16:48 to 18:17 on 30 December 2026. The dead part is done; the officer part was built, measured and taken back.

## Now against before
1. In a police chase the dead passers-by and officers of the city's crowd stay where they fell. Before, each vanished 8 s after he died, in plain
   view, and only his blood stayed.
2. This holds in every normal launch and needs no switch, because it only draws. `--bystander-steps-n45=off` shows the before.
3. An officer in a car: nothing changed. The mend I built gained nothing, so `--dead-stay-n45` does not exist.

## What I expected, and whether it held
- *Expected: four causes (a pin that ran out, a slot given away, the hand-over, a clean-up).* Only one happened: the clean-up of the
  city sim. All 15 different cases were dead men, 8.0 s after death. No living or lying person went out of the picture.
- *Expected: the two cases of chase-clean are open.* Under `--n45=on` they were already mended by `CrowdRemains` (bystander-steps). chase-clean counted
  without a window and could not see the kept bodies. In a normal launch the fault was there.
- *Expected: officers stick inside cars.* Hardly, near Rivet: one for 0.7 s in twelve chases by car, none in ten on foot. Those my first count
  showed for up to 22 s stand beside a cruiser, against its side.

## Earlier work found and used
`CrowdRemains` (n45 bystander-steps), `StreetDeadRest` (n10), the lab `chase_clean` and the scene doctor, `CityCarCells` (n45 no-standoff), the
crew's "getting out" (n45 free-spot).

## Landed
- `CrowdRemains` is on in every launch.
- When more than 48 bodies lie there, the one furthest off goes first, no longer the oldest. The same for the bodies kept from the near drawings
  (`StreetDeadRest`). I built no fade: a body goes only as the furthest of more than 48.
- The scene doctor now reports a dead foe of the fight whom nothing draws. It found none.
- `chase_clean_probe` counts who goes out of the picture and who is inside a car (`stay` in its output).
- `roam_probe` takes `--frames=<json>`.

## Taken back
`CarLeave`: it sent officers under a slow or standing car out on a free side, and closed the ground under a car only once it was empty. Officers inside
the drawn car for over 0.5 s, within 40 m of Rivet, by car: seeds 1 to 12 without it, 1; with it, 7 over the same seeds, in three successive forms.
The last form alone, seeds 7 to 12: 0 without, 2 with (0.6 s each). The chases take another course with it, so this does not prove harm; it is no gain.

## See it
`node tools/dev/run.mjs project/dev/n40_roam/roam_probe.tscn --windowed -- --roam-take=chase --seed=1`
(before: add `--bystander-steps-n45=off`). The passer-by on the pavement at 1012,1026, tick 552.

## Measured
| | before | now |
|---|---|---|
| **In a window, normal launch:** dead that vanish in view, seed 1 (22 s) | 2 | 0 |
| unseen seeds 11, 12, 13, 14, 15 and seed 2 (30 s each) | 0 | 0 |
| The rest of the doctor's list, seeds 1, 11, 12 | 5, 7, 9 | 5, 7, 9 (the same) |

- **The unseen seeds prove little:** nobody vanished in them before either. The seeds that do lose bodies in a normal launch are 17 (ticks 1692, 1736)
  and 20 (tick 1393); I found them too late to show them in a window. The proof before against now on the screen is seed 1 alone.
- With `--n45=on`, now, seed 7, 45 s in a window: the doctor finds nothing at all.
- What the sim lets go in the picture, no window, 60 s, `--n45=on`: on foot, seeds 1 to 10, 3 bodies (seeds 6, 7, 7). By car, seeds 1 to 12, 7 bodies
  (seeds 2, 7, 12). Every one of these the view now has to keep; by car I did not check that in a window.
- Normal launch on foot, 30 s, no window, seeds 13 to 20: 3 bodies (seeds 17, 17, 20).
- Frame time, chase on foot, seed 1, windowed, in the order off, on, on, off: mean 5.76, 6.00, 5.93, 6.15 ms; 99th percentile 12.7, 13.9,
  12.8, 14.0 ms; frames over 25 ms 5, 6, 9, 9. No difference beyond the noise.

## Checks
- Lint: all 23 checks pass (the commit hook, last commit).
- Unit, six files beside the change (`--select=`): 56 passed, 0 failed.
- Scenarios, five that play it, one a quest: `city_chase`, `corpse_horde`, `crowd_react`, `quest_collect_call`, `rig_stress`: all ran ok. The time limit
  of `rig_stress` was **not judged**: 1.003 ms against 1.000 with three other runs on the computer.
- Not run: the wide suites, as Athena asked at 17:36.

## Written outside my own folders
`project/features/crowd/crowd_remains.gd`, `project/features/characters/street_dead_rest.gd`, `project/dev/{chase_clean,scene_doctor,n40_roam}/`,
`project/tests/unit/test_crowd_remains.gd`, `docs/decisions.md`, `tools/debt/accepted.jsonl` (5 lines). No quest file. `StreetDeadRest` also draws in quest 1, but
differs only past 48 kept bodies.

## Found, not mine
All in a normal launch, by the doctor; the takes show the first:
- Two cruisers stand nose to tail as one long car (seed 1). `--chase-clean-n45` mends it.
- Officers stand in Rivet's parked sedan for 0.3 to 0.9 s (seeds 1, 11, 12) and are suddenly there beside a cruiser (same seeds).
  `--free-spot-n45` and `--chase-clean-n45` are aimed at both; seed 7 with everything on is clean.
- The ambulance at 995.6,1031.1 is painted over an officer in front of it (seeds 1, 11, 12).
- A startled passer-by slides 1.7 to 2.4 m on one drawing (seeds 1, 11). `--bystander-steps-n45` is aimed at it.
- A riot officer slides 1.4 m (seed 12, tick 1752): the slide chase-clean named.

## For the owner
Nothing to decide for this piece. The list above is a reason to turn on `--free-spot-n45` and `--chase-clean-n45`: I recommend it.

## Still weak
- The flag `--bystander-steps-n45` now has two meanings: `on` adds the steps, `off` also takes the kept dead away.
- A kept body without a near drawing is a copy of the far, small figure; it stays that way when Rivet comes close.
- No test shows a kept body on the screen; that rests on the window runs.
- The rare officer who is carried along under a rolling cruiser is still there.

Takes: `C:/Users/kazda/kiro/gtai-masters/n45/dead-stay/` with `frames.json`. The pair for a card is `card_before.jpg` and `card_after.jpg` (seed 1, same
start, tick and camera). I looked at stills of the films, not at them moving.

# n39 vehicles: report

Flag: `--cars-n39=on` (default off, sim; also on under `--n39=on`, an explicit `--cars-n39=off` wins).
Nobody drove it by hand tonight: every statement about feel below comes from a scripted stick, numbers and
filmed takes I looked at. That is the main limit of this report.

## Design note in three lines

- The base car was on rails (0.7 degrees of slip on a 26 m radius at 20 m/s) until the handbrake, and the
  handbrake un-swung itself: a tap turned the nose 51 degrees and the car ended on 26.
- Nothing on the car answered speed (fixed camera with 0.96 s of road at top speed, no smoke, no lamps), the
  last crash turned the car into an explosion with no warning, and no police car hunted a moving car.
- Chosen: keep the deterministic handling model and add five optional preset fields (preset `n39`), then
  motion cues, then the crash (jolt, glass, a fuse), then police cruisers that hunt, all behind one flag.

## How it plays now against the base

- A corner: lift and turn holds a lane at 22 m/s where the base ran across the road into the far kerb.
  Floor it through the corner and the tail steps out 13 to 18 degrees with smoke; lift and it grips again
  within 0.75 s. Hold lock and throttle and it becomes a donut.
- The handbrake: the car goes where the nose was swung (keeps 46.5 of 50 degrees), and held it swings
  past 90 into a bootleg turn (137 degrees in 0.8 s). The base died sideways at 84.
- Speed: the camera pulls back from 36 to 26 px/m and leads 10 m; tyres smoke in a slide and off the line;
  brake lamps light; the body leans a few degrees into a gripping corner.
- A crash: a hard hit holds the clock 4 ticks and drops glass; a clipped corner turns the car off the wall;
  a scrape throws amber sparks; a car at its second damage state trails soot. The hit that would have
  wrecked it lights it instead: it burns 4 s on a growing flame, still driving, then blows and takes cars,
  traffic and people near it with it.
- A chase: from wanted level 2 up to two cruisers join on Rivet's trail, take the corners he took, ram
  his rear quarter, drop back for a beat and come again, and stop across his nose when he slows. In the
  base, 30 s at wanted level 3 cost the car 0 hp.

## What landed

| commit | what the player gets |
|---|---|
| `3ee305350` | the n39 handling preset; speed camera, tyre smoke, brake lamps, drawn lean; wall clip spin, hard-crash hold, glass, scrape sparks, soot; the crash fuse and its blast; the numbers tool and the drive reel |
| `f04c499ee` | police cruisers that follow, ram and pin (`VehiclePursuit`); cruisers strike no pedestrians |
| `b6689127e` | `slide_visc` 2.2 (a flat-out corner holds its line); the pin rounds the flank and stops across the nose; cruisers cap their closing speed; wheelspin smoke off the line; shards that triangulate at city coordinates |
| `e00576495` | the fuse and the cruisers act only in the free-roam city (quest stages and arenas keep theirs) |
| `0d6047b12` | scripted drivers (arrivals, cruisers) lift in a corner under the flag; a roof bar (reverted in the next) |
| `82894c984` | cruisers slow for a bend on the trail and ease off after a ram; the roof bar removed; a slower chase take |
| the closing commits | this report; tests for the cruisers' bend and ease-off rules |

Tried and changed or reverted:

- **Reverted: a flashing roof bar on hunting cruisers.** The police card already shows a lit bar when it
  moves, the paper half does not show on its cream roof, the blue half is a few pixels. Not better.
- `power_yaw` 1.12: no slide at all (the restore yaw ate it). 1.3 is the value that slides.
- `slide_visc` 1.6: the flat-out corner opened its line by half and ended in the far kerb. Now 2.2.
- A burning car that blew on any further knock: it blew on its own rebound. A lit car now keeps its fuse.
- Aiming the pin straight at Rivet's nose from behind: the cruiser drove through his boot. It rounds the flank.
- Cruisers closing at 32 m/s on a braking car: capped to 7 m/s at the bumper plus 0.35 per metre of gap.
- Cruisers that ran through their own riot line (and raised Rivet's heat): they strike nobody now.
- Cruisers flat out on the trail: 4 sent, 4 wrecked and blown in 30 s, and at a slower pace they never reached
  him. A bend within 20 m is now entered at 9 m/s: 2 sent, 0 blown. Then they rammed without pause (100 hp
  in 30 s on a bot that does not dodge): they now ease off 80 ticks after each hit.
- Glass as triangles: 33 000 triangulation errors in one 30 s take (a 4 px polygon 60 000 px from the origin).
  Now short fat strokes; the wreck shards are drawn under a transform.

## See it in one command

```
node tools/dev/run.mjs project/dev/n39_vehicles/car_reel.tscn --windowed -- --car-reel=handbrake --cars-n39=on
```

Takes: `corner`, `handbrake`, `power`, `crash`, `bootleg`, `traffic`, `chase`, `chase_slow` (`--cars-n39=off`
is the before with the same stick). To drive it: the game with `--drive-start=toner_room --cars-n39=on`
(key 1 gets in). Numbers: `node tools/dev/run.mjs project/dev/n39_vehicles/car_numbers.gd -- --cars=on`.

## Numbers, sedan, before -> after

| | before | after |
|---|---|---|
| 0 to 20 m/s / 0 to top (95 % of 28 m/s) / braking from top | 2.62 s / 3.80 s / 21.5 m | unchanged (engine and brakes untouched) |
| turn radius at 12 / 20 / 28 m/s, full lock, speed held | 9.4 / 26.1 / 51.2 m | 5.5 / 15.3 / 30.0 m |
| slip angle in a held corner at 20 m/s | 0.7 deg | 1.2 deg (grip) |
| flat-out corner from 20 m/s, slip after 90 deg of turn | 0.6 deg | 18 deg |
| flat-out, lock held 3 s | 28 m/s on a 51 m radius | a donut: 30 deg slip, 8.8 m radius, 13 m/s |
| handbrake tap 0.35 s at 20 m/s: swing -> heading kept after 2.5 s | 50.6 -> 25.8 deg | 49.9 -> 46.5 deg |
| handbrake held 0.8 s at 20 m/s: swing | 83.7 deg | 136.9 deg |
| slide after the handbrake release | 0.50 s | 0.45 s |
| corner take, 22 m/s entry, same stick | wide to x 902, 52 hp lost on the parked car | lane held (x 909), 0 hp |
| handbrake take, 28 m/s entry, same stick | 52 hp lost, never makes the street | 0 hp, back at 25 m/s by the next junction |
| 30 s chase, heat 3, the block at 8 to 10 m/s corners (filmed) | 0 cruisers, 0 hp lost | 2 cruisers, 0 wrecked, 26 hp lost, one hit turns the sedan 26 deg |
| 30 s chase, heat 3, 12 to 14 m/s corners (filmed) | the shipped car wrecks at the first junction | 2 cruisers, 0 wrecked, 33 hp lost |
| frame rate, 720p, vsync off, traffic take (machine loaded by 9 lanes) | 482 and 713 fps | 558 and 517 fps: no cost over the noise |

## First-minute list

| a player would miss | base | now (flag on) |
|---|---|---|
| weight and grip | rails, wide arcs | tighter arcs, a drawn lean; still no weight transfer under braking |
| slide | handbrake only, snaps back | throttle-on slide, a handbrake that commits, a bootleg turn |
| camera looking ahead at speed | fixed 48 px/m, 7 m lead | the speed camera as default (existing w07 work, switched on) |
| skid marks | there | unchanged |
| body roll or squash | none | lean only (up to 6 degrees of drawn yaw); no squash |
| headlights and brake lights | headlights at night on sim traffic only | brake lamps on service cars; the driven car still has no headlight cone at night |
| damage that shows | two damage cards + wreck | plus soot off a D2 engine, glass, the fuse flame |
| sparks on a scrape | a spark per knock | a stream of amber sparks while the hull drags above 6 m/s |
| smoke | wreck smoke | tyre smoke in slides and off the line |
| engine note following speed | there (audio_hooks) | unchanged |
| the crash answering with a jolt | shake | plus a 4-tick hold on 22+ hp hits and a spin off a clipped wall |

## Shared edits

- `project/core/render/car_camera.gd`: `night_cars()` + 2 lines in `block_id()`: the speed camera is the default
  under the flag (core cannot name the vehicles switch, so it reads the two flags itself).
- `project/boot/city_vehicle_world.gd`: `open_city()` returns true (3 lines): the fuse and cruisers are city only.
- `project/data/tables/camera.json`: a new hitstop `car_crash` (4 ticks). Nothing reads it with the flag off.
- `project/data/tables/fx_triggers.json`: a new row `crash_hard` (smoke + that hitstop), fired only under the flag.
- `project/data/tables/launch_flags.json`: rows `cars_n39` (sim) and `car_reel` (dev).
- `tools/debt/accepted.jsonl`: `dev_loc` and `lane_named_dev_dirs` for `project/dev/n39_vehicles` (405 lines).

## Digests and checks at the end

- Digests: none moved with the flag off. `run_scenarios.mjs --changed=main` ran all 54 scenarios at
  `e00576495`: 54 passed. The two later sim commits touch only flag-gated code; the seven car and city
  scenarios (`car_combat`, `car_knocks_rivet`, `city_chase`, `vehicle_carnage`, `vehicle_doors`,
  `vehicle_drive`, `vehicle_yield`) were run again on the final tree: 7 passed.
- Unit: `run_unit.mjs --changed` (the whole suite, because a boot file is in the diff) at `0d6047b12` minus
  the roof bar: 6758 passed, 4 skipped, 3 failed. The three are `test_city_cop_fire`
  (`test_told_rounds_are_bit_exact_native_vs_reference`) and `test_city_police_run` (two tests), the ones the
  brief names as known on every lane (the older native DLL). After the last sim commit the n39 test files
  were run again: 28 passed, and 30 with the two tests added last (the bend and the ease-off). The ghosts lane's Dent tests are in the suite and pass.
- Lint: all 22 checks pass (the full lint ran in the commit hook of `82894c984`, the last code commit
  before the tests-only one; the closing commits' scoped lint passes).
- With the flag on there is no digest baseline: the n39 behaviour is covered by 30 unit tests in six files
  (`test_cars_n39_handling`, `_motion`, `_crash`, `_fuse`, `_pursuit`, `_pursuit_rules`), not by a scenario.

## Takes worth two minutes (`C:\Users\kazda\kiro\gtai-masters\n39\vehicles\`, `frames.json` has the order)

1. `handbrake_before_after.mp4`: the same handbrake corner at 28 m/s; the clearest before | after.
2. `chase_before_after.mp4`: 30 s at wanted level 3: nothing touches the car in the base; two cruisers hunt it after.
3. `crash_before_after.mp4`: instant explosion against jolt, glass, fuse, blast.
4. `bootleg_turn.mp4` and `power_slide.mp4`: the two new moves.
5. `chase_30s.mp4` (the faster loop), `corner_before_after.mp4`, the stills, `handling_numbers.txt`.

Caveat on the pairs: the stick is the same, so the two arms do not hit the same spot (the night car turns
tighter); the crash pair shows the same manoeuvre, not the same wall. `chase_still.png` (the pin) is from
an earlier build of the cruisers; the pin is covered by a test, and was not reached in the final takes
because the bot never slows under 5 m/s.

## Calls for the owner

1. **Flooring it through a corner slides the car.** On a keyboard that is W + A held for half a second above
   11 m/s. It is catchable by lifting, but it is a change of habit. Recommendation: keep it for a week of
   play; if it annoys, lower `power_yaw` from 1.3 toward 1.15 (1.12 does not slide at all).
2. **The speed camera as the car default.** It shows 1.7 s of road instead of 1.0 but the car is small at
   26 px/m. Recommendation: keep `speed`; if Rivet's car reads too small, raise `ppm_top` to 30.
3. **How hard the cruisers hunt.** Two at once, about 30 hp off a car that does not dodge in 30 s, a beat
   between hits. Recommendation: play one chase before judging; the dials are `MAX_CARS`, `BACKOFF_TICKS`
   and `CLOSE_MPS` in `vehicle_pursuit.gd`.
4. **A blown car kills whoever stands by it, officers included, and each death raises Rivet's heat** (the
   same event as a run-over). Rivet himself is thrown out unhurt, as before. Recommendation: keep both for
   now; decide with the weapon balance whether his own car's blast should cost him.
5. **Cruisers stop and nobody gets out.** The sim's dispatch still brings officers on foot, so a stopped
   chase is not empty, but the cruisers themselves are shells. Recommendation: let the `squad` lane give
   them a crew next.
6. **Brake lamps are vermilion**, not red (red is blood). Recommendation: keep.

## What still feels wrong, and what I would do next

- Nobody has held the stick. The slide entry, the 0.45 s bite after a handbrake and the 3.5 rad/s swing are
  numbers that look right on film; they need ten minutes of play and probably one more pass.
- The cruisers were only ever tested against a bot that neither dodges nor brake-checks. They follow the
  trail, so on a long straight they never overtake to block, and the pin needs Rivet under 5 m/s.
- Cruisers have no siren sound and no light-layer glow (audio and gfx lanes own those).
- The car on its fuse shows the D2 card, which is already close to black: it reads as a wreck that still
  drives. A dedicated burning card would be clearer (no car art was generated tonight: 0 of 8 images).
- Glass reads as grit at 26 px/m; the lean does not show in a still.
- The driven car has no headlight cone at night (the gfx lane's `CityHeadlights` covers sim traffic only).
- No shooting from the car; getting in and out under fire is unchanged.
- Next: a hands-on tuning pass with the owner's verdict on Calls 1 and 3; cruisers that overtake on
  straights and carry a crew; a brake dive and squash on the drawn body; a burning damage card.

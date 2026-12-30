# n45 city-cost: driving through the city, and rain, without hiccups

## Now against before
- City drive and police chase: the scripts' share of a frame is down by 9 to 23 % on four windowed pairs, and frames over 12 ms fell on each
  (18 -> 2, 107 -> 3, 150 -> 18, 11 -> 7). A block's shop fronts no longer cost 3 to 8 ms in the one frame it comes near.
- The state is the same: hashes equal every second, city and chase, seeds 1 and 2.
- **Rain is not faster.** The one mend that would have paid there changes the picture, so I took it back. **An equal picture is not
  proven for the chase:** 4 to 5 of 31 stills show one car a turn of its sheet off.

**Expected, and whether it held.** Expected: crowd and car views in the drive, the cruisers' sensing in the chase, drawing in the rain. It held.
Not expected: no single giant. The cost was many small questions, each asked of everybody, every frame.

## The three dearest things, by name (build before, windowed 1080p, share of script and redraw time)
| | 1 | 2 | 3 | then |
|---|---|---|---|---|
| (a) city, 60 s, seed 1 | the sim's step 11 % | `city_view` 9 % | `character_rigs` 8 %, `vehicle_view` 8 % | `city_occlusion` 6 %, `vehicle_stage_cards` 6 % |
| (b) chase, 30 s, seed 1 | the sim's step 16 % (cars and pursuit most of it) | `city_view` 11 % | `character_rigs` 8 % | `vehicle_view` 7 %, `city_occlusion` 5 % |
| (c) gauntlet in rain, seed 7 | `character_rigs` 13 % | `street_cast` drawing bystanders 10 % | `street_steam` 7 % | `gauntlet_view` 5 %, `street_life` 5 % |

(c) was named on one seed only. With `--n45=on` (seed 1, headless): the city sim's step 186 -> 213 us and the frame 3.4 -> 3.6 ms in the drive;
274 -> 169 us and 5.0 -> 4.7 ms in the chase. One run each: today's traffic, street life and walk-in do not cost more than they should.

## Earlier work used
`n45-frame-cost` and `n45-late-waves` (reports, `street_ab.mjs`), `pixel_ab.mjs`, `CarEscapeDriver`, the C++ crowd scan of `CityCrowdOcclusion`.

## What landed
- 046698591: the bench. `street_ab.mjs run --scene=city|chase` drives free roam on a seed: every node and sim system by name, a state hash each second.
- a6d545c91: the city's cars and people are asked by area; about 590 kerb cars a block at a time; three views take the rigs from the depth sort instead
  of walking the actor layer; the King's strips are worked out once a folder; car flags are read once a sim step (the leftover of frame-cost);
  a pursuit car skips side lines that cannot win; crash glass and exhaust are drawn again only while something moves.
- dc597b1f6: a block's shop fronts are planned a building a frame, 40 to 60 m ahead, and land on the frame they did before.
- 9c61928ac: `compare` called two drives equal when they part at tick 0. My own bug of the first commit; every pair here was also compared byte for byte.

**Taken back:** 2d62e6621 (by a25a49166), umbrellas carried instead of redrawn. See "For the owner".

## See it
`node tools/perf/street_ab.mjs run --scene=chase --secs=31 --out=build/ab --arm=now --seeds=1` (add `--bare` for frame times, `--shots=60` for stills)

## Measured
Windowed, 1080p, no node probe, order alternating. "Scripts per draw" is the script time over the draw phase of the same frame: the draw is the same
work in both builds (equal draw calls), so it cancels most of the machine's load. Trust it before the milliseconds.

| scene, seed (order) | CPU % at start, old / new | median ms | scripts per draw | over 12 ms | over 16.7 ms | draw calls |
|---|---|---|---|---|---|---|
| city 1 (old first) | 68 / 48 | 5.16 -> 5.59 | 3.34 -> 2.57 | 18 -> 2 | 2 -> 0 | 722 = 722 |
| city 2 (new first) | 73 / 67 | 7.54 -> 4.90 | 3.26 -> 2.77 | 107 -> 3 | 1 -> 0 | 512 = 512 |
| chase 1 (old first) | 95 / 73 | 9.18 -> 5.23 | 3.52 -> 3.19 | 150 -> 18 | 7 -> 1 | 693 = 693 |
| chase 2 (new first) | 60 / 63 | 5.99 -> 5.35 | 3.86 -> 3.07 | 11 -> 7 | 3 -> 1 | 530 = 530 |

- **The noise is large.** The new build against itself gave 4.06 / 4.12 ms (city 2) and 4.89 / 5.45 ms (chase 2). City 1 got slower by its median.
- By name, headless, seed 1, city: `vehicle_view` 0.66 -> 0.21 ms, `city_occlusion` 0.48 -> 0.16, `vehicle_stage_cards` 0.45 -> 0.12,
  `view_pitch_ease` 0.36 -> 0.08. Unchanged rows also read about 30 % lower there (load), so the real fall is half to two thirds of each, not three quarters.
- **No rain timing, old against new, exists.** The window queue took 10 to 25 minutes a slot; the rain pairs were cut off by my slot's time limit.

## Same picture?
| scene | stills, 60 ticks apart | differ |
|---|---|---|
| gauntlet in rain, seed 7 | 43 | **0** |
| city in rain, seed 1, old against old | 40 | 0 |
| city in rain, seed 1, with the umbrellas | 40 | 38, umbrellas in every patch I opened. **Not run again since they were taken back** |
| chase, seed 1 | 31 | **5** |

**The chase is open.** In each of the 5 stills one or two cars stand in the same place with the same shadow, drawn from the neighbouring turn of the sheet.
Old against old does it too: 1 of 31 (tick 240, where the old build's second run equals mine). The other 4 (ticks 780, 960, 1080, 1140) are equal
between the two old runs and differ from mine. So the drawing is not steady by itself, but **I cannot say my change has no part in it.**
Not the cause: place, heading, drawn lean and wheel of the service cars, equal in all 238 samples of 20 s, old and new. Suspected, not shown: every
service car is drawn twice, with and without its lean, and `VehicleFront.blocks` decides which lies on top. A print of all cards of every frame
in both builds would settle it; three tries failed (two slips of mine, then no free engine slot).

## Checks
- Unit, `--changed=int-n45`: 8926 passed, 0 failed, 3 skipped. Scenarios, `--changed=int-n45`: 61 passed. Both ran with the umbrellas still in.
  **After that only the umbrellas were taken back and no test was run again:** the last try found no engine slot. Please run `test_street_life_city`.
- Lint: all 23 checks pass at 9c61928ac (full); the 22 of the commit hook at a25a49166.

## Outside my folders
`project/boot/world.gd` (a five-line seam for the bench), `project/boot/city_vehicle_world.gd`, `project/features/characters/` (`rig_depth_sort.gd`,
`rig_cast_shadows.gd`, `rivet_seen.gd`), `project/features/view_pitch/view_pitch_court.gd`, `project/features/street_life/` (`street_chunks.gd`,
`street_city_plan.gd`, `street_city_draft.gd` new), `tools/debt/accepted.jsonl`, `docs/decisions.md`, two unit tests. No quest file.

## Found, not mine
- **An officer's first pose of a kind reads its sheet from disk on the spot** (`RigCarry.pose` in `character_rigs.gd`): 18 to 36 ms headless. In a window it
  is the chase's one frame over 25 ms on seed 2 (tick 1642, in every run, old and new). Needs a list of the sheets to load ahead.
- `project/boot/collect_call/view/stage_view.gd` draws the whole map's quest places every frame: about 5 % in the city drive. Quest folder.
- `arena_robot_rigs`, first use of a robot kind: single frames of 9 to 77 ms in the rainy gauntlet; texture loads of 67 to 130 MB in waves 1 and 2.
- Every service car is drawn twice, by `vehicle_view` (with its lean) and `vehicle_stage_cards` (without); kerb cars too.
- Rivet's rig is posed while he sits hidden in the car.

## For the owner
**Umbrellas in the city's rain: carry them (2d62e6621)?** Before, an umbrella's pale panels come and go as its walker moves, because the engine
cannot cut a shape that far from the map's origin: 5608 error lines in 40 s of driving, none after. Carried, all panels always show and nothing is
cut anew. Headless they were the third dearest drawing or view of a rainy drive (0.42 ms, at worst 3.8). I recommend yes: `git revert a25a49166`.
Its gain in a window was not measured. Stills: `wet_city_t840_*` in the masters folder.

## Still weak
- The chase's 4 stills, above. If the merge must have an equal picture, run two more old and two more new chases with `--shots=60` first; if they
  still differ, look at `people_near` and `put_near` of a6d545c91.
- The rain. Bystanders and steam are cut anew every tick; the same picture needs shapes of their own there.
- The city's view and Rivet's hidden rig still lead the drive.
- `project/dev/bench/street_frames.gd:17-22` (found by same-fight, told by Athena, not mended here): without a window it always opens the pick
  cards, also when `street_ab.mjs --play` asks for none, so a headless count and a film play two different fights. Proposed:
  `_open_view(ArenaArgs.parse().has("--pick-view"))`. My city and chase numbers do not use that bench. My rain runs do, but all were windowed.

# n45 road-ahead: report

**Now against before.** Before, 15 of 30 road choices (ten seeds, average bot) changed something in the picture in one frame:
41 things went, 40 came. All 41 men who ran off were let go while still in the picture. With `--road-ahead-n45=on` it is 0 of
30 choices and 0 of 44 men: the street you see stays, the block you chose starts just past the picture's edge.

**Expected, and whether it held.** Both faults were there, and the runners' was worse than the brief said: three men vanished
13 to 19 m from Rivet. I feared a long extra walk; from the choice to the next wave it is 0.1 s longer at the median, 0.5 s on average.

**Earlier work used.** `walk-in`'s recorded picture (`SquadWalkIn.reach()`, no second measure), n43's `RouteStreet` and
`ChoiceTape`, d40's block layers, the scene doctor. `docs/decisions.md` had nothing on the swap but n43's choice of the map screen.

**Landed**
- `RouteTail`: the block ahead is cut just past the picture, or past the last thing partly in it, and the chosen block starts
  there. The rest belongs to the block Rivet stands in, so the wave starts on the chosen block's first metre, as its card drew it.
- Cars, cover, pavement furniture, lamps, shop fronts and passers-by of that rest stay as they were.
- A runner is let go where the picture ends. He has 14 s instead of 7, and takes the middle of the street if his way out ends
  in a parked car (one stood behind a car for the whole 7 s).

**Taken back.** The first cut moved on from one thing to the next: up to 49.9 m to walk, 29.8 m on average. Two other ways were
rejected on paper, not built: keeping the whole old block (28 to 34 m nobody chose), and keeping its near half inside the
chosen one (the card would be false). Asking earlier does not help: the seam was in the picture at 16 of 30 choices.

**See it**
`node tools/dev/run.mjs gauntlet --windowed --seed=10 --bot=average --walk-in-n45=on --road-ahead-n45=on` (the choice is at tick 1617)

## Measured (seeds 1 to 10, four waves, average bot, walk-in on in both)
| | Off | On |
|---|---|---|
| Choices that change the picture | 15 of 30 | 0 of 30 |
| Runners let go in the picture | 41 of 41 | 0 of 44 |
| Metres from Rivet to the chosen block, mean / longest | 22.1 / 42.6 | 26.9 / 42.8 |
| Seconds from the choice to the wave, median / mean | 3.93 / 4.11 | 4.07 / 4.65 |
| Rivet's health when the wave starts, mean | 98.7 | 100.2 |
| Doctor, 30 s, seeds 1 / 2 / 3 | 0 / 1 / 1 findings | 0 / 0 / 0 |

- Both of the doctor's findings with it off are a passer-by who is suddenly there at the choice.
- The shortest walk changes most: seed 10 goes from 6.4 m (0.95 s) to 27.4 m (4.1 s).
- Men, number and rewards come from the map's block, which I did not touch. After the first runner the two runs differ in
  timing, so the fights are not the same blow for blow.

**State**
- Lint: all 23 checks pass.
- Unit `--changed=int-n45` (it chose the full suite): 8792 passed, 0 failed, 3 skipped. After it I changed one line of my own
  test (a node it left behind) and ran that file again: 6 passed.
- Scenarios: 71 of 71 passed, in two goes (my time limit cut the first after 33). No digest moved.
- A tape of two waves with a road chosen in the picture replays to the same state (`test_road_ahead_replay`).

**Written outside `route/`.** `gauntlet_street.gd` (two lines), `gauntlet_segment.gd` (two fields, one function), a few lines each in
`gauntlet_cars.gd`, `gauntlet_floor_blocks.gd`, `gauntlet_landmarks.gd`, `gauntlet_prop_shadows.gd`, `street_lamp_pools.gd` and
`street_blocks.gd`; new: `street_life/street_cut.gd`, the probe `project/dev/road_ahead/`, two test files. Also `docs/decisions.md`
and one line in the debt ledger (the probe, until 2027-01-31).

**Found, not mine.** Nothing new.

**For the owner.** Turn it on? I recommend yes, together with `--walk-in-n45`.

**Still weak**
- The last front of the rest can be cut through a window or a door; it reads as the next house standing before it.
- With `--walk-in-n45` off nothing tells the run about a window wider than 16:9, so there the change can still be seen.
- A runner still in the picture after 14 s would vanish there; none did in ten seeds.
- Lamps at dusk (later blocks) are covered by the code, but I did not film or count them.
- The frame on which the road is laid now draws two blocks instead of one; its time is not measured.
- I looked at it in films with a bot; nobody has played it by hand with the map screen open.

Takes: `C:/Users/kazda/kiro/gtai-masters/n45/road-ahead/` (`seed10_off.mp4`, `seed10_on.mp4`, `pair.jpg`).

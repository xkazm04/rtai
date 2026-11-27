# n32-g06: why the seed-7 arched_line prologue pilot stalls south of the trimmed forklift

## Cause
Seed 7's stall is in BEAT_TWO (`encounter 2`). The bot's `_ranged` walks to `carry.ground.items[0]`
first (`project/dev/bots/prologue_bot.gd:125-127`). That item is the patrol pistol, which
`PrologueBattle._fallen_pistol` (`project/boot/prologue/prologue_battle.gd:65-82`) drops on a fallen
patrol cop's position. In seed 7 that cop fell at (42.071, 17.323). That spot is inside the forklift's
drawn footprint, in the pocket the g04 trim opened: north of the fork solid (south edge 17.55) and west
of the body solid (west edge 42.2). It is 0.23 m and 0.13 m from those two solids. Before the trim this was
all one box, so no body could lie there.

The guard route map fills whole cells from the solids (`project/features/arena/guard_route_map.gd:95-98`,
floor/ceil), so the pistol's cell (42, 17) is solid. `_entry` finds no neighbour cell with a clear line
from a spot that is inside the padded slab (`guard_route_map.gd:184-200`), so `route()` returns `[]`.
`_waypoint` then falls back to the goal itself (`prologue_bot.gd:176-185`), and the bot walks straight
north into the body solid. It stands at (42.455, 19.0), Rivet's 0.6 m radius south of it, until the budget runs out.

Probe (was `project/dev/ground_n32/seed7_stall_probe.gd` + `seed7_stall_run.gd`, run through `tools/dev/run.mjs`; moved out of the tree to `build/n32/g06/probe/` before the commit because the debt ratchet refuses a new lane dev dir, lane_named_dev_dirs 6 -> 7):
`build/n32/g06/probe7.jsonl`. From tick 8040 to 14000 every row reads the same: at (42.4554, 19.0), phase 2,
items `[[42.0705, 17.3230, "pistol"]]`, clear false, route `[]`, slots empty. Forklift solids:
fork [41.15, 17.55]-[42.2, 18.4], body [42.2, 17.05]-[45.35, 18.4], cab [42.8, 16.15]-[44.9, 17.05].

Candidates:
- (a) partly yes. The nav grid IS built from `solids`, not `size_m`. But it fills whole cells
  (`guard_route_map.gd:96-98`), so a pocket narrower than a cell is a wall to the router. This is not
  the root: the pickup should never lie where Rivet cannot stand.
- (b) no. The bot has no hard-coded waypoint or cover spot. The target is the dropped pistol.
- (c) yes, the root. `_fallen_pistol` (`prologue_battle.gd:65-82`) in `project/boot/prologue/**` took a
  fallen body's position without checking it against the trimmed solids. The trimmed row opened a pocket
  that a dead cop slides into but Rivet's 0.6 m body cannot reach.
- (d) partly. The bot has no unstick (`prologue_bot.gd:184`: an empty route falls back to the goal). It
  is a symptom only: the goal is unreachable, so no unstick would help.

## Fix (preference 1: in `project/boot/prologue/**`)
`PrologueYard.clear_spot(at, radius)` (`project/boot/prologue/prologue_yard.gd`): a spot inside a cover row's
drawn footprint is moved `radius` clear of that row's solids (two passes over its rects; inside a rect
it leaves through the nearest edge). `_fallen_pistol` now returns
`yard.clear_spot(at, stage.arena.rivet.radius_m)`. A spot outside every footprint is unchanged. So the
untrimmed dressings (plain, torn_line, raised_line, line_fire: there the footprint is the solid, and a
body cannot be inside it) keep their pistol spot. The bot is unchanged.

After the fix the probe (`build/n32/g06/probe7_after.jsonl`) shows the pistol picked up by tick 7080 and
seed 7 finishing at tick 11682.

## Pilot finish ticks (arched_line, after the fix)
`node tools/tests/run_scenarios.mjs --only=prologue_pilot` (log `build/n32/g06/pilot.log`): the scenario is red on pins only
(not re-pinned: item 3 re-pins once for items 2 and 3). The other dressings (legacy shas, raised_line, line_fire) did not move.

| seed | g04 (trimmed, before g06) | g06 |
|---|---|---|
| 3 | 9313 | 9313 |
| 7 | does not finish (stall above) | 11682 (the probe, same stepping. The scenario checks seed 7's sha first: new 485439e5e628d28a6ee45d0a60b2aa8cf46820bd53d9c1a627845bb96a51038f) |
| 11 | 12062 | 12062 |
| 21 | 12517 | 12517 |
| 42 | 10800 | 10800 |

The unit pin `test_prologue_pump_tell.gd` (the seed-7 shotgun shot tick) moved from 6366 to 6371, because the pistol now lies
out of the pocket. It is updated in this commit, which keeps it green: `node tools/tests/run_unit.mjs --changed` ran 4580 passed with only
that pin failing, and after the update `--select=test_prologue_pump_tell` passes 4/4.
Not done: no unit test of `PrologueYard.clear_spot` itself (time). The guard map's whole-cell fill and the bot's empty-route
fallback are unchanged: the first is in `project/features/arena` (outside this allowlist), the second is moot once the goal is reachable.

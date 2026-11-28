# b7d: why the patrol peek almost never runs (cause measured, product unchanged)

I put the probe `project/dev/foes_n33/peek_cause.gd` (+ `.tscn`, `.uid`, its own `KNOWN` list) in the
gauntlet loop the way `kind_probe` does: it observes after every headless tick. For each living
`patrol_cop` whose sig is `FoeSigPeek`, it reads `_site`, `_driven_tick`, `_peek_since` and `_next_plan`.
Driven ticks fall into one of three classes. A tick that is not driven gets the exit its last plan took:
`urgent` (`FoeGait.urgent`), `ceiling` (a plan was due but `_next_plan` did not move), `keeps_false`
(driven last tick, then replanned to nothing), or the reason a replayed `FoeSigPeek.pick` returned null.
Between plans that reason stays in place. The `map.cover_searches` / `sight_checks` counters are
restored after every replay.

Run: average bot, greedy picks, wheel controls, `--waves=4`, `--foe-sig=patrol_cop`, seeds 1-4 (17 s each).
Non-perturbation: `average-1.result.json` from the probe is byte-identical (`cmp`) to the
`kind_probe` run with the same args. Raw files: `build/n33/b7d/cause-{1..4}.json` (git-ignored).

## Exit table (% of living patrol-cop ticks; 56,148 ticks)

| Exit | Ticks | All | s1 | s2 | s3 | s4 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| pick: hide spot outside `pit.bounds` | 17921 | 31.9 | 46.3 | 43.1 | 13.3 | 27.7 |
| pick: peek spot beyond `attack_m` (14 m) | 11603 | 20.7 | 16.4 | 18.3 | 30.8 | 18.2 |
| pick: peek spot has no sight line to Rivet | 8886 | 15.8 | 7.0 | 2.9 | 23.2 | 24.6 |
| ceiling (`cover_searches >= cover_ceiling`) | 6277 | 11.2 | 11.6 | 11.4 | 13.1 | 9.4 |
| urgent (Rivet inside `danger_m` 4 m) | 5083 | 9.1 | 6.6 | 8.0 | 10.5 | 10.5 |
| `_keeps` false, replan found nothing | 491 | 0.9 | 0.8 | 1.1 | 0.8 | 0.8 |
| pick: box near but no `best_cover` | 72 | 0.1 | 0.5 | 0 | 0 | 0 |
| pick: no box within 8 m | 0 | 0 | 0 | 0 | 0 | 0 |
| pick: peek spot outside bounds / no clear line hide->peek | 0 | 0 | 0 | 0 | 0 | 0 |
| plan failed then, replay finds a site now | 24 | 0.0 | 0 | 0 | 0 | 0.1 |
| **driven: walking to the site** | 5256 | 9.4 | 9.9 | 12.4 | 7.6 | 8.5 |
| **driven: hiding (within 0.3 m of hide spot)** | 439 | 0.8 | 0.9 | 2.1 | 0.7 | 0.0 |
| **driven: peeking** | 96 | 0.2 | 0 | 0.9 | 0 | 0 |

Driven makes up 10.4 % of ticks, and 9.4 points of that is walking. A pick that failed with several
boxes reports the furthest check any box reached. `pick` already erases a failed box and tries the next,
so in every failing tick no box within 8 m passed.

## Box facts

- Boxes in the whole street map (`boxes_near` over the whole region): 9 / 9 / 13 / 11 for seeds 1-4.
- Nearest box to a cop (sampled every 6 ticks): p50 1.68 / 1.46 / 1.87 / 1.58 m; p90 4.0 / 3.6 / 3.6 / 3.5 m.
- Mean boxes within `COVER_RADIUS_M` (8 m): 2.96 / 2.81 / 3.70 / 3.60.
- `pit.bounds` is the road strip only: `Rect2(0, -5.55, 60..66, 11.1)` (`gauntlet_street.gd:190`).
- When walking to the site, the cop's p50 distance to its hide spot is 2.9 / 4.3 / 4.4 / 5.0 m.
- `keeps_false` drops per run: 10 / 10 / 9 / 14.

Boxes are always close, but the nearest ones are the street-edge walls. A cover spot is projected away
from Rivet through the box centre. When the wall runs along the road and Rivet is on the same road, that
spot lands on the far side of the wall, outside the road strip. That gives the largest exit (32 %). The
mid-road boxes that survive the bounds check mostly sit on the cop's side of Rivet but put the peek spot
more than 14 m from him (21 %), or around a corner with no sight line (16 %).

## The changes that would move the most ticks into driven

1. **Search wider for the site, and leave edge walls out of the search.** In
   `project/features/combat/squad/foe_sig_peek.gd:32`, `pick(e, pit, map, SquadMind.COVER_RADIUS_M)`
   only looks 8 m out, and inside 8 m only edge walls and the boxes behind the cop exist. Pass
   `e.arch.attack_m` (14 m) as the radius, or a new `sig.search_m`. In `pick` (`:71-98`), drop any box
   whose `cover_spot` is outside `pit.bounds` before `best_cover`, so the walls stop costing a search
   pass. Expected share: most of the 32 % out-of-bounds exits and the 21 % beyond-`attack_m` exits
   become sites. Tick budget: a wider pick means longer walks, and walking already holds 9.4 % of ticks
   at a 3-5 m p50, so a realistic guess is driven rising from 10 % to about 35-45 % (not measured). If
   the street really has fewer than about one mid-road box per cop, no radius gets there. The second
   lever is then content, in the gauntlet street props (`gauntlet_street.gd`), which this lane does not
   own.
2. **Do not let the shared cover budget block the peek replan.** `foe_sig_peek.gd:30` returns INF while
   `map.cover_searches >= mind.cover_ceiling`. That budget is `ceil(n/12)` per tick, shared with every
   ordinary squad cover plan (`arena_squad.gd:123-124`), and it costs 11.2 % of ticks. The fix is to give
   the peek its own slot, or to set `_next_plan` on a denied search so the denial does not repeat every
   tick, staggered by `e.id` like `SquadMind` does. Expected share: up to 11 points move into the pick
   outcome above. They only reach driven once change 1 lands.

The cycle has a third problem after a site exists. Hiding (0.8 %) and peeking (0.2 %) are tiny next to
walking (9.4 %). A cop has to stand still within 0.3 m of the hide spot for `hide_ticks` (72) unseen
with the token. `urgent` exits (9.1 %) and `_keeps` drops cut that short. I did not split this further:
measure it again once change 1 lands, because the walk length will change.

## Not done

- Only seeds 1-4 at waves 4. There is no ten-seed run and no arm with the fix: the proposed shares are
  estimates from this table, not measurements.
- The urgent exit uses the agent's position after the step, against the pit's Rivet position at
  assign time, so it may be off by one tick of motion.
- I wrote `peek_cause.gd.uid` by hand in Godot's `uid://` format. No `--import` registered it.
- The probe is not committed. Adding 223 lines under `project/dev/` trips the `debt-ratchet` check
  (`dev_loc` 48316 -> 48539), and `tools/debt/baseline.json` is outside this brief's owned paths. The
  source is parked in `build/n33/b7d/probe/` (`peek_cause.gd`, `.gd.uid`, `.tscn`). To land it, move
  those back to `project/dev/foes_n33/` and run `node tools/debt/debt.mjs --update
  --accept-regression="n33 b7d peek cause probe"`.

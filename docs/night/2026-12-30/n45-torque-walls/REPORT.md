# n45 torque-walls: report

**Against before, in three lines** (`--torque-walls-n45=on`, off by default).
1. Torque's wall kick starts at a planter, kiosk or parked car one can see. Before, most started at a car nobody draws.
2. Neither his kick nor his spin goes through a fixed object: 8 crossings in 68 fights before, 0 now.
3. Not solved: he can still run over a wrecked or driven car on the gauntlet street, as every body there can.

**Expected:** only the wall kick is at fault, and shutting it would cost kicks. Both wrong: 6 of the 8 crossings were
spins, and a way is nearly always found.

**Earlier work used:** the n43 hunt (its seeds, its `through_wall` rule), its note on seed 207, `TorqueVentWalk.slide`
(the floor and walls through `BossTrackRoute`), x-tells' `TorqueCover` (a tell dropped at the plant).

## What was wrong
- His lot's four parked cars came along to the street as solids, undrawn, and his kick started only at those. They also
  stood in Rivet's way. With the switch on they are left out on the street.
- A leap held up by a prop made up the whole rest of the way in its last tick (up to 2.3 m), through the prop.

## What landed
- `TorqueWay`, `TorqueGround`: the way is looked at before the tell. No way: the row weighs nothing and another is rolled
  the same tick. The landing follows Rivet over free spots until he plants, then stays.
- The hunt writes what each boss did (`boss` in `hunt.jsonl`), and `--boss-phase=2` starts him in his second phase. Tapes of
  such a hunt do not replay.
- **Taken back:** the first choice of wall (the nearest): it gave kicks with no run-up.

## See it
`node tools/fuzz/fuzz.mjs hunt --seed=208 --cases=1 --keep=1 --mode=gauntlet --waves-from=5 --gauntlet-boss=on --torque-walls-n45=on --out=build/tw/see`,
then `node tools/fuzz/fuzz.mjs play build/tw/see/run_208.json --windowed --from=2680`

## Measured, off -> on
| | seeds 200-233 | seeds 300-333 (fresh) | 51 fights begun in phase 2 |
|---|---|---|---|
| crossings of a fixed object | 4 -> 0 | 4 -> 0 | 5 -> 0 |
| wall kicks begun | 7 -> 4 | 4 -> 5 | 24 -> 24 |
| wall kicks a minute | 0.24 -> 0.13 | 0.13 -> 0.16 | 0.65 -> 0.64 |
| stands in reach doing nothing | 13.7 -> 14.0 % | 11.5 -> 11.6 % | about 14 -> 14.5 % |
| all blows a minute | 34.9 -> 34.8 | 35.4 -> 34.9 | about 36 -> 35.5 |

- The 68 named fights hold 11 kicks against 9: too few to judge the 10 % line, hence the third column (seeds 200-233 and
  300-316, 60 s each). Its on side was run before the last commit's check of moving cars, which changed no number in the 68.
- No other fault of the hunt with the switch on in the 68. One version in between showed `rivet_deaf` once (seed 207: Rivet
  pushes and does not move for 1.5 s). It is gone in the final version; I did not find its cause.
- Switch off: seeds 200 to 204 come out as on the base.
- Seed 207 has no crossing on today's build even with the switch off, so the true pair is seed 208.

## Checks
- Unit: `--changed=int-n45` ran the full suite: 8702 passed, 0 failed, 3 skipped, before the last change (moving cars). After
  it only the four files nearest to it: 31 passed.
- Scenarios: `--changed=fe4eed8d9` (this branch's base): 5 passed, also before the last change. Against `int-n45`, which has
  moved on, my 590 s limit stopped the run.
- Lint: the commit hook runs it in full; the commit exists only if it passed.

**Outside my folders:** `gauntlet_boss.gd` (two lines, behind the switch), `boss_track_route.gd` (two getters), `dev/fuzz/`,
`test_torque_way.gd`, `docs/decisions.md`, `tools/debt/accepted.jsonl` (the hunt grew). `torque.json` is unchanged.

## For the owner
**On by default?** Yes after one fight by hand; the undrawn cars alone are worth it.

## Still weak
- Wrecked and driven cars are not solid on the gauntlet street (inferred: the car check never fired there). Seed 208 shows
  him running over one. It needs those cars made solid for everyone; not a matter of his moves.
- The dev arena's lot was not played or measured with the switch on; only unit tests cover solid cars there.
- A kick from a wall close to Rivet still happens when there is no better one.

# n32 ghost 02: Kerf shows when its lock jumps (view only)

## Cause (confirmed in code)
`KerfDrop.cut_target` (project/features/souls/kerf_drop.gd) re-picks on the cut tick when `_broken` is
true (dead / range + SLACK_M / wall) via `GhostDeploySpot.kerf_target(stage, aim_spot, aim, attacks)`
(`relock nearest`). `KerfSightLine.show_for` required `foe.alive()` and drew only to `kerf.target`,
which is not updated until that cut tick, so a dead lock hid the beam and brackets and the new
victim was cut with no sign. At short range the beam was `dist - radius - GAP_M` long from START_M 0.3,
i.e. ~0.15 m at 1 m, under the body. `kerf_target` is read-only (loops hostiles, no RNG, no state).

## What changed (view only; no sim state, kerf_drop.gd / ghost_deploy_spot.gd untouched)
- `project/features/souls/kerf_lock_jump.gd` (new): drawn bracket state. TRAVEL_TICKS 7, ease-out
  (1-(1-u)^2); arrival flash 1.3 -> 1.0 over 4 ticks; no pick: scale 1 -> 0 over 7 ticks.
- `project/features/souls/kerf_sight_line.gd`: mirrors `_broken` in the wind-up, previews the pick
  (same picker, same args as the cut), brackets + beam follow `KerfLockJump`; after the cut a
  `kerf.relocked` travels from `kerf.lost` for the same ticks. `span()`: >= 0.6 m of beam at <= 1.5 m
  (start pulled in, end runs onto the body). Stage is read from the parent `GhostDeployView`, so
  ghost_deploy_view.gd (not on the allowlist) is unchanged. z stays the fx band (400), above the body
  cards (actors 100 + 60); the stills show no hidden beam.
- Tests: `project/tests/unit/test_kerf_lock_jump.gd` (bracket centre = old body at tick 0, new body at
  TRAVEL_TICKS, strictly monotonic between; flash; null pick scale 0 at TRAVEL_TICKS; beam >= 0.6 m).
- Probe: `project/dev/ghost_n32/kerf_relock*` (copy of the n31 Kerf probe, the target dies 3 ticks
  after the press).
- docs/decisions.md: one DECISION line.

## Commits
- 0d698368a code + test (+ .uid)
- c772bc70d stills + decision line
- 309804079 relock probe

## Commands (last lines)
- `node tools/tests/run_unit.mjs --select=test_kerf_lock_jump,test_kerf_drop_beats,test_kerf_drop,test_ghost_deploy_view,test_ghost_deploy,test_ghost_deploy_attacks,test_ghost_deploy_bot` -> `52 passed, 0 failed`
- `node tools/lint/lint.mjs` on commit -> `lint: all 18 checks pass` (code), `all 19 checks pass` (probe)
- `node tools/dev/run.mjs kerf_relock --ppm=64 --out=<abs> --at=5 --position=0,1440 --windowed` (head and a
  temp worktree at 71ef7a745, removed after) -> `ok exit 0; SCRIPT ERROR 0; unknown arg 0`.
  `run.mjs` refuses `--rendering-driver`, so the project's default driver ran, not forced d3d12.
- No digest or replay is touched (nothing in sim changed); the ghost unit subset above is green.
  I did not run the full scenario suite.

## Stills (64 px/m, press + 5 ticks, target dead since +3, cut on +12)
- `evidence/n32/ghost/02-relock-main.png`: nothing on screen (the old behaviour).
- `evidence/n32/ghost/02-relock-head.png`: beam swung toward the new victim and brackets mid-travel.
- `evidence/n32/ghost/02-relock-head-cut.png`: cut tick, brackets arrived on the cut victim.
Both looked at. The probe draws no cop bodies (bare patrol_cop fighters), so the pick is shown by
brackets only.

## Mutate
`node tools/mutate/mutate.mjs --file=features/souls/kerf_lock_jump.gd --max=8 --tests=test_kerf_lock_jump` (sampled 8 of 40): killed 6 / (6 + 2) = 75.0%. Survivors: `:24` (`active()` `>= 0` -> `>= 1`, the tests never ask `active()` at tick 0) and `:29` (`clear()` resetting scale 1.0, unasserted). The first run (20 mutants, two files) hit the 10 min tool limit and was stopped; kerf_sight_line.gd was not mutated (only `span()` is unit-covered).

## Could not do
- Forced d3d12 for the stills (see above). Full scenario/replay suite not run. The relock-on-cut-tick
  branch (`_after_cut`) and `_wind_up` glue are covered by the stills, not by a unit test (they need a
  live stage), so mutants there are not killed by unit tests.

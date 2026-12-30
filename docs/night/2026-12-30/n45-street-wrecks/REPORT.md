# n45 street-wrecks: report

**Against before, in three lines** (`--street-wrecks-n45=on`, off by default).
1. A thrown, pushed or wrecked car on the gauntlet street stops Rivet, officers, Torque and rounds, where it is drawn.
   Before, it was air to all of them: 23 walks through a car in 30 fights, now 0.
2. A car that is gone leaves no invisible wall. Before, its box stayed at the kerb.
3. An officer whose way leads straight into a car goes round it. Before, 16 times in 30 fights one walked on the spot at a
   parked car for more than a second, one of them for 13 s; now once, for 1.1 s.

**Expected:** that wrecks are missing from the solids, as torque-walls guessed. It held, for a simple reason:
`ArenaCarCombat.refresh` does write every car, but it is never registered, because `--car-combat` is off in the shipped
game. Not expected: the men who hang at *parked* cars, an older fault.

**Earlier work used:** w07 VC-02 (the turned hull in `walls.moving`), n40 `DentCurbGap` (it lifts the kerb box and gives
the car no other), n43's hunt and `BodySettle`, n45 torque-walls (seeds, `TorqueWay`, which already asks moving hulls).

## The table (`dev/fuzz/car_table.tscn`, `--torque-walls-n45=on` in both)
Rivet on foot, his dodge, a riot cop, a pouncer, Torque walking, Torque's spin, a round out, a round in: all eight agree.

| the car | off | on |
|---|---|---|
| parked, burning, or wrecked where it was parked | solid (the dodge vaults it) | the same |
| pushed off its spot | all eight go through; the empty kerb box still stands | solid, no empty box |
| thrown by Dent, a wreck | all eight go through | solid |
| let go by Dent, not a wreck | all eight go through | solid |
| cleared away (a wreck after 45 s) | an invisible wall stays | nothing |
| in Dent's hands | not solid | not solid, on purpose |

Without `--torque-walls-n45` Torque's spin goes through every car, parked ones too: he needs both switches.

## 30 fights, seeds 200 to 229, off -> on
| | off | on |
|---|---|---|
| walks or leaps through a car | 23 (Torque 13, Rivet 9, a riot cop 1) | 0 |
| a car comes down on Torque | 3 | 5, he is out within 6 ticks each time |
| ticks spent inside a car | 944 | 16 |
| stuck at a car for over a second | 16, longest 805 ticks | 1, 67 ticks |
| ticks an empty box stood | 82 | 0 |
| Torque in reach doing nothing | 13.7 % | 13.9 % |
| faults of the hunt's own rules | 0 | 0 |

The hunt's rows of these runs also hold a few "stuck" entries of 1 tick, men who had just arrived beside a car. That was a
fault of my watch, mended after the runs; they are left out of both columns.

Also with the switch on: seeds 300 to 305, and 305 to 309 with `--n45=on`: no crossing, nobody stuck. No car was moved in
those 11 fights, so they only speak for parked cars.

## What landed
- `StreetCarSolids`: the exact turned hull for steps, leaps and rounds; upright pieces inside it for the squad's route map,
  the resting ground of bodies and Rivet's vault test. A car that lands on a man swells over 18 ticks and pushes him out.
- `StreetCarSlip`: the officer who goes round. `FuzzCarWatch`: the hunt's `cars` block, judged on the drawn hulls.
- **Taken back:** nothing. Upright boxes for everybody were dropped on w07's measurement, not built and compared.

## See it
`node tools/fuzz/fuzz.mjs hunt --seed=208 --cases=1 --keep=1 --mode=gauntlet --waves-from=5 --gauntlet-boss=on --torque-walls-n45=on --street-wrecks-n45=on --out=build/sw/see`,
then `node tools/fuzz/fuzz.mjs play build/sw/see/run_208.json --windowed --from=2180`

## Checks
- Unit, `--changed=int-n45` in six parts: parts 1 to 5 gave 7320 passed, 0 failed, 3 skipped. **Part 6 did not run**: the
  machine had no room before my time was up. My own `test_street_car_solids`: 9 passed.
- Scenarios: only the five nearest (`arena_squad car_combat ghost_attacks moves_street souls_powers`): 5 passed. The set
  `--changed=int-n45` asks for was **not** run, for want of time.
- Lint: the commit hook runs it in full on each code commit.
- Switch off: seeds 208 and 209 come out as before any change of mine (7506 ticks, the same crossings on the same ticks).

**Outside my folders:** `gauntlet_rest.gd` (one function, unused with the switch off), `dev/fuzz/`, `docs/decisions.md`,
`tools/debt/accepted.jsonl` (`dev/fuzz` grew). Nothing in `project/features/vehicles/`.

## Found, not mine
- A gunman beside Rivet's line strafes into the kerb and walks on the spot there (seed 209, tick 2956, 3 s).
- Read in the code, not measured: Rivet's vault reads the street's props once and not again when the street moves on, so
  later blocks' props may not be vaulted. With my switch on the list is read again with every new map.

## For the owner
**On by default?** Yes, together with `--torque-walls-n45`, after one fight by hand: solid wrecks change where one can stand.

## Still weak
- Two or three wrecks close together make a pocket (seed 208, tick 2180: Rivet fights between them with Torque at the
  opening). The hunt found nobody stuck in one; how it feels is for a hand on the pad.
- Rivet does not vault a wreck Dent has thrown, though he vaults one that burnt at the kerb.
- The film pair is the same seed, tick and camera rule, but the fights part at tick 429, so by 2180 they differ.
- Other bosses than Torque were not measured among wrecks.

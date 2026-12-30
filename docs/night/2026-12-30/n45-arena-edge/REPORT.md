# n45 arena-edge: report

**Before:** past the edge of a boss's floor lay blank cream paper to the edge of the screen, in all five arenas.
**Now, with `--arena-edge-n45=on`:** a kerb, 8 m of the city's slabs, then dark house fronts along the north and roofs on the other sides.
**The fight is the same:** the state hash is equal with the switch on and off. The switch is off by default.

## Expected, and whether it held
- I expected the fault in King's street only. It is in all five: the boss is held on his floor, Rivet is not, and the camera follows Rivet.
- I expected the gauntlet's drawing to fit as it is. It did not: its pale roofs were louder than the fight and looked like more pavement. They are printed darker here.

## Earlier work found and used
- `GauntletFrontage` (n41): its slabs, kerb, fronts and roofs, and its way of placing them. No new image.
- The decision of 7 November on `BossDressing`: dressing beside a boss's floor is paint only. Kept, and hooked in at the same place.
- The report of `yes-live`, which named the fault.

## Landed
- `project/features/arena/arena_edge.gd`, `project/data/tables/arena_edge.json` and its schema, one line in `project/features/city/view/boss_dressing.gd`, one row in the flag table, `project/tests/unit/test_arena_edge_n45.gd`.
- Both floors are changed: the boulevard (King, Kronk) and the pit (Torque, Krump, Servo).
- It draws under the floor (slabs, kerb) and on it (houses). The fighters are on a canvas above both, so no house can hide one.

**Taken back:** slabs a step darker (the print swallowed their joints, blank again); roofs at the gauntlet's tone.

## See it
`node tools/dev/run.mjs arena --windowed -- --rigs --boss=king --phase=2 --bot=boss --boss-brain=on --duel-kit=on --stance=on --seed=1 --arena-edge-n45=on`

Takes in `C:/Users/kazda/kiro/gtai-masters/n45/arena-edge/`: a still pair for each of the five bosses, two of King's wind-ups, one 12 s clip of King off and on.

## Measured
How far Rivet went past the edge, headless bot, 45 s a fight, switch off:

| Fight | Seeds | Furthest |
|---|---|---|
| King, phase 2 | 1 to 4 | 2.3 m |
| King, phase 3 | 1, 5, 6, 7 | 2.3 m |
| Torque | 1 to 4 | 3.0 m |
| Kronk | 1 to 4 | 5.9 m |
| Krump | 1 to 4 | 4.5 m |
| Servo | 1 to 4 | 4.6 m |

No boss left his floor in any of them.

- **State hash:** all five bosses, the arena's own scene with its view, at ticks 600, 1200, 1800 and 2400: all twenty equal, off and on (King phase 2 seed 1, Torque seed 1, Kronk seed 4, Krump seed 1, Servo seed 3).
- **Frame, King seed 1, ticks 850 to 1150 (the edge in the picture), 1 window at a time, order off on on off off on, median of three runs:**

| | Off | On |
|---|---|---|
| Frame | 7.5 ms (6.7 to 8.2) | 6.9 ms (5.7 to 7.9) |
| Graphics card | 1.20 ms | 1.05 ms |
| 99th percentile | 12.9 ms | 11.6 ms |
| Draw calls | 389 | 438 |

  The runs differ among themselves by more than off and on do: no cost can be seen, and "faster" is noise. It issues about 50 more draw calls.

## Looked at
- **King's two wind-ups at the edge** (the slam at clip frame 400, the raised arms at 582): the raised arms and cape stand out against the slabs as they did against the paper. That is my own reading of the stills; no blind reader was asked.
- **What is wrong in the pictures:** on the north side a slab's joints and the old cracks of the print lie over one another and look a little busy. The kerb is thin, about 14 px.

## Tests
- Lint, whole tree: all 23 checks pass. One debt rise is inherited (`dev_loc`, chase_clean), not mine.
- Unit, eight files (`test_arena_edge_n45`, `test_boss_dressing`, `test_crowd_readback`, `test_arena_hooks`, `test_survival`, `test_king_cars_n45`, `test_parked_car_n45`, `test_gauntlet_printworks`): 43 passed, 0 failed.
- Scenarios `arena_pit`, `arena_stations`, `torque_duel`: 3 passed. The full suites were not run, as the rules say.
- **Quest scenes:** none is touched. The edge is added only where `BossView` mounts a boss on the dev arena's own floor; the prologue, the survival yard and the gauntlet have plans of their own without these floors. Read in the code, not filmed.

## Outside my folders
`docs/decisions.md` (one line). The two measuring scripts are not in git, because a new dev folder counts as debt; they lie in `labs/` beside the takes.

## Found, not mine
- **Nothing stops Rivet at the edge.** A player who keeps walking passes the 8 m of slabs and then walks over the house fronts and roofs, drawn on top of them.
- Beside the pit the dev arena's other floors can be seen: the weapon rack with its rings, a taxi, black practice walls. They are solid, so I left them. Torque's, Krump's and Servo's fights still look like a test hall to the west and north.

## For the owner
- **Turn it on?** I recommend yes.
- **Should Rivet stop at the houses?** I recommend yes: a boss cannot follow him there anyway. It changes where he can walk, so it was not mine to do.

## Still weak
- In the pit the houses stand on the east and south sides where a fight can bring them into the picture; my three pit stills show the kerb and slabs, but no house.
- The houses are the same four in turn, with no doorstep, lamp or shadow on the slabs.

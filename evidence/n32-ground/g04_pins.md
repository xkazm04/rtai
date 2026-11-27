# n32-g04 pins that moved (pilot NOT re-pinned: item 3 re-pins once for both)

Measured with `node tools/tests/run_scenarios.mjs --only=prologue_pilot` on the tree of the second g04
commit (fork solid south 18.4, tool-head solid 9.3-9.65); log `build/n32/g04/pilot2.log`.

| pin | where | old | new |
|---|---|---|---|
| arched_line seed 3 finish tick | `scenario_prologue_pilot.gd` ARCHED_LINE_TICKS | 10051 | 9313 |
| arched_line seed 11 finish tick | same | 13383 | 12062 |
| arched_line seed 21 finish tick | same | 12466 | 12517 |
| arched_line seed 42 finish tick | same | 10451 | 10800 |
| arched_line seed 7 | same + ARCHED_SEED_7 digest | 11552 (b4a113db...) | **does not finish**: tick budget 18000 expired in encounter 2, street 0, bot at (42.455, 19.0) |
| seed-7 shotgun shot tick | `test_prologue_pump_tell.gd` (unit, updated in 92b1fb1f6) | 8379 | 6366 |

Seed 7 is not a pin: the bot stands 0.6 m (Rivet's radius) south of the forklift body solid (south edge 18.4)
and keeps pushing north. On the first g04 tree it stood at (41.998, 18.965), on the 5 cm lip between the
fork solid (south 18.35) and the body (south 18.4); aligning the two moved it 0.46 m east but it still
stalls. Before g04 the forklift was one box down to 18.75. Likely cause, not verified: the bot's route or
the police/guard nav grid still sees floor where the trimmed solid now ends (or the reverse); fixing it is
in `dev/bots` or the arena nav, outside g04's allowlist. NEED for the director: decide whether item 3
re-pins with the trimmed forklift (and someone fixes the bot) or the forklift solid goes back to the box
south edge. Line_fire and raised_line pins did not move (not trimmed). No quest 1 script or native city
digest was run or touched.

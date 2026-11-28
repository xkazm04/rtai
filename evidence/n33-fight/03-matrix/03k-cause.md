# Hand-cannon blowback at the start of 03k

Starting revision on `n33-fight` was `20e25eb70ee354155d4a695b6c2109ab42e232e8`.

The kill owns the drawing from the instant of impact. In `brutality_hook.gd`, a successful `SignatureKills.on_kill` hides the victim's live rig. Its registered `_takes_death` callback recognizes the consumed actor. In `react/death_pipe.gd`, that callback returns control to the signature kill before the normal death family can start. Consequently the bullet fall in `react/death_pose.gd` never poses this body.

The `hand_cannon_blowback` row throws a whole body and hat. In `kills/kill_styles.gd`, `parts` takes the visible sprites through `GibCut.parts`. For a whole-figure card, `GibCut._copy` copies the living texture and its exact frame. The blowback branch attaches the exit wound to that snapshot. The styles that mount and advance `KillFallCells` go through `KillNewStyles`, whose dispatch list omits blowback. `KillView._process` moves, spins and scales the same snapshot with the body piece throughout flight and landing. Its chest wound moves with it. The non-lethal knockdown still owns a live rig and advances its fall sheet normally.

The archived after-03c selection has no hand-cannon cells. A fresh seed-1, 64 px/m render of the starting revision shows the patrol cop, riot cop, SWAT, contractor and rocket trooper all holding their aiming drawings through +50. Each still carries the wound as the blood trail grows behind him. All five sets of pieces settle after 102 ticks.

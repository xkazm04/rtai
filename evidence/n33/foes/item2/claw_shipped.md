# claw shipped: hit_half_width_m 0.25

Decision text (for docs/decisions.md, not appended: another builder owns that file this hour):

- [2026-11-27] DECISION foes: the robot thug claw strike is `hit_half_width_m` 0.25 (was 0.57), the half-width of the redrawn forward-thrust art (evidence/n33/foes/item2/claw_width.md). A walk-speed sidestep started 0.2 s or more before the strike is now safe, the same rule the riot baton meets; straight-on and standing Rivet is still always hit. Rejected: keeping 0.57 (a sidestep had to start 0.35 s early, the strike stayed wider than the drawing).

Lab on the real data (no width post-processing; probe project/dev/foes_n32/foe_sidestep.gd, tool tools/gauntlet/foe_sidestep.mjs, label claw_shipped_025, before = n32 capsule_after):
robot_thug claw 0.25: sidestep hits 11/51, unfair 0, straight-on/standing 34/34. riot_cop baton 0.1: sidestep 9/36, unfair 0, straight-on 24/24.
Output: claw_shipped_025.md / .json. No test pinned 0.57 (the 0.57 in test_prologue_yard_lights.gd is a ground shade).

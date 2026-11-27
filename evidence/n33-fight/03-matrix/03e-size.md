# Rendered hit heights

All four pistol targets and the Gloria patrol contact meet the ±6% limit at 64 px/m. The largest remaining difference is SWAT at +2, three pixels shorter than its 92 px stand. The riot cop takes the frontal pistol round behind his shield and keeps the shield drawing through recovery.

| Weapon and actor | Before hit +0 / +2 / +6 (px) | Before +12 / stand +24 (px) | After hit +0 / +2 / +6 (px) | After +12 / stand +24 (px) | Largest after difference from stand |
|---|---:|---:|---:|---:|---:|
| Pistol · patrol cop | 91 / 88 / 90 | 93 / 92 | 93 / 93 / 93 | 93 / 92 | +1.1% |
| Pistol · riot cop | 93 / 93 / 93 | 93 / 91 | 93 / 93 / 93 | 93 / 91 | +2.2% |
| Pistol · SWAT | 102 / 107 / 104 | 92 / 92 | 94 / 89 / 90 | 92 / 92 | −3.3% |
| Pistol · robot thug | 143 / 142 / 142 | 146 / 146 | 143 / 142 / 142 | 146 / 146 | −2.7% |
| Gloria · patrol cop | 94 / 83 / 91 | 94 / 92 | 92 / 94 / 93 | 94 / 92 | +2.2% |

In the gauntlet entry at **32 px/m**, the patrol pistol contact measured **45 / 44 / 45** against a 46 px stand before, and **46 / 47 / 47** against a 46 px stand after. The entry ran with `--pick-view`, seed 1 and wheel controls. A scripted input held a spawned patrol cop facing Rivet and fired the equipped pistol once. The wound arrived at tick 53. The upper rows are photographs of the game viewport. The lower rows are the figure's alpha channel. [Before](03e-before/live32.png) · [After](after-03e/live32.png)

At 64 px/m, the probe photographed a five-metre square on the contact tick and at each offset. After the real frame drew, it copied the visible sprite's texture, cell, offset, flip, centring and final canvas transform into a transparent GPU viewport. It retained every nonzero alpha pixel of the figure and its attached equipment. The floor, shadows, impact ink, blood, sparks and detached props use separate draw calls. The mask plates contain 320 × 320 px tiles in the same row order as the table. Within each tile the height is the last occupied row minus the first, plus one. [Before masks](03e-before/alpha64.png) · [After masks](after-03e/alpha64.png)

The standard matrix keeps its original three-metre, 192 px cells and pixel density. The old crop cut 7–9 rows from the robot's head and two columns from its recovery at +12. The revised crop includes the whole figure in all five photographed poses. The head plate and the spread of the claws show why the side-on robot hit reads narrower despite the similar heights. [Unclipped baseline](03e-before/robot-thug-wide.png) · [Original matrix crop](03e-before/cells/pistol_robot_thug.png) · [Revised matrix crop](after-03e/cells/pistol_robot_thug.png)

I inspected the colour strips at +0, +2, +6, +12 and +24. The previously floating black pistol is absent on patrol, riot, SWAT and robot thug. SWAT carries its drawn rifle through the recoil. The robot's bright contact marks are sparks. Both patrol weapons recover to an aimed, hand-held gun. [Patrol](after-03e/cells/pistol_patrol_cop.png) · [Riot](after-03e/cells/pistol_riot_cop.png) · [SWAT](after-03e/cells/pistol_swat.png) · [Robot thug](after-03e/cells/pistol_robot_thug.png) · [Gloria](after-03e/cells/gloria_patrol_cop.png)

All measured simulation and effect fields from the five before/after hit and death takes matched, including contact tick, damage, shove vector and stagger duration. Wall-clock capture times were excluded from that comparison.

The fix is `a820ef7b5`. The `human_react` and `react_line` scenarios passed, including the 16-shot replay. The changed unit suite passed 4,702 tests and skipped two. The radio-action test passed on its automatic retry. All 19 lint checks passed.

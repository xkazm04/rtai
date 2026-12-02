# RTAI n36, lane routes2: report (2026-12-01)

Branch `n36-routes2`, slot `gtai-wt/n23-loop`, base `eff5dc67b`. Builder: Claude sub-agent (Opus), about 75 min. The builder could not write
this file; the director saved its final message here, condensed. Commits `4da7afdc2`, `f574ac774`, `64572ab7c`, `a023f6ba8`. Images 0 of 4.
Takes `C:\Users\kazda\kiro\gtai-masters\n36\routes2\` (`frames.json`).

**In short:** the war machine dies by every damage type including electric (its last `deaths_by_type` waiver retires); in the robot matrix one death
cell is still under 3. An electric kill crackles, bursts, then stands dead and smoking (before: slumped flat); the chainsaw kill ends with a clear
"boss down" pop and ring after the plates come off; matrix strips show both Rivet and the victim.

## W1 chainsaw fatality on the war machine (`--war-saw-pop`, on)
After the 20-tick grind and five plates peeling, 40 ticks in as the head tears off, the core blows out of the opening (the katana's flash, spark
column, smoke, cream ring, shared as `RobotDeathBurstArt.core_pop`). 32 px/m `war_chainsaw_32_before_after.mp4` (seed 1, 15 s), stills
`still_war_chainsaw_32_before_over_after.png`: before a muddle of plates, after a readable pop and ring over Rivet. Matrix cell stays 3.

## W2 war machine electric death (`--war-overload`, on)
`robot_deaths.json` boss row `bosses.war_machine.deaths.electric` = `robot_overloaded`, drawn by a new `overload` fx (schema updated);
`RobotDeathTable.boss_death_of` checks a boss's own rows first; `RobotDeaths.play` swaps in the boss death. `robot_finish.gd` and `never_finish`
untouched (never shut down). A kill by electro baton / electro gun / charged claw: three arcs crawl over the frame as it shudders; lit lamps go
dark block by block (`robot_overload.gdshader`; hazard-striped feet excluded; the cannon's stripes at cockpit height probably go dark too); at tick
56 a surge (lamps flare, big flash, six arcs to the street, sparks); it sags, darkens and smokes pale grey from its stacks. Matrix electro_baton x
war_machine 2 -> 3; take `war_baton_32_before_after.mp4` (16 s; war machine set to 0.6 hp, `GTAI_TAKE_HP`), still `still_war_baton_64_before_over_after.png`.
`tools/enemy/stages.mjs` counts a boss's own rows as routes (tests).

## W3 matrix framing (`--matrix-frame=line` is the before)
`matrix_take.gd` `_place`: a lethal melee victim stands 40 deg round toward the camera at the same reach, Rivet aiming at it; `matrix_crop.gd`
measures the robot death's own parts. What plays is unchanged. Re-score `evidence/n36/routes2/scores.json` (70 robot cells): death 2 -> 3 for
chainsaw and katana on thug and gunner, claw on gunner and war machine, electro baton on war machine; mean 2.89 -> 2.99; still 2: hand cannon on
the war machine (blunt reads like the pierce topple: art). Hit and reaction carried over. `matrix_frame_64_before_after.png`.

## Checks
Full unit 5259 passed, 0 failed (1 known flaky); narrow 23 passed; node `tools/enemy` 49/49; lint 20/20. Mutation: `robot_death_table.gd` boss
lines 4/4; `robot_death_overload.gd` 8/20 then 6/20 on a fresh sample after splitting the timeline (survivors are paint constants). No scenarios
(render only). Debt accepted three times. DECISION lines `n36 routes2 W1`, `W2`, `W3`.

## What did not work
Godot ignored `--resolution 1920x1080` all day: takes recorded 1280x800 (cropped 640x400 per side, scaled up); this morning's takes were 1080p.
DISPLAY5's taskbar now cuts its usable height to 1032 px. The overload's first smoke (soot-dark) vanished on dark paving: now pale grey.

## Waivers retired
war_machine `deaths_by_type` (8 of 8): `robot_deaths.json` boss electric row + `evidence/n36/routes2/scores.json`.

## Next steps
A crumple read for the blunt death on the war machine (the last robot death cell at 2).

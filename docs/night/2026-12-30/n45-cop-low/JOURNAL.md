# n45 cop-low: journal

**Seen:** the patrol cop walks, waits and shoots in one and the same pose, both arms at Rivet. Only a red dot changes.
**The worst of it:** a raised arm means nothing, so the player learns to look at a dot of four pixels.
**What will be different:** the pistol hangs at his leg until a wind-up begins; the arms come up on that very tick.
**How one could tell:** a reader who gets the stills with the red dot hidden names who is about to shoot, 15 of 20 on two seeds.
**Forecast (08:21):** with the marks hidden, today's cop gets about 8 to 10 of 20 (a guess); with the gun low 17 or more.

- 08:18 **The flat cop.** `human_reactions.json` `ghost_wound` gives the survivors of Tonnage's ground slam (`stomp`, `stomp_wave`)
  the class `blast`, which plays the 2.2 s knock-down. That table is view only: the sim never lays them down (`FighterFx.down_ticks`
  stays 0), so they walk and shoot while drawn on their faces. The drawing is wrong, not the sim. Real knock-downs
  (rockets, cars, rams) set `down_ticks` 54 and `rise_ticks` 29: there nobody shoots.
  Kept: he doubles up on his feet (the drawn heavy blow). Not taken: holding him down in the sim for the drawing's 2 s, which would make the slam stronger.
- 08:18 No drawing with the gun low exists: `foe_gait_drive.gd` has said "gun low" since n31, but only the flags of the cut-out arms change; the
  whole-figure sheets of the walk and the run both aim. `cop_patrol_walk.png` has empty hands, four steps and a broader man.
- 08:20 First plate (40 figures, only the arms redrawn, the way n35 gave SWAT his kit): good at once. Two cells of the eighth step had the gun in the
  wrong hand; that row goes on the next plate as extra figures.
- 09:16 **First readers, seed 1:** marks hidden 8 of 20 off, 18 on; with marks 14 off, 20 on. Seed 2 (09:33): hidden 4 off, 18 on; with marks 18 and 18.
  All four misses with the marks hidden have the gun up; in two he is seen from behind, where the shipped aiming drawing hides both arms.
- 09:31 **Flat cops, ten seeds of the normal gauntlet:** 0 of 405 shots lying down, off as well as on. The slam kills the men it throws there, so this proves
  nothing. With cops that live through it: 4 of 163 off (all in seed 1), 0 on. State hashes equal in all twenty pairs.
- 09:47 **A fault the readers could not see.** In the film the gun drops between two rounds of a volley and the second round leaves on the tick it comes up again.
  `RangedTell` counts only to the opening round. Counted: 82 of 159 shots came out of a gun that was not up for three ticks.
- 09:57 Up as long as rounds are left: 11 of 159. The rest: loaded, his turn, standing, only the line to Rivet missing; he fires the tick it clears.
  Up there too: 0 of 159, and the gun is up 21 % of his time instead of 16. Stills, film and flat count with the switch on are taken again.
- 10:22 **Final version read again:** marks hidden 19 (seed 1) and 15 (seed 2), with marks 20 and 18. Seed 2 lost three: two are men who hold
  their aim with a round left or the line blocked, one is a reader who named the man who had just shot. Not tuned further on these stills.
  Flat cops 0 of 163, state hashes the same as off.

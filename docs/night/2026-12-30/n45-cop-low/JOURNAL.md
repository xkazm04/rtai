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

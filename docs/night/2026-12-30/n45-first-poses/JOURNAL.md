# n45 first-poses: journal

**What I saw first (14:51, Torque seed 1, street seed 7, chase seed 2, windowed, with the engine's own list of what is loaded where).** Everything the four earlier
pieces named is one thing: a sheet read from disk in the frame it is first drawn. Torque tick 64 (41 ms) his walk sheet; tick 76 (39 ms) `torque_acts.png`, which was only
guessed before; tick 29 his hit sheet; chase tick 1642 (38 ms) the SWAT officer's walk sheet and head; street tick 1339 (36 ms) 14 cut parts of the robot rig.

**The worst thing:** Torque's two frames in his first steps, one after the other.

**What will be different, and how one can tell:** one loader, `SheetsAhead`, a child of the view that needs the sheets; what each scene can show is worked out by the
same tables the poses use. The ticks above fall under 20 ms, nothing is loaded late any more, hashes and stills stay equal.

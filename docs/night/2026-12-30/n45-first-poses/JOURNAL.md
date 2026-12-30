# n45 first-poses: journal

**What I saw first (14:51, Torque seed 1, street seed 7, chase seed 2, windowed, with the engine's own list of what is loaded where).** Everything the four earlier
pieces named is one thing: a sheet read from disk in the frame it is first drawn. Torque tick 64 (41 ms) his walk sheet; tick 76 (39 ms) `torque_acts.png`, which was only
guessed before; tick 29 his hit sheet; chase tick 1642 (38 ms) the SWAT officer's walk sheet and head; street tick 1339 (36 ms) 14 cut parts of the robot rig.

**The worst thing:** Torque's two frames in his first steps, one after the other.

**What will be different, and how one can tell:** one loader, `SheetsAhead`, a child of the view that needs the sheets; what each scene can show is worked out by the
same tables the poses use. The ticks above fall under 20 ms, nothing is loaded late any more, hashes and stills stay equal.

**15:26, it holds.** Torque 64 and 76: 42 to 48 ms, now 5 to 12. Chase 1642: 27 to 35, now 9 to 11. Hashes equal.

**15:35, a scare.** In all three street pairs every frame of mine was slower, by 1 to 7 ms, not only first uses. All phases grew by the same factor, the graphics card's too, with the same
number of draw calls, and the loader is off by then. Four more short pairs in turn: whichever ran first in a pair was the faster one. I take it for the machine; see the report for the numbers.

**17:29, second round.** Asked to settle the street. Twelve timed runs are void: my temporary switch did not compile, and I had not waited for the unit run that said so. The mended one got no capture slot.
The street's lists are out; Torque and the chase stay. Next time: the red or green of the unit run first, then the slot.

# n45 first-hitch: journal

**What I saw first (11:27, King, Kronk and Torque, seed 1, 60 s each, windowed, with the per-node probe).** The three named causes are two.
- When a boss engages, the camera eases and at tick 32 the art changes from the 70-degree set to the 55-degree one. Everything warmed at the start
  was warmed for 70 degrees only. So at tick 32 the street's props are read, parsed and loaded again (22 to 34 ms), and Dent's driver loads his
  55-degree sheet on the first car in reach (11 to 12 ms: King tick 968, Kronk 366, Torque 33).
- `prop_occlusion` has a second first use nobody had named: the outline a hidden body is cut by is traced from the picture the first time somebody stands
  behind a crate row or a dumpster, 15 to 21 ms each (King ticks 989 and 1028, Kronk 2413, Torque 162 and 230). Most of it is waiting for the graphics
  card to hand the picture back.

**The worst thing:** Torque's tick 32: a frame of 56 ms just as he comes at you.

**What will be different, and how one can tell:** both pitches are made behind the load, and the outlines too; the driver is shown once at the start.
The named rows at those ticks go below 2 ms, on the same seeds. State hashes and stills stay equal.

**12:03, the worst first use was in no list.** The boss bot never takes a soul's shape. Made to do it (`--servo-ghost=`, King, seed 1), one frame cost
46 ms (Tonnage), 56 (Kerf) and 112 (Ohm): same reason, the boss angle's sheets. With them asked as the camera eases: 6, 5 and under 3 ms.

**Two ways for the load.** First everything was made behind the load: 92 to 131 ms, most of it spent waiting for fifty strips of which the fight's
outlines need two. Now the load waits for those two only and the rest is collected one a frame before the camera reaches the swap.

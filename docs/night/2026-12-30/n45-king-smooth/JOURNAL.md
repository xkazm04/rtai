# n45 king-smooth: journal

**What I saw first (the 07:20 recording read again, before any run of mine).** The 22 slow frames were counted with `--spans` on. That
probe walks the whole tree every 30th frame. 14 of the 22 stand on frame 30n + 1 (901, 931, 1021, 1051, 1201, 1424 is not one, ...), and so do both of
the two slow frames with everything off. So more than half of the 22 are the probe's own. Left: a block at ticks 914 to 921, then single ones.
The three "dearest nodes" (`prop_occlusion` 25 ms, `ghost_deploy_warm` 16 ms) belong to frames 0 and 30, the load, and cost the same
with everything off (22 and 17 ms).

**The worst thing:** the block at 914 to 921: a car's first dent (13 ms), then King's own drawing at 4.5 ms a frame.

**What will be different, and how one can tell:** counted without the probe, on and off in turn, same seed; the drawing calls a frame
of King's view fewer, the pictures at fixed ticks the same.

**10:10, the first pair without the probe (seed 1, 90 s).** Off 70 slow frames, on 40. So no switch "brings" them; with the machine busy
either side can have more. What they are: every part of the frame a half slower at once, on top of a frame that is already 14 to 16 ms.
The switches were therefore not tried one by one: there was no surplus left to share out among them.

**What King's own part is.** 144 circles for a coin volley, up to 192 for his dust, 14 for each cloud of smoke, each a shape of its own sent
to the graphics card every frame. And the rigs of beaten guards and of riders who left are stepped and posed for the rest of the fight.

**Two ways for the car (200 bands a frame):** keep its drawing while it stands, or cut the script around it. Neither built: 0.46 ms headless,
and on is already below off. The discs were the bigger piece and are exact.

**10:28.** Seed 1, 60 s in turn: before 60, now 5, off 20. The machine was slower during "before" (the sim's own step, the same work, 1.6
against 1.1 ms in places), so the honest number is the one at ticks where that step took equally long: drawing 4.8 -> 3.3 ms.

# n45 king-smooth: journal

**What I saw first (the 07:20 recording read again, before any run of mine).** The 22 slow frames were counted with `--spans` on. That
probe walks the whole tree every 30th frame. 14 of the 22 stand on frame 30n + 1 (901, 931, 1021, 1051, 1201, 1424 is not one, ...), and so do both of
the two slow frames with everything off. So more than half of the 22 are the probe's own. Left: a block at ticks 914 to 921, then single ones.
The three "dearest nodes" (`prop_occlusion` 25 ms, `ghost_deploy_warm` 16 ms) belong to frames 0 and 30, the load, and cost the same
with everything off (22 and 17 ms).

**The worst thing:** the block at 914 to 921: a car's first dent (13 ms), then King's own drawing at 4.5 ms a frame.

**What will be different, and how one can tell:** counted without the probe, on and off in turn, same seed; the drawing calls a frame
of King's view fewer, the pictures at fixed ticks the same.

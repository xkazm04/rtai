# n45 servo-duel: journal

**Seen first** (22:40, seed 1, normal launch, 20 s, then a log of what his rig draws, two bots, five seeds each).
He never stands idle (0.2 s a minute), his feet do not slide, 31 blows a minute. **The worst thing: his blows do not
travel.** The pad is wound up in one picture and 6.1 m further on, thrown, in the next (thrust 7.1 m); body and facing
jump with it (0.5 m, 26 degrees). The backhand's pad then stands in front of him while the blow bites 75 degrees to
either side: 22 of its 37 hits landed where no arm of his was drawn (boss bot, seeds 1 to 5). The vault turns him 180 degrees in one picture.

**What will be different:** the pad swings to Rivet over the last eight ticks of the wind-up and meets him where the
blow does; he turns in the air. One can tell it from the frames of one swipe side by side.

**22:59, a second fault:** in the air he is still pushed out of crates and walls. He hangs behind one, then crosses up to
3.8 m in one tick at the end of the flight (vault, hop, the swipe's lunge). Mend: a flight is not held up (`ServoFlight`).

Two ways for the pad: (a) the swing fixed to the middle of the cone, (b) the swing to where Rivet is, inside the cone.
(a) is what stands in the shipped picture's end pose and is exactly what misses the backhand's hits, so (b).

**23:22, on film:** his legs stretched to 5.6 m as he came down (a foot that had never been tucked stepped from where
it had left the floor). Mended. **23:44:** the flight hooks moved from `servo_duel.gd` to `servo_moves.gd`; the fights and
the drawing are the same to the row (seeds 1 to 3).

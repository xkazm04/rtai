# n45 stop-turn: journal

Seen (every tick of a bot's fights written down): he stops seldom, and then nearly always with a leg out; but about every
four seconds, when he turns a strafe round, his whole body flips by 90 degrees in one frame with his aim held still.
Worst: that flip. Different: he goes through the facing of his aim; on a stop his feet come together and he stands as he
walked. Told by counts of the same fights off and on, and by strips of the same ticks.

- 19:41 The gate held my first run for its whole time; since then ten fights run in one engine.
- The switch had no row in `launch_flags.json` although the common brief says so: added.
- Cause of the flip: `RivetStride.row` may go from one side of the aim to the other in one go. Cause of the snap at a stop:
  the stand is drawn in the aim's facing, the walk one facing beside it. Cause of the held leg: the stride steps by ground covered.
- The braking is 40 m/s2: from a walk he stands after about four ticks, plus three in which the walk drawing is kept.
- Run drawings at 0 m/s come from the end of a dodge, not from the walk.
- Two ways for the turn after a stop, same ticks and camera. A: he stands in the facing he walked in for 7 ticks, then in
  his aim's. B: he turns feet together in the walk's own passing drawings, then stands. A lost: with the pistol walking
  right he threw the gun arm out and pulled it back, and the gun pointed off his aim for 7 ticks. B kept.
- "A run becomes a walk in one frame" is mostly the same event: 64 of 97 are a strafe turned round, ten ticks from run to
  run. No mend of its own.

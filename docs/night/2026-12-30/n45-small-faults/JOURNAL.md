# n45 small-faults: journal

**Seen first (14:40 to 14:52).** Tape 404: the rocket trooper stands from tick 880 to the end, 22 m off, no sight of Rivet,
no goal, speed 0. In the same tape a SWAT man walks on the spot at the kerb four times, 656 ticks in all. In fights where the
men live through Tonnage's slam, 76 of 497 rounds leave a man who is drawn lying down.
**The worst thing:** the trooper: he is out of the fight for good.
**What will be different:** those three counts go to nothing, and a man shoots as often as before while he stands. One can tell
by `project/dev/small_faults/faults_gauge.tscn`, which plays whole fights and counts all of it from outside.

**Found in `docs/`.** `cop-low` looked at the cop on his face before me: the sim never lays him down, only the picture does. It
turned down laying him down in the sim, because the slam would become stronger. I keep to that: he may move as before, but
neither shoots nor strikes. `free-spot` has moved Kronk's sedan and the one at downtown_court behind its own switch.
`armed-body` has Gloria's true gun tips behind its switch, which is on in a normal launch.

# n45 same-fight: journal

**What I saw.** On seed 7 wave 3 begins at tick 3172 or at 3493, the two numbers `late-waves` reported. Both come without
a window too: 3172 is the fight without the pick cards, 3493 the one with them.
**The worst thing.** A film with cards and a count without them are two fights from the first card on, and nothing says so.
**What will be different.** One command names the first tick at which two ways of starting a fight part, and one flag
gives a film the fight of the counts. One can tell by a trace of the whole state, tick by tick.

## Written while working
- 11:19 A trace a tick: input, dice, a hash of each part of the stage, every fighter in numbers.
- 11:20 Seed 7: the bare sim and the street's whole view are equal on every tick. With the cards the two part at tick 1291, the
  first clear: the world plays on under the last death (LastKillHold) before the cards show, and Rivet walks on in it.
- 11:43 In a window, seeds 7 and 1: equal to the headless run of the same kind on every tick, also at the machine's own frame rate.
- `street_ab.mjs run` leaves the cards out only in a window: headless, `street_frames.gd` opens them whatever `--play` says.
  That is how `late-waves` got one of each. The file belongs to `city-cost`; named in the report, not touched.
- 11:45 With `--pick-hold=0` the film plays the fight of the counts, tick for tick.
- 11:46 The hold does read the drawn body (its pose clock). In a real fight (seed 5, four waves, 60 and 20 frames a second) it
  never decided anything, but a test with a body posed every third tick gets its cards at tick 67 instead of 66. Mended.
- 12:05 With `--n45=on` a second cause: a film window of 1920x1080 parts from the count at tick 273, the first wave. At 1280x720 it does not.
- 12:43 In a window, `--n45=on`, `--pick-hold=0`, 1280x720: seeds 7 and 1 write the same trace as the count, byte for byte. Seed 3 did not get its turn.

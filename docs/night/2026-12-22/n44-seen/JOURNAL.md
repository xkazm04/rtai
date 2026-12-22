# n44 seen: journal

## Design note (10:05)

What I saw, in last night's merged takes (gauntlet, King, Krump; night 43 on) at play size:

1. Behind a boss he is gone. Krump stands two and a half Rivets tall; when the bot rolls behind him
   only a brown dome shows over the bubble canopy, and it is the same brown as Krump's back.
2. His own ghosts and hit bursts are drawn over him: Tonnage's teal body lands on top of him, a claw
   hit throws a white star the size of his torso in front of his chest.
3. The game already knows this problem and answers it three times in three ways: a capsule of ink
   behind a crate (PropOcclusion), the same capsule behind Kronk (KronkXray), a capsule behind a
   roof (CityOcclusion). None is his shape, none works for the other bosses, foes or effects.

**Prediction.** With one rule for everything that can pass in front of him, a stranger can put a
finger on Rivet in every still of a close fight, and nobody notices that a rule exists: in a frame
where nothing covers him, no pixel changes. How to tell: the share of frames with at least half of
his silhouette showing goes to about 100 % in all five fights, and a reader with unlabelled stills
points at him in the frames where he could not before.

**Two rivals**
- A, twice printed: his own drawing is printed once more over everything on the actors canvas, not
  at full strength. What covers him is thinned over his outline and nowhere else.
- B, ink through: only where something covers him, his exact outline is printed as an ink figure with
  the cream edge and his vermilion collar, the way the crates do it today with a capsule.

## The instrument (10:10)

`project/dev/seen/seen_meter.tscn` stops a fight every few ticks and draws the still frame six times:
Rivet alone on top, plain and tinted (his whole silhouette), then the game's own frame plain and
tinted, without and with the new print. A pixel of the silhouette is seen when tinting him changes
it. Off and on come from the same frame, so they pair exactly; the bots and the sim are untouched.

## Cycle 1 (10:20): the two rivals

Same frames (Torque ticks 120 to 1000, gauntlet seed 1 ticks 1572 to 2700).

- **A, twice printed, kept.** At a flat 62 % it already gives him back everywhere, but over white
  crates he washed out and over Krump's olive he went muddy. So the print is split as a print would
  be: his ink lines, his collar and the paper keyline go on in full, his flat fills at 55 %
  (`rivet_seen.gdshader`). He reads as himself behind a crate, a cop, a boss, Tonnage's ghost.
- **B, ink through, dropped** (`dev/seen/seen_ink.gdshader`, `GTAI_SEEN_RIVAL=ink`). It has to ask,
  pixel by pixel, whether the screen still shows him, which needs a copy of the screen and guesses
  wrong where the cover is as brown as he is. Partly covered, he became two figures, half bronze and
  half burnt black; over a dark blue cop the ink figure was one more dark man. Stronger than A only
  on white crates.

One rule replaces three: with the flag on, the ink capsule behind crates (PropOcclusion), behind
Kronk (KronkXray) and behind roofs (CityOcclusion) is left out for Rivet. Other bodies keep it.

Share of sampled frames with at least half / at least 80 % of him showing, main -> now:

| fight | half | 80 % |
|---|---|---|
| gauntlet seed 1, waves 2 and 3 | 98.1 -> 100 | 96.2 -> 100 |
| Krump | 97.0 -> 100 | 87.4 -> 100 |
| Torque | 97.1 -> 100 | 87.9 -> 100 |
| King | 100 -> 100 | 96.4 -> 100 |
| Kronk | 100 -> 100 | 92.1 -> 100 |

Honest reading: on main he is more than half hidden in only 0 to 3 frames of a hundred. It is a
matter of moments (rolls behind crates, a slam on top of him), and those are the moments that count.

## Cycle 2: the man in his claw, and the places the brief did not name (10:30-10:55)

- Finisher yard: the second print laid his arm and body over the man he holds, so half a cop vanished
  under the claw in the one picture that is about the cop. The print now rests while he grips and comes
  back over 10 ticks. In those frames the flag changes nothing, by choice (worst 43 % seen, both arms).
- Close fight, seed 11, duel style (225 frames): 80 % seen 96.9 -> 100, mean .963 -> .987.
- Rain, seed 7 (175 frames): 80 % seen 89.1 -> 99.4, mean .880 -> .922.
- Quest 1 start (152) and a city fight on foot (100): he is hardly ever covered there; mean
  .986 -> .996 and .985 -> .993. A passer-by crossing in front of him goes half through his legs.
- One city frame (tick 804) reads 76 % in both arms with nothing over him: a fault of the meter in
  that frame, not cover. Left in the numbers.
- The table of cycle 1 was taken at a 50 % fill; the kept value is 55 %.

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

## Cycle 3: final numbers and the blind reading (11:05-11:15)

Re-measured at the kept 55 % fill (same runs as cycle 1): the "off" column is identical, "on" as well
to the third decimal. Half seen / 80 % seen / mean, off -> on: gauntlet seed 1 waves 2-3
98.1 -> 100 / 96.2 -> 100 / .950 -> .995; Torque 97.1 -> 100 / 87.9 -> 100 / .879 -> .998; Krump
97.0 -> 100 / 87.4 -> 100 / .869 -> .997; King 100 -> 100 / 96.4 -> 100 / .914 -> .997; Kronk
100 -> 100 / 92.1 -> 100 / .906 -> .998.

Blind reading: the 12 moments where main shows least of him (Torque 3, Krump 3, King 2, Kronk 1,
gauntlet 3), cropped to 800x450 so that he is not mid-frame, no labels. Two helpers, each saw every
moment once, half of them off and half on.

| | found | ease 1-5 (mean) |
|---|---|---|
| off | 9 of 12 | 2.1 |
| on | 12 of 12 | 3.6 |

The three misses are Torque 444, Torque 840 and Krump 1380. What they disliked with the flag on: over
the pale crates the boards show through the ball, and he can read as on top of the crates and not
behind them. Kept: the alternative on main is that he is not there.

## Cycle 4: my "before" was unfair to main (11:25-11:50)

Looking at the roof case I found a fault in my own instrument. Both arms came from one run with the
flag ON, and "off" only hid the second print. But the flag also leaves out the ink capsules with which
main marks him behind crates, Kronk and roofs, so the "off" pictures of cycles 1-3, the stills and
the first blind reading showed a main with no capsule. The "off" shares above are "visible", not the
brief's "visible or marked". The takes were right: they are two runs, flag off and flag on.
Fixed: the meter now draws the off arm by main's rules (`dev/seen/seen_main.gd`) and counts the
capsule (`off_marked`). Every number, still and blind answer above this line is replaced below.

Fair numbers (`off` = main as it is, its capsule counted as a mark), fill 55 %, same frame for both arms:

| run | frames | half seen or marked | 80 % | mean | worst frame |
|---|---|---|---|---|---|
| gauntlet seed 1, waves 2-3 | 157 | 98.1 -> 100 | 96.2 -> 100 | .950 -> .995 | .46 -> .94 |
| Torque | 140 | 97.1 -> 100 | 88.6 -> 100 | .882 -> .998 | .04 -> .99 |
| Krump | 135 | 97.0 -> 100 | 87.4 -> 100 | .870 -> .997 | .00 -> .92 |
| King | 140 | 100 -> 100 | 96.4 -> 100 | .914 -> .997 | .50 -> .99 |
| Kronk | 140 | 100 -> 100 | 93.6 -> 100 | .907 -> .998 | .67 -> .99 |

Main's capsule moves these by a point at most: it is cut to the prop and lands beside a roll.

Blind reading again, two new helpers, new crops, main drawn as main (12 moments, each seen once by
each helper, half off and half on):

| | found | ease 1-5 (mean) |
|---|---|---|
| off | 9 of 12 | 2.0 |
| on | 12 of 12 | 3.7 |

One helper missed Krump 1380, Torque 444 and Torque 840 with the flag off. With it on, both still
note the crate boards showing through him, and that he can look as if he were on top of the crates.

## Cycle 5: the fill goes to 70 % (11:45-11:55)

Three of the four blind readers complained about the boards showing through him, so the same Torque and Krump
moments were drawn at 70 % beside 55 %. On the crates he keeps his brown and reads as one body; on
Krump's canopy the two are nearly alike. Kept 70 %. What it costs: whatever is in front of him keeps
30 % of itself over his figure and no more. The table and the blind readings above are from 55 %.

Behind a building (Rivet moved there by hand, 12 frames): main shows a cap and a black diamond, 41.7 %
of frames half seen or marked; with the flag 100 %.

Final: the three "on" clips and all stills re-made at 70 % (12:00-12:07); the watch points hold in
both arms (Torque 3.0 s and 7.0 s, Krump 17.0 s, gauntlet 9.8 s).

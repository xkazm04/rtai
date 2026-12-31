# n45 souls-feel: journal

**01:05, 31 December. Read before looking.** The souls have been worked on four nights (n31 one press, n39 chain, dread and answers,
n40 Dent's cars, n45 frame costs). Nobody has counted presses: what a person asked for and what he got. From the code I expect:
- a key of a soul that is still locked does nothing and says nothing (`GhostNumberKeys.pressed` returns empty: no refusal is counted);
- a second soul pressed while the first still stands is refused, though the first has long struck: Tonnage stands 81 ticks and hits on 27;
- the refusal shakes a chip in the lower left corner, where nobody looks who fights.

**The measure.** `project/dev/souls_feel/souls_gauge.tscn`: whole street fights without a picture, all four souls in hand. A hand with its own
dice points at the nearest foe (up to half a metre off), presses mostly a soul that is back, one press in four blindly, and sometimes two in a row.
Of each press: went, refused and why, silent; the strike; whom it hit; whether it hit the one it was pointed at.

**01:22. First count, the game as it was, seeds 300 and 301 (23 presses).** 15 brought the soul, 8 did not. Kerf is the worst: 6 of 7 presses
refused ("no target"), five of them with the foe pointed at 9.0 to 9.7 m away; his reach is 9 m. Nobody can see that border. A soul that comes, comes on the
tick of the press (0 ticks) and strikes after 12 to 27; nothing is slow there. So the fault is in the presses that bring nobody, not in the strikes.
The hand of this first count pressed on the very tick a foe came within 10 m, which makes Kerf look worse than he is; from here on it waits a quarter
of a second to a second, as a person does. (`--feel-hand=hasty` keeps the first form: its two hashes are the proof that "off" is the old game.)

**What will be different** (`SoulPress`, `SoulPressView`): a press that is a moment early is kept. The soul on the street makes room once his strike has been
seen; a clock with 0.3 s or less left is waited for; Kerf waits up to 0.75 s for a foe a step outside his reach. And when nobody comes, a ring round Rivet
says why: how far the clock has run, a padlock, or the border of Kerf's reach. One can tell by the count of presses that bring a soul.

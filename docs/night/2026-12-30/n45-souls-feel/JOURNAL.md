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

**01:33 to 01:41. Two forms, the same five seeds (300 to 304, from wave 3, 2400 ticks each).** Off: 53 presses, 39 brought a soul (74 %); refused: 8 clock, 4 "no target", 2 busy.
Every soul that came struck, and 35 of 39 hit the man pointed at. First form (Kerf waits only for a man past his reach): 42 of 54, the four "no target" were still there:
men 7 to 8 m away behind a wall. Second form (behind a wall too): 48 of 57 (84 %), no "no target", no busy; the nine left are clocks with more than 0.3 s to run.
Kills 72 and 71: more answers, not more strength. Off, seeds 300 and 301 with the first hand end on the two hashes written down before there was any code.
Waiting is not free: of four Kerfs who waited, two cut nobody (the man died, or was behind the wall again). That costs him half a second, as before.

**On film** (seed 302, tick 420): Kerf's key goes down while Ohm stands. Off: nothing in the street answers. On: small marks at Rivet's feet, Ohm fades, Kerf cuts.

**02:02. Correction, and five new seeds.** The counts above are a little too good on both sides: the counter took a refused press for a good one when the same key was pressed
again within a second. Mended (`SoulWatch`), all ten fights counted anew: seeds 300 to 304 off 38 of 53, on 47 of 57; new seeds 305 to 309 off 42 of 51, on 43 of 50.
Together 77 % to 84 %. The new seeds gain almost nothing in the share; what holds on both is that "another soul stands" and "nobody in reach" fell from 12 to 2.

**City.** A normal start locks all four souls, so a key there said nothing at all. Now the padlock stands over Rivet, three times of three. The ring under him is faint on the pale pavement.

**02:05. With every switch of the night on**, seven presses of 37 were still "busy" with nobody on the street: Rivet wore a full form. The rule is old and stays.
My ring drew a full clock then, which says "ready" and is false. It now shows how much of the form's time has run.

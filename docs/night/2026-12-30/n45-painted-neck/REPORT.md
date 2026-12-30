# n45 painted-neck: one picture of Rivet with the stripes painted on his neck

## Now and before

- Before: the stripes sit on a band that is wider than his neck and has its own black outline. It looks worn, like a ring.
- Now, in one picture: his metal runs from under the helmet into the shoulders, and worn stripes are painted on it. Nothing goes round his neck.
- Nothing in the game has changed. The picture waits for the owner's yes.

**My one doubt: the paint goes too far down.** The neck itself is very short under the big helmet, so the stripes also cover his
shoulders and the upper half of his chest. The owner said "paint on neck". The brief allowed a second image only if the first
showed a thing round his neck. It does not, so I stopped at one.

## Expected, and did it hold

- Expected: the shape makes the ring, not the stripes, so a column without a line across it reads as paint. It held.
- Not expected: at the boss pitch the same paint covers so much of the slim chest that it looks more like a painted chest than a neck.

## Two readers who were told nothing

Each saw one picture and the question "What is orange and black in this picture, and is it a separate object or part of the body?"

`paint.png`:
> The orange and black area is a set of diagonal hazard stripes across the robot's neck, upper chest and shoulders, just below the
> helmet. It looks like part of the body, as worn paint on the metal, and not a separate object such as a scarf or collar. The
> stripes have no outline, thickness or shadow of their own. Their lower edge flakes away raggedly into the bare brown metal, and
> the zigzag crack in the chest runs straight through them.

`today.png`, asked as a check that the question can also come out the other way:
> The orange and black element is a wide band of diagonal hazard stripes circling the robot's neck, between the domed helmet head
> and the riveted torso. It reads to me as a separate object: a collar or neck ring worn around the neck, not a painted part of the
> body. It flares out past the neck, has its own heavy black outline, and overlaps the top of the chest and shoulders. Its flat,
> clean, saturated colour also lacks the rust, rivets and hatching seen on the rest of the metal, though a built-in collar plate
> painted with stripes can't be fully ruled out from the picture alone.

- The first reader named "scarf or collar" unasked. I cannot rule out that such an agent sees project notes, so it may not be fully blind.
- The second reader's path contained the folder name `painted-neck`; it still said "separate object".
- A third reader saw a wrong "today" of mine (a round band that does not ship) and also said separate object. That picture is replaced.

## At game size (mock)

`mock_70.png` and `mock_55.png`: top row at 64 px/m, below enlarged.

- **Stripes:** still seen at both pitches, front and diagonal. The orange is duller because the paint is worn.
- **Head:** still stands off the body, by its own black outline and the notch between helmet and shoulders.

Bright orange pixels at 64 px/m, today > painted, one still cell each:

| | front | diagonal |
|---|---|---|
| street | 657 > 640 | 612 > 658 |
| boss | 287 > 338 | 176 > 315 |

Their mean colour goes from about 226, 93, 13 to 203, 88, 31 on the street.

The mock is one drawn piece laid under the helmet of today's cells. It has small dark scraps at the shoulders, and the hose arm's
top is cut on the street. Those are faults of the mock, not of the picture.

## How many cells carry the neck

Figures counted on the sheets by a script, both pitches together. A few roll cells hide the neck.

| Sheets | Cells |
|---|---|
| Stand | 28 |
| Walk | 128 |
| Run | 128 |
| Claw strikes and heavy blows | 98 |
| Guard; hit, deflect and fall | 80 |
| Roll | 128 |
| Knock-down | 40 |
| Hold (street only) | 20 |
| **Bare Rivet together** | **650** |
| Katana cut | 60 |
| Slide (built, off) | 64 |
| Pistol, Gloria, machine pistol on the bare body (50 sheets, `--armed-body-n45`) | 782 |
| All shipped sheets with a weapon, copies without muzzle flash included (274 sheets) | 3255 |

There are also three card sheets of head or bust (15 drawings), the HUD's `rivet.png` and `rivet_mood.png`, five faces in
`d5/portraits`, and the loading picture. **The dialogue and HUD faces show the thickest ring of all.** I did not open or count
the pictures in the quest folder.

## The cheapest honest way, after a yes

About 17 images, plus retries. The counts per step come from what earlier lanes needed for the same cells.

1. **One image: the stand, both pitches, all eight facings.** Show it to the owner before going on. A script can put this neck into the
   standing cells, because he holds still there.
2. **About 11 images: the other bare sheets.** walk-collar and collar-rest repainted the bare cells with 12 images, stand included.
   Give the painter each sheet with the band cut out, as here. A script takes only neck, chest top and shoulders from the result.
   Their packers are in git before 43342053a (`tools/art/rivet_plate*.py`); they must take a larger patch than the hoop's.
3. **No image: the fifty armed sheets,** by the one command in the armed-walk report. Not tried with this neck: its masks look for the
   band, and here the shoulders change too, so expect some work on it.
4. **Two images: the katana cut.** One or two more for the slide, only if it is ever turned on.
5. **Two or three images: the faces and cards.**
6. **Not included: the other weapons.** Until they get the bare body as those three did, he has the old band with them.

A script alone cannot do it: arms cross the painted chest in the walk, run and strikes. walk-collar tried carrying one drawn piece per
facing through the stride by code and dropped it for torn ends and wrong places behind the arms.

## Earlier work used

- n44's two paintings of the stand, for the reference and for a sharp `today.png`.
- The reports of walk-collar, collar-rest and armed-walk. All the earlier prompts I read named a thing (hoop, collar, scarf), also as "never".
  Mine names only neck, metal and paint.
- **Left out on purpose:** `older_drawings.png`. Its head card also has a rim and a hard lower edge and would have pulled towards a ring.

## See it

Open `C:/Users/kazda/kiro/gtai-masters/n45/painted-neck/paint.png` beside `today.png` (both 700 x 700, the head in the same place).
The mocks are made again with `python mock.py` in `C:/Users/kazda/kiro/gtai-art/n45-painted-neck/`.

## Landed, and taken back

- Landed: this report, the journal, one provenance line. **Images: 1 of 2, no retry.**
- Taken back: nothing.

## Checks

- Lint: all 23 checks pass.
- Unit tests and scenarios: not run. No code, data or art of the game changed.

## Written outside my own folders

One line in `steam/ai-provenance/2026-12.jsonl`.

## Found, not mine

- On the street, today's front standing cell has thin grey scraps left and right of the band, seen when enlarged.
- The loading picture and the `d5` faces show an older Rivet with a square head.

## For the owner

1. **Is this it: paint on the bare metal, nothing worn?** I recommend yes to the kind.
2. **How far down may the paint go?** I recommend only the neck and the slope of the shoulders, with the chest bare, and brighter orange.
   That would be asked for in step 1's image and seen there first.

## Still weak

- Only one facing is really drawn. Side and back are not shown.
- The chest lost its riveted plates in the picture. They should come back when the sheets are painted.
- The crack through the chest is new; I asked for it to tie the paint to the metal.

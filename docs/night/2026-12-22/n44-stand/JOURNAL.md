# n44 stand: journal

## Design note (10:10)

What I saw, his shipped sheets side by side at one texel density (stand, walk, run, strike):

1. Boss pitch: two robots. The stand is a thin figure with a small helmet and pipe legs, the walk a
   stocky one with a big round helmet and heavy boots. Code draws the stand 1.15 times larger to
   hide it, which makes the thin one taller still. Each start and stop swaps the builds.
2. Street: the standing helmet is 1 to 17 % wider than the running one, by facing, covered in
   halftone dots and a net of bright orange cracks; the run is smooth red-brown bronze.
3. Every sheet has its own metal, and the walk and run even one per row: running right he is redder
   than running down; at the boss pitch running up-right he is salmon pink. So a repainted stand
   alone would only move the jump from "stand to walk" to "stand to strike": the strike, the guard
   and the hit sheets are painted in the old stand's metal.

Prediction: the boss pitch gains most, because there the build changes and not only the shade. In
the street the gain is that nothing flashes when he stops. How to tell: helmet width stand to run
1.00 in every facing at both pitches (now 0.92 to 1.17), helmet metal of stand, strike and run within
5 % of each other per facing, and a reader who is told nothing calls the stills one robot.

Two approaches:
- A, new drawings: one sheet of eight standing facings a pitch, painted from the walk sheet as model.
- B, no new drawing: the stand is taken from the walk itself, its passing step (or its upper body
  joined to the old stand's legs), so metal and size are right by construction.

## Drawings (2 of 6 calls)

`stand_70` and `stand_55` (gtai-art/n44-stand), refs: the walk's contact step in eight facings as
the model, the old stand for the pose only, the camera guide. Both came out right the first time:
all eight facings, arms on the right sides, a rigid ring at the neck.

### For `roll` and `slide`: the wording that got the run's metal and size at the first try

Both sheets came out right on call one. The full text is in `C:/Users/kazda/kiro/gtai-art/n44-stand/`
(`mk.py` writes `jobs.json`; `refs/` are ready to copy). What did the work:

1. **Ref 1 is the walk itself**, not the old sheet of the pose: `refs/walk_70.png`, `refs/walk_55.png`
   (or `run_70.png`, `run_55.png`): one cell per facing, enlarged x2, on flat #00B140, in 4 x 2:
   right, front right, front, front left / left, back left, back, back right. The boss pitch's refs
   are already darkened as the game draws that sheet (x 0.79, 0.83, 0.75), so what comes back needs
   no grading. Call it "the MODEL SHEET of the game's hero robot".
2. **The old drawing of the pose comes second, for the pose only**: "use it ONLY for the pose and for
   which way each figure faces; its metal, its proportions and its surface texture are WRONG and must
   not be copied". Then the camera guide as Ref 3 ("about 70 degrees", "about 55 to 60 degrees").
3. **The metal**: "The same smooth red-brown bronze plates as Ref 1, with the same few thin rust seams
   and small rivets (no halftone dots, no cross-hatched helmet, no bright orange crack network), the
   same brightness and the same colour of metal in ALL figures".
4. **The build.** Street: "CHIBI PROPORTIONS, an enormous dome helmet about half of his whole height
   and wider than his torso, on a short barrel body with short stubby legs, big boots and thick short
   arms (measure Ref 1; do not draw a larger or smaller head or longer limbs)". Boss pitch: "a big
   round dome helmet a good third of his height, a sturdy barrel chest, thick plated legs with big
   heavy boots and thick arms (measure Ref 1: he is stocky; do not draw the thin limbs and the small
   head of Ref 2)".
5. **The size**: "Every figure is drawn at the same scale as in Ref 1: the helmet as wide and the
   figure as tall as in Ref 1."
6. **The collar**: "the same RIGID hazard collar: a hard metal ring painted in orange and black
   diagonal stripes, rigid like a pipe flange; never cloth, never a scarf, no loose ends, no folds".
7. **The arms**: "His RIGHT arm is the plated arm with the closed metal hand (on the picture's left
   when he faces the viewer, the near arm when he faces the right edge). His LEFT arm is the dark
   ribbed HOSE ending in a pale drill-spike (the near arm when he faces the left edge)."

After the call the metal was within 3 % (boss pitch) and 5 to 13 % (street, a touch too bright) of the
run's helmet. Do not level it in the PNG: give the sheet a row in `tools/art/rivet_level.py` (SHEETS)
and `RivetLevel` draws it in his one metal: helmet median r g b (164, 109, 81) in the street,
(126, 90, 65) at the boss pitch. That holds while `--stand-n44` is on. Packing: `tools/art/rivet_stand.py`
(`figures` keys and cuts, `larger` measures his head against the walk and the run).

## Cycle 1 (10:45): the new stand is in, and one metal for every bare sheet

- Worst thing: at the boss pitch he changes build when he stops; in the street he changes colour.
- Rival B (the walk's passing step as the stand) compared on a sheet beside A, both pitches: right
  metal and size for free, but the boots are together, and in the side and back facings he stands on
  one leg with the other foot in the air. A stands with weight. A kept.
- A alone would have moved the jump: strike, guard and hit sheets are in the old stand's bronze. So
  every row of every bare sheet gets a measured factor (`rivet_level.py`, `RivetLevel`).
- Two readings of n43 were wrong and are corrected behind this flag: facing straight away the ear
  discs had passed for the helmet (his run "wider" by a fifth, so an away strike was 10 % too large in
  the street and 10 % too small at the boss pitch), and the salmon run up-right had most of its
  helmet left out of the colour reading.
- The guard and hit rows (5 to 24 % larger than his run) are drawn at his size too, or he would have
  swelled into every parry.
- Boss pitch, claw on the run up-left: the upper body turns up to 18 degrees about the collar, so the
  pelvis sits over the thighs. First try also turned his legs (child of the card): fixed, tested.

## Cycle 2 (11:05): two blind readers, and a correction for `roll` and `slide`

Two helpers, each shown one unlabelled set (eight facings, standing and running, both pitches) and
told nothing about a change. "Same robot, build, material and light?"

| | off | on |
|---|---|---|
| street | 1 yes, 7 nearly | 3 yes, 5 nearly |
| boss | 0 yes, 4 nearly, 4 no | 0 yes, 5 nearly, 3 no |

- Street holds. At the boss pitch metal and head size are no longer named, but the build is: my stand
  is a heavy block beside a lean runner.
- **`roll`, `slide`: my boss-pitch wording above is wrong.** "He is stocky, sturdy barrel chest, big heavy
  boots, thick arms" made him too fat. At p55 say: helmet WIDER than the chest; a small tapered chest
  that narrows to a waist with a separate pelvis; LONG jointed arms with small fists; LONG jointed
  legs, over a third of his height, with a gap between them; lean, not stocky; seams, small rivets on
  chest, arms, thighs and boots, dark gaps at the joints. Give the run sheet as a third reference.
  The p70 wording (chibi) stands.
- `--act=none` in the course keeps the pistol in his hand; the bare course is `--act=none:claw`.
  Seen that way, the armed stands have the fault this lane repairs for the bare one.
- Up-right run (p55): the plain run's legs were red/green 1.68 where the other facings are near 1.5;
  levelled 1.49. The reader still calls it pinker, with greenish ear disc and hand: one factor for a
  row cannot cool the plates without greening the pale parts.

## Cycle 3 (11:30): a leaner boss stand, and the up-right run out of its salmon

- Call 3 of 6: the boss stand drawn again with the corrected wording. Waist, long jointed arms and
  legs, small rivets; head and metal as before. First stand and A2 captured on the same course.
- Rival B in the engine too (same course, seed and view): it stands with boots together, and up-left it balances
  on one leg with the other foot behind. (It was drawn with A's levels, so its colour there says nothing.)
- Up-right run (p55): row 3 of the run grid is graded onto the spread of row 7 (`rivet_grade.py`),
  shown from a second file behind the flag. First with a factor of its own: too bright (the helmet
  crop is the row's dark part); now with row 7's factor.
- Two fresh blind readers, boss pitch only: A2 alone 2 yes, 5 nearly, 1 no (the salmon run); A2 and the graded
  run 1 yes, 7 nearly, 0 no. On main: 0 yes, 4 nearly, 4 no. What they still name: runs have more
  contrast than the calm stand, and the down-left run shrinks its body under the head (pair 4).

## Cycle 4 (11:50): he shrank in every block, and what the frames say

- Looked at the guard and hit rows at their drawn size beside the new stand: at the boss pitch the crossed
  arms and the thrown-back pose came out a fifth too small (sizes 1.211 and 1.243: the arms hide the
  helmet, so its width was misread). Heads matched row to row are one size: now one size a sheet, from
  the open guard, with a test. This was in the first commit of this lane, never on main.
- The table's metal is 174 115 83 (street) and 134 95 68 (boss); the numbers in the note for `roll`
  and `slide` above were an early reading. `RivetLevel` levels whatever has a row, so nothing to redo.
- Metal over his whole body in captured frames, stand against run, distance in rgb, mean of eight
  facings (worst): street 14.1 (19) to 4.2 (10); boss 7.9 (17) to 4.5 (8).
- Helmet width, stand over walk and run: street 1.02 to 1.28, now 0.95 to 1.05; boss 0.92 to 1.14, now
  0.97 to 1.02 (heads matched drawing to drawing, `reg.py` in the lane's scratch).
- The prediction asked for 1.00 and one robot. Width and metal hold within 5 %. "One robot" holds as
  "nearly": no reader says no any more, and most say nearly.

## Cycle 5 (12:30, the director's follow-up): the collar as a plate, the gun in the same metal

- Collar: calls 4 and 5 of 6 paint the two finished sheets again with only the collar corrected, beside an
  enlarged reference of the run's collar. Flat, straight cut, broad stripes at once, but wider than his neck: the
  corners hung over his shoulders like a cape. The packer cuts the plate to the outline of the first
  painting's collar and inks the cut. A reader still called the boss row a rolled scarf: black stripes
  that ran into the ink notched the edge. Now an unbroken orange edge runs inside the ink.
- The shipped street walk and run still wear the round, twisted collar; only the stand is a plate.
- Gun and bare claw: four measures before one held on screen. Helmet only: the pistol's body went further
  off. One factor a weapon: a third of the street seam left. Median over the body with a fixed brightness
  limit: matched on the sheets, and in captured frames the street pistol was at 18 (main 4), worse than
  doing nothing. The limit let darker pixels in as the factor rose. By hue, against the drawing's own
  highlights and with the game's downscale in it, the tool is within 1.6 % of the frames.
- Every weapon captured in both views, eight facings, and looked at beside main. Boss view: the mini-nuke's and
  the chainsaw's stand moved further from their run (8 to 13, 9 to 13), so both keep main's metal there.
- By this measure the bare stand against the bare run in the street is 17 on main and 11 now, not
  the 14 and 4 of cycle 4: that one had the fixed limit too.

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

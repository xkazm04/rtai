# n43 halves: journal

## Design note (00:45)

What I saw, reading the code and a sheet of crops at 64 px/m (claw pressed on the run, eight headings):

1. A claw strike on the run drops the run grid for a three-cell standing sheet. He moves at full
   speed with both boots planted: he glides for 0.3 s a hit, and a chain is one long slide.
2. A reload on the run is not drawn at all: the armed walk wins over the reload strip, so the
   magazine fills with nothing to see.
3. A hit with a gun out swaps the running grid for a standing cell for 0.18 s: he stops dead in the
   picture while he keeps moving. The arm's recoil is off on every running grid, so a gun fired on
   the run kicks nothing, and with a gun out no boot plants.

Prediction: if the legs under a strike are the legs of the run he was in, the eye reads "he ran
through him", and pressing the claw while running stops feeling like a brake. How to tell: on the
eight-facing sheet no frame of a moving strike has the strike sheet's own boots; in a clip at play
zoom a fresh pair of eyes cannot point at the seam; the boots under a strike advance with the
stride phase (counted: distinct leg cells a strike, before 3 frozen, after the run's own).

Two approaches:
- A, the splice: the action cell keeps the upper body, the running cell gives its legs; both cut
  along the ink between the painted parts and joined at the hazard collar.
- B, the bend: the strike cell's own legs are swung by a banded mesh (as RivetSoleSheet does).

## Interface for claw (`RivetHalves`, features/characters/rivet_halves.gd)

- Place your cell on `rig.head_card` as `RivetStrike.placed` does. `RivetFrames.step` then calls
  `RivetHalves.join`; nothing else to call.
- Give a new sheet a row in `tools/art/rivet_hips.json` ("half": "upper", a `legs` box round each
  thigh and boot per "row,col") and run `python tools/art/rivet_hips.py` (`--check=<dir>` draws the
  cuts). No row for a sheet or cell = drawn whole and planted: right for a throw or a seize.
- `RivetHalves.hit_index(rig)`: 1 jab, 2 backhand, 3 slam, 0 no strike.
- A drawn point is `card.to_global(card.offset + texel)` after the step; `RivetHalves.shift(rig)` is
  how far the join moved the card.
- `RivetHalves.split(rig)`: he is on running legs now.

## Cycle 1 (00:45): the claw on the run

- Cause: `RivetWalk.path_of` gives way to the strike sheet.
- Fix: approach A for the street's strike and run sheets; the legs are a child of the card.
- Seen on the sheet: legs run under the claw in seven headings; the eighth stood against the
  street's edge in my course (fixed by starting further in).

## Cycle 2 (01:20): the boss pitch, reloads, recoil, armed boots

- Cuts for both view arts: strike, run, walk and the nine drawn reloads. An arm painted across a
  thigh stays as dark metal, so no hole shows where it was.
- A reload now wins over the walking grid when it has cuts (`RivetReload.over_walk`).
- The arm's kick is drawn on the armed walk and run grids too (`RivetRecoilDraw.warp_of`).
- Armed boots plant on the run: `rivet_soles.json` holds the measured soles of the armed run grids.
  The bend starts under his hands so the barrel stays put. Armed WALKS (four cells) do not plant.
- Unit tests only at this point; not yet looked at in the engine for these four.

## Cycle 3 (01:30): hits on the move

- A light hit, and any hit with a gun out, no longer drops the running grid for 0.18 s.
- A heavy bare hit has its own drawn cell on a second sprite; it is cut too and rides the legs.
  SHARED EDITS: one line in `player/player_guard_view.gd`, one in `player/player_guard_pose.gd`.
- Rival B is built (`dev/rivet_motion/halves_rival.gd`, `--rival`), not yet compared.
- Lost a capture slot: the run started while `rivet_halves.gd` had a wrong name in it. From now on
  the unit tests pass before a capture is queued and the scripts rest until it is over.

## Cycle 4 (02:20): blades, and one metal

- Found with a unit test over eight facings and both pitches: a blade swung on the run plants him
  too, and on the diagonals it shows a standing facing cell. 96 blade cells are cut now (katana,
  plasma sword, chainsaw, baton; street and boss pitch).
- Both halves are drawn in the metal of the running grid he is in (measured on the same body part,
  his legs), so his colour does not jump when a strike or a reload starts or ends.
- Mistakes that cost capture slots: `tilt55` is a view without drawn cards, the boss pitch is
  `tilt`; and the course had a type error no test loaded. A unit test loads the course now.
- Seen only in composites made outside the engine so far; the engine sheets are queued.

## Cycle 5 (03:05): the rival, and the boot that switched sprites

- Rival B filmed on the street, same seed and course as the splice's "off" sheet: the strike's own
  legs bent by a mesh. It LOST: the crotch tears open between the two legs in most facings, the hose
  and glove hanging over a thigh stretch with it, and he still never takes a step, because one
  drawn stance is all there is to bend. The splice stays.
- The run stopped at the first "on" take: the planted boot moves from his card to the legs under a
  strike and back, and `RivetSoleSheet` connected its draw signal twice. Fixed, with a test that
  goes back and forth. The same test found that a boot under an armed action was never planted (an
  edit of cycle 2 had not been applied, though that cycle's entry did not say so).

## Cycle 6 (03:27 to 03:50): what the first full sheets in the engine showed (boss pitch, 6 acts)

The waist holds: claw, reload, hit and blade keep his stride in all eight facings, no gap at the
belt. Four faults the offline composites had hidden:

1. A shot on the run pulled the visor into a beak: the arm's bend is a capsule wide enough to
   catch the helmet. Tried a guard ring round the helmet: it saved the visor and sheared the barrel
   where the gun is drawn against it. Kept: on the run his whole upper body rocks back about his
   hips as one piece and bends at the waist only. The paper keyline stays on while it does.
2. An armed boot planted on a down diagonal squashed the leg (there is less leg to bend under a
   gun). Its reach there is 13 texels, not 28.5: a little slide is left, the leg keeps its length.
3. Up-right a black blob hung beside the waist: the running cell's own fist kept as shade. Shade is
   now only drawn between his legs, and 13 cells lost a fist, shoulder or hose stub.
4. The striking helmet was 15 % too dark (110 against 128; main 131). I had matched the action's
   legs to the run's legs, but the sheets paint helmet and legs in different ratios. Each half is
   now matched to its own half of the run: helmet by its median, legs by their mean.

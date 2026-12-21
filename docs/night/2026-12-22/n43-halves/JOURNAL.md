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

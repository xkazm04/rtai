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

## Cycle 7 (03:58): both pitches in the engine, sixteen sheets

- The four fixes of cycle 6 hold at both pitches: visor whole through a shot, armed legs keep their
  length, no blob, helmet back in the run's metal. No gap at the waist in any of 8 facings x 4 acts.
- Colour, honestly: against the run's helmet the striking one is off by 4 % at the boss pitch (main
  6 %, cycle 5's version 15 %) and 7 % in the street (main 13 %), mean of the five facings with
  bare road behind him. The three others have a car or a wall in the crop and cannot be judged so.
- Scraps the strike's own legs left behind (a thigh plate that read as a second, torn claw) are cut
  in five boss-pitch cells.
- Still ragged: the street's passing step seen from the side, where the drawing hides both thighs
  behind an arm and there is no other cell to borrow them from.
- Scenarios `--changed=int-n43`: 20 passed, no golden moved.

## Cycle 8 (04:16): he no longer grows when he acts

The director saw it on the street claw sheet: the upper body grows as a strike starts. Measured, a
circle fitted to the helmet's outline per cell, against the same facing of his run (x 1.00 = same):

| sheet | right side (0 to 3) | up, down-left, left, up-left |
|---|---|---|
| street claw | 1.08 1.13 1.03 1.13 | 0.99 1.26 1.19 1.18 |
| boss claw | 1.13 1.07 1.04 1.09 | 1.12 1.16 1.21 1.26 |

Reloads: 0.91 to 1.11 in the street; at the boss pitch, with the strips' own x1.15 fit, 1.02 to 1.27
and the assault rifle 1.42. Heavy hit 1.09 and 1.04. A shot on the run is the running sheet
itself: 1.00. It is the paint, not the splice: main grows the same way.

- `rivet_hips.json` now carries `size` per action cell; `RivetHalves.join` and `ride` draw the cell
  by 1/size, then join it at the collar as before, so the seam holds. Standing too, or a strike that
  ends standing would pop.
- Not measured but set by eye: the boss-pitch claw per facing, and five sheets where a blade or a
  pack hides the helmet. Blade wind-ups where no helmet circle is found keep their size (by eye
  within 8 %).
- His claw reaches less far on screen by the same factor; the blow's reach in the sim is untouched.

## Cycle 9 (04:53): seen in the engine

Twenty sheets at 6793e30f7, 0 script errors. The claw holds one size in all eight facings at the
boss pitch; in the street two spots were over-corrected (down-left, one down-right cell: an arm
beside the helmet had pulled the measuring circle wide, 1.26 measured, 1.13 by overlay). So: one
size per facing, not per cell, and the street claw's eight values checked against the cells by eye.
Reload next to his own armed run: metal medians within 4 % (helmet, boss pitch). Rust ink painted on
the reload sheet still reads a little more orange at a distance; that is the drawing.

## Cycle 10 (05:05): the hit course measured nothing after its first heading

My course refilled his health on the tick of the blow, so his view saw health fall only once a take:
seven of eight rows in every hit sheet so far, main's too, show a plain run. The sheets of 03:55 and
04:52 prove the heavy hit in the first heading only. Course fixed (refilled at the start line).

## Cycle 11 (05:09): whole legs on the passing step to the right

Worst thing left in the street claw sheet: running right, two of eight steps had torn thighs, because
in the bare run his forearm is painted over them. The molotov run holds both arms clear on the same
step, boots on the same spot, so those two cells now take their legs from it (`sheet` in the spec;
metal levelled to his run like every other half). No new art.

## Cycle 12 (05:18): his dash ghost keeps his running legs

A dash begun mid-reload or mid-swing left a ghost of the uncut cell: planted legs beside the running
ones. The ghost now copies both halves (one flag-gated line in `player_motion_dash_view.gd`). Proved
by unit test, not yet seen in a take.

## Cycle 13 (05:21): his size is the size he started the blow at

Claw found it, the director relayed it: cycle 8 sized every action to the RUN, but he stands larger
than he runs, so a standing Rivet shrank into his blow. I had written "standing and running agree";
true of the pistol, wrong for the bare claw. Standing helmet against the run's, by octant from right,
clockwise:

| pitch | r | dr | d | dl | l | ul | u | ur |
|---|---|---|---|---|---|---|---|---|
| street | 1.05 | 1.10 | 1.12 | 1.06 | 1.08 | 1.07 | 1.01 | 1.17 |
| boss (with the strips' x1.15) | 0.92 | 1.01 | 1.04 | 1.06 | 1.11 | 1.11 | 1.11 | 1.04 |

- `RivetSize` (new, 43 lines): remembers the strip he is on while no action plays; an action is drawn
  at that strip's size and keeps it to its end. Starting or stopping to walk mid-blow changes his
  legs, not his size. The next blow takes the size of what he does then.
- The table's `starts` holds every strip an action can start from, armed ones too: the electro gun's
  run is 0.85 of the bare run, the assault rifle's 0.89, so their reloads are now smaller, not larger.
- Merged n43-claw first; its blows count as a grid (its change), its three stated sizes are kept.
- Tests: stand, run, stand to run, run to stand, eight facings, both pitches: within 0.2 %.
- Blades: swings were levelled to the pistol run's metal and flashed orange against the greyer blade
  run; now to that blade's own run.
- Looked at the lunge at the boss pitch because it seems huge: helmet 145 px against 142 in the run.
  It is the wide stance. Left alone.
- The sheets of 05:33 (tree of this cycle): the heavy hit now shows in all eight headings on running
  legs, the claw holds one size in the street.

## Cycle 14 (05:50): he shrinks when he raises a blade, and I had painted him purple

Read off the 05:33 sheets. (a) The blade wind-ups are painted 0.79 to 0.93 of his run at both
pitches (the baton's left one 1.05), so he shrinks as the blade goes up and pops back on the cut; on
main too. My fit found no helmet circle there and had quietly said "1": the table now states each
size, read off a grid. (b) The plasma sword's wind-up went purple on my branch only: the metal was
sampled at the top of the picture, which there is the glowing blade, and the level pushed blue up.
Blades are now sampled over the collar.
Checked and left: the plasma-rifle reload looks large, his helmet is 158 px against 158.

## Cycle 15 (06:00): the look the director asked for, and a loose boot

Sheets at 831a2f44c, 8 facings, both pitches, flag off and on: claw, reload and plasma sword from a
stand; claw, katana, plasma sword and claw-under-a-hit on the run. 0 SCRIPT ERROR. The claw keeps
his size out of a stand and out of a run; the wind-ups no longer shrink him; the plasma sword is
bronze again.
Found in the zoom: in the street's passing step to the right a dark scrap of the far boot hung
loose behind his shin (the bottle hand covers the rest of it in the sheet the step is borrowed
from). Three versions composited: as it was; the scrap dropped; the plasma-sword run's cell (whole
boot, but a hole at the hips where the fist was, or a flat dark block if filled). Kept: the scrap
dropped. All 64 street steps composited under the wind-up after it: no other scrap.

## Closing look (06:12): he starts, or stops, in the middle of a strike

New course flag `--change=start|stop` (the stick flips six ticks into the act). Claw, right and
down-left, both pitches, every 2 ticks: the legs change under him within the strike, his helmet keeps
its size to the strike's end, the waist holds, no boot is left behind. Not fixed: in the street his
metal turns redder on the tick he starts walking, because the run sheet is painted redder than the
stand and the action follows the sheet its legs come from. Between stand and run without a strike
the same jump is on main.

## Close (06:40)

- Blind check: a helper got four claw sheets under neutral names and no word on what changed. Mine
  ranked first and second ("running"), main's third and fourth ("sliding"). Faults he named in mine
  are in the report's Still weak; the worst is the waist at the boss pitch, running up-left.
- Gates on ea8a7a207, `--changed=int-n43`: unit 2014 passed, scenarios 24 passed, lint 23 of 23.

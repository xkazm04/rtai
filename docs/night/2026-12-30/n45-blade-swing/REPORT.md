# n45 blade-swing: the katana cuts where he aims, in all eight facings

**Before:** in five of eight facings Rivet stood in his guard while a pale arc went by; on the first tick that cuts, the drawn blade was up to 180 degrees from the blade the game hits with.
**Now** (`--blade-swing-n45=on`, off by default): he draws the blade back, cuts through where he aims, ends wide and comes back to guard, in all eight facings, at both pitches, standing and running.
**The drawn blade follows the blade that hits:** 9 to 13 degrees off in the middle, 26 at worst, where it was 88 and 180.

## What was expected, and whether it held

- *A reader told nothing names the direction from one frame in seven of eight facings.* Held, 16 of 16, but it proves little: **the old drawing also got 16 of 16**. His body and the arc already told the direction.
- So I asked two more readers a harder question: is he striking, or only holding the blade? The frames are the tick the blade meets the aim.

| facing | right | left | down | up | the four diagonals |
|---|---|---|---|---|---|
| old | striking | striking | striking | holding | holding on the run, unsure standing |
| new | striking | striking | **holding, unsure** | **holding, unsure** | striking (the two lower ones unsure standing) |

  New: striking in six of eight facings. Old: three of eight. Straight toward the camera the old thrust read better in a single frame than the new cut does.
- *The drawings of one image agree, those of two less.* Better than expected: no drawing had to be thrown away.
- *The hips on the run are the weak spot.* They hold; one crumb is left (see "Found, not mine").

## Earlier work used

n43-halves (his upper body on running legs), n43-claw (five facings mirrored to eight), n44 stand (one metal, one size), n45 walk-collar (the steel hoop), n33 (back to guard six ticks after the cut). n33's plasma-wide, a body without a blade and a turned blade, stays off and is not used: n15 had tried composed blades and dropped them.

## Landed

- `project/features/characters/rivet_cut.gd`, two sheets `art/view/{p70,p55}/rivet_cut_katana.png` (five facings by six poses), table `rivet_cut.json` with its schema, `tools/art/rivet_cut.py` and `rivet_cut_guide.py`, ten unit tests.
- `project/dev/rivet_motion/cut_probe.gd`: reads the drawn blade against the sim's a tick at a time, in the dev course or in a real fight.
- The boss chain's third hit has no arc now: he goes straight in. The one chain that carries its own lunge keeps the old thrust drawing.

Taken back: nothing. Two readings of mine were wrong and are fixed: which side a cut comes from, and which tick is on screen (JOURNAL.md, 06:45).

## See it

`node tools/dev/run.mjs res://dev/rivet_motion/halves_course.tscn --windowed --act=fire:katana --view=tilt70,tilt --pair --lane=--blade-swing-n45`

## Measured

Angle between the drawn blade's tip, seen from the arc's centre, and `MeleeSweep.drawn`, on the eight ticks that cut (5 to 12), eight facings, dev course, seed 1, one cut a facing:

| | median | worst |
|---|---|---|
| street, standing, off | 88 | 180 |
| street, standing, on | 13 | 26 |
| street, running, on | 12 | 24 |
| boss pitch, standing, on | 10 | 21 |
| boss pitch, running, on | 8 | 25 |

Boss pitch, off: not measured, the shipped sheets carry no blade tip there. The worst tick is mostly the ninth, where the sim's blade lies between two drawn poses.

In real fights, seed 1, off and on from the same run of the sim (every melee tick the probe logged is identical):

| | swings | drawn as the new cut | median | worst |
|---|---|---|---|---|
| gauntlet wave 1, off | 4 | 0 | 106 | 149 |
| gauntlet wave 1, on | 4 | 4 | 17 | 43 |
| King, blade chain, on | 44 | 42 | 6 | 25 |

- The gauntlet sample is small: four swings. The 43 comes from an aim between two facings; the dev course only aims straight along one.
- The King's two missing swings came while another animation was playing, with the switch off as well. The boss chain's third hit is left out of the angles.
- The bots do not swing a blade by themselves, so the gauntlet bot was given a helper that does (`project/dev/rivet_motion/blade_hand.gd`).
- The King film showed what no strip did: on the chain's second hit the arc ran almost right round behind him (up to 262 degrees). Fixed, now 101.

Time strips, a frame every second tick, same seed and camera: `stand_street`, `stand_boss`, `run_street`, `run_boss`, each `_off.jpg` and `_on.jpg`.

## State of the checks

- Lint: all 23 checks pass.
- Unit, `--changed=int-n45`: 8776 passed, 0 failed, 3 skipped. My diff reached the whole suite because int-n45 moved on meanwhile.
- Scenarios, `--changed=int-n45`: 64 passed (headless).
- Not run: replay digests on their own. The switch only changes what is drawn, and the sim rows of both fights are the same with it off and on.

## Written outside my own files

- `rivet_frames.gd` (two lines), `rivet_strip_warm.gd` (one), `player/rivet_swipe_tip.gd` (two), `player/rivet_swipe_view.gd` (the arc follows the sim's sweep for a drawn cut and starts anew at each; none for a thrust).
- `project/features/arena/arena_rigs.gd`: one line, the rig feed also names the side the sim cuts from. With the switch off nothing reads it.
- `tools/art/rivet_hips.json`, `project/data/tables/rivet_hips.json`: new rows only.
- `docs/decisions.md` one line, `steam/ai-provenance/2026-12.jsonl` two, `tools/debt/accepted.jsonl` five (two files past the soft size cap, one dev folder grown).

## Found, not mine

- **The first cut after drawing goes the other way.** `MeleeSweep.side` reads the last *finished* hit, so the first street cut runs left to right and all later ones right to left. In the boss chain the side does not change from hit to hit either. I draw what the sim does.
- **The blade bot for bosses has no blade.** `--boss-blade` only puts the weapon on the wheel now, so the bot claws. It works with `--controls=legacy`.
- A brown crumb a few pixels wide floats beside his hip on some running frames at the boss pitch. It is in the leg half of `p55/rivet_run8_eq_katana`.

## For the owner

**Switch it on?** I recommend yes. The gain is largest in the five facings that had no blow at all.

## Still weak

- Straight toward and straight away from the camera the middle of the cut reads as holding. Against the King a hit-stop also holds that very pose. Two images would repaint it.
- His collar changes at each swing: the armed standing, walking and running sheets still wear the old striped band, the cut has the steel hoop.
- In the left facings his hose arm changes sides, because they are mirrored.
- The boss chain's third hit is drawn straight in while the sim still sweeps it to both sides.
- At the gauntlet's camera distance he is small; the change shows best in the close clips.
- Two more sheets in memory, about 5.5 MB each.

**One more weapon** (chainsaw, plasma sword, baton): four images, about seven minutes of generation, one entry in `RivetCut.DRAWN`, and the hip boxes for 60 cells, which are the slow part. The code stays.

**Images used: 4 of 8, no retry.**

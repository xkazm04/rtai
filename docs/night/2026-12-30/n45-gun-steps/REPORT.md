# n45 gun-steps: report

**Before:** walking sideways with pistol, Gloria or machine pistol, the planted boot rode along and jumped 35 to 41 cm at each new drawing.
**Now:** walking to the right it stays on its mark (0.5 to 1.7 cm a step, greatest jump 1.6 to 2.3 cm). Leftward at the street camera it still moves about 13 cm a step.
**Still:** diagonal gun walks jump as before.

- Expected: the four-drawing walk only needed teaching. Held, plus `rivet_sole_sheet.gd` assumed an 8-column sheet (fixed; not in my list).
- Count (60 s, bot, pistol, seed default): gun walk drawn in 558/3600 frames (15 %) in the pit, 700/3600 (19 %) against Torque; median stretch 9 to 10 frames, longest 54. The bot walks on half stick more than a keyboard player does.
- Found and used: n45-feet-grip report, its step-length rows (they match the drawn boots), n41 slide meter code, n43 sole table.
- Landed: walk plant (profile only), soles for the gun walks, and (a) yes: the redrawn machine pistol run at the street camera had other boot places (up to 11.5 texels, 8 of 24 cells), now measured. Other runs and the bare walk: table rows unchanged.
- Taken back: the diagonal rows (changed, but the film was cut off waiting for the capture slot).
- (b) Scrap and orange point: `p55/stand/rivet_walk_eq_pistol_body.png`, facing row 2 (right profile), the contact drawing seen in strip ticks 63-68; column 0 or 2 not pinned down.
- State hashes equal before and after, seeds 1 and 2, pit and Torque, views running (5bf61371, 84b74f55, d6783c21, 55a7dd2a). Taken with the diagonals still planted; drawing only.
- Checks: `test_rivet_plant` and the new `test_rivet_plant_walk` (pistol, right and left, both cameras, diagonal untouched): 9 passed, 0 failed. gdformat and gdlint clean; commit hook (fast lint). Gloria and the machine pistol are not in the test: there her walk was never bent (probably the test's flag setup; the film shows both bent). Full lint timed out at 70 s: not run. Scenarios: not run.
- Leftward is measured only headless, pistol: at most 4.3 world px (13 cm) at the street camera, within 3 px (9 cm) at the boss camera. Cause, read in code and not tried: only the right profile takes the drawn step length, the left takes the general one. Start and stop not measured. No bot-fight take; the takes are the walk tile, right profile.
- See it: `node tools/dev/run.mjs walk_slide --windowed -- --view=tilt --ppm=64 --out=<absolute dir>` (lower row is the pistol).
- Takes: `C:/Users/kazda/kiro/gtai-masters/n45/gun-steps/` (six strips, `frames.json`).
- Found, not mine: `--bot=gunplay --weapon=pistol` in the arena fights bare-handed (the wheel stows the gun).
- Written outside my files: one line in `docs/decisions.md`, `tools/art/rivet_soles.py`, `rivet_sole_sheet.gd`. The new test's `.uid` was written by hand (no import run). Ran about 5 minutes past the hour.
- For the owner: nothing. Next: give the left profile its drawn step length, then film the diagonals and plant them if they look right.

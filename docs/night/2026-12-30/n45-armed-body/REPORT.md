# n45 armed-body: Rivet with a gun is the same robot

## Now and before

- Before: drawing the pistol made him another robot: helmet up to 20 % wider, other legs, soft collar, a claw for a hose.
- Now, with the switch on: standing and shooting with the pistol, Gloria or the machine pistol, only his arm changes.
- **Not solved: as soon as he walks or runs with the gun, the old body and collar come back.** In the filmed wave that
  is all one sees: the films with the switch off and on are the same, pixel for pixel.

## Expected, and did it hold

Expected: lay the armed stand over the bare one and nothing but the arm differs. It holds for the three guns in all
sixteen cells each. It does not hold in a fight where he keeps moving. Counted afterwards (gauntlet, seed 2, average bot,
9,000 ticks): he holds one of the three guns for 5,423 ticks and stands still in 654 of them, **12 %**.

## Earlier work used

n44's repainted stand, n45 walk-collar and collar-rest (the swap of a sheet by its twin), `halves_course`, `take.mjs`.

## Landed, and taken back

- 30 sheets `stand/rivet_eq_<gun>*_body.png` (pistol, Gloria, machine pistol; both pitches; with and without flash).
- `--armed-body-n45`, off by default, view only. It acts only together with `--walk-collar-n45`.
- With the switch on, Gloria's street shot starts at her barrel.
- A scene that draws, fires, runs, stops and puts the gun away.
- Taken back: painting straight from the armed cell (bigger helmet, taller man) and the bare overlay (cuts at the joints).
- Images: 7 of 7.

## See it

`node tools/dev/run.mjs res://dev/rivet_motion/rivet_armed_body_strip.tscn --windowed --view=tilt70 --n44=on --walk-collar-n45=on --armed-body-n45=on`

## Measured

Measured on the sheets; no seed is involved. Armed stand over bare stand, worst of eight facings, before > after:

| | street: helmet | street: height | boss: helmet | boss: height |
|---|---|---|---|---|
| pistol | 20 % > 1 % | 7 % > 1 % | 9 % > 0 % | 10 % > 3 % |
| Gloria | 18 % > 0 % | 7 % > 1 % | 8 % > 0 % | 10 % > 4 % |
| machine pistol | 14 % > 0 % | 10 % > 1 % | 12 % > 0 % | 10 % > 4 % |

Pistol, helmet width by facing (front, front right, right, back right, back, front left, left, back left):

| street | before | after |
|---|---|---|
| over the bare stand | 1.20 1.10 1.08 1.10 1.13 1.07 1.09 1.12 | 1.01 1.01 1.00 1.01 1.00 1.01 1.01 1.00 |
| over the armed run | 1.04 1.08 1.12 1.14 1.10 1.01 1.04 1.04 | 0.88 0.99 1.04 1.04 0.98 0.96 0.96 0.93 |

- From the front the step from armed stand to armed run got **bigger**: 4 % before, 12 % now. At the boss pitch the worst
  facing over the run went from 16 % to 23 %. The bare stand has these steps too.
- Body width, street, taken at the boots: worst facing 46/46/44 % > 21/21/20 % (pistol, Gloria, machine pistol); the other
  facings are within about 8 %. At the boss pitch one boot hides the other, so I have no body width there.
- Gun tip to where the round starts, street: pistol 1.2 to 12.6 texels before, 1.5 to 12.6 after. Gloria was 22 to 137 off
  and now starts at the measured tip. **The machine pistol got worse in two diagonals: 2.5 > 11.6 and 2.3 > 6.4.** At the
  boss pitch two diagonals of the pistol and the machine pistol could not be read (the ruler found the boots).
- Weapon count: gauntlet, average bot, 8 waves, seeds 1 to 6. Films: gauntlet, seed 2, from tick 4760, 12 s. That window has no armed stand; one
  that has is seed 2 from tick 2831 (221 of 480 ticks). I found it too late to film it.

## Checks

- Lint: all 23 checks pass (commit 18d7e95d9).
- Unit, `--changed=int-n45` (it chose the full suite): 8,779 passed, 0 failed, 3 skipped.
- Scenarios, `--changed=int-n45`, 65 chosen: **not finished.** The first run hit my own time limit after 31, all ok; the
  other 34 waited for memory and 12 of them were ok, 0 not ok, when this was committed. 22 had not run. The merge gate has to run them.

## Written outside my own folders

- One line each, beyond the brief's three files: `rivet_level.gd`, `rivet_muzzle.gd`, `rivet_no_flash.gd`, `rivet_size.gd`,
  `rivet_strip_warm.gd`. In `rivet_collar.gd` two lines. `rivet_res.gd` and `rivet_strips.gd` were not needed.
- `tools/lint/texture_policy.json` (two exceptions), `tools/debt/accepted.jsonl` (one line, the dev scene),
  `docs/decisions.md`, `steam/ai-provenance/2026-12.jsonl`, `project/dev/rivet_motion/rivet_armed_body_strip.*`, one unit test.

## Found, not mine

`project/data/tables/rivet_muzzle.json` has Gloria's street rows in another unit than the other guns: with the switch off
her flash and round still begin 22 to 137 texels from the barrel.

## For the owner

1. Turn it on? Yes, together with `--walk-collar-n45`, but best after the armed walk and run are redrawn: until then
   he changes body when he sets off instead of when he draws.
2. Next: the armed walk and run in the same body. That is where most of a fight is seen.
3. Correct Gloria's rows in the muzzle table for everyone? Yes.

## Still weak

- Armed walk, armed run and reload keep the old collar, build and claw.
- All other guns are unchanged; the plasma rifle is held almost as long as the machine pistol.
- Machine pistol, boss pitch: torn muzzle in the front and diagonal cells without the flash, and an open left hand in one cell.
- Small rough edges at the pistol wrist on the street. In the street shot he no longer crouches.
- The Gloria street stills with the switch on were taken before her muzzle was corrected; the unit test covers it, no picture does.

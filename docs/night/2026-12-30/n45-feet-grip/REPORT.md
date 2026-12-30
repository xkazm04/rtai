# n45 feet-grip: report

**Before:** walking sideways with the pistol, the foot on the ground crept forward 13.6 cm a step at the boss camera and 6 to 8 cm at
the street camera (bare: 2 cm and about 1 cm).
**Now:** 2.3 cm and 1.0 cm, about as the bare walk. Running was already fine.
**Still:** the foot moves in jumps, because a gun walk has only four drawings. That is the larger slide and it is not mended here.

## What held of the brief

- **The run claim did not hold.** A run takes its step length from `project/data/tables/rivet_motion.json` (`bare_run`,
  `run_cycle_cell`), looked up by the unpainted path. Only a walk reads `StrideMatch`. Run slide measured at 2.6 and 3.2 m/s: 0.6 to
  1.8 cm, bare and pistol, both cameras.
- **The gun walks did miss their rows**, with pistol, Gloria and machine pistol, both cameras: the redrawn sheets `stand/..._body.png`.
  The bare walk (`rivet_walk8.png`) has its row and is drawn from that path.
- **Where a player meets it:** walk sheets are drawn only below 2.5 m/s, and the table gives him 6.75 m/s. So it is a half-tilted
  stick, or the moment of starting and stopping. With keys one hardly sees it. Read in code, not seen in a fight.

## What landed

- Rows in `project/features/player/stride_match.gd` for every redrawn walk and run sheet, measured on the drawn legs. The walk rows
  change the game. The run rows do not: they are for the slide meter.
- Two tests in `project/tests/unit/test_stride_match.gd`: every walk sheet has a step length for each boot, and every redrawn run
  sheet has a row. They were red before the rows. Flamethrower, gatling, katana and plasma rifle are named as exceptions: they keep the
  older single measured length (`armed_cycle_cell`), and on two of them the meter picks the wrong boot.
- No switch. Nothing was taken back.

## Measured

Slide meter (`project/dev/rivet_motion/walk_slide.tscn`, `tools/film/foot_slide.py`), 64 px per metre, pistol, 1.2 to 2.4 m/s:

| net creep a step, cm | before | now | bare |
|---|---|---|---|
| boss camera | 13.6 to 13.9 | 2.3 | 2.0 to 2.3 |
| street camera | 6.3 to 8.1 | 1.0 | 0.2 to 1.3 |
| whole excursion of the foot, boss camera | 64 to 66 | 41 to 43 | 3 to 5 |

In texels a step, worked out from the sheets (general length against drawn legs; contact 1 / contact 2), now 0 by construction:

| sheet | boss camera | street camera |
|---|---|---|
| pistol | 6.9 / 5.9 | 7.5 / 1.0 |
| Gloria | 6.9 / 5.9 | 6.5 / -1.5 |
| machine pistol | 6.9 / 5.9 | 7.1 / 2.6 |

Gloria and the machine pistol were not filmed: their numbers come from the sheets only.

**State hashes**, old code against new, all equal (`dodge_bots.tscn`, seeds 1 and 2): Torque boss fight, two dodge plans each
(`23c85e8c`, `b6e8c85d`, `f043f0b3`, `130de426`); gauntlet of four waves (`013804d5`, `db804920`).

## Checks

- Lint: all 23 passed at 14:47 on the code as committed. Later changes are documents only.
- Unit: 128 passed, 0 failed, in the 18 walk, stride, stand, paint and plant scripts. `--changed=int-n45` picked nearly the whole
  suite (`int-n45` has moved on); I stopped it for time. **The full reached set has not run.**
- Scenarios: **not finished.** `--changed` from my base was cut off at 150 s. The equal hashes are what stands in for it.

## Not done

**No 12-frame strip from a boss fight.** The bots run, and I had no way to make him walk in a fight in the time. The strips are from the
slide meter: the running engine, the boss camera's pitch, the same ticks before and now.

## See it

`node tools/dev/run.mjs walk_slide --windowed -- --view=tilt --ppm=64 --out=<absolute dir>` (the lower row is the pistol).

Takes: `C:/Users/kazda/kiro/gtai-masters/n45/feet-grip/` (two before/now clips, four strips, `frames.json`).

Found and used: n9 `rivet/armed-cycle` in `docs/decisions.md` (older armed grids have their own measured length), n41-rivet's slide
meter, the note in n45-neck-stand's report. Written outside my own files: one line in `docs/decisions.md`.

## Found, not mine

- **The planted boot (`rivet_plant.gd`, n41) only takes 8-column sheets.** The gun walks have 4, so nothing holds their boot between
  drawings. This is the jumping above.
- In the boss camera's pistol walk, one drawing has a thin stray scrap under the gun and a small orange point behind the back.
- The redrawn machine pistol run at the street camera has other legs than the old sheet, and `rivet_soles.gd` seems to hold the old
  boot places. Read from the numbers, not seen.

## For the owner

Nothing to decide. My advice for a next round: let the planted boot take the 4-column walks first (code only), and draw eight frames
only if that is not enough.

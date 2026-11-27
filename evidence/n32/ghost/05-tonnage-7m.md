# n32 ghost 05: Tonnage at 7 m, measured

Measure only, nothing changed. Tool: `res://dev/ghost_n31/ghost_measure.tscn` (n31 shapes.json, 15 shapes per size,
13 for 12 cops), run through `node tools/dev/run.mjs`.

## 2. Lab hits (full circle at the drop spot, victim body radius added, 27-tick charge)

Command: `ghost_measure -- --mode=lab --radius=6.5,7 --full=only --at=spot --out=build/n32/05/lab.json`
(raw rows: `evidence/n32/ghost/05-tonnage-7m-lab.json`).

| cluster | 6.5 m (n31) | 7 m | gain | all foes hit, 6.5 -> 7 (of 15/15/13 shapes) |
|---|---|---|---|---|
| 4 cops | 91.7 % (3.67) | 98.3 % (3.93) | +6.6 pts | 11 -> 14 |
| 8 cops | 86.7 % (6.93) | 89.2 % (7.13) | +2.5 pts | 3 -> 5 |
| 12 cops | 89.1 % (10.69) | 92.9 % (11.15) | +3.8 pts | 6 -> 6 |

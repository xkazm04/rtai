# 09b dump frame cost

rounds: on 3, off 3; 12 frames, one before to 10 after the first frame at the dump tick, median over rounds

### dump1 (tick 1227, 8 kills)

| frame | tick | script on | script off | wall on | wall off |
|---|---|---|---|---|---|
| -1 | 1226 | 3.10 | 3.84 | 12.80 | 13.71 |
| 0 | 1227 | 2.77 | 3.85 | 13.45 | 14.23 |
| 1 | 1228 | 3.51 | 7.43 | 47.94 | 39.49 |
| 2 | 1228 | 1.62 | 2.19 | 18.53 | 21.99 |
| 3 | 1228 | 2.05 | 1.88 | 8.56 | 7.52 |
| 4 | 1228 | 1.46 | 1.77 | 6.28 | 6.61 |
| 5 | 1228 | 1.58 | 1.76 | 6.49 | 6.60 |
| 6 | 1228 | 1.37 | 1.71 | 5.53 | 6.26 |
| 7 | 1228 | 1.17 | 1.78 | 7.38 | 6.26 |
| 8 | 1228 | 1.34 | 1.71 | 5.83 | 6.76 |
| 9 | 1228 | 1.38 | 1.52 | 5.89 | 5.76 |
| 10 | 1228 | 1.37 | 1.46 | 5.93 | 5.53 |

max script on 3.51 off 7.43; max per-frame on - off script 0.17 ms, wall 8.45 ms

### dump2 (tick 1708, 9 kills)

| frame | tick | script on | script off | wall on | wall off |
|---|---|---|---|---|---|
| -1 | 1707 | 5.07 | 4.26 | 20.27 | 14.83 |
| 0 | 1708 | 3.72 | 3.62 | 21.43 | 15.03 |
| 1 | 1709 | 3.99 | 80.61 | 60.36 | 115.11 |
| 2 | 1709 | 1.81 | 2.32 | 12.92 | 21.68 |
| 3 | 1709 | 1.69 | 1.77 | 8.35 | 6.94 |
| 4 | 1709 | 1.72 | 1.69 | 6.78 | 5.76 |
| 5 | 1709 | 1.52 | 1.57 | 6.97 | 5.41 |
| 6 | 1709 | 1.54 | 1.54 | 6.30 | 6.67 |
| 7 | 1709 | 1.51 | 1.39 | 5.86 | 5.45 |
| 8 | 1709 | 1.50 | 1.52 | 7.23 | 5.16 |
| 9 | 1709 | 1.79 | 1.60 | 7.73 | 5.75 |
| 10 | 1709 | 1.48 | 1.36 | 5.69 | 5.24 |

max script on 5.07 off 80.61; max per-frame on - off script 0.82 ms, wall 6.39 ms

frames over 25 ms wall per round (whole window): on 467,746,423; off 217,106,319

per-round script ms at first kill frame: 1227 on: 3.9/2.8/2.8; 1227 off: 3.9/4.4/3.1 | 1708 on: 4.4/3.7/3.7; 1708 off: 3.0/4.5/3.6

dump kill frame script on - off = 0.2 ms (first use) / 0.8 ms (second use)

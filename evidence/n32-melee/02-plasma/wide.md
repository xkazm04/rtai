# n32 melee 02d - the plasma sword with `--plasma-wide` on (HEAD 6c8d6a2eb, no product change)

Flag on = `--melee-sweep --plasma-wide`; off = before.md's render (`volumes/`, HEAD d256cf28a, `--melee-sweep` only).
Render: `blade_volume.mjs --weapons=plasma_sword --game-flags=--melee-sweep,--plasma-wide` -> `volumes-on/`; hit side
re-measured with the flag (`--model --game-flags=...`, headless ring) and judged against it.

## 1. LOOK

Still: `evidence/n32-melee/02-plasma/look_64_off_on.png` (copy of `build/n32/02-plasma/look_64_off_on.png`), 64 px/m,
facing 0, columns = cut-window ticks k6 / k10 / k13 (window k5-k14), top row flag off, bottom row flag on (unlabelled:
ffmpeg drawtext failed on the font path).

Honest read: no, it does not yet read as the plasma blade sweeping wide. The crescent is a flat, solid amber sliver with
no glow or edge life, detached from the blade (the baked strike cell and its blade stay unchanged underneath). It does
move across ticks (k6: a thin arc right of the blade tip; k10: an arc at the top of the frame, behind Rivet; k13: gone),
so it is not one fixed shape, but it jumps about 140 deg in 4 ticks and is absent at k13 while the baked blade is still
shown, so it reads as a ribbon pasted on. Colour: amber/yellow only; nothing red, teal or vermilion.

## 2. Drawn arc = hit arc (deg off the aim, + clockwise; p5-p95 of the blade, union over k6-k14)

| facing | off lo..hi (span) | on lo..hi (span) | hit arc | within 10 deg of [-101, 101]? |
|---|---|---|---|---|
| 0 | -59.9 .. +39.2 (99) | -68.5 .. +42.2 (111) | -101 .. +101 | NO (lo off by 33, hi by 59) |
| 90 | -34.8 .. +26.1 (61) | -94.9 .. +37.1 (132) | -101 .. +101 | NO (hi off by 64); lo ok |
| 315 | -86.2 .. +44.9 (131) | -86.1 .. +44.0 (130) | -101 .. +101 | NO (no change: no crescent drawn) |

Per tick on (facing 0): k6 -56..42, k7 -54..40, k8 -63..34, k9 -67..36, k10 -69..38, k11-14 -60..39 (the baked cell, as
before). Facing 90: the crescent shows at k6-8, k10-12 only (k9, k13, k14 baked cell -35..26). Reach p95 2.2-2.5 m.

Hit vs drawn (blade_volume's 60-cell ring, 12 angles x 5 distances, flag-on hit side): both 20 (off 17), drawn-not-hit 11
(off 14), hit-not-drawn 8 (off 8). In front (angles 0, 30, 60, 90, 270, 300, 330): hit-not-drawn 7 (60 deg x1, +-90 deg
x3 each), drawn-not-hit 2 (300 and 330 deg at the outer ring). Bar 0 and 0: NOT met. The drawn-not-hit behind
(120-210 deg) is the arm/body leakage and the crescent at the top of the frame.

## 3. The group (`plasma_group --plasma-wide --melee-sweep`, 20 swings, headless; `group_on.json`)

| arm | hits per swing (of 4) | swing time | damage per second of swinging |
|---|---|---|---|
| today (flag off) | 2.0 | 0.533 s | 2 x 3 / 0.533 = 11.3 |
| `--plasma-wide` on | 4.0 (20 of 20 swings, all four dummies) | 0.533 s | 4 x 3 / 0.533 = 22.5 |
| old cone | 4.0 | 0.533 s | 22.5 |

Bar 4.0 hits per swing: met (equals the old cone).

## Verdict

Hit side: done (4 of 4, old-cone parity). Draw side: not done. The crescent covers only part of the hit arc (facing 0
-68..+42 vs +-101), vanishes at facing 315 and for several ticks at facing 90, and looks flat and pasted on. Not
measured here: other facings, the owner's windowed play.

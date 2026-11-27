# n32 ground g05a1: yard rounds, legacy | HEAD

Probe `res://dev/ground_n32/yard_rounds.gd` (restored from foes n31), 5 seeds, bands <4 / 4-8.8 / >8.8 m. HEAD = `9be868705` (+ notes commit); legacy = `--foe-moves=legacy`.

| seed | legacy <4 / 4-8.8 / >8.8 = total | HEAD <4 / 4-8.8 / >8.8 = total | HEAD/legacy | cleared tick legacy / HEAD | deaths L/H |
|---|---|---|---|---|---|
| 7 | 5 / 23 / 35 = 63 | **0** / 14 / 19 = 33 | 52 % | 5368 / 4655 | 0/0 |
| 3 | 4 / 10 / 22 = 36 | **0** / 6 / 14 = 20 | 56 % | 4281 / 3643 | 0/0 |
| 11 | 34 / 24 / 50 = 108 | **0** / 6 / 12 = 18 | 17 % | 7040 / 3716 | 1/0 |
| 21 | 6 / 12 / 24 = 42 | **0** / 11 / 26 = 37 | 88 % | 4636 / 5549 | 0/0 |
| 42 | 18 / 8 / 28 = 54 | **0** / 14 / 17 = 31 | 57 % | 5011 / 4321 | 0/0 |

Totals: legacy 303, HEAD 139.

**Bar (HEAD rounds inside 4 m = 0 on every seed): holds.**

Dev verdict lines:
- HEAD: ok exit 0; SCRIPT ERROR 0; unknown arg 0; flags checked: 1 against KNOWN_FLAGS
- legacy: ok exit 0; SCRIPT ERROR 0; unknown arg 0; flags checked: 2 against KNOWN_FLAGS

Raw: build/n32/g05/rounds_head.json, rounds_legacy.json.

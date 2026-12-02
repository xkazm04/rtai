# wk03 CB-05: execution openings, captured and blind-judged

- Capture: `node tools/fight_n33/react_matrix.mjs --ppm=64` over 8 kinds x {katana, plasma_sword, electro_baton},
  `--game-flags=--execution-open=on` and `=off` (build/cb/react/exec-{on,off}, 24 cells each).
- Judges: 3 fresh blind Opus judges, one A/B pair per weak cell (14 cells), each judge its own shuffle
  (`judge_pairs.py`, key `judge-key.json`); reaction 0-3 in the first ticks, and which take reads better.
- Scores per cell and arm: `judge-scores.json`.

Result:
- Blade cells (11): the judges see no difference between the arms (every blade pair "same"). Under this fresh
  judging 10 of 11 already reach reaction 2 in at least 2 of 3 judges on BOTH arms (katana on the patrol cop,
  contractor, SWAT, rocket trooper and warden; plasma sword on all six) — the routes2 W3 reframing already lifted
  them; plasma_sword/riot_cop is 2 of 3 too. Only katana on the contractor-like cells sits at 1 for judge 1.
- Baton lock on the thug and gunner: judges 1 and 3 both pick the `on` take as reading better (2 of 3 confirm the
  change), but reaction >= 2 only from 1 of 3 judges: not enough to retire those cells.
- Baton on the rocket trooper (the launcher drop): not built.
- `--execution-open` stays off: the bar (14 cells to reaction 2, blind-confirmed) is met by the before arm for
  the blade cells and missed for the baton cells.
